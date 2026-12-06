class_name BlockPainter
## Desenha os blocos a partir do atlas assets/sprites/blocks.png (gerado por
## tools/aseprite/gen/blocks.lua): uma linha por tipo (I O T S Z J L e Lixo) e 4 colunas de 16 px.
## No modo daltônico, cada bloco ganha o símbolo do seu tipo no centro.

const ATLAS_PATH := "res://assets/sprites/blocks.png"
const ATLAS: Texture2D = preload(ATLAS_PATH)
const BLOCK := 0
const SMALL := 1
const GHOST := 2
const SYMBOL := 3
const GARBAGE_ROW := 7
const ROW_SIZE := 16

## Opções › Acessibilidade › Modo daltônico (o Settings é lido por quem desenha).
static var colorblind := false


## Onde fica um bloco no atlas. `row` é o tipo da Peça (0–6) ou GARBAGE_ROW.
static func region(row: int, variant: int) -> Rect2:
	var size := 8 if variant == SMALL else ROW_SIZE
	return Rect2(variant * ROW_SIZE, row * ROW_SIZE, size, size)


## Linha do atlas para o valor guardado numa célula do Tabuleiro (tipo + 1 ou Board.GARBAGE).
static func row_of_cell(value: int) -> int:
	return GARBAGE_ROW if value == Board.GARBAGE else value - 1


static func block(canvas: CanvasItem, pos: Vector2, size: int, kind: int) -> void:
	_draw_row(canvas, pos, size, kind)


## Célula do Tabuleiro pelo valor guardado (tipo + 1 ou Board.GARBAGE).
static func cell(canvas: CanvasItem, pos: Vector2, size: int, value: int) -> void:
	_draw_row(canvas, pos, size, row_of_cell(value))


static func _draw_row(canvas: CanvasItem, pos: Vector2, size: int, row: int) -> void:
	var variant := SMALL if size < ROW_SIZE else BLOCK
	canvas.draw_texture_rect_region(ATLAS, Rect2(pos, Vector2(size, size)), region(row, variant))
	if colorblind and variant == BLOCK and row != GARBAGE_ROW:
		canvas.draw_texture_rect_region(ATLAS, Rect2(pos, Vector2(size, size)), region(row, SYMBOL))


static func ghost(canvas: CanvasItem, pos: Vector2, size: int, kind: int) -> void:
	canvas.draw_texture_rect_region(ATLAS, Rect2(pos, Vector2(size, size)), region(kind, GHOST))


## Peça inteira no estado de spawn, centrada em `center`, para hold e preview.
static func piece_centered(canvas: CanvasItem, center: Vector2, size: int, kind: int, dim: bool = false) -> void:
	var cells := Piece.cells(kind, 0)
	var min_c := Vector2i(99, 99)
	var max_c := Vector2i(-99, -99)
	for c in cells:
		min_c = min_c.min(c)
		max_c = max_c.max(c)
	var w := (max_c.x - min_c.x + 1) * size
	var h := (max_c.y - min_c.y + 1) * size
	var origin := center - Vector2(w, h) / 2.0
	for c in cells:
		var p := origin + Vector2((c.x - min_c.x) * size, (max_c.y - c.y) * size)
		block(canvas, p.floor(), size, kind)
		if dim:
			canvas.draw_rect(Rect2(p.floor(), Vector2(size, size)), Color(0, 0, 0, 0.5))
