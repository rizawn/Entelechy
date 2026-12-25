"""Builds GLB models from the short-form sources in parts.forma with a local Forma MCP server.

    python -I bake_forma.py <parts.forma> <out dir> [name ...]

`== name` starts a model. `!steel Spin_Main` at the end of a line is short for the material
ent_steel and the group <name>/Spin_Main. `%base`, `%lamp` ... insert the block of that name.
`[shape for i in range(n)]` joins n copies into one part.
`%include file` puts another source in its place.
`&NAME(a,b) = expression` makes a short form for the whole file; later ones may use earlier ones.
A group must not end with _wheel, _col, _rigid, _loop or the like: Godot reads such an ending as an order and renames the node.
"""
import json, pathlib, re, subprocess, sys

MATS = {
    "timber": "(0.36,0.25,0.16), metallic=0, roughness=0.85", "stone": "(0.45,0.44,0.41), metallic=0, roughness=0.92",
    "iron_cast": "(0.20,0.21,0.22), metallic=0.75, roughness=0.62", "steel": "(0.62,0.63,0.64), metallic=1.0, roughness=0.32",
    "bronze": "(0.62,0.45,0.24), metallic=1.0, roughness=0.38", "paint_green": "(0.17,0.27,0.21), metallic=0.25, roughness=0.6",
    "paint_ochre": "(0.78,0.55,0.16), metallic=0.1, roughness=0.55", "lamp": "(0.15,0.15,0.13), metallic=0, roughness=0.3",
    "handle": "(0.5,0.35,0.2), metallic=0, roughness=0.7", "cloth": "(0.5,0.45,0.35), metallic=0, roughness=0.95",
    "copper": "(0.72,0.40,0.26), metallic=1.0, roughness=0.36", "bark": "(0.22,0.16,0.11), metallic=0, roughness=0.95",
    "rope": "(0.60,0.48,0.30), metallic=0, roughness=0.95", "gravel": "(0.42,0.41,0.38), metallic=0, roughness=0.95",
    "shingle": "(0.30,0.24,0.18), metallic=0, roughness=0.9",
    "leaf": "(0.32,0.42,0.18), metallic=0, roughness=0.9", "leather": "(0.30,0.18,0.10), metallic=0, roughness=0.8",
    "coal": "(0.05,0.05,0.05), metallic=0, roughness=0.7", "brick": "(0.55,0.27,0.18), metallic=0, roughness=0.95",
    "clay": "(0.50,0.42,0.34), metallic=0, roughness=0.95", "sand": "(0.76,0.66,0.46), metallic=0, roughness=1",
    "iron_ore": "(0.45,0.20,0.12), metallic=0, roughness=0.9", "copper_ore": "(0.22,0.42,0.34), metallic=0, roughness=0.85",
    "ceramic": "(0.90,0.88,0.82), metallic=0, roughness=0.25", "ember": "(1.0,0.36,0.08), metallic=0, roughness=1",
    "glow_lamp": "(1.0,0.86,0.6), metallic=0, roughness=1", "water": "(0.20,0.42,0.50), metallic=0.1, roughness=0.1",
    "rubber": "(0.05,0.05,0.05), metallic=0, roughness=0.9",
    "concrete": "(0.58,0.57,0.54), metallic=0, roughness=0.95", "limestone": "(0.72,0.68,0.58), metallic=0, roughness=0.95",
    "firebrick": "(0.80,0.68,0.48), metallic=0, roughness=0.95", "tin_ore": "(0.16,0.14,0.15), metallic=0.2, roughness=0.6",
    "silica": "(0.88,0.86,0.80), metallic=0, roughness=0.9", "soil": "(0.24,0.17,0.11), metallic=0, roughness=1",
    "glass": "(0.70,0.85,0.88), metallic=0, roughness=0.08", "paint_slate": "(0.30,0.37,0.44), metallic=0.1, roughness=0.6",
    "glow_green": "(0.35,1.0,0.45), metallic=0, roughness=1", "glow_yellow": "(1.0,0.78,0.20), metallic=0, roughness=1",
    "glow_red": "(1.0,0.20,0.12), metallic=0, roughness=1", "paint_red": "(0.55,0.14,0.09), metallic=0.1, roughness=0.6", "sheet": "(0.55,0.58,0.60), metallic=0.8, roughness=0.5",
}
src, out, only = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).resolve(), sys.argv[3:]
blocks, models, cur, short = {}, {}, None, {}
text = src.read_text(encoding="utf8")
while re.search(r"(?m)^%include ", text):
    text = re.sub(r"(?m)^%include (\S+)$", lambda m: (src.parent / m[1]).read_text(encoding="utf8"), text)
