extends SceneTree
## Opens copies of old worlds, compares what is in them with what the file says, saves them anew and opens that again.
##   godot --headless --path <game> -s res://tests/migration_check.gd -- <folder of .json files> [make]
## With "make" it writes a world with the Genesis campus into the folder instead: for the sources of an older version.

var bad: int = 0


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var dir: String = args[0]
	if args.size() > 1:
		var site: SiteBench = SiteBench.new(PlanBook.text("BP-250", PlanBook.values("BP-250", {})))
		print("MIGRATION made: %s, %d machines" % [SaveManager.save_game(site.s, dir.path_join("campus.json")), site.s.buildings.size()])
		site.close()
		quit()
		return
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".json") and not f.begins_with("again_"):
			_try(dir, f)
	print("MIGRATION RESULT %d bad" % bad)
	quit(int(bad > 0))


func _try(dir: String, f: String) -> void:
	var file: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(f)))
	var before: String = FileAccess.get_md5(dir.path_join(f))
	var raw: Dictionary = file["payload"] if file["payload"] is Dictionary else JSON.parse_string(file["payload"])
	var r: Dictionary = SaveManager.load_game(dir.path_join(f))
	if not r["ok"]:
		_say(f, file["version"], false, r["error"])
		return
	var s: GameSession = r["session"]
	Designs.open(s)
	var again: String = dir.path_join("again_" + f)
	var saved: Dictionary = SaveManager.save_game(s, again)
	var r2: Dictionary = SaveManager.load_game(again)
	var a: Dictionary = _count(s)
	var b: Dictionary = _count(r2["session"]) if r2["ok"] else {}
	var same: bool = a["machines"] == raw["buildings"].size() and a["bag"] == _sum(raw["slots"])
	_say(f, file["version"], saved["ok"] and r2["ok"] and a == b and same and before == FileAccess.get_md5(dir.path_join(f)),
		"%s; the file had %d machines and %d pieces in the bag; %s" % [a, raw["buildings"].size(), _sum(raw["slots"]), "saved and opened again: the same" if a == b else "after saving: %s %s" % [b, r2.get("error", "")]])


func _count(s: GameSession) -> Dictionary:
	var held: int = 0
	for c: Vector2i in s.buildings:
		for n: Variant in Logistics.contents(s, c).values():
			held += int(n)
	return {"machines": s.buildings.size(), "parts": s.structures.size(), "held": held, "bag": _sum(s.inventory.slots), "stage": Quests.tier(s), "designs": s.designs.size()}


func _sum(slots: Array) -> int:
	return slots.reduce(func(sum: int, x: Variant) -> int: return sum + (int(x[1]) if x is Array else 0), 0)


func _say(f: String, version: int, ok: bool, more: String) -> void:
	bad += int(not ok)
	print("MIGRATION %s format %d %s: %s" % ["PASS" if ok else "FAIL", version, f, more])
