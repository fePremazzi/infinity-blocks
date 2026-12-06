extends GdUnitTestSuite
## Bindings: até 2 binds por Comando em cada dispositivo; bind já usado troca de lugar;
## teclas reservadas recusadas; nenhum Comando fica sem bind.

const K := Bindings.Device.KEYBOARD
const J := Bindings.Device.JOYPAD


func test_defaults_follow_the_gdd() -> void:
	var b := Bindings.defaults()
	assert_int(b.get_bind("rotate_cw", K, 0)).is_equal(KEY_X)
	assert_int(b.get_bind("rotate_cw", K, 1)).is_equal(KEY_UP)
	assert_int(b.get_bind("hard_drop", K, 1)).is_equal(-1)
	assert_int(b.get_bind("hold", J, 1)).is_equal(JOY_BUTTON_RIGHT_SHOULDER)
	assert_int(b.get_bind("restart", J, 0)).is_equal(JOY_BUTTON_BACK)


func test_assigning_a_free_key_fills_the_slot() -> void:
	var b := Bindings.defaults()
	var r := b.assign("hard_drop", K, 1, KEY_W)
	assert_bool(r.ok).is_true()
	assert_int(b.get_bind("hard_drop", K, 1)).is_equal(KEY_W)


func test_assigning_a_used_key_swaps_with_the_other_command() -> void:
	var b := Bindings.defaults()
	var r := b.assign("rotate_cw", K, 0, KEY_Z)
	assert_bool(r.ok).is_true()
	assert_str(r.swapped_with).is_equal("rotate_ccw")
	assert_int(b.get_bind("rotate_cw", K, 0)).is_equal(KEY_Z)
	assert_int(b.get_bind("rotate_ccw", K, 0)).is_equal(KEY_X)


func test_reserved_keys_are_refused() -> void:
	var b := Bindings.defaults()
	assert_str(b.assign("hold", K, 0, KEY_ESCAPE).error).is_equal("reserved")
	assert_str(b.assign("hold", K, 0, KEY_ENTER).error).is_equal("reserved")
	assert_str(b.assign("hold", J, 0, JOY_BUTTON_START).error).is_equal("reserved")
	assert_int(b.get_bind("hold", K, 0)).is_equal(KEY_C)


func test_taking_the_only_bind_of_another_command_into_an_empty_slot_is_refused() -> void:
	var b := Bindings.defaults()
	# hard_drop só tem Espaço; o slot 2 do soft drop está vazio, não há o que devolver.
	var r := b.assign("soft_drop", K, 1, KEY_SPACE)
	assert_str(r.error).is_equal("last_bind")
	assert_int(b.get_bind("hard_drop", K, 0)).is_equal(KEY_SPACE)
	assert_int(b.get_bind("soft_drop", K, 1)).is_equal(-1)


func test_taking_one_of_two_binds_into_an_empty_slot_moves_it() -> void:
	var b := Bindings.defaults()
	var r := b.assign("hard_drop", K, 1, KEY_UP)
	assert_bool(r.ok).is_true()
	assert_str(r.swapped_with).is_equal("rotate_cw")
	assert_int(b.get_bind("rotate_cw", K, 1)).is_equal(-1)
	assert_int(b.get_bind("rotate_cw", K, 0)).is_equal(KEY_X)


func test_clear_empties_a_slot_but_never_the_last_bind() -> void:
	var b := Bindings.defaults()
	assert_bool(b.clear("rotate_cw", K, 1).ok).is_true()
	assert_int(b.get_bind("rotate_cw", K, 1)).is_equal(-1)
	assert_str(b.clear("rotate_cw", K, 0).error).is_equal("last_bind")
	assert_int(b.get_bind("rotate_cw", K, 0)).is_equal(KEY_X)


func test_reset_restores_only_that_device() -> void:
	var b := Bindings.defaults()
	b.assign("hold", K, 0, KEY_A)
	b.assign("hold", J, 0, JOY_BUTTON_A)
	b.reset(K)
	assert_int(b.get_bind("hold", K, 0)).is_equal(KEY_C)
	assert_int(b.get_bind("hold", J, 0)).is_equal(JOY_BUTTON_A)


