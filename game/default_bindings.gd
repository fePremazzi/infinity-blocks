class_name DefaultBindings
## Binds padrão de teclado e controle (GDD §3). O remapeamento (fatia 5) parte daqui.

const STICK_DEAD_ZONE := 0.5

## Comandos da Simulação, o analógico (lido à parte, sem diagonais) e as Ações de interface.
const ACTIONS: Array[String] = [
	"move_left", "move_right", "soft_drop", "hard_drop", "rotate_cw", "rotate_ccw", "hold",
	"stick_left", "stick_right", "stick_up", "stick_down",
	"pause", "restart", "tab_prev", "tab_next",
]


static func install() -> void:
	_bind("move_left", [KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_bind("move_right", [KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_bind("soft_drop", [KEY_DOWN], [JOY_BUTTON_DPAD_DOWN])
	# Só o direcional ↑ faz hard drop no controle; o analógico nunca.
	_bind("hard_drop", [KEY_SPACE], [JOY_BUTTON_DPAD_UP])
	_bind("rotate_cw", [KEY_X, KEY_UP], [JOY_BUTTON_A, JOY_BUTTON_X])
	_bind("rotate_ccw", [KEY_Z, KEY_CTRL], [JOY_BUTTON_B, JOY_BUTTON_Y])
	_bind("hold", [KEY_C, KEY_SHIFT], [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER])
	_bind("pause", [KEY_ESCAPE, KEY_F1], [JOY_BUTTON_START])
	_bind("restart", [KEY_R], [JOY_BUTTON_BACK])
	# Menus: trocar de aba (LB/RB; no teclado, Q/E além das setas de cada tela).
	_bind("tab_prev", [KEY_Q], [JOY_BUTTON_LEFT_SHOULDER])
	_bind("tab_next", [KEY_E], [JOY_BUTTON_RIGHT_SHOULDER])
	# Voltar nos menus também com Backspace (Esc e B já são padrão do Godot).
	var back := InputEventKey.new()
	back.physical_keycode = KEY_BACKSPACE
	if not InputMap.action_has_event("ui_cancel", back):
		InputMap.action_add_event("ui_cancel", back)
	_bind_axis("stick_left", JOY_AXIS_LEFT_X, -1.0)
	_bind_axis("stick_right", JOY_AXIS_LEFT_X, 1.0)
	_bind_axis("stick_up", JOY_AXIS_LEFT_Y, -1.0)
	_bind_axis("stick_down", JOY_AXIS_LEFT_Y, 1.0)


static func _reset(action: String) -> void:
	if InputMap.has_action(action):
		InputMap.action_erase_events(action)
	else:
		InputMap.add_action(action, STICK_DEAD_ZONE)


static func _bind(action: String, keys: Array, buttons: Array) -> void:
	_reset(action)
	for key: Key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)
	for button: JoyButton in buttons:
		var ev := InputEventJoypadButton.new()
		ev.button_index = button
		ev.device = -1
		InputMap.action_add_event(action, ev)


static func _bind_axis(action: String, axis: JoyAxis, direction: float) -> void:
	_reset(action)
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = direction
	ev.device = -1
	InputMap.action_add_event(action, ev)
