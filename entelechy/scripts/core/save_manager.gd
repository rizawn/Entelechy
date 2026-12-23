class_name SaveManager
extends RefCounted
## Single-slot save file with integrity checking.
##
## File layout (JSON): {"format": "entelechy-save", "version": 2, "checksum": sha256(payload),
##                      "payload": "<JSON text of GameSession.to_payload()>"}
## The payload is stored as a string so the checksum covers the exact bytes written
## (re-serialising parsed numbers would change "5" into "5.0").
##
## Writes are atomic: temp file -> verify -> previous good save becomes .bak -> rename.
## Loads verify format, version, checksum and the full session schema, and fall back to
## the .bak copy when the main file is damaged.

const FORMAT: String = "entelechy-save"
## Version 2 added workshop parts, item logistics, spin, quests and the hotbar. Version 1 files
## still load; the first save over one keeps the original next to it (keep_original).
const VERSION: int = 3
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
			DirAccess.copy_absolute(main_abs, bak_abs)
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
