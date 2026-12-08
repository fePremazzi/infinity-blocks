extends GdUnitTestSuite
## Publicação (fatia 9): o preset de exportação Windows leva o que o jogo lê em tempo de execução,
## deixa de fora o que é só do desenvolvimento, e o Menu mostra a versão.

const PRESETS := "res://export_presets.cfg"


func _preset() -> Dictionary:
	var cfg := ConfigFile.new()
	assert_int(cfg.load(PRESETS)).is_equal(OK)
	for section in cfg.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options") and cfg.get_value(section, "name") == "Windows":
			var out := {}
			for key in cfg.get_section_keys(section):
				out[key] = cfg.get_value(section, key)
			for key in cfg.get_section_keys(section + ".options"):
				out["options/" + key] = cfg.get_value(section + ".options", key)
			return out
	fail("sem preset Windows")
	return {}


func test_windows_preset_ships_credits_and_keeps_dev_files_out() -> void:
	var p := _preset()
	assert_str(p.platform).is_equal("Windows Desktop")
	# A tela de Créditos lê res://CREDITS.md, que não é um recurso importado.
	assert_str(p.include_filter).contains("CREDITS.md")
	for dev in ["test/*", "addons/gdUnit4/*", "audio-src/*", "art/*", "tools/*", "docs/*"]:
		assert_str(p.exclude_filter).contains(dev)


func test_windows_preset_is_x86_64_with_the_pck_beside_the_exe() -> void:
	var p := _preset()
	assert_str(p["options/binary_format/architecture"]).is_equal("x86_64")
	assert_bool(p["options/binary_format/embed_pck"]).is_false()
	assert_str(p.export_path).is_equal("build/windows/InfinityBlocks.exe")


func test_window_icon_is_the_ico() -> void:
	assert_str(ProjectSettings.get_setting("application/config/windows_native_icon", "")).is_equal("res://assets/icons/icon.ico")
	assert_bool(FileAccess.file_exists("res://assets/icons/icon.ico")).is_true()


func test_menu_shows_the_game_version() -> void:
	SceneRouter.params = {}
	var menu: Node = auto_free(load(SceneRouter.MENU).instantiate())
	add_child(menu)
	await get_tree().process_frame
	var version: String = ProjectSettings.get_setting("application/config/version")
	var texts: Array = menu.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	assert_array(texts).contains(["v" + version])
