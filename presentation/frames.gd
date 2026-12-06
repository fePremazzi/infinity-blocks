class_name Frames
## Molduras de cristal em 9-slice, do assets/sprites/frames.png (tools/aseprite/gen/frames.lua):
## Tabuleiro (16 px, sem borda em cima), painéis (8 px) e os botões de vitral dos menus.

const TEXTURE: Texture2D = preload("res://assets/sprites/frames.png")
const BOARD_BORDER := 16
const PANEL_BORDER := 8

static var _cache := {}


static func board() -> StyleBoxTexture:
	return _box("board", Rect2(0, 0, 48, 32), [BOARD_BORDER, 0, BOARD_BORDER, BOARD_BORDER], false)


static func panel() -> StyleBoxTexture:
	return _box("panel", Rect2(48, 0, 24, 24), [PANEL_BORDER, PANEL_BORDER, PANEL_BORDER, PANEL_BORDER], false)


## Botões: "normal", "focus", "disabled" e "pressed".
static func button(state: String) -> StyleBoxTexture:
	var origin: Vector2 = {"normal": Vector2(72, 0), "focus": Vector2(84, 0),
		"disabled": Vector2(72, 12), "pressed": Vector2(84, 12)}[state]
	var box := _box("button_" + state, Rect2(origin, Vector2(12, 12)), [4, 4, 4, 4], true)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 4
	box.content_margin_bottom = 4
	return box


## margins: esquerda, cima, direita, baixo.
static func _box(key: String, region: Rect2, margins: Array, draw_center: bool) -> StyleBoxTexture:
	if _cache.has(key):
		return _cache[key]
	var box := StyleBoxTexture.new()
	box.texture = TEXTURE
	box.region_rect = region
	box.texture_margin_left = margins[0]
	box.texture_margin_top = margins[1]
	box.texture_margin_right = margins[2]
	box.texture_margin_bottom = margins[3]
	box.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	box.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	box.draw_center = draw_center
	_cache[key] = box
	return box
