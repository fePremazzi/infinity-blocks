class_name DefaultBindings
## Binds padrão de teclado e controle (GDD §3). Os remapeáveis vêm de Bindings.DEFAULTS; aqui ficam
## também os fixos: pausa, abas, Backspace para voltar e o analógico.

const STICK_DEAD_ZONE := 0.5

## Comandos da Simulação, o analógico (lido à parte, sem diagonais) e as Ações de interface.
const ACTIONS: Array[String] = [
	"move_left", "move_right", "soft_drop", "hard_drop", "rotate_cw", "rotate_ccw", "hold",
	"stick_left", "stick_right", "stick_up", "stick_down",
	"pause", "restart", "tab_prev", "tab_next",
]


static func install() -> void:
	# Só o direcional ↑ faz hard drop no controle; o analógico nunca (ele não é remapeável).
	Bindings.defaults().apply_to_input_map()
	_bind("pause", [KEY_ESCAPE, KEY_F1], [JOY_BUTTON_START])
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
