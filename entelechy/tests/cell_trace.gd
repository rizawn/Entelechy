extends SceneTree
## Shows what happens on a bench second by second: -- BP-104 "tokens" [every steps] [how many]
func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var b: CellBench = CellBench.new(PlanBook.of(a[0])["sort"], PlanBook.text(a[0], PlanBook.values(a[0], {})))
	print(b.why)
	for w: String in a[1].split(" ", false):
		var bad: String = b.token(w)
		if bad != "":
			print(w, " ", bad)
	for n in a[3].to_int():
		for _i in a[2].to_int():
			b.step()
		var row: PackedStringArray = ["%.1f" % b.time]
		for r: String in b.robots:
			row.append("%s: %s [%s*%d] out %d" % [r, b.robots[r].state(), b.robots[r].s["held"], b.robots[r].s["many"], b.robots[r].s["out"]])
		for p: String in b.plcs:
			row.append(p + ": " + " ".join(b.plcs[p].prog.tags.keys().filter(func(t: String) -> bool: return b.plcs[p].get_(t) != 0)))
		for x: String in b.fluids:
			var c: FluidCore = b.fluids[x]
			row.append(x + ": " + " ".join(c.nodes.slice(1).map(func(n: String) -> String: return "%s %.1f" % [n, c.read_(n)])) + " | " + " ".join(c.things.keys().filter(func(n: String) -> bool: return c.things[n]["k"] == "cylinder").map(func(n: String) -> String: return "%s %.1f mm %.1f kN" % [n, c.read_(n + ".MM"), c.read_(n + ".KN")])))
		for m: String in b.machines:
			row.append("%s in %s out %s" % [m, b.machines[m]["e"]["in"], b.machines[m]["e"]["out"]])
		print(" | ".join(row))
	quit()
