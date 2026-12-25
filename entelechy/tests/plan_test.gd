extends SceneTree
## Tries official plans: godot --headless -s res://tests/plan_test.gd -- BP-071 ... | all [part n/m]


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var ids: Array = PlanBook.all().keys() if args.is_empty() or args[0] == "all" else Array(args)
	var bad: int = 0
	for id: String in ids:
		if not PlanBook.has(id):
			print("NO %s" % id)
			continue
		var v: Dictionary = PlanBook.values(id, {})
		var text: String = PlanBook.text(id, v)
		var t0: int = Time.get_ticks_msec()
		var found: Dictionary = Plans.examine(PlanBook.of(id)["sort"], text, PlanBook.tests(id, v))
		var said: PackedStringArray = []
		for f: Array in found["faults"]:
			said.append("line %d (%s): %s" % [f[0], text.split("\n")[maxi(int(f[0]) - 1, 0)], f[1]])
		for t: Dictionary in found["tests"]:
			if not t["ok"]:
				said.append("%s: %s" % [t["n"], t["why"]])
		bad += int(not found["ok"])
		print("%s %s %s %d ms%s" % ["ok  " if found["ok"] else "FAIL", id, PlanBook.of(id)["name"], Time.get_ticks_msec() - t0, "" if said.is_empty() else "\n      " + "\n      ".join(said)])
	print("RESULT %d of %d are good" % [ids.size() - bad, ids.size()])
	quit(int(bad > 0))
