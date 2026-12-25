class_name SaveManager
extends RefCounted
## One file per world with integrity checking. All worlds lie in one folder; the single save of
## the versions before v0.3.5 ("world.json") is simply one of them.
##
## File layout (JSON): {"format": "entelechy-save", "version": 8, "checksum": sha256(payload),
##                      "payload": "<JSON text of GameSession.to_payload()>"}
## The payload is stored as a string so the checksum covers the exact bytes written
## (re-serialising parsed numbers would change "5" into "5.0").
##
## Writes are atomic: temp file -> verify -> previous good save becomes .bak -> rename.
## Loads verify format, version, checksum and the full session schema, and fall back to
## the .bak copy when the main file is damaged.

const FORMAT: String = "entelechy-save"
## Version 2 added workshop parts, item logistics, spin, quests and the hotbar. Version 1 files
## still load; the first save over one keeps the original next to it (keep_original). Version 4 (v0.3.6)
## added water, steam, current, benches, blueprints and deposits. Version 5 (v0.4.0) added reshaped
## ground, concrete sites and the second layer of deposits. Version 6 (v0.5.0) added boards, posts and trains.
## Version 7 (v0.6.0) added electronics: circuits, processors, designs, data cables and histories.
## Version 8 (v0.7.0) added drawings with revisions, racks, orders, and devices that read and hold machines.
const VERSION: int = 9
const OLDEST_VERSION: int = 1
const DEFAULT_PATH: String = "user://saves/world.json"
const MAX_BYTES: int = 32 * 1024 * 1024


static func backup_path(path: String) -> String:
	return path + ".bak"


static func has_any_file(path: String = DEFAULT_PATH) -> bool:
	return FileAccess.file_exists(path) or FileAccess.file_exists(backup_path(path)) \
		or FileAccess.file_exists(path + ".tmp")


## Returns {ok: bool, error: String}.
static func save_game(session: GameSession, path: String = DEFAULT_PATH) -> Dictionary:
	var r: Dictionary = _save(session, path)
	Designs.hold(session)
	return r


static func _save(session: GameSession, path: String) -> Dictionary:
	var payload_text: String = JSON.stringify(session.to_payload(), "", true, true)
	var envelope: Dictionary = {
		"format": FORMAT,
		"version": VERSION,
		"checksum": payload_text.sha256_text(),
		"payload": payload_text,
	}
	var text: String = JSON.stringify(envelope, "\t", true)
	var dir_abs: String = ProjectSettings.globalize_path(path.get_base_dir())
	if DirAccess.make_dir_recursive_absolute(dir_abs) != OK:
		return _fail("could not create the save folder")
	var tmp: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return _fail("could not write the save file (%s)" % error_string(FileAccess.get_open_error()))
	f.store_string(text)
	f.flush()
	f = null
	# Verify what actually reached the disk before it replaces anything.
	var check: Dictionary = _load_one(tmp)
	if not check["ok"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
		return _fail("verification of the new save failed: %s" % check["error"])
	var tmp_abs: String = ProjectSettings.globalize_path(tmp)
	var main_abs: String = ProjectSettings.globalize_path(path)
	var bak_abs: String = ProjectSettings.globalize_path(backup_path(path))
	if FileAccess.file_exists(path):
		if not keep_original(path):
			return _fail("could not keep a copy of the save from the older version")
		if _load_one(path)["ok"]:
			if DirAccess.copy_absolute(main_abs, bak_abs) != OK:
				return _fail("could not back up the previous save")
		else:
			# Never destroy a damaged save silently: keep a copy next to it before replacing.
			_quarantine(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(main_abs)
	var err: Error = DirAccess.rename_absolute(tmp_abs, main_abs)
	if err != OK:
		return _fail("could not move the new save into place (%s)" % error_string(err))
	session.dirty = false
	AppLog.info("save", "saved %d buildings to %s" % [session.buildings.size(), path])
	return {"ok": true, "error": ""}


## Before a file of an older save version is replaced: copy it to "<name>.v<version>-original",
## once. False only when a needed copy could not be made.
static func keep_original(path: String) -> bool:
	var r: Dictionary = _read_file(path)
	if not r["ok"] or int(r["version"]) == VERSION:
		return true
	var dest: String = "%s.v%d-original" % [path, int(r["version"])]
	if FileAccess.file_exists(dest):
		return true
	AppLog.info("save", "older save kept as %s" % dest)
	return DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(dest)) == OK


## Returns {ok, session, error, used_backup}.
static func load_game(path: String = DEFAULT_PATH) -> Dictionary:
	var main: Dictionary = _load_one(path)
	if main["ok"]:
		return {"ok": true, "session": main["session"], "error": "", "used_backup": false}
	var main_error: String = main["error"]
	# A verified temp file is a complete save that was interrupted just before the swap
	# (newer than the backup); then the backup.
	for pair: Array in [[path + ".tmp", "interrupted save"], [backup_path(path), "backup"]]:
		var alt_path: String = pair[0]
		if not FileAccess.file_exists(alt_path):
			continue
		var alt: Dictionary = _load_one(alt_path)
		if alt["ok"]:
			AppLog.warn("save", "main save unusable (%s); recovered from %s" % [main_error, pair[1]])
			return {"ok": true, "session": alt["session"], "error": "", "used_backup": true,
				"main_error": main_error}
		main_error += "; %s also unusable (%s)" % [pair[1], alt["error"]]
	AppLog.error("save", "no usable save: %s" % main_error)
	return {"ok": false, "session": null, "error": main_error, "used_backup": false}


## Every world in a folder, the last played first: {path, state: "ok"|"damaged", name, seed, mode,
## minutes, stage, time, version, backup, error}.
static func worlds(dir: String = DEFAULT_PATH.get_base_dir()) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	for f: String in DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray():
		var path: String = dir.path_join(f.trim_suffix(".tmp").trim_suffix(".bak"))
		if seen.has(path) or not path.ends_with(".json"):
			continue
		seen[path] = true
		var w: Dictionary = {"path": path, "state": "damaged", "name": path.get_file(), "time": FileAccess.get_modified_time(dir.path_join(f))}
		# shortcut: loads every world completely, fine for dozens; store a summary apart when lists get long
		var r: Dictionary = load_game(path)
		if r["ok"]:
			var s: GameSession = r["session"]
			w.merge({"state": "ok", "name": s.world_name, "seed": s.world_seed, "mode": s.mode, "task": s.challenge.duplicate(), "rules": WorldRules.words(s.rules), "minutes": int(s.play_seconds / 60.0),
				"stage": Quests.tier(s), "backup": r["used_backup"], "version": int(_read_file(path).get("version", VERSION))}, true)
		else:
			w["error"] = r["error"]
		out.append(w)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return [a["time"], a["path"]] > [b["time"], b["path"]])
	return out


