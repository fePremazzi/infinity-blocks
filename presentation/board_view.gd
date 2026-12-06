class_name BoardView
extends Node2D
## Tabuleiro na tela (layout variante A): x 240-400, y 24-344, blocos de 16 px.
## Mostra 20 linhas mais uma faixa de 3 px da 21ª, o ghost e a moldura de cristal.

const ORIGIN := Vector2(240, 24)
const CELL := 16
const VISIBLE_ROWS := 20
const STRIP := 3

## Dissolução do Infinito: o Tabuleiro de antes some de cima para baixo em DISSOLVE_SECONDS.
const DISSOLVE_SECONDS := 1.0

var simulation: Simulation
## Pausa fora do Infinito: só a moldura e o fundo, sem as Peças.
var concealed := false
## Peça fantasma (Opções › Geral).
var show_ghost := true
var _dissolved: Board = null
var _dissolve_time := 0.0


func _process(delta: float) -> void:
	if _dissolved != null:
		_dissolve_time += delta
		if _dissolve_time >= DISSOLVE_SECONDS:
			_dissolved = null
	queue_redraw()


func on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.BOARD_DISSOLVED:
			_dissolved = Board.from_bytes(e.data.cells)
			_dissolve_time = 0.0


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
	if simulation == null or concealed:
		return
	if _dissolved != null:
		_draw_dissolving()
	var board := simulation.board()
	for y in VISIBLE_ROWS:
		for x in Board.WIDTH:
			var v := board.cell(x, y)
			if v != 0:
				BlockPainter.cell(self, _cell_pos(x, y), CELL, v)
	for x in Board.WIDTH:
		var v := board.cell(x, VISIBLE_ROWS)
		if v != 0:
			_strip(x, v)
	var piece := simulation.active_piece()
	if piece == null:
		return
	if show_ghost:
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
			_strip(c.x, piece.kind + 1)


## Cada linha começa a sumir um pouco depois da de cima; some cobrindo o bloco com o fundo.
func _draw_dissolving() -> void:
	var progress := _dissolve_time / DISSOLVE_SECONDS
	for y in VISIBLE_ROWS:
		var start := float(VISIBLE_ROWS - 1 - y) / VISIBLE_ROWS * 0.5
		var fade := clampf((progress - start) / 0.5, 0.0, 1.0)
		for x in Board.WIDTH:
			var v := _dissolved.cell(x, y)
			if v != 0:
				var pos := _cell_pos(x, y)
				BlockPainter.cell(self, pos, CELL, v)
				draw_rect(Rect2(pos, Vector2(CELL, CELL)), Color(Palette.BOARD_PANEL, fade))


func _strip(x: int, value: int) -> void:
	var color := Palette.GARBAGE if value == Board.GARBAGE else Palette.BASE[value - 1]
	draw_rect(Rect2(ORIGIN + Vector2(x * CELL, -STRIP), Vector2(CELL, STRIP)), color)


func _draw_frame() -> void:
	for i in VISIBLE_ROWS + 1:
		BlockPainter.frame_block(self, Vector2(ORIGIN.x - CELL, ORIGIN.y + i * CELL), CELL)
		BlockPainter.frame_block(self, Vector2(ORIGIN.x + Board.WIDTH * CELL, ORIGIN.y + i * CELL), CELL)
	for x in Board.WIDTH:
		BlockPainter.frame_block(self, Vector2(ORIGIN.x + x * CELL, ORIGIN.y + VISIBLE_ROWS * CELL), CELL)
