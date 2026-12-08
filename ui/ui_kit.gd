class_name UiKit
## Peças visuais compartilhadas pelos menus (placeholder até a arte e as fontes das fatias 6 e 8).

## Chaves dos nomes dos modos (Loc.t na hora de mostrar).
const MODE_NAMES := {
	MatchConfig.Mode.MARATHON: "MODE_MARATHON", MatchConfig.Mode.SPRINT: "MODE_SPRINT",
	MatchConfig.Mode.ULTRA: "MODE_ULTRA", MatchConfig.Mode.INFINITE: "MODE_INFINITE",
}

## Menus na monogram (CC0), só no tamanho nativo (16) ou no dobro (32, títulos).
const MONOGRAM: Font = preload("res://assets/fonts/thirdparty/monogram-extended.ttf")
const TEXT := 16
const TITLE := 32

static var _theme: Theme
## Até quando (ms) a troca de foco fica em silêncio: a tela abrindo pega o foco sozinha.
static var _quiet_until := 0


static func theme() -> Theme:
	if _theme != null:
		return _theme
	_theme = Theme.new()
	_theme.default_font = MONOGRAM
	_theme.default_font_size = TEXT
	# Botões de vitral (Frames). O foco usa a peça clara; hover só desenha o mesmo foco.
	_theme.set_stylebox("normal", "Button", Frames.button("normal"))
	_theme.set_stylebox("hover", "Button", Frames.button("focus"))
	_theme.set_stylebox("pressed", "Button", Frames.button("pressed"))
	_theme.set_stylebox("focus", "Button", Frames.button("focus"))
	_theme.set_stylebox("disabled", "Button", Frames.button("disabled"))
	_theme.set_color("font_color", "Button", Palette.VALUE)
	_theme.set_color("font_focus_color", "Button", Palette.VALUE)
	_theme.set_color("font_hover_color", "Button", Palette.VALUE)
	_theme.set_color("font_disabled_color", "Button", Palette.LABEL.darkened(0.3))
	_theme.set_color("font_color", "Label", Palette.VALUE)
	return _theme


## Prepara a raiz de uma tela de menu: ocupa tudo, tema, e um véu escuro sobre o fundo estrelado
## (o Background volta para a Região dos menus, com o salto se vier de uma Partida).
static func setup(root: Control) -> void:
	root.theme = theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := root.get_node_or_null("/root/Background")
	if background != null:
		background.show_menu()
	var audio := root.get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.set_danger(false)
		audio.set_paused(false)
		audio.music("menu")
	# O foco inicial da tela não toca o som de navegar.
	_quiet_until = Time.get_ticks_msec() + 150
	var bg := ColorRect.new()
	bg.color = Color(Palette.BACKGROUND, 0.45)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)


## A monogram só fica nítida em múltiplos inteiros: tamanhos de título (16 ou mais) viram ×2,
## o resto ×1.
static func pixel_size(size: int) -> int:
	return TITLE if size >= 16 else TEXT


static func label(text: String, size := 12, color := Palette.VALUE, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", pixel_size(size))
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, on_press: Callable, width := 160) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 0)
	b.pressed.connect(func() -> void: _sound("menu_confirm"))
	b.pressed.connect(on_press)
	b.mouse_entered.connect(b.grab_focus)
	b.focus_entered.connect(func() -> void:
		if Time.get_ticks_msec() > _quiet_until:
			_sound("menu_move"))
	return b


## Coluna centralizada na tela, com `children` empilhados.
static func centered_column(root: Control, children: Array, separation := 6) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", separation)
	center.add_child(column)
	for c: Control in children:
		column.add_child(c)
	return column


static func clock_ms(ms: int) -> String:
	var seconds := ms / 1000
	return "%d:%02d.%03d" % [seconds / 60, seconds % 60, ms % 1000]


static func pps(pieces: int, ms: int) -> String:
	return "%.2f" % (pieces * 1000.0 / ms) if ms > 0 else "0.00"


## Clique direito volta, como Esc e B (ticket 13).
static func is_back(event: InputEvent) -> bool:
	var back: bool = event.is_action_pressed("ui_cancel") 		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT)
	if back:
		_sound("menu_back")
	return back


static func _sound(id: String) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var audio := tree.root.get_node_or_null("AudioDirector") if tree != null else null
	if audio != null:
		audio.play(id)
