class_name BoardView
extends Node2D
## Tabuleiro na tela (layout variante A): x 240-400, y 24-344, blocos de 16 px.
## Mostra 20 linhas mais uma faixa de 3 px da 21ª, o ghost e a moldura de cristal.

const ORIGIN := Vector2(240, 24)
const CELL := 16
const VISIBLE_ROWS := 20
const STRIP := 3

## Dissolução do Infinito: as linhas se desfazem em pixels, de cima para baixo, em ~60 ticks; os
## pixels sobem como estrelas até a constelação ∞ da Deriva.
const DISSOLVE_SECONDS := 1.0
const STAR_FLIGHT_SECONDS := 1.4
## Contorno roxo do T quando o giro vira T-spin: 6 frames.
const TSPIN_GLOW_FRAMES := 6.0
## Onda de luz da Quadra subindo pela moldura, e a moldura inteira acesa do perfect clear.
const WAVE_SECONDS := 0.5
const FRAME_LIT_SECONDS := 0.8
## Perigo: o pulso vermelho de cada batida dura um pouco menos que o intervalo entre elas.
const DANGER_PULSE_SECONDS := 0.8
const DANGER_FADE_SECONDS := 0.6
const DANGER_RED := Color("e43b44")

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
## Perigo ligado (a tela decide); o nível sobe e desce aos poucos.
var danger := false
var _danger_level := 0.0
var _danger_pulse := 0.0
var _tspin_glow := 0.0
var _wave := 0.0
var _frame_lit := 0.0
## Células do Tabuleiro dissolvido que já viraram estrela.
var _dissolve_sent := {}

## Quanto a Peça escurece no fim do lock delay, e quanto um bloco acende (com e sem flashes).
const LOCK_DIM := 0.3
const LIGHT_FLASH := 0.6
const LIGHT_TONE := 0.2


## Uma batida do Perigo (AudioDirector.heartbeat, ligado pela tela): a moldura pulsa em vermelho.
func on_heartbeat() -> void:
	_danger_pulse = DANGER_PULSE_SECONDS


func _process(delta: float) -> void:
	if _dissolved != null:
		_dissolve_time += delta
		_send_stars()
		if _dissolve_time >= DISSOLVE_SECONDS:
			_dissolved = null
	var frames := delta * 60.0
	_danger_level = move_toward(_danger_level, 1.0 if danger else 0.0, delta / DANGER_FADE_SECONDS)
	_danger_pulse = maxf(0.0, _danger_pulse - delta)
	_tspin_glow = maxf(0.0, _tspin_glow - frames)
	_wave = maxf(0.0, _wave - delta)
	_frame_lit = maxf(0.0, _frame_lit - delta)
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
			"celebrate":
				if e.type == "quad":
					_wave = WAVE_SECONDS
				else:
					_frame_lit = FRAME_LIT_SECONDS
					_burst()


func on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.BOARD_DISSOLVED:
			_dissolved = Board.from_bytes(e.data.cells)
			_dissolve_time = 0.0
			_dissolve_sent = {}
		elif e.type == SimEvent.ROTATED and TSpinHint.after_rotation(simulation, e.data.kick):
			_tspin_glow = TSPIN_GLOW_FRAMES


## Perfect clear: explosão de partículas pelo Tabuleiro inteiro.
func _burst() -> void:
	if fx == null:
		return
	var center := ORIGIN + Vector2(Board.WIDTH * CELL, VISIBLE_ROWS * CELL) / 2.0
	for i in 120:
		var angle := randf() * TAU
		var speed := randf_range(40.0, 160.0)
		var color: Color = Palette.BASE[i % Palette.BASE.size()]
		fx.spawn(center, Vector2.from_angle(angle) * speed, color, 2 if i % 3 == 0 else 1, randf_range(0.6, 1.1), 60.0)


## Cada linha se desfaz um pouco depois da de cima; cada bloco vira um pixel que sobe até uma
## estrela da constelação.
func _send_stars() -> void:
	var points := Regions.constellation_points()
	var progress := _dissolve_time / DISSOLVE_SECONDS
	for y in VISIBLE_ROWS:
		if progress < _row_start(y):
			continue
		for x in Board.WIDTH:
			var v := _dissolved.cell(x, y)
			var key := y * Board.WIDTH + x
			if v == 0 or _dissolve_sent.has(key):
				continue
			_dissolve_sent[key] = true
			if fx != null:
				var from := _cell_pos(x, y) + Vector2(CELL / 2.0, CELL / 2.0)
				var star: Vector2 = points[(x * 7 + y * 3) % points.size()]
				fx.spawn_to(from, star, Palette.light(FxLayer.row_kind(v)), STAR_FLIGHT_SECONDS)


