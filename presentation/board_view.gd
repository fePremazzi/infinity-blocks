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
## Cor do vidro atrás das Peças.
var glass := Palette.BOARD_GLASS
## Opções › Acessibilidade › Flashes: desligado, os acendimentos mudam no máximo 1 tom.
var flashes := true
## Onde saem os estilhaços da limpeza.
var fx: FxLayer
var _dissolved: Board = null
var _dissolve_time := 0.0
## Limpeza em andamento: {before: Board, rows, cells, big, tspin, frame: float, shattered: bool}.
var _clear := {}
## Brilho da Peça que travou: {cells, piece, frame: float}.
var _flash := {}

## Quanto a Peça escurece no fim do lock delay, e quanto um bloco acende (com e sem flashes).
const LOCK_DIM := 0.3
const LIGHT_FLASH := 0.6
const LIGHT_TONE := 0.2


func _process(delta: float) -> void:
	if _dissolved != null:
		_dissolve_time += delta
		if _dissolve_time >= DISSOLVE_SECONDS:
			_dissolved = null
	var frames := delta * 60.0
	if not _clear.is_empty():
		_clear.frame += frames
		if not _clear.shattered and _clear.frame >= ClearAnimation.LIGHT_END:
			_clear.shattered = true
			if fx != null:
				fx.shatter(_clear.rows, _clear.cells, _clear.big, _clear.tspin)
		if _clear.frame >= ClearAnimation.TICKS:
			_clear = {}
	if not _flash.is_empty():
		_flash.frame += frames
		if _flash.frame >= JuiceMap.LOCK_FLASH_FRAMES:
			_flash = {}
	queue_redraw()


## Efeitos do JuiceMap que acontecem no Tabuleiro.
func apply(effects: Array[Dictionary]) -> void:
	for e in effects:
		match e.kind:
			"shards":
				_clear = {"before": ClearAnimation.board_before(simulation.board(), e.rows, e.cells),
					"rows": e.rows, "cells": e.cells, "big": e.big, "tspin": e.tspin, "frame": 0.0, "shattered": false}
			"lock_flash":
				_flash = {"cells": e.cells, "piece": e.piece, "frame": 0.0}


func on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.BOARD_DISSOLVED:
			_dissolved = Board.from_bytes(e.data.cells)
			_dissolve_time = 0.0


func _cell_pos(x: int, y: int) -> Vector2:
	return ORIGIN + Vector2(x * CELL, (VISIBLE_ROWS - 1 - y) * CELL)


func _draw() -> void:
	var size := Vector2(Board.WIDTH * CELL, VISIBLE_ROWS * CELL)
	draw_rect(Rect2(ORIGIN, size), glass)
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
	var clearing := not _clear.is_empty()
	var frame: float = _clear.get("frame", 0.0)
	var showing_rows: bool = clearing and frame < ClearAnimation.SHATTER_END
	if showing_rows:
		board = _clear.before
	var lowest_cleared: int = _clear.rows.min() if clearing else -1
	# Quique de 1 px: as linhas de cima acabaram de descer.
	var bounce: bool = clearing and not showing_rows and frame < ClearAnimation.SHATTER_END + 2
	for y in VISIBLE_ROWS:
		var cleared_row: bool = showing_rows and _clear.rows.has(y)
		if cleared_row and frame >= ClearAnimation.LIGHT_END:
			continue
		for x in Board.WIDTH:
			var v := board.cell(x, y)
			if v == 0:
				continue
			var pos := _cell_pos(x, y)
			if bounce and y >= lowest_cleared:
				pos.y += 1
			BlockPainter.cell(self, pos, CELL, v)
			if cleared_row:
				_light(pos, Palette.light(FxLayer.row_kind(v)))
	if not _flash.is_empty():
		for c: Vector2i in _flash.cells:
			if c.y < VISIBLE_ROWS and not (showing_rows and frame >= ClearAnimation.LIGHT_END and _clear.rows.has(c.y)):
				_light(_cell_pos(c.x, c.y), Palette.light(_flash.piece))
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
	# A Peça escurece até 1 tom enquanto o lock delay corre.
	var dim := LOCK_DIM * clampf(simulation.lock_progress(), 0.0, 1.0)
	for c in piece.cells():
		if c.y < VISIBLE_ROWS:
			BlockPainter.block(self, _cell_pos(c.x, c.y), CELL, piece.kind)
			if dim > 0.0:
				draw_rect(Rect2(_cell_pos(c.x, c.y), Vector2(CELL, CELL)), Color(0, 0, 0, dim))
		elif c.y == VISIBLE_ROWS:
			_strip(c.x, piece.kind + 1)


## Um bloco acende no tom claro (com flashes desligados, só 1 tom).
func _light(pos: Vector2, color: Color) -> void:
	draw_rect(Rect2(pos, Vector2(CELL, CELL)), Color(color, LIGHT_FLASH if flashes else LIGHT_TONE))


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


## Moldura de cristal: laterais e fundo de 16 px em volta das 20 linhas visíveis.
func _draw_frame() -> void:
	var b := Frames.BOARD_BORDER
	draw_style_box(Frames.board(), Rect2(ORIGIN.x - b, ORIGIN.y, Board.WIDTH * CELL + 2 * b, VISIBLE_ROWS * CELL + b))
