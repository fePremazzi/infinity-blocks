class_name OptionsPanel
extends Control
## Opções (ticket 16): abas trocadas com Q/E ou LB/RB (ou clique), ↑/↓ escolhem a linha e
## ←/→ mudam o valor, que vale na hora. Voltar salva o settings.cfg e emite `closed`.
## Na Pausa (`in_match`), só Vídeo, Áudio e Acessibilidade: Geral e Controles mudam a Partida.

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

var in_match := false

var _tabs: Array = []
var _tab := 0
var _header: HBoxContainer
var _rows: VBoxContainer
var _buttons := {}


func _ready() -> void:
	UiKit.setup(self)
	_tabs = MATCH_TABS if in_match else TABS.keys()
	_header = HBoxContainer.new()
	_header.add_theme_constant_override("separation", 4)
	_header.alignment = BoxContainer.ALIGNMENT_CENTER
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 3)
	UiKit.centered_column(self, [UiKit.label("OPÇÕES", 16), _header, Control.new(), _rows, Control.new(),
		UiKit.label("◄ Q / LB    E / RB ►    ←/→ muda    Esc volta e salva", 8, Palette.LABEL)], 6)
	_show_tab()


func _show_tab() -> void:
	for c in _header.get_children() + _rows.get_children():
		c.queue_free()
	_buttons.clear()
	for i in _tabs.size():
		var tab := Button.new()
		tab.text = _tabs[i]
		tab.focus_mode = Control.FOCUS_NONE
		tab.add_theme_font_size_override("font_size", 8)
		tab.add_theme_color_override("font_color", Palette.VALUE if i == _tab else Palette.LABEL)
		tab.pressed.connect(_switch_tab.bind(i - _tab))
		_header.add_child(tab)
	var first: Button = null
	for row: Array in TABS[_tabs[_tab]]:
		var b := UiKit.button(row[1], _change.bind(row[0], 1), ROW_WIDTH)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var value := UiKit.label("", 12, Palette.QUAD_TEXT, HORIZONTAL_ALIGNMENT_RIGHT)
		value.name = "Value"
		value.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		value.offset_right = -10
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		value.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(value)
		_buttons[row[0]] = b
		_rows.add_child(b)
		first = first if first != null else b
		_refresh(row[0])
	if _tabs[_tab] == "CONTROLES":
		_rows.add_child(UiKit.label("Remapeamento de teclas e botões: em breve.", 8, Palette.LABEL))
		_rows.add_child(UiKit.button("RESTAURAR PADRÃO", _restore_controls, ROW_WIDTH))
	first.grab_focus.call_deferred()


func _switch_tab(step: int) -> void:
	if step == 0:
		return
	_tab = (_tab + step + _tabs.size()) % _tabs.size()
	_show_tab()


func _change(key: String, direction: int) -> void:
	Settings.data.step(key, direction)
	if key == "scale" and Settings.data.get_value("scale") > Settings.max_scale():
		Settings.data.set_value("scale", Settings.max_scale())
	Settings.apply()
	_refresh(key)


func _restore_controls() -> void:
	Settings.data.set_value("vibration", GameSettings.SPECS.vibration.default)
	DefaultBindings.install()
	_refresh("vibration")


func _refresh(key: String) -> void:
	var value: Label = _buttons[key].get_node("Value")
	value.text = "◄ %s ►" % format_value(key, Settings.data.get_value(key))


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
