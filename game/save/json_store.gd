class_name JsonStore
extends RefCounted
## Small JSON file helper with atomic writes and corrupt-file detection.

const CORRUPT_KEY := "__corrupt"


## Returns the stored dictionary, {} if the file is missing,
## or {CORRUPT_KEY: true} if it exists but can't be parsed.
static func read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
		return json.data
	return {CORRUPT_KEY: true}


## Writes to a temp file first, then renames, so a crash never leaves half a file.
static func write(path: String, data: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return DirAccess.rename_absolute(tmp, path) == OK


## Moves an unreadable file aside so it can be inspected and isn't overwritten silently.
static func backup_corrupt(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(path, path + ".bak")
