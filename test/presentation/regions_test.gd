extends GdUnitTestSuite
## Regions: qual cenário cada modo mostra conforme o progresso, e a constelação ∞ da Deriva.

const M := MatchConfig.Mode
var rules := Rules.v1()


func _at(mode: int, level := 1, lines := 0, ticks := 0) -> String:
	return Regions.for_progress(mode, level, lines, ticks, rules)


func test_marathon_changes_every_three_levels() -> void:
	assert_str(_at(M.MARATHON, 1)).is_equal("nursery")
	assert_str(_at(M.MARATHON, 3)).is_equal("nursery")
	assert_str(_at(M.MARATHON, 4)).is_equal("rings")
	assert_str(_at(M.MARATHON, 7)).is_equal("fractal")
	assert_str(_at(M.MARATHON, 10)).is_equal("supernova")
	assert_str(_at(M.MARATHON, 13)).is_equal("horizon")
	assert_str(_at(M.MARATHON, 15)).is_equal("horizon")


func test_sprint_changes_every_eight_lines() -> void:
	assert_str(_at(M.SPRINT, 1, 7)).is_equal("nursery")
	assert_str(_at(M.SPRINT, 1, 8)).is_equal("rings")
	assert_str(_at(M.SPRINT, 1, 32)).is_equal("horizon")
	assert_str(_at(M.SPRINT, 1, 40)).is_equal("horizon")


func test_ultra_changes_every_24_seconds() -> void:
	assert_str(_at(M.ULTRA, 1, 0, 24 * 60 - 1)).is_equal("nursery")
	assert_str(_at(M.ULTRA, 1, 0, 24 * 60)).is_equal("rings")
	assert_str(_at(M.ULTRA, 1, 0, 7200)).is_equal("horizon")


func test_infinite_is_always_drift() -> void:
	assert_str(_at(M.INFINITE, 15, 999, 99999)).is_equal("drift")


func test_constellation_lights_one_star_every_five_lines_up_to_all() -> void:
	assert_int(Regions.constellation_lit(0)).is_equal(0)
	assert_int(Regions.constellation_lit(4)).is_equal(0)
	assert_int(Regions.constellation_lit(5)).is_equal(1)
	assert_int(Regions.constellation_lit(10_000)).is_equal(Regions.CONSTELLATION_STARS)


func test_every_region_has_its_three_layers() -> void:
	for id: String in Regions.IDS:
		for layer in Regions.LAYERS:
			var path := Regions.layer_path(id, layer)
			var tex: Texture2D = load(path)
			assert_object(tex).override_failure_message("falta " + path).is_not_null()
			assert_int(tex.get_width()).is_equal(640)
			assert_int(tex.get_height()).is_equal(360)


func test_background_switches_region_and_returns_to_the_menu_one() -> void:
	Background.set_region("supernova", false)
	assert_str(Background.region).is_equal("supernova")
	Background.show_menu()
	assert_str(Background.region).is_equal(Background.MENU_REGION)


func test_constellation_has_one_point_per_star_inside_the_screen() -> void:
	var points: Array[Vector2] = Regions.constellation_points()
	assert_int(points.size()).is_equal(Regions.CONSTELLATION_STARS)
	for p in points:
		assert_bool(Rect2(0, 0, 640, 360).has_point(p)).is_true()
