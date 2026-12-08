class_name Bindings
extends RefCounted
## Binds remapeáveis (ticket 13): até 2 por Comando em cada dispositivo. Um bind já usado por outro
## Comando troca de lugar; teclas reservadas são recusadas; nenhum Comando fica sem bind.
## Um bind é um int: physical_keycode no teclado, button_index no controle e TRIGGER_BASE + eixo
## para os gatilhos (LT/RT). -1 é slot vazio.

enum Device { KEYBOARD, JOYPAD }

## Os 7 Comandos da Simulação e o reiniciar. Pausa, navegação, analógico e abas são fixos.
const ACTIONS: Array[String] = [
	"move_left", "move_right", "soft_drop", "hard_drop", "rotate_cw", "rotate_ccw", "hold", "restart",
]
const SLOTS := 2
const EMPTY := -1
const TRIGGER_BASE := 100
const LT := TRIGGER_BASE + JOY_AXIS_TRIGGER_LEFT
const RT := TRIGGER_BASE + JOY_AXIS_TRIGGER_RIGHT
const TRIGGER_THRESHOLD := 0.5
## Esc pausa e volta; Enter confirma e Backspace volta nos menus; Menu/Start pausa.
const RESERVED := {
	Device.KEYBOARD: [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_BACKSPACE],
	Device.JOYPAD: [JOY_BUTTON_START],
}
const DEFAULTS := {
	Device.KEYBOARD: {
		"move_left": [KEY_LEFT, EMPTY], "move_right": [KEY_RIGHT, EMPTY], "soft_drop": [KEY_DOWN, EMPTY],
		"hard_drop": [KEY_SPACE, EMPTY], "rotate_cw": [KEY_X, KEY_UP], "rotate_ccw": [KEY_Z, KEY_CTRL],
		"hold": [KEY_C, KEY_SHIFT], "restart": [KEY_R, EMPTY],
	},
	Device.JOYPAD: {
		"move_left": [JOY_BUTTON_DPAD_LEFT, EMPTY], "move_right": [JOY_BUTTON_DPAD_RIGHT, EMPTY],
		"soft_drop": [JOY_BUTTON_DPAD_DOWN, EMPTY], "hard_drop": [JOY_BUTTON_DPAD_UP, EMPTY],
		"rotate_cw": [JOY_BUTTON_A, JOY_BUTTON_X], "rotate_ccw": [JOY_BUTTON_B, JOY_BUTTON_Y],
		"hold": [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER], "restart": [JOY_BUTTON_BACK, EMPTY],
	},
}


class Result:
	var ok := true
	## O Comando que ficou com o bind antigo, quando houve troca.
	var swapped_with := ""
	## "reserved" ou "last_bind".
	var error := ""

	static func fail(reason: String) -> Result:
		var r := Result.new()
		r.ok = false
		r.error = reason
		return r


var _binds := {}


static func defaults() -> Bindings:
	var b := Bindings.new()
	b._binds = DEFAULTS.duplicate(true)
	return b


func get_bind(action: String, device: Device, slot: int) -> int:
	return _binds[device][action][slot]


func assign(action: String, device: Device, slot: int, code: int) -> Result:
	if RESERVED[device].has(code):
		return Result.fail("reserved")
	var mine: Array = _binds[device][action]
	var old: int = mine[slot]
	var result := Result.new()
	var owner := _find(device, code)
	if not owner.is_empty() and not (owner[0] == action and owner[1] == slot):
		var theirs: Array = _binds[device][owner[0]]
		if owner[0] != action and old == EMPTY and theirs[1 - owner[1]] == EMPTY:
			return Result.fail("last_bind")
		theirs[owner[1]] = old
		if owner[0] != action:
			result.swapped_with = owner[0]
	mine[slot] = code
	return result


## [ação, slot] de quem usa o bind no dispositivo, ou [] se ninguém.
func _find(device: Device, code: int) -> Array:
	for action: String in ACTIONS:
		var slots: Array = _binds[device][action]
		for slot in SLOTS:
			if slots[slot] == code:
				return [action, slot]
	return []


func clear(action: String, device: Device, slot: int) -> Result:
	var mine: Array = _binds[device][action]
	if mine[1 - slot] == EMPTY:
		return Result.fail("last_bind")
	mine[slot] = EMPTY
	return Result.new()


