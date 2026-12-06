class_name OptionsPanel
extends Control
## Opções (ticket 16): abas trocadas com Q/E ou LB/RB (ou clique), ↑/↓ escolhem a linha e
## ←/→ mudam o valor, que vale na hora. Voltar salva o settings.cfg e emite `closed`.
## Na Pausa (`in_match`), só Vídeo, Áudio e Acessibilidade: Geral e Controles mudam a Partida.
## Controles: escolhe o dispositivo, Enter/A num slot captura a próxima tecla ou botão daquele
## dispositivo (Esc/Menu ou 5 s cancelam), Delete/X limpa o slot.

signal closed

const TABS := {
	"GERAL": [["language", "IDIOMA"], ["das", "DAS"], ["arr", "ARR"], ["soft_drop", "SOFT DROP"],
		["next_count", "PRÓXIMAS PEÇAS"], ["ghost", "PEÇA FANTASMA"]],
	"CONTROLES": [["vibration", "VIBRAÇÃO"]],
	"VÍDEO": [["window_mode", "TELA"], ["scale", "ESCALA DA JANELA"], ["vsync", "VSYNC"],
		["show_fps", "MOSTRAR FPS"]],
	"ÁUDIO": [["master_volume", "VOLUME GERAL"], ["music_volume", "MÚSICA"], ["sfx_volume", "EFEITOS"],
		["move_sound", "SOM DE MOVER"]],
	"ACESSIBILIDADE": [["colorblind", "MODO DALTÔNICO"], ["shake", "TREMOR DE TELA"],
		["flashes", "FLASHES"], ["plain_background", "FUNDO SIMPLES"]],
}
const MATCH_TABS := ["VÍDEO", "ÁUDIO", "ACESSIBILIDADE"]
const LANGUAGES := {"pt_BR": "PORTUGUÊS", "en": "ENGLISH"}
const WINDOW_MODES := ["JANELA", "TELA CHEIA SEM BORDA", "TELA CHEIA EXCLUSIVA"]
const ROW_WIDTH := 360
const ACTION_NAMES := {
	"move_left": "MOVER ←", "move_right": "MOVER →", "soft_drop": "SOFT DROP", "hard_drop": "HARD DROP",
	"rotate_cw": "GIRAR HORÁRIO", "rotate_ccw": "GIRAR ANTI-HORÁRIO", "hold": "HOLD", "restart": "REINICIAR",
}
const DEVICE_NAMES := {Bindings.Device.KEYBOARD: "TECLADO", Bindings.Device.JOYPAD: "CONTROLE"}
const CAPTURE_SECONDS := 5.0
const HINT := "Enter/A muda · Delete/X limpa · Esc volta e salva"
const ERRORS := {"reserved": "TECLA RESERVADA", "last_bind": "O COMANDO FICARIA SEM TECLA"}

var in_match := false

var _tabs: Array = []
var _tab := 0
var _header: HBoxContainer
var _rows: VBoxContainer
var _buttons := {}
var _device := Bindings.Device.KEYBOARD
## [ação, slot] em captura, ou [].
var _capture: Array = []
var _capture_left := 0.0
var _slots := {}
var _message: Label
## Rodapé com as teclas; a aba Controles tem a própria linha de ajuda e não cabe com ele.
var _footer: Label


func _ready() -> void:
	UiKit.setup(self)
	_tabs = MATCH_TABS if in_match else TABS.keys()
	_header = HBoxContainer.new()
	_header.add_theme_constant_override("separation", 4)
	_header.alignment = BoxContainer.ALIGNMENT_CENTER
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 3)
	_footer = UiKit.label("◀ Q / LB    E / RB ▶    ←/→ muda    Esc volta e salva", 8, Palette.LABEL)
	UiKit.centered_column(self, [UiKit.label("OPÇÕES", 16), _header, Control.new(), _rows, Control.new(), _footer], 6)
	_show_tab()


func _show_tab() -> void:
	for c in _header.get_children() + _rows.get_children():
		c.queue_free()
	_buttons.clear()
	_slots.clear()
	_capture = []
	for i in _tabs.size():
		var tab := Button.new()
		tab.text = _tabs[i]
		tab.focus_mode = Control.FOCUS_NONE
		tab.add_theme_color_override("font_color", Palette.VALUE if i == _tab else Palette.LABEL)
		tab.pressed.connect(_switch_tab.bind(i - _tab))
		_header.add_child(tab)
	var first: Button = null
	_footer.visible = _tabs[_tab] != "CONTROLES"
	if _tabs[_tab] == "CONTROLES":
		first = _value_row("device", "DISPOSITIVO")
		_build_bindings()
	for row: Array in TABS[_tabs[_tab]]:
		var b := _value_row(row[0], row[1])
		first = first if first != null else b
	if _tabs[_tab] == "CONTROLES":
		_rows.add_child(UiKit.button("RESTAURAR PADRÃO DO " + DEVICE_NAMES[_device], _restore_controls, ROW_WIDTH))
		_message = UiKit.label(HINT, 8, Palette.LABEL)
		_rows.add_child(_message)
	first.grab_focus.call_deferred()


