extends TestCase
## Programs to begin with: at least three for every device that runs one, every one tried on every device it is for.

const BRAINS: PackedStringArray = ["microcontroller", "sensor_controller", "motor_controller", "industrial_controller", "computer"]
var _drop: RegEx = RegEx.create_from_string("\\s+")


func test_every_device_has_three() -> void:
	var must: PackedStringArray = ["plc_cpu", "control_station", "wall_display", "hmi_panel", "machine_interface", "route_gate", "stacker_crane", "agv_control", "freight_port", "rail_signal", "cnc_lathe", "cnc_mill", "polymer_printer", "machine_stand"]
	must.append_array(BRAINS)
	for kind: String in BuildingDB.INFO:
		if BuildingDB.INFO[kind].has("robot") or kind in ["smart_drill", "plc_drill", "multi_drill", "cnc_rig", "extraction_station", "grading_rig", "earthmover", "concrete_pump"]:
			must.append(kind)
	for kind: String in must:
		check(Starters.at(kind).size() >= 3, "%s: %d programs" % [kind, Starters.at(kind).size()])
	for kind: String in Starters.devices():
		check(ItemDB.is_item(kind) or BuildingDB.INFO.has(kind), "%s is a real thing" % kind)
		check(must.has(kind), "%s belongs into this list" % kind)


func test_every_one_says_what_it_is() -> void:
	eq(Starters.all().size(), StartersBoards.ALL.size() + StartersPlc.ALL.size() + StartersRobots.ALL.size() + StartersTools.ALL.size(), "no two have the same number")
	for id: String in Starters.all():
		var e: Dictionary = Starters.of(id)
		for k: String in ["name", "lang", "level", "for", "does", "needs", "gives", "fails", "tests"]:
			check(e.has(k) and not (e[k] is String and e[k] == ""), "%s has %s" % [id, k])
		check(e["lang"] in Starters.LANGS and e["level"] in [1, 2, 3], "%s: language and level" % id)
		for kind: String in e["for"]:
			eq(Starters.rule(id, Starters.values(id, kind, null)), "", "%s fits %s as it comes" % [id, kind])


func test_boards_run_their_programs() -> void:
	_try(func(e: Dictionary) -> bool: return e["lang"] == "asm")


func test_controllers_run_their_programs() -> void:
	_try(func(e: Dictionary) -> bool: return e["lang"] == "plc" and not e.has("yard") and not e.has("unit"))


func test_what_carries_is_led() -> void:
	_try(func(e: Dictionary) -> bool: return e["lang"] == "plc" and (e.has("yard") or e.has("unit")))


func test_robots_carry() -> void:
	_try(func(e: Dictionary) -> bool: return e["lang"] == "robot")


func test_machine_tools_do_their_jobs() -> void:
	_try(func(e: Dictionary) -> bool: return e["lang"] in ["job", "machine"])


## A copy is one's own: it can be changed, passes what it is tried with by itself, and nothing starts by it.
func test_a_copy_is_ones_own() -> void:
	var s: GameSession = GameSession.new()
	s.mode = GameSession.MODE_CREATIVE
	for id: String in Starters.all():
		var e: Dictionary = Starters.of(id)
		var kind: String = e["for"].keys()[0]
		var v: Dictionary = Starters.values(id, kind, null)
		var before: String = Starters.text(id, kind, v)
		var got: String = Starters.keep(s, id, kind, v)
		check(got != "", "%s is in the library" % id)
		if e["lang"] == "asm":
			continue
		var d: Dictionary = s.designs[got]
		for t: Dictionary in d["tests"]:
			check(Plans.try(d["sort"], d["text"], t["x"])["ok"], "%s, %s: %s" % [id, t["n"], Plans.try(d["sort"], d["text"], t["x"])["why"]])
		if e["lang"] in ["job", "machine"]:
			check(Plans.freeze(s, got, Plans.examine(d["sort"], d["text"], d["tests"])) > 0, "%s can be made" % id)
			check(RecipeDB.RECIPES.has(("part_" if e["lang"] == "job" else "machine_") + got), "%s is something to make" % id)
		d["text"] += "// mine"
		eq(Starters.text(id, kind, v), before, "%s stays as it was" % id)


