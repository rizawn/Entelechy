class_name AppLog
extends RefCounted
## Application logging: console + rotating file + in-memory ring buffer (debug overlay).
## Static only, no autoload, so it works in tests and in the exported build alike.

enum Level { DEBUG, INFO, WARN, ERROR }

const LEVEL_NAMES: PackedStringArray = ["DEBUG", "INFO", "WARN", "ERROR"]
const MAX_RING: int = 200
const MAX_FILE_BYTES: int = 1_000_000

static var min_level: int = Level.INFO
static var log_path: String = "user://logs/entelechy.log"
static var echo_to_console: bool = true
static var _ring: Array[String] = []
static var _file: FileAccess = null
static var _opened: bool = false
static var _error_count: int = 0
static var _warn_count: int = 0


static func debug(tag: String, msg: String) -> void:
	_write(Level.DEBUG, tag, msg)


static func info(tag: String, msg: String) -> void:
	_write(Level.INFO, tag, msg)


static func warn(tag: String, msg: String) -> void:
	_write(Level.WARN, tag, msg)


static func error(tag: String, msg: String) -> void:
	_write(Level.ERROR, tag, msg)


static func recent(count: int = 8) -> Array[String]:
	var n: int = clampi(count, 0, _ring.size())
	var out: Array[String] = []
	for i in range(_ring.size() - n, _ring.size()):
		out.append(_ring[i])
	return out


static func error_count() -> int:
	return _error_count


static func warn_count() -> int:
	return _warn_count


static func reset_counters() -> void:
	_error_count = 0
	_warn_count = 0


## Redirect the log file (tests). Closes the previous file.
static func set_path(path: String) -> void:
	close()
	log_path = path


static func close() -> void:
	if _file != null:
		_file.flush()
		_file = null
	_opened = false


static func _open() -> void:
	_opened = true
	var dir_path: String = log_path.get_base_dir()
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path)) != OK:
		return
	if FileAccess.file_exists(log_path):
		var probe: FileAccess = FileAccess.open(log_path, FileAccess.READ)
		if probe != null:
			var too_big: bool = probe.get_length() > MAX_FILE_BYTES
			probe = null
			if too_big:
				var old_path: String = log_path + ".old"
				DirAccess.copy_absolute(
					ProjectSettings.globalize_path(log_path),
					ProjectSettings.globalize_path(old_path))
				DirAccess.remove_absolute(ProjectSettings.globalize_path(log_path))
	var mode: int = FileAccess.READ_WRITE if FileAccess.file_exists(log_path) else FileAccess.WRITE
	_file = FileAccess.open(log_path, mode)
	if _file != null:
		_file.seek_end()


static func _write(level: int, tag: String, msg: String) -> void:
	if level == Level.ERROR:
		_error_count += 1
	elif level == Level.WARN:
		_warn_count += 1
	if level < min_level:
		return
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	var line: String = "%s [%s] %s: %s" % [stamp, LEVEL_NAMES[level], tag, msg]
	_ring.append(line)
	if _ring.size() > MAX_RING:
		_ring.remove_at(0)
	if echo_to_console:
		if level >= Level.WARN:
			printerr(line)
		else:
			print(line)
	if not _opened:
		_open()
	if _file != null:
		_file.store_line(line)
		_file.flush()