func after_test() -> void:
	DefaultBindings.install()


func test_round_trip_through_config_file() -> void:
	var b := Bindings.defaults()
	b.assign("hold", K, 1, KEY_A)
	b.assign("hard_drop", J, 1, Bindings.RT)
	var cfg := ConfigFile.new()
	b.to_config(cfg)
	var parsed := ConfigFile.new()
	parsed.parse(cfg.encode_to_text())

	var back := Bindings.from_config(parsed)

	assert_int(back.get_bind("hold", K, 1)).is_equal(KEY_A)
	assert_int(back.get_bind("hard_drop", J, 1)).is_equal(Bindings.RT)
	assert_array(parsed.get_value("bindings_keyboard", "hold")).is_equal([KEY_C, KEY_A])


func test_broken_device_section_loads_that_device_as_default() -> void:
	var cfg := ConfigFile.new()
	Bindings.defaults().to_config(cfg)
	cfg.set_value("bindings_keyboard", "hold", [KEY_ESCAPE, -1])  # reservada
	cfg.set_value("bindings_joypad", "hold", [JOY_BUTTON_X, -1])  # já é do rotate_cw
	cfg.set_value("bindings_joypad", "restart", [JOY_BUTTON_BACK, JOY_BUTTON_LEFT_STICK])
	cfg.set_value("bindings_joypad", "hold", [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER])

	var b := Bindings.from_config(cfg)

	assert_int(b.get_bind("hold", K, 0)).is_equal(KEY_C)
	assert_int(b.get_bind("restart", J, 1)).is_equal(JOY_BUTTON_LEFT_STICK)


func test_duplicates_or_missing_entries_fall_back_to_default() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("bindings_joypad", "hold", [JOY_BUTTON_X, -1])
	var b := Bindings.from_config(cfg)
	assert_int(b.get_bind("hold", J, 0)).is_equal(JOY_BUTTON_LEFT_SHOULDER)
	assert_int(b.get_bind("rotate_cw", J, 1)).is_equal(JOY_BUTTON_X)


func test_apply_replaces_the_events_of_remapped_actions_only() -> void:
	var b := Bindings.defaults()
	b.assign("hold", K, 0, KEY_A)
	b.assign("hold", J, 1, Bindings.LT)
	b.apply_to_input_map()

	var a := InputEventKey.new()
	a.physical_keycode = KEY_A
	var c := InputEventKey.new()
	c.physical_keycode = KEY_C
	var lt := InputEventJoypadMotion.new()
	lt.axis = JOY_AXIS_TRIGGER_LEFT
	lt.axis_value = 1.0
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	assert_bool(InputMap.action_has_event("hold", a)).is_true()
	assert_bool(InputMap.action_has_event("hold", c)).is_false()
	assert_bool(InputMap.action_has_event("hold", lt)).is_true()
	assert_bool(InputMap.action_has_event("pause", esc)).is_true()


func test_names_for_the_options_screen() -> void:
	assert_str(Bindings.name_of(K, KEY_SPACE)).is_equal("SPACE")
	assert_str(Bindings.name_of(K, -1)).is_equal("—")
	assert_str(Bindings.name_of(J, JOY_BUTTON_A)).is_equal("A")
	assert_str(Bindings.name_of(J, JOY_BUTTON_LEFT_SHOULDER)).is_equal("LB")
	assert_str(Bindings.name_of(J, Bindings.RT)).is_equal("RT")
	assert_str(Bindings.name_of(J, JOY_BUTTON_DPAD_UP)).is_equal("↑")


func test_captured_events_become_binds_only_for_the_device_being_captured() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_Y
	button.pressed = true
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = 0.9
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 1.0
	assert_int(Bindings.code_of(K, key)).is_equal(KEY_W)
	assert_int(Bindings.code_of(J, key)).is_equal(-1)
	assert_int(Bindings.code_of(J, button)).is_equal(JOY_BUTTON_Y)
	assert_int(Bindings.code_of(J, trigger)).is_equal(Bindings.RT)
	assert_int(Bindings.code_of(J, stick)).is_equal(-1)
	assert_int(Bindings.code_of(K, button)).is_equal(-1)
