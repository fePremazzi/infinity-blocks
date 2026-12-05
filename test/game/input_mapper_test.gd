extends GdUnitTestSuite
## InputMapper: ações do InputMap -> bitmask de Comandos.

var mapper: InputMapper


func before() -> void:
	DefaultBindings.install()


func before_test() -> void:
	mapper = InputMapper.new()


func after_test() -> void:
	for action in DefaultBindings.ACTIONS:
		Input.action_release(action)


func test_nothing_held_is_zero() -> void:
	assert_int(mapper.read_mask()).is_equal(0)


func test_each_command_action_sets_its_bit() -> void:
	var expected := {
		"move_left": Commands.LEFT,
		"move_right": Commands.RIGHT,
		"soft_drop": Commands.SOFT,
		"hard_drop": Commands.HARD,
		"rotate_cw": Commands.CW,
		"rotate_ccw": Commands.CCW,
		"hold": Commands.HOLD,
	}
	for action: String in expected:
		Input.action_press(action)
		assert_int(mapper.read_mask()).override_failure_message(action).is_equal(expected[action])
		Input.action_release(action)


func test_combined_actions_combine_bits() -> void:
	Input.action_press("move_left")
	Input.action_press("soft_drop")
	Input.action_press("rotate_cw")
	assert_int(mapper.read_mask()).is_equal(Commands.LEFT | Commands.SOFT | Commands.CW)


# Analógico: zona morta 0,5, sem diagonais (vence o eixo mais forte) e nunca faz hard drop.
func test_stick_diagonal_keeps_only_the_stronger_axis() -> void:
	Input.action_press("stick_left", 0.8)
	Input.action_press("stick_down", 0.6)
	assert_int(mapper.read_mask()).is_equal(Commands.LEFT)


func test_stick_inside_dead_zone_does_nothing() -> void:
	Input.action_press("stick_right", 0.4)
	assert_int(mapper.read_mask()).is_equal(0)


func test_stick_up_never_hard_drops() -> void:
	Input.action_press("stick_up", 1.0)
	assert_int(mapper.read_mask()).is_equal(0)


func test_interface_actions_never_reach_the_simulation() -> void:
	Input.action_press("pause")
	Input.action_press("restart")
	assert_int(mapper.read_mask()).is_equal(0)
