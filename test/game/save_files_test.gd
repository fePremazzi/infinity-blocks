extends GdUnitTestSuite
## SaveFiles (as operações de arquivo do autoload SaveStore) numa pasta de teste: escrita atômica (.tmp e renomear) com .bak da versão anterior;
## arquivo quebrado cai no .bak; os dois quebrados viram .corrupt-<data> (nunca apaga) e valem
## os padrões; números do JSON voltam a int; migração por schema_version.

const DIR := "user://test_save_files"

var store: SaveFiles


func before_test() -> void:
	_wipe(DIR)
	store = SaveFiles.new(DIR)
	store.clock = func() -> String: return "20261205-100000"


func after_test() -> void:
	_wipe(DIR)


static func _wipe(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null:
		return
	for sub in dir.get_directories():
		_wipe(path.path_join(sub))
	for file in dir.get_files():
		dir.remove(file)
	DirAccess.remove_absolute(path)


func _write_raw(file: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var f := FileAccess.open(DIR.path_join(file), FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _read_raw(file: String) -> String:
	return FileAccess.get_file_as_string(DIR.path_join(file))


func test_saved_json_loads_back_with_integers() -> void:
	assert_bool(store.save_json("records.json", {"a": 3, "nested": {"b": [1, 2]}, "s": "x"})).is_true()

	var data := store.load_json("records.json", {})

	assert_dict(data).is_equal({"a": 3, "nested": {"b": [1, 2]}, "s": "x"})
	assert_bool(typeof(data.a) == TYPE_INT).is_true()
	assert_bool(typeof(data.nested.b[0]) == TYPE_INT).is_true()


func test_missing_file_gives_the_defaults() -> void:
	assert_dict(store.load_json("nope.json", {"x": 1})).is_equal({"x": 1})


func test_saving_again_keeps_the_previous_version_as_bak_and_leaves_no_tmp() -> void:
	store.save_json("records.json", {"v": 1})
	store.save_json("records.json", {"v": 2})

	assert_str(_read_raw("records.json")).contains("2")
	assert_str(_read_raw("records.json.bak")).contains("1")
	assert_bool(FileAccess.file_exists(DIR.path_join("records.json.tmp"))).is_false()


func test_a_broken_file_falls_back_to_the_bak() -> void:
	store.save_json("records.json", {"v": 1})
	store.save_json("records.json", {"v": 2})
	_write_raw("records.json", "{ quebrado")

	assert_dict(store.load_json("records.json", {})).is_equal({"v": 1})


func test_when_both_are_broken_the_file_is_kept_as_corrupt_and_defaults_are_used() -> void:
	_write_raw("records.json", "{ quebrado")
	_write_raw("records.json.bak", "[1, 2]")

	var data := store.load_json("records.json", {"d": 0})

	assert_dict(data).is_equal({"d": 0})
	assert_str(_read_raw("records.json.corrupt-20261205-100000")).is_equal("{ quebrado")
	assert_bool(FileAccess.file_exists(DIR.path_join("records.json"))).is_false()


func test_bytes_round_trip_in_a_subfolder_and_can_be_deleted() -> void:
	var bytes := PackedByteArray([1, 2, 3, 250])
	assert_bool(store.save_bytes("replays/ab12.ibr", bytes)).is_true()

	assert_array(Array(store.load_bytes("replays/ab12.ibr"))).is_equal([1, 2, 3, 250])
	store.delete("replays/ab12.ibr")
	assert_array(Array(store.load_bytes("replays/ab12.ibr"))).is_empty()


# Cada passo leva da versão N para N+1. Arquivos sem schema_version são da versão 1.
func test_migrations_run_in_order_up_to_the_current_version() -> void:
	var steps: Array[Callable] = [
		func(d: Dictionary) -> Dictionary: d["b"] = d.a * 10; return d,
		func(d: Dictionary) -> Dictionary: d["c"] = d.b + 1; return d,
	]

	var migrated := SaveFiles.migrate({"a": 2}, steps)

	assert_dict(migrated).is_equal({"a": 2, "b": 20, "c": 21, "schema_version": 3})
	assert_dict(SaveFiles.migrate({"schema_version": 2, "b": 5}, steps)).is_equal({"schema_version": 3, "b": 5, "c": 6})


func test_config_round_trip_keeps_a_bak_of_the_previous_version() -> void:
	var first := ConfigFile.new()
	first.set_value("general", "das", 6)
	store.save_config("settings.cfg", first)
	var second := ConfigFile.new()
	second.set_value("general", "das", 8)
	store.save_config("settings.cfg", second)

	assert_int(store.load_config("settings.cfg").get_value("general", "das")).is_equal(8)
	assert_str(_read_raw("settings.cfg.bak")).contains("das=6")


func test_broken_config_falls_back_to_the_bak() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("general", "das", 6)
	store.save_config("settings.cfg", cfg)
	store.save_config("settings.cfg", cfg)
	_write_raw("settings.cfg", "[general\ndas = {{{")

	assert_int(store.load_config("settings.cfg").get_value("general", "das", 0)).is_equal(6)


func test_broken_config_without_bak_is_kept_as_corrupt_and_loads_empty() -> void:
	_write_raw("settings.cfg", "[general\ndas = {{{")

	var cfg := store.load_config("settings.cfg")

	assert_array(cfg.get_sections()).is_empty()
	assert_bool(FileAccess.file_exists(DIR.path_join("settings.cfg.corrupt-20261205-100000"))).is_true()
