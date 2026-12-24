"""Steps 81 to 88 of the survival acceptance: what the exported game did with a world.

compare_saves.py <folder> with 0.json (the world given to the exe), 1.json (saved after playing),
2.json (saved right after a new start), 3.json (saved after playing on). Exit code 1 if a check fails.
"""
import json
import sys


def world(path):
    with open(path, encoding="utf-8") as f:
        return json.loads(json.load(f)["payload"])


def machines(w):
    return {(b["x"], b["z"]): b for b in w["buildings"]}


def total(w, key):
    return sum(float(b.get(key, 0.0)) for b in w["buildings"])


def work(w):
    return {k: v for k, v in w["stats"].items() if k.startswith("worked:")}


failed = 0


def check(name, ok, detail):
    global failed
    failed += not ok
    print("EXE %s %s  %s" % ("PASS" if ok else "FAIL", name, detail))


a, b, c, d = (world("%s/%d.json" % (sys.argv[1], i)) for i in range(4))


def played(name, x, y):
    more = {k: v - work(x).get(k, 0) for k, v in work(y).items() if v != work(x).get(k, 0)}
    check(name, sum(more.values()) > 0, "%.0f s played, runs more: %s" % (y["play_seconds"] - x["play_seconds"], more))


played("production.first_start", a, b)
mb, mc = machines(b), machines(c)
kinds = lambda m: {k: (v["kind"], v["rot"]) for k, v in m.items()}
gap = c["play_seconds"] - b["play_seconds"]
check("reload.machines", kinds(mb) == kinds(mc), "%d machines" % len(mc))
check("reload.parts", b["structures"] == c["structures"], "%d parts" % len(c["structures"]))
check("reload.bag", b["slots"] == c["slots"], "%d places used" % sum(x is not None for x in c["slots"]))
check("reload.goals", b["goals"] == c["goals"], "%d goals" % len(c["goals"]))
links = lambda m: {k: [{x: y for x, y in l.items() if x not in ("flow", "amps", "hot")} for l in v.get("links", [])] for k, v in m.items()}
check("reload.cables_and_boards", links(mb) == links(mc) and sum("board" in v for v in mb.values()) == sum("board" in v for v in mc.values()),
      "%d links, %d boards" % (sum(map(len, links(mc).values())), sum("board" in v for v in mc.values())))
# A cable cools from one save to the next, so its heat is compared with a tolerance: 1 is its rated current, 2.5 burns it through.
hot = lambda m: [l.get("hot", 0.0) for k in sorted(m) for l in m[k].get("links", [])]
apart = max((abs(x - y) for x, y in zip(hot(mb), hot(mc))), default=0.0)
check("reload.heat_of_cables", len(hot(mb)) == len(hot(mc)) and apart < 0.05, "at most %.3g apart" % apart)
for key, unit, scale in (("charge", "kJ in batteries", 1000.0), ("water", "l of water", 1.0), ("steam", "kJ of steam", 1000.0)):
    x, y = total(b, key) / scale, total(c, key) / scale
    if not (total(a, key) or x or y):
        print("EXE NOT TESTED reload.%s  nothing of it in this world" % key)
        continue
    check("reload." + key, x > 0 and abs(x - y) <= 0.05 * x, "%.1f, then %.1f %s; %.1f s of play between the two saves" % (x, y, unit, gap))
if a.get("trains") or b["trains"] or c["trains"]:
    check("reload.trains", len(b["trains"]) == len(c["trains"]) > 0, json.dumps(c["trains"])[:300])
else:
    print("EXE NOT TESTED reload.trains  none in this world")
played("production.second_start", c, d)
print("EXE RESULT %d failed" % failed)
sys.exit(1 if failed else 0)
