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
	assert_array(screen._options._tabs).is_equal(["VÍDEO", "ÁUDIO", "ACESSIBILIDADE"])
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