func reset(device: Device) -> void:
	_binds[device] = DEFAULTS[device].duplicate(true)


const SECTIONS := {Device.KEYBOARD: "bindings_keyboard", Device.JOYPAD: "bindings_joypad"}
const JOY_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB", LT: "LT", RT: "RT",
	JOY_BUTTON_BACK: "VIEW", JOY_BUTTON_START: "MENU", JOY_BUTTON_GUIDE: "XBOX",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_DPAD_UP: "↑", JOY_BUTTON_DPAD_DOWN: "↓", JOY_BUTTON_DPAD_LEFT: "←", JOY_BUTTON_DPAD_RIGHT: "→",
	JOY_BUTTON_MISC1: "SHARE",
}


func to_config(cfg: ConfigFile) -> void:
	for device: Device in SECTIONS:
		for action: String in ACTIONS:
			cfg.set_value(SECTIONS[device], action, _binds[device][action].duplicate())


## Cada dispositivo é lido inteiro: se algo estiver quebrado (falta, tipo errado, reservado,
## repetido ou Comando sem bind), aquele dispositivo volta ao padrão.
static func from_config(cfg: ConfigFile) -> Bindings:
	var b := Bindings.defaults()
	for device: Device in SECTIONS:
		var loaded := _read_device(cfg, device)
		if not loaded.is_empty():
			b._binds[device] = loaded
	return b


static func _read_device(cfg: ConfigFile, device: Device) -> Dictionary:
	var out := {}
	var seen := {}
	for action: String in ACTIONS:
		if not cfg.has_section_key(SECTIONS[device], action):
			return {}
		var value: Variant = cfg.get_value(SECTIONS[device], action)
		if not value is Array or value.size() != SLOTS:
			return {}
		var slots: Array = []
		for v: Variant in value:
			if v is float and v == floorf(v):
				v = int(v)
			if not v is int or v < EMPTY or RESERVED[device].has(v) or (v != EMPTY and seen.has(v)):
				return {}
			seen[v] = true
			slots.append(v)
		if slots[0] == EMPTY and slots[1] == EMPTY:
			return {}
		out[action] = slots
	return out


## Troca os eventos das ações remapeáveis no InputMap; as fixas (pausa, menus, analógico) ficam.
func apply_to_input_map() -> void:
	for action: String in ACTIONS:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action, TRIGGER_THRESHOLD)
		for code: int in _binds[Device.KEYBOARD][action]:
			if code != EMPTY:
				var key := InputEventKey.new()
				key.physical_keycode = code as Key
				InputMap.action_add_event(action, key)
		for code: int in _binds[Device.JOYPAD][action]:
			if code != EMPTY:
				InputMap.action_add_event(action, joy_event(code))


static func joy_event(code: int) -> InputEvent:
	if code >= TRIGGER_BASE:
		var motion := InputEventJoypadMotion.new()
		motion.axis = (code - TRIGGER_BASE) as JoyAxis
		motion.axis_value = 1.0
		motion.device = -1
		return motion
	var button := InputEventJoypadButton.new()
	button.button_index = code as JoyButton
	button.device = -1
	return button


## Nome do bind na tela de Controles (os ícones de botão chegam na fatia 6).
static func name_of(device: Device, code: int) -> String:
	if code == EMPTY:
		return "—"
	if device == Device.KEYBOARD:
		return OS.get_keycode_string(code as Key).to_upper()
	return JOY_NAMES.get(code, Loc.f("BIND_BUTTON", [code]))


## O bind de um evento de entrada para o dispositivo em captura, ou EMPTY se não servir
## (outro dispositivo, soltar, gatilho fraco).
static func code_of(device: Device, event: InputEvent) -> int:
	if device == Device.KEYBOARD and event is InputEventKey and event.pressed and not event.echo:
		return event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if device == Device.JOYPAD:
		if event is InputEventJoypadButton and event.pressed:
			return event.button_index
		if event is InputEventJoypadMotion and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT] \
				and event.axis_value >= TRIGGER_THRESHOLD:
			return TRIGGER_BASE + event.axis
	return EMPTY
