extends GdUnitTestSuite
## Fumaça: cada tela abre e roda alguns frames sem erro (cena quebrada, script com erro, caminho errado).
## A aparência é conferida por screenshot.


func _open(path: String, params := {}) -> Node:
	SceneRouter.params = params
	var scene: PackedScene = load(path)
	assert_object(scene).is_not_null()
	var node: Node = auto_free(scene.instantiate())
	add_child(node)
	for i in 5:
		await get_tree().process_frame
	return node


func before() -> void:
	Settings.data.set_value("first_boot_done", true)


## Os textos conferidos aqui são os do PT-BR, não os do idioma da máquina (o primeiro boot
## aplica o idioma detectado no sistema).
func before_test() -> void:
	TranslationServer.set_locale("pt_BR")


func test_every_screen_opens() -> void:
	var config := MatchConfig.new()
	config.mode = MatchConfig.Mode.SPRINT
	var record := {"score": 1234, "lines": 40, "time_ms": 61234, "pieces": 101, "level": 1,
		"quads": 2, "tspins": 1, "max_combo": 3}
	for case: Array in [
		[SceneRouter.SPLASH, {}],
		[SceneRouter.MENU, {}],
		[SceneRouter.MODE_SELECT, {}],
		[SceneRouter.RECORDS, {}],
		[SceneRouter.OPTIONS, {}],
		[SceneRouter.CREDITS, {}],
		[SceneRouter.FIRST_BOOT, {}],
		[SceneRouter.RESULTS, {"config": config, "record": record, "rank": 3, "title": "FIM"}],
		[SceneRouter.MATCH, {"config": config}],
	]:
		var node := await _open(case[0], case[1])
		assert_bool(node.is_inside_tree()).is_true()
		node.queue_free()
		await get_tree().process_frame


func test_match_screen_pauses_and_offers_the_pause_menu() -> void:
	var config := MatchConfig.new()
	var screen := await _open(SceneRouter.MATCH, {"config": config})
	screen._pause()
	await get_tree().process_frame
	assert_bool(screen._driver.paused).is_true()
	assert_int(screen._menu.get_child_count()).is_equal(4)


func test_pause_options_only_have_the_tabs_that_do_not_change_the_match() -> void:
	var screen := await _open(SceneRouter.MATCH, {"config": MatchConfig.new()})
	screen._pause()
	screen._open_options()
	await get_tree().process_frame
	assert_array(screen._options._tabs).is_equal(["OPT_TAB_VIDEO", "OPT_TAB_AUDIO", "OPT_TAB_ACCESSIBILITY"])
	screen._options.closed.emit()
	await get_tree().process_frame
	assert_object(screen._options).is_null()
	assert_int(screen._hud.overlay).is_equal(HudView.Overlay.PAUSED)


func test_options_value_text() -> void:
	assert_str(OptionsPanel.format_value("das", 10)).is_equal("167 ms")
	assert_str(OptionsPanel.format_value("arr", 0)).is_equal("INSTANTÂNEO")
	assert_str(OptionsPanel.format_value("soft_drop", 20)).is_equal("×20")
	assert_str(OptionsPanel.format_value("scale", 0)).is_equal("AUTO")
	assert_str(OptionsPanel.format_value("ghost", false)).is_equal("DESLIGADO")


func test_controls_tab_shows_two_slots_per_command_for_each_device() -> void:
	var screen := await _open(SceneRouter.OPTIONS)
	var panel: OptionsPanel = screen.get_child(0)
	panel._switch_tab(1)
	await get_tree().process_frame
	assert_int(panel._slots.size()).is_equal(Bindings.ACTIONS.size() * Bindings.SLOTS)
	assert_str(panel._slots[["hard_drop", 0]].text).is_equal(Bindings.name_of(Bindings.Device.KEYBOARD, Settings.bindings.get_bind("hard_drop", Bindings.Device.KEYBOARD, 0)))
	panel._change("device", 1)
	await get_tree().process_frame
	assert_str(panel._slots[["rotate_cw", 0]].text).is_equal(Bindings.name_of(Bindings.Device.JOYPAD, Settings.bindings.get_bind("rotate_cw", Bindings.Device.JOYPAD, 0)))


func _texts(node: Node) -> Array:
	var out := []
	for c in node.find_children("*", "", true, false):
		if (c is Label or c is Button) and c.text != "":
			out.append(c.text)
	return out


func test_changing_the_language_in_options_translates_the_screen_at_once() -> void:
	Settings.data.set_value("language", "pt_BR")
	Settings.apply()
	var panel: OptionsPanel = auto_free(OptionsPanel.new())
	add_child(panel)
	await get_tree().process_frame
	assert_array(_texts(panel)).contains(["OPÇÕES", "GERAL"])
	panel._change("language", 1)
	await get_tree().process_frame
	await get_tree().process_frame
	var texts := _texts(panel)
	assert_array(texts).contains(["OPTIONS", "GENERAL", "LANGUAGE"])
	assert_array(texts).not_contains(["OPÇÕES", "GERAL"])
	panel._change("language", -1)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_array(_texts(panel)).contains(["OPÇÕES", "IDIOMA"])
