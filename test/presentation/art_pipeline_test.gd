extends GdUnitTestSuite
## Pipeline de assets (ticket 19): o manifesto confere que cada .aseprite foi reexportado, e todo
## asset de terceiros que vai no jogo (res://assets/**/thirdparty/) tem a sua linha no CREDITS.md.
## Em art/**/thirdparty/ ficam o original e a licença, como prova; não vão no jogo.

const MANIFEST := "res://assets/art_manifest.json"


static func _files(dir_path: String, out: Array[String]) -> Array[String]:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return out
	for sub in dir.get_directories():
		_files(dir_path.path_join(sub), out)
	for file in dir.get_files():
		out.append(dir_path.path_join(file))
	return out


func _manifest() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))


func test_every_source_matches_the_manifest() -> void:
	var manifest := _manifest()
	assert_dict(manifest).is_not_empty()
	for path: String in manifest:
		var hash := FileAccess.get_sha256("res://" + path)
		assert_str(hash).override_failure_message("%s mudou sem reexportar (rode tools/export_art.ps1)" % path).is_equal(manifest[path])


func test_every_source_is_in_the_manifest() -> void:
	var manifest := _manifest()
	for path in _files("res://art", []):
		if path.ends_with(".aseprite") and not path.contains("/prototypes/"):
			assert_bool(manifest.has(path.trim_prefix("res://"))).override_failure_message("%s fora do manifesto" % path).is_true()


func test_every_thirdparty_file_is_credited() -> void:
	var credited := {}
	for row: Dictionary in Credits.parse(FileAccess.get_file_as_string("res://CREDITS.md")):
		credited[row.path] = true
	for path in _files("res://assets", []):
		if not path.contains("/thirdparty/") or path.get_extension() in ["import", "uid"]:
			continue
		var rel := path.trim_prefix("res://")
		assert_bool(credited.has(rel)).override_failure_message("%s sem linha no CREDITS.md" % rel).is_true()
