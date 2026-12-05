class_name BlockPainter
## Desenha blocos placeholder: contorno escuro de 1 px, 3 tons (luz em cima à esquerda, sombra
## embaixo à direita) e um brilho. Também desenha o ghost e os blocos de moldura.


static func block(canvas: CanvasItem, pos: Vector2, size: int, kind: int) -> void:
	_gem(canvas, pos, size, Palette.BASE[kind], Palette.light(kind), Palette.SHADE[kind])


## Célula do Tabuleiro pelo valor guardado (tipo + 1 ou Board.GARBAGE).
static func cell(canvas: CanvasItem, pos: Vector2, size: int, value: int) -> void:
	if value == Board.GARBAGE:
		_gem(canvas, pos, size, Palette.GARBAGE, Palette.GARBAGE.lightened(0.25), Palette.GARBAGE.darkened(0.35))
	else:
		block(canvas, pos, size, value - 1)


static func frame_block(canvas: CanvasItem, pos: Vector2, size: int) -> void:
	_gem(canvas, pos, size, Palette.FRAME, Palette.FRAME.lightened(0.3), Palette.FRAME.darkened(0.4))


static func ghost(canvas: CanvasItem, pos: Vector2, size: int, kind: int) -> void:
	var r := Rect2(pos, Vector2(size, size))
	canvas.draw_rect(r, Color(Palette.BASE[kind], 0.12))
	canvas.draw_rect(r.grow(-0.5), Palette.BASE[kind], false, 1.0)


static func _gem(canvas: CanvasItem, pos: Vector2, size: int, base: Color, hi: Color, lo: Color) -> void:
	var s := float(size)
	canvas.draw_rect(Rect2(pos, Vector2(s, s)), Palette.OUTLINE)
	canvas.draw_rect(Rect2(pos + Vector2(1, 1), Vector2(s - 2, s - 2)), lo)
	canvas.draw_rect(Rect2(pos + Vector2(1, 1), Vector2(s - 3, s - 3)), hi)
	canvas.draw_rect(Rect2(pos + Vector2(2, 2), Vector2(s - 4, s - 4)), base)
	if size >= 16:
		canvas.draw_rect(Rect2(pos + Vector2(3, 3), Vector2(2, 2)), Color.WHITE)
		canvas.draw_rect(Rect2(pos + Vector2(5, 3), Vector2(1, 1)), Color.WHITE)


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