for line in text.splitlines():
    if line.startswith("== "):
        cur = models.setdefault(line[3:].strip(), [])
    elif line.startswith("%% "):
        cur = blocks.setdefault(line[3:].strip(), [])
    elif line.startswith("&"):
        m = re.match(r"&(\w+)\(([^)]*)\) = (.*)", line)
        short[m[1]] = (m[2].replace(" ", "").split(","), m[3])
    elif line.strip() and not line.startswith("#"):
        cur.append(line)


def expand(line):
    """Puts the long form in place of every &short(...) use."""
    while m := re.search(r"\b(%s)\(" % "|".join(short or ["$^"]), line):
        depth, a, args = 1, m.end(), [""]
        while depth:
            c = line[a]
            depth += (c in "([") - (c in ")]")
            if c == "," and depth == 1:
                args.append("")
            elif depth:
                args[-1] += c
            a += 1
        names, body = short[m[1]]
        assert len(names) == len(args), line
        given = dict(zip(names, (x.strip() for x in args)))
        line = line[:m.start()] + "(" + re.sub(r"\b(%s)\b" % "|".join(names), lambda k: given[k[1]] if re.fullmatch(r"\w[\w.]*", given[k[1]]) else "(%s)" % given[k[1]], body) + ")" + line[a:]
    return line


def repeat(line):
    """[e for i in range(n)] -> e0 | add(e1) | ... ; Forma itself has lists but no list of shapes to one part."""
    while (end := re.search(r" for i in range\((\d+)\)\]", line)):
        depth, a = 1, end.start()
        while depth: # back to the bracket that opens this list
            a -= 1
            depth += (line[a] == "]") - (line[a] == "[")
        parts = [re.sub(r"\((\d+)%(\d+)\)", lambda m: str(int(m[1]) % int(m[2])), re.sub(r"\bi\b", str(k), line[a + 1:end.start()]))
                 for k in range(int(end[1]))]
        parts = [re.sub(r"int\((\d+)/(\d+)\)", lambda m: str(int(m[1]) // int(m[2])), p) for p in parts]
        parts = [re.sub(r"\((\d+)%(\d+)\)", lambda m: str(int(m[1]) % int(m[2])), p) for p in parts]
        line = line[:a] + parts[0] + "".join(f" | add({p})" for p in parts[1:]) + line[end.end():]
    return line


def flat(lines):
    """Puts every %block in its place, blocks inside blocks as well."""
    return [x for l in lines for x in (flat(blocks[l[1:].strip()]) if l.startswith("%") else [l])]


def code(name):
    lines = ['units("m")', "AX = 0.5"] + flat(models[name])
    return "\n".join(re.sub(r"!(\w+) (\w+)$", lambda m: '| smooth(35) | mat("ent_%s", color=%s) | group("%s/%s")' % (
        m[1], MATS[m[1]], name.capitalize(), m[2]), repeat(expand(l))) for l in lines)


proc = subprocess.Popen("npx -y -p forma-3d forma-3d-mcp", shell=True, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                        stderr=subprocess.DEVNULL, text=True, encoding="utf8")
count = 0


def rpc(method, params, reply=True):
    global count
    msg = {"jsonrpc": "2.0", "method": method, "params": params}
    if reply:
        count += 1
        msg["id"] = count
    proc.stdin.write(json.dumps(msg) + "\n")
    proc.stdin.flush()
    while reply:
        r = json.loads(proc.stdout.readline())
        if r.get("id") == count:
            return r


def tool(name, **args):
    r = rpc("tools/call", {"name": name, "arguments": args})
    res = r.get("result", r)
    text = " ".join(c.get("text", "[image]") for c in res.get("content", [])) or str(r)
    return bool(res.get("isError")) or "error" in r, text


rpc("initialize", {"protocolVersion": "2024-11-05", "capabilities": {}, "clientInfo": {"name": "bake", "version": "1"}})
rpc("notifications/initialized", {}, False)
names = [t["name"] for t in rpc("tools/list", {})["result"]["tools"]]
ev, tx = next(n for n in names if n.endswith("eval")), next(n for n in names if n.endswith("tx"))
bad = 0
for name in only or models:
    tool(tx, action="reset")
    glb = out / f"{name}.glb"
    failed, text = tool(ev, code=code(name), scene=True, out=[str(glb)])
    failed = failed or not glb.exists()
    bad += failed
    print("FAIL" if failed else "ok  ", name, text[:900] if failed else f"{glb.stat().st_size // 1024} KiB")
proc.stdin.close()
proc.kill()
sys.exit(1 if bad else 0)
