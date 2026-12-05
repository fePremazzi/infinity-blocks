class_name BoardView
extends Node2D
## Tabuleiro na tela (layout variante A): x 240-400, y 24-344, blocos de 16 px.
## Mostra 20 linhas mais uma faixa de 3 px da 21ª, o ghost e a moldura de cristal.

const ORIGIN := Vector2(240, 24)
const CELL := 16
const VISIBLE_ROWS := 20
const STRIP := 3

var simulation: Simulation


func _process(_delta: float) -> void:
	queue_redraw()


func _cell_pos(x: int, y: int) -> Vector2:
	return ORIGIN + Vector2(x * CELL, (VISIBLE_ROWS - 1 - y) * CELL)


func _draw() -> void:
	var size := Vector2(Board.WIDTH * CELL, VISIBLE_ROWS * CELL)
	draw_rect(Rect2(ORIGIN, size), Palette.BOARD_PANEL)
	for x in range(1, Board.WIDTH):
		draw_line(ORIGIN + Vector2(x * CELL, 0), ORIGIN + Vector2(x * CELL, size.y), Palette.GRID)
	for y in range(1, VISIBLE_ROWS):
		draw_line(ORIGIN + Vector2(0, y * CELL), ORIGIN + Vector2(size.x, y * CELL), Palette.GRID)
	_draw_frame()
	if simulation == null:
		return
	var board := simulation.board()
	for y in VISIBLE_ROWS:
		for x in Board.WIDTH:
			var v := board.cell(x, y)
			if v != 0:
				BlockPainter.block(self, _cell_pos(x, y), CELL, v - 1)
	for x in Board.WIDTH:
		var v := board.cell(x, VISIBLE_ROWS)
		if v != 0:
			_strip(x, v - 1)
	var piece := simulation.active_piece()
	if piece == null:
		return
	var ghost := piece
	while board.fits(ghost.moved(0, -1)):
		ghost = ghost.moved(0, -1)
	for c in ghost.cells():
		if c.y < VISIBLE_ROWS:
			BlockPainter.ghost(self, _cell_pos(c.x, c.y), CELL, piece.kind)
	for c in piece.cells():
		if c.y < VISIBLE_ROWS:
			BlockPainter.block(self, _cell_pos(c.x, c.y), CELL, piece.kind)
		elif c.y == VISIBLE_ROWS:
			_strip(c.x, piece.kind)


func _strip(x: int, kind: int) -> void:
	draw_rect(Rect2(ORIGIN + Vector2(x * CELL, -STRIP), Vector2(CELL, STRIP)), Palette.BASE[kind])


func _draw_frame() -> void:
	for i in VISIBLE_ROWS + 1:
		BlockPainter.frame_block(self, Vector2(ORIGIN.x - CELL, ORIGIN.y + i * CELL), CELL)
		BlockPainter.frame_block(self, Vector2(ORIGIN.x + Board.WIDTH * CELL, ORIGIN.y + i * CELL), CELL)
	for x in Board.WIDTH:
		BlockPainter.frame_block(self, Vector2(ORIGIN.x + x * CELL, ORIGIN.y + VISIBLE_ROWS * CELL), CELL)