## Linha "NOME  ◀ valor ▶" que muda com ←/→.
func _value_row(key: String, text: String) -> Button:
	var b := UiKit.button(text, _change.bind(key, 1), ROW_WIDTH)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var value := UiKit.label("", 12, Palette.QUAD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
	value.name = "Value"
	value.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	value.offset_right = -10
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(value)
	_buttons[key] = b
	_rows.add_child(b)
	_refresh(key)
	return b


## Uma linha por Comando: nome e os 2 slots do dispositivo escolhido.
func _build_bindings() -> void:
	for action: String in Bindings.ACTIONS:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(ROW_WIDTH, 0)
		row.add_theme_constant_override("separation", 4)
		var name_label := UiKit.label(ACTION_NAMES[action], 10, Palette.VALUE, HORIZONTAL_ALIGNMENT_LEFT)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		for slot in Bindings.SLOTS:
			var b := UiKit.button("", _start_capture.bind(action, slot), 96)
			b.set_meta("bind", [action, slot])
			_slots[[action, slot]] = b
			row.add_child(b)
		_rows.add_child(row)
	_refresh_slots()


func _refresh_slots() -> void:
	for pair: Array in _slots:
		var code := Settings.bindings.get_bind(pair[0], _device, pair[1])
		_slots[pair].text = "…" if _capture == pair else Bindings.name_of(_device, code)


func _start_capture(action: String, slot: int) -> void:
	_capture = [action, slot]
	_capture_left = CAPTURE_SECONDS
	_say("PRESSIONE %s PARA %s… (Esc cancela)" % ["UMA TECLA" if _device == Bindings.Device.KEYBOARD else "UM BOTÃO", ACTION_NAMES[action]])
	_refresh_slots()


func _end_capture(text := "") -> void:
	_capture = []
	_say(text if text != "" else HINT)
	_refresh_slots()


func _say(text: String) -> void:
	if _message != null:
		_message.text = text


func _process(delta: float) -> void:
	if _capture.is_empty():
		return
	_capture_left -= delta
	if _capture_left <= 0.0:
		_end_capture("TEMPO ESGOTADO")


## A captura vem antes da navegação: a tecla escolhida não pode mover o foco.
func _input(event: InputEvent) -> void:
	if _capture.is_empty() or event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()
	var cancel: bool = (event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE) \
		or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START)
	if cancel:
		_end_capture("CANCELADO")
		return
	var code := Bindings.code_of(_device, event)
	if code == Bindings.EMPTY:
		return
	var result: Bindings.Result = Settings.bindings.assign(_capture[0], _device, _capture[1], code)
	_after_bind_change(result)


func _after_bind_change(result: Bindings.Result) -> void:
	var text := ""
	if not result.ok:
		text = ERRORS[result.error]
	elif result.swapped_with != "":
		text = "TROCADO COM " + ACTION_NAMES[result.swapped_with]
	Settings.bindings.apply_to_input_map()
	_end_capture(text)


func _focused_slot() -> Array:
	for pair: Array in _slots:
		if _slots[pair].has_focus():
			return pair
	return []


func _switch_tab(step: int) -> void:
	if step == 0:
		return
	_tab = (_tab + step + _tabs.size()) % _tabs.size()
	_show_tab()


func _change(key: String, direction: int) -> void:
	if key == "device":
		_device = Bindings.Device.JOYPAD if _device == Bindings.Device.KEYBOARD else Bindings.Device.KEYBOARD
		_show_tab()
		return
	Settings.data.step(key, direction)
	if key == "scale" and Settings.data.get_value("scale") > Settings.max_scale():
		Settings.data.set_value("scale", Settings.max_scale())
	Settings.apply()
	_refresh(key)


func _restore_controls() -> void:
	Settings.data.set_value("vibration", GameSettings.SPECS.vibration.default)
	Settings.bindings.reset(_device)
	Settings.bindings.apply_to_input_map()
	_refresh("vibration")
	_refresh_slots()
	_say("PADRÃO DO %s RESTAURADO" % DEVICE_NAMES[_device])


func _refresh(key: String) -> void:
	var value: Label = _buttons[key].get_node("Value")
	if key == "device":
		value.text = "◀ %s ▶" % DEVICE_NAMES[_device]
	else:
		value.text = "◀ %s ▶" % format_value(key, Settings.data.get_value(key))


static func format_value(key: String, value: Variant) -> String:
	if value is bool:
		return "LIGADO" if value else "DESLIGADO"
	match key:
		"language":
			return LANGUAGES[value]
		"das":
			return "%d ms" % _ms(value)
		"arr":
			return "INSTANTÂNEO" if value == 0 else "%d ms" % _ms(value)
		"soft_drop":
			return "INSTANTÂNEO" if value == 0 else "×%d" % value
		"window_mode":
			return WINDOW_MODES[value]
		"scale":
			return "AUTO" if value == 0 else "%d×" % value
		"vibration", "master_volume", "music_volume", "sfx_volume":
			return "%d%%" % value
	return str(value)


## Ticks (60 por segundo) em ms arredondados.
static func _ms(ticks: int) -> int:
	return roundi(ticks * 1000.0 / 60.0)


func _focused_key() -> String:
	for key: String in _buttons:
		if _buttons[key].has_focus():
			return key
	return ""


func _unhandled_input(event: InputEvent) -> void:
	if UiKit.is_back(event) or (in_match and event.is_action_pressed("pause")):
		accept_event()
		Settings.save()
		closed.emit()
	elif event.is_action_pressed("tab_prev"):
		accept_event()
		_switch_tab(-1)
	elif event.is_action_pressed("tab_next"):
		accept_event()
		_switch_tab(1)
	elif _is_clear(event) and not _focused_slot().is_empty():
		accept_event()
		var pair := _focused_slot()
		_after_bind_change(Settings.bindings.clear(pair[0], _device, pair[1]))
	else:
		var key := _focused_key()
		if key == "":
			return
		if event.is_action_pressed("ui_left"):
			accept_event()
			_change(key, -1)
		elif event.is_action_pressed("ui_right"):
			accept_event()
			_change(key, 1)


## Delete limpa no teclado; X no controle.
static func _is_clear(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo:
		return event.physical_keycode == KEY_DELETE
	return event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_X
