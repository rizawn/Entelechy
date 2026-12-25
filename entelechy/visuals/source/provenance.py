"""Brings PROVENANCE.json up to date with the files on disk: sizes, checksums, the sheet each new model was
built from. Says what it cannot explain instead of guessing.

    python -I source/provenance.py <version>          (from the visuals folder)
"""
import datetime, hashlib, json, pathlib, re, sys

root = pathlib.Path(__file__).resolve().parent.parent
game = root.parent
path = root / "PROVENANCE.json"
book = json.loads(path.read_text(encoding="utf8"))
sheets = {}
for f in sorted((root / "source").glob("*.forma")):
    for name in re.findall(r"(?m)^== (\S+)", f.read_text(encoding="utf8")):
        sheets[name] = f


def entry(f, base):
    raw = f.read_bytes()
    if raw[:40].startswith(b"version https://git-lfs"):
        sys.exit("%s is only a pointer: fetch the LFS files first" % f)
    return {"file": f.relative_to(base).as_posix(), "bytes": len(raw), "sha256": hashlib.sha256(raw).hexdigest()}


unknown = []


def renew(old, files, base):
    was, out = {x["file"]: x for x in old}, []
    for f in sorted(files):
        e = entry(f, base)
        more = dict(was.get(e["file"], {}))
        more.update(e)
        if f.suffix == ".glb":
            sheet = root / more["source"] if "source" in more and (root / more["source"]).exists() else sheets.get(f.stem)
            if sheet:
                s = entry(sheet, root)
                more.update({"source": s["file"], "source_bytes": s["bytes"], "source_sha256": s["sha256"]})
                more.setdefault("description", 'Model "%s", built by source/bake_forma.py' % f.stem.replace("_", " "))
        if e["file"] not in was and "source" not in more and f.suffix == ".glb":
            unknown.append(e["file"])
        out.append(more)
    return out


book["manifest"] = "Entelechy visuals, audio and UI theme (%s)" % sys.argv[1]
book["updated"] = datetime.date.today().isoformat()
book["models"] = renew(book["models"], (root / "models").glob("*.glb"), root)
made = [f for d in ("icons", "textures", "models/items") for f in (root / d).rglob("*") if f.suffix in (".png", ".glb", ".jpg", ".hdr", ".res", ".exr")]
listed = {x["file"] for x in book["generated_files"]}
extra = [root / x for x in sorted(listed) if (root / x).exists() and (root / x) not in made]
book["generated_files"] = renew(book["generated_files"], made + extra, root)
book["audio"]["files"] = renew(book["audio"]["files"], [f for f in (game / "audio").iterdir() if f.suffix in (".ogg", ".wav")], game)
book["audio"]["generator"] = ", ".join("source/" + f.name for f in sorted((root / "source").glob("bake_audio*.py")))
book["materials"]["files"] = renew(book["materials"]["files"], (root / "materials").glob("*.tres"), root)
book["code"] = renew(book["code"], [root / x["file"] for x in book["code"] if (root / x["file"]).exists()], root)
book["ui_theme"].update(entry(root / "theme.tres", root))
path.write_text(json.dumps(book, indent=1, ensure_ascii=False) + "\n", encoding="utf8", newline="\n")
print("models %d, icons, textures and item models %d, sounds %d; without a known source: %s" % (len(book["models"]), len(book["generated_files"]), len(book["audio"]["files"]), unknown or "none"))