## A file name for a new world that no other world uses.
static func free_path(world_name: String, dir: String = DEFAULT_PATH.get_base_dir()) -> String:
	var slug: String = ""
	for c: String in world_name.to_lower().left(32):
		slug += c if c in "abcdefghijklmnopqrstuvwxyz0123456789" else "_"
	var n: int = 1
	var path: String = ""
	while path == "" or not _files_of(path).is_empty():
		path = dir.path_join("world_%s%s.json" % [slug, "" if n == 1 else "_%d" % n])
		n += 1
	return path


static func rename_world(path: String, world_name: String) -> Dictionary:
	var r: Dictionary = load_game(path)
	if not r["ok"]:
		return r
	(r["session"] as GameSession).world_name = world_name.strip_edges().left(GameSession.NAME_MAX)
	return save_game(r["session"], path)


## Moves a world and its backups to the recycle bin of the system.
static func trash_world(path: String) -> bool:
	return _files_of(path).all(func(p: String) -> bool: return OS.move_to_trash(ProjectSettings.globalize_path(p)) == OK)


## The file of a world with its backups, originals and damaged copies.
static func _files_of(path: String) -> Array:
	var dir: String = path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		return []
	return Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool:
		return f == path.get_file() or f.begins_with(path.get_file() + ".")).map(func(f: String) -> String: return dir.path_join(f))


static func has_valid_save(path: String = DEFAULT_PATH) -> bool:
	if not has_any_file(path):
		return false
	return load_game(path)["ok"]


static func delete_all(path: String = DEFAULT_PATH) -> void:
	for p: String in [path, backup_path(path), path + ".tmp"] + quarantined(path):
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


## Copies of damaged saves kept by save_game ("world.json.corrupt-<unix time>-<n>").
static func quarantined(path: String = DEFAULT_PATH) -> Array[String]:
	var out: Array[String] = []
	var dir: DirAccess = DirAccess.open(path.get_base_dir())
	if dir == null:
		return out
	var prefix: String = path.get_file() + ".corrupt-"
	for f: String in dir.get_files():
		if f.begins_with(prefix):
			out.append(path.get_base_dir().path_join(f))
	out.sort()
	return out


const MAX_QUARANTINE: int = 5


static func _quarantine(path: String) -> void:
	var n: int = quarantined(path).size()
	var dest: String = "%s.corrupt-%d-%d" % [path, int(Time.get_unix_time_from_system()), n]
	if DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(dest)) == OK:
		AppLog.warn("save", "damaged save kept as %s" % dest)
	else:
		AppLog.error("save", "could not keep a copy of the damaged save before replacing it")
	var all: Array[String] = quarantined(path)
	while all.size() > MAX_QUARANTINE:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(all.pop_front()))


static func _load_one(path: String) -> Dictionary:
	var r: Dictionary = _read_file(path)
	if not r["ok"]:
		return r
	var parsed: Dictionary = GameSession.from_payload(r["payload"])
	if not parsed["ok"]:
		return _fail("invalid save data: %s" % parsed["error"])
	return {"ok": true, "session": parsed["session"], "error": ""}


## Reads and checks the envelope. Returns {ok, error, payload: Dictionary (parsed)}.
static func _read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return _fail("save file not found")
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return _fail("cannot open the save file")
	if f.get_length() > MAX_BYTES:
		return _fail("save file is implausibly large")
	var text: String = f.get_as_text()
	f = null
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return _fail("save file is not valid JSON")
	var env: Variant = json.data
	if typeof(env) != TYPE_DICTIONARY:
		return _fail("save file has no header")
	var e: Dictionary = env
	if e.get("format") != FORMAT:
		return _fail("not an Entelechy save")
	var ver: Variant = e.get("version")
	if (typeof(ver) != TYPE_INT and typeof(ver) != TYPE_FLOAT) or float(ver) != floorf(float(ver)) or int(ver) < OLDEST_VERSION or int(ver) > VERSION:
		return _fail("unsupported save version (%s; this build reads versions %d to %d)" % [str(ver), OLDEST_VERSION, VERSION])
	var payload_text: Variant = e.get("payload")
	var checksum: Variant = e.get("checksum")
	if typeof(payload_text) != TYPE_STRING or typeof(checksum) != TYPE_STRING:
		return _fail("save file is missing data")
	if (payload_text as String).sha256_text() != checksum:
		return _fail("checksum mismatch (file was damaged or edited)")
	var pj: JSON = JSON.new()
	if pj.parse(payload_text) != OK:
		return _fail("payload is not valid JSON")
	return {"ok": true, "error": "", "payload": pj.data, "version": int(ver)}


static func _fail(reason: String) -> Dictionary:
	return {"ok": false, "error": reason}
