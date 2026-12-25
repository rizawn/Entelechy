extends SceneTree
## Sheets, modules and the official blueprints: every blueprint with its usual settings and with every value of
## each setting, on the solver that runs boards in the world. "-- BP-018" tries one, "-- all" every value.

var _bad: int = 0
var _good: int = 0


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var only: PackedStringArray = []
	var part: PackedStringArray = ["1", "1"]
	for a: String in args:
		if a.begins_with("BP-"):
			only.append(a)
		elif a.contains("/"):
			part = a.split("/")
	var nth: int = 0
	for id: String in BlueprintBook.all():
		nth += 1
		if (not only.is_empty() and not only.has(id)) or nth % part[1].to_int() != part[0].to_int() % part[1].to_int():
			continue
		var tried: Dictionary = {}
		var sets: Array = [{}]
		if args.has("all"):
			for name: String in BlueprintBook.of(id).get("params", {}):
				var p: Array = BlueprintBook.of(id)["params"][name]
				for x in range(p[1], p[2] + 1):
					sets.append({name: x})
		for given: Dictionary in sets:
			var v: Dictionary = BlueprintBook.values(id, given)
			if tried.has(str(v)) or BlueprintBook.rule(id, v) != "":
				continue
			tried[str(v)] = true
			_try(id, v)
	print("RESULT %d passed, %d failed" % [_good, _bad])
	quit(int(_bad > 0))


func _try(id: String, v: Dictionary) -> void:
	var t: int = Time.get_ticks_usec()
	var s: Dictionary = Modules.sheet_of(id, 0, v)
	if s.is_empty():
		_bad += 1
		print("FAIL %s%s no sheet" % [id, SheetText.values_text(v)])
		return
	var flat: Dictionary = SheetFlat.of(s)
	var said: PackedStringArray = []
	for test: Dictionary in BlueprintBook.tests(id, v):
		var r: Dictionary = SheetBench.check(s, test, flat)
		if r["ok"]:
			_good += 1
			said.append("%s %d" % [test["n"], r["rows"]])
		else:
			_bad += 1
			print("FAIL %s%s %s: %s | %s | %s" % [id, SheetText.values_text(v), test["n"], r["why"], test["x"], r["got"]])
	print("%s%s  %d parts drawn, %d in all, %d nets, %d ms: %s" % [id, SheetText.values_text(v), (s["parts"] as Array).size(), (flat["parts"] as Array).size(), (flat["nets"] as Array).size(), (Time.get_ticks_usec() - t) / 1000, "; ".join(said)])
