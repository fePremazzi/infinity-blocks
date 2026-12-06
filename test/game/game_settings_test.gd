extends GdUnitTestSuite
## GameSettings: valores das Opções com padrões, limites e ida e volta pelo settings.cfg.


func test_new_settings_have_the_defaults() -> void:
	var s := GameSettings.new()
	assert_int(s.get_value("das")).is_equal(10)
	assert_int(s.get_value("arr")).is_equal(2)
	assert_int(s.get_value("soft_drop")).is_equal(20)
	assert_int(s.get_value("next_count")).is_equal(5)
	assert_bool(s.get_value("ghost")).is_true()
	assert_bool(s.get_value("first_boot_done")).is_false()


func test_numbers_outside_the_range_are_clamped() -> void:
	var s := GameSettings.new()
	s.set_value("das", 99)
	s.set_value("arr", -3)
	assert_int(s.get_value("das")).is_equal(20)
	assert_int(s.get_value("arr")).is_equal(0)


func test_invalid_values_fall_back_to_the_default() -> void:
	var s := GameSettings.new()
	s.set_value("soft_drop", 7)
	s.set_value("ghost", "sim")
	s.set_value("das", "rápido")
	s.set_value("language", "fr")
	assert_int(s.get_value("soft_drop")).is_equal(20)
	assert_bool(s.get_value("ghost")).is_true()
	assert_int(s.get_value("das")).is_equal(10)
	assert_str(s.get_value("language")).is_equal("pt_BR")


func test_step_moves_through_ranges_and_options_and_stops_at_the_ends() -> void:
	var s := GameSettings.new()
	s.step("master_volume", 1)
	assert_int(s.get_value("master_volume")).is_equal(90)
	s.step("master_volume", 1)
	s.step("master_volume", 1)
	assert_int(s.get_value("master_volume")).is_equal(100)
	s.step("soft_drop", 1)
	assert_int(s.get_value("soft_drop")).is_equal(40)
	s.step("soft_drop", 1)
	s.step("soft_drop", 1)
	assert_int(s.get_value("soft_drop")).is_equal(0)
	s.step("soft_drop", -1)
	assert_int(s.get_value("soft_drop")).is_equal(40)


func test_step_toggles_booleans() -> void:
	var s := GameSettings.new()
	s.step("ghost", 1)
	assert_bool(s.get_value("ghost")).is_false()
	s.step("ghost", -1)
	assert_bool(s.get_value("ghost")).is_true()


func test_apply_to_copies_the_handling_into_the_match_config() -> void:
	var s := GameSettings.new()
	s.set_value("das", 7)
	s.set_value("arr", 0)
	s.set_value("soft_drop", 0)
	var config := MatchConfig.new()
	s.apply_to(config)
	assert_int(config.das).is_equal(7)
	assert_int(config.arr).is_equal(0)
	assert_int(config.soft_drop_factor).is_equal(0)


func test_round_trip_through_config_file() -> void:
	var s := GameSettings.new()
	s.set_value("das", 6)
	s.set_value("language", "en")
	s.set_value("flashes", false)
	s.set_value("first_boot_done", true)
	var cfg := ConfigFile.new()
	cfg.parse(s.to_config().encode_to_text())

	var back := GameSettings.from_config(cfg)

	assert_int(back.get_value("das")).is_equal(6)
	assert_str(back.get_value("language")).is_equal("en")
	assert_bool(back.get_value("flashes")).is_false()
	assert_bool(back.get_value("first_boot_done")).is_true()
	assert_int(cfg.get_value("meta", "schema_version")).is_equal(GameSettings.SCHEMA_VERSION)
	assert_int(cfg.get_value("general", "das")).is_equal(6)


func test_missing_or_broken_entries_load_as_defaults() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("general", "das", "muito")
	cfg.set_value("audio", "music_volume", 250)

	var s := GameSettings.from_config(cfg)

	assert_int(s.get_value("das")).is_equal(10)
	assert_int(s.get_value("music_volume")).is_equal(100)
	assert_int(s.get_value("arr")).is_equal(2)
