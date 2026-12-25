extends SceneTree
## Tries official plans: godot --headless -s res://tests/plan_test.gd -- BP-071 ... | all [n/m] [sweep]
## With "sweep" every setting is also tried at its smallest and at its largest, the others as they come.

var bad: int = 0
var good: int = 0


func _initialize() -> void:
	var args: Array = Array(OS.get_cmdline_user_args())
	var sweep: bool = args.has("sweep")
	args.erase("sweep")
	var part: PackedStringArray = ["1", "1"]
	for a: String in args.duplicate():
		if a.contains("/"):
			part = a.split("/")
			args.erase(a)
	var ids: Array = PlanBook.all().keys() if args.is_empty() or args[0] == "all" else args
	for i in ids.size():
		if i % int(part[1]) != int(part[0]) - 1:
			continue
		var id: String = ids[i]
		if not PlanBook.has(id):
			print("NO %s" % id)
			bad += 1
			continue
		var tried: Dictionary = {}
		var sets: Array = [{}]
		if sweep:
			sets = []
			for name: String in PlanBook.of(id).get("params", {}):
				sets.append_array([{name: PlanBook.of(id)["params"][name][1]}, {name: PlanBook.of(id)["params"][name][2]}])
		for given: Dictionary in sets:
			var v: Dictionary = PlanBook.values(id, given)
			if tried.has(v) or PlanBook.rule(id, v) != "":
				continue
			tried[v] = true
			_try(id, v, given)
	print("RESULT %d of %d are good" % [good, good + bad])
	quit(int(bad > 0))


func _try(id: String, v: Dictionary, given: Dictionary) -> void:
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
	good += int(found["ok"])
	print("%s %s %s %s %d ms%s" % ["ok  " if found["ok"] else "FAIL", id, PlanBook.of(id)["name"], given if not given.is_empty() else "", Time.get_ticks_msec() - t0, "" if said.is_empty() else "\n      " + "\n      ".join(said)])
