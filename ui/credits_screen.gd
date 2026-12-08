extends Control
## Créditos (ticket 16): lista rolando gerada do CREDITS.md, com as licenças. Segurar qualquer
## botão acelera; voltar sai.

const SPEED := 20.0
const FAST := 5.0
const AUTHOR := "fePremazzi"
## Página do jogo; vazia até a publicação (fatia 9).
const ITCH_URL := ""

var _scroll: ScrollContainer
var _offset := 0.0


func _ready() -> void:
	UiKit.setup(self)
	_scroll = ScrollContainer.new()
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(_scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 4)
	_scroll.add_child(column)
	for c: Control in lines(Credits.parse(FileAccess.get_file_as_string("res://CREDITS.md"))):
		column.add_child(c)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## O conteúdo: espaço de uma tela, o jogo, os assets de terceiros e as licenças.
static func lines(rows: Array[Dictionary]) -> Array[Control]:
	var out: Array[Control] = []
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 340)
	out.append(gap)
	out.append(LogoView.make(2))
	out.append(UiKit.label(Loc.f("CREDITS_BY", [AUTHOR.to_upper()]), 12))
	if not rows.is_empty():
		out.append(UiKit.label(" ", 12))
		out.append(UiKit.label(Loc.t("CREDITS_THIRD_PARTY"), 14, Palette.B2B_TEXT))
		for row: Dictionary in rows:
			out.append(UiKit.label("%s — %s" % [row.asset, row.author], 12))
			out.append(UiKit.label("%s · %s · %s" % [row.use, row.license, row.url], 8, Palette.LABEL))
	out.append(UiKit.label(" ", 12))
	out.append(UiKit.label(Loc.t("CREDITS_LICENSES"), 14, Palette.B2B_TEXT))
	out.append(UiKit.label(Loc.t("CREDITS_OWN"), 8, Palette.LABEL))
	out.append(UiKit.label(Loc.t("CREDITS_OTHERS"), 8, Palette.LABEL))
	if ITCH_URL != "":
		out.append(UiKit.label(ITCH_URL, 10))
	var end := Control.new()
	end.custom_minimum_size = Vector2(0, 200)
	out.append(end)
	return out


func _process(delta: float) -> void:
	var fast := Input.is_anything_pressed() and not Input.is_action_pressed("ui_cancel")
	_offset += delta * SPEED * (FAST if fast else 1.0)
	_scroll.scroll_vertical = int(_offset)


func _unhandled_input(event: InputEvent) -> void:
	if UiKit.is_back(event):
		accept_event()
		SceneRouter.goto(SceneRouter.MENU, {"focus": "credits"})