## Quando a linha y começa a se desfazer, de 0 (a de cima) a 0,5 (a de baixo).
static func _row_start(y: int) -> float:
	return float(VISIBLE_ROWS - 1 - y) / VISIBLE_ROWS * 0.5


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
	if _tspin_glow > 0.0:
		_outline(piece.cells(), Palette.TSPIN_TEXT if not flashes else Palette.TSPIN_TEXT.lerp(Color.WHITE, 0.4))


## Contorno de 1 px em volta de um grupo de células (só as bordas que não encostam em outra célula).
func _outline(cells: Array[Vector2i], color: Color) -> void:
	for c in cells:
		if c.y >= VISIBLE_ROWS:
			continue
		var r := Rect2(_cell_pos(c.x, c.y), Vector2(CELL, CELL)).grow(1)
		if not cells.has(c + Vector2i(0, 1)):
			draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), color)
		if not cells.has(c + Vector2i(0, -1)):
			draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), color)
		if not cells.has(c + Vector2i(-1, 0)):
			draw_rect(Rect2(r.position, Vector2(1, r.size.y)), color)
		if not cells.has(c + Vector2i(1, 0)):
			draw_rect(Rect2(r.end.x - 1, r.position.y, 1, r.size.y), color)


## Um bloco acende no tom claro (com flashes desligados, só 1 tom).
func _light(pos: Vector2, color: Color) -> void:
	draw_rect(Rect2(pos, Vector2(CELL, CELL)), Color(color, LIGHT_FLASH if flashes else LIGHT_TONE))


## Os blocos que ainda não viraram estrela continuam no lugar.
func _draw_dissolving() -> void:
	for y in VISIBLE_ROWS:
		for x in Board.WIDTH:
			var v := _dissolved.cell(x, y)
			if v != 0 and not _dissolve_sent.has(y * Board.WIDTH + x):
				BlockPainter.cell(self, _cell_pos(x, y), CELL, v)


func _strip(x: int, value: int) -> void:
	var color := Palette.GARBAGE if value == Board.GARBAGE else Palette.BASE[value - 1]
	draw_rect(Rect2(ORIGIN + Vector2(x * CELL, -STRIP), Vector2(CELL, STRIP)), color)


## Moldura de cristal: laterais e fundo de 16 px em volta das 20 linhas visíveis.
func _draw_frame() -> void:
	var b := Frames.BOARD_BORDER
	draw_style_box(Frames.board(), Rect2(ORIGIN.x - b, ORIGIN.y, Board.WIDTH * CELL + 2 * b, VISIBLE_ROWS * CELL + b))
	_draw_frame_light()
	_draw_danger_top()


## As três faixas da moldura (esquerda, direita, fundo).
func _frame_strips() -> Array[Rect2]:
	var b := Frames.BOARD_BORDER
	var w := Board.WIDTH * CELL
	var h := VISIBLE_ROWS * CELL
	return [Rect2(ORIGIN.x - b, ORIGIN.y, b, h + b), Rect2(ORIGIN.x + w, ORIGIN.y, b, h + b), Rect2(ORIGIN.x, ORIGIN.y + h, w, b)]


## Luz sobre os cristais da moldura: onda da Quadra (de baixo para cima), moldura inteira do
## perfect clear e o vermelho do Perigo. Sem flashes, só 1 tom e o Perigo fica fixo.
func _draw_frame_light() -> void:
	var tone := 0.45 if flashes else 0.15
	if _frame_lit > 0.0:
		for r in _frame_strips():
			draw_rect(r, Color(Palette.QUAD_TEXT, tone * _frame_lit / FRAME_LIT_SECONDS))
	if _wave > 0.0:
		var h := VISIBLE_ROWS * CELL + Frames.BOARD_BORDER
		var t := 1.0 - _wave / WAVE_SECONDS
		var band_y := ORIGIN.y + h - t * (h + 48.0)
		for r in _frame_strips():
			var band := r.intersection(Rect2(r.position.x, band_y, r.size.x, 48.0))
			if band.has_area():
				draw_rect(band, Color(Palette.QUAD_TEXT, tone))
	if _danger_level > 0.0:
		var pulse := 1.0 if not flashes else 0.35 + 0.65 * _danger_pulse / DANGER_PULSE_SECONDS
		for r in _frame_strips():
			draw_rect(r, Color(DANGER_RED, 0.45 * pulse * _danger_level))


## Perigo: gradiente vermelho sutil nas 4 linhas de cima.
func _draw_danger_top() -> void:
	if _danger_level <= 0.0:
		return
	var rows := Danger.MARGIN
	for i in rows * 4:
		var a := 0.18 * _danger_level * (1.0 - float(i) / (rows * 4))
		draw_rect(Rect2(ORIGIN.x, ORIGIN.y + i * CELL / 4.0, Board.WIDTH * CELL, CELL / 4.0), Color(DANGER_RED, a))