func _try(which: Callable) -> void:
	for id: String in Starters.all():
		var e: Dictionary = Starters.of(id)
		if not which.call(e):
			continue
		var seen: Dictionary = {}
		for kind: String in e["for"]:
			var got: Array[int] = [0, 0, 0, 0] # settings read, benches run, tests run, faults
			for v: Dictionary in _settings(id, kind):
				var text: String = Starters.text(id, kind, v)
				eq(Starters.faults(id, text), [], "%s for %s %s can be read" % [id, kind, v])
				got[0] += 1
				got[3] += int(not Starters.faults(id, text).is_empty())
				var on: Array = Starters.bench(id, kind, v)
				if seen.has(on[1]):
					continue
				seen[on[1]] = true
				got[1] += 1
				var tests: Array = Starters.tests(id, kind, v)
				check(not tests.is_empty(), "%s %s: is tried" % [id, v])
				for t: Dictionary in tests:
					var said: Dictionary = _board(text, t["x"], e["for"].has("computer")) if e["lang"] == "asm" else Plans.try(on[0], on[1], t["x"])
					check(said["ok"], "%s for %s %s, %s: %s" % [id, kind, v, t["n"], said["why"]])
					got[2] += 1
					got[3] += int(not said["ok"])
			print("COMBO %s %s %s %d %d %d %d" % ([id, kind, e["lang"]] + got)) # read by refinement_doc.gd


## As it comes, and with every setting once lower and once higher.
func _settings(id: String, kind: String) -> Array:
	var e: Dictionary = Starters.of(id)
	var fixed: Dictionary = e.get("bench", {}) # what the yard of its tests asks for
	var out: Array = [Starters.values(id, kind, fixed)]
	if e.has("plan") or e["lang"] in ["job", "machine"]: # tried by the tests of the plans
		return out
	for name: String in e.get("params", {}):
		var p: Array = e["params"][name]
		for x: int in [maxi(int(p[0]) / 2, p[1]), mini(int(p[0]) + maxi(int(p[0]) / 3, 1), p[2])]:
			var v: Dictionary = Starters.values(id, kind, fixed.merged({name: x}))
			if not fixed.has(name) and Starters.rule(id, v) == "" and (e["lang"] != "robot" or Plans.faults("robot", Starters.text(id, kind, v)).is_empty()):
				out.append(v)
	return out


## A processor and what hangs at its pins: A0=50%  A0=~  A0=100  P4=1  P4^3  HEAR=255,7  P0?1  PWM?>10  SAID?255,7  SCREEN?text
func _board(text: String, x: String, computer: bool) -> Dictionary:
	var made: Dictionary = Assembler.build(text, 1024)
	var cpu: Processor = Processor.new(1024, 512 if computer else 128)
	cpu.burn(made["bytes"])
	cpu.reset()
	var pins: int = 0
	var said: PackedByteArray = []
	var screen: String = ""
	for w: String in x.split(" ", false):
		var name: String = w.get_slice("=", 0).get_slice("?", 0).get_slice("^", 0)
		var word: String = w.substr(name.length() + 1)
		var bit: int = 1 << name.substr(1).to_int()
		var turns: Array = [0.05]
		if name == "wait":
			turns = [word.to_float()]
		elif name == "HEAR":
			for one: String in word.split(","):
				cpu.hear(Processor.HEARS, one.to_int())
		elif w.contains("^"):
			turns = []
			for _i in maxi(word.to_int(), 1):
				turns.append_array([bit, -bit])
		elif w.contains("="):
			if name.begins_with("A"):
				cpu.put_in(2 + name.substr(1).to_int(), 0 if word == "~" else roundi(26.0 + 2.04 * word.to_float()) if word.contains("%") else word.to_int())
			else:
				pins = pins | bit if word == "1" else pins & ~bit
		else:
			var now: String = ""
			match name:
				"PWM": now = str(cpu.out(6))
				"SAID": now = ",".join(Array(said.slice(0, word.split(",").size())).map(func(b: int) -> String: return str(b)))
				"SCREEN": now = screen.get_slice("\f", screen.count("\f")).replace(" ", "_")
				_: now = str(int(cpu.out(0) & cpu.out(1) & bit != 0))
			if word.begins_with(">") and now.to_int() <= word.substr(1).to_int() or not word.begins_with(">") and now != word:
				return {"ok": false, "why": "%s is %s" % [w, now]}
			said.clear()
			continue
		if name == "HEAR":
			said.clear()
		for t: Variant in turns:
			var long: float = t if t is float else 0.05
			var before: int = pins
			if t is int:
				pins = pins | t if t > 0 else pins & ~(-t)
			for i in roundi(long / 0.05):
				var rises: int = pins & ~before & cpu.out(8) if i == 0 else 0
				var drive: int = cpu.out(1)
				cpu.put_in(0, pins & ~drive | cpu.out(0) & drive)
				cpu.run(ControllerBook.HZ, 0.05, rises != 0)
				said.append_array(cpu.take(Processor.SAYS))
				screen += cpu.take(Processor.SCREEN).get_string_from_ascii()
	if cpu.stopped() > 1:
		return {"ok": false, "why": Processor.STOPS[cpu.stopped()]}
	return {"ok": true, "why": ""}
