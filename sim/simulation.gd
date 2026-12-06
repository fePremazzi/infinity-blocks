class_name Simulation
extends RefCounted
## A Partida de um jogador: avança 1 tick por step() a partir do estado dos Comandos.
## Só usa inteiros e só referencia res://sim/.

const PREVIEW_SIZE := 6
const SPAWN_ROW := 20
const ONE_ROW := 65536

var _rules: Rules
var _config: MatchConfig
var _bag: PieceBag
## Fluxo de Lixo: separado do das Peças, então Lixo nunca muda a fila.
var _garbage_prng: Prng
## Ataques pendentes, do mais antigo ao mais novo: (linhas, coluna do buraco).
var _pending: Array[Vector2i] = []
var _queue: Array[int] = []
var _board := Board.new()
var _active: ActivePiece = null
var _level: int
## Fração de linha acumulada pela gravidade, em 1/65536.
var _fall := 0
var _score := 0
## Comandos do tick anterior, para detectar o momento de apertar.
var _prev_mask := 0
## Ticks que faltam para a próxima Peça nascer (0 = nasce no próximo step).
var _spawn_wait := 0
## Direção do deslocamento lateral (-1, 0, 1) e ticks segurando desde o aperto.
## O DAS continua carregando durante o ARE.
var _shift_dir := 0
var _shift_ticks := 0
## Para o T-spin: a última ação bem-sucedida foi uma rotação, e com qual kick.
var _last_was_rotation := false
var _last_kick := -1
## Lock delay: ticks no chão, resets que restam, se já encostou desde a última recarga,
## e a linha mais baixa alcançada pela Peça (recarrega os resets ao superá-la).
var _lock_ticks := 0
var _resets_left := 0
var _touched := false
var _lowest_row := 0
## Hold: tipo guardado (-1 vazio) e se pode usar de novo (volta ao travar).
var _hold := -1
var _hold_available := true
var _lines := 0
var _b2b := false
var _combo := Scoring.NO_COMBO
var _topped_out := false
var _finished := false
var _tick := 0
## Peças travadas na Partida.
var _pieces := 0
## Duração da contagem 3-2-1 em ticks (0 = sem contagem).
var _countdown_len := 0


func _init(seed_value: int, rules: Rules, config: MatchConfig) -> void:
	_rules = rules
	_config = config
	_level = Modes.level_for(config, rules, 0)
	if config.countdown and config.mode != MatchConfig.Mode.INFINITE:
		_countdown_len = rules.countdown_ticks
	var streams := RngStreams.from_seed(seed_value)
	_bag = PieceBag.new(streams.pieces)
	_garbage_prng = streams.garbage
	_fill_queue()


func step(held_mask: int) -> Array[SimEvent]:
	var events: Array[SimEvent] = []
	var pressed := held_mask & ~_prev_mask
	_prev_mask = held_mask
	if _topped_out or _finished:
		return events
	_tick += 1
	var fresh_shift := _update_shift(held_mask, pressed)
	if _tick <= _countdown_len:
		var step_len := _countdown_len / 3
		if (_tick - 1) % step_len == 0:
			events.append(SimEvent.new(SimEvent.COUNTDOWN, {"n": 3 - (_tick - 1) / step_len}))
		return events
	if _countdown_len > 0 and _tick == _countdown_len + 1:
		events.append(SimEvent.new(SimEvent.COUNTDOWN, {"n": 0}))
	_play(held_mask, pressed, fresh_shift, events)
	if not _finished and not _topped_out:
		_check_finished(events)
	return events


func _play(held_mask: int, pressed: int, fresh_shift: bool, events: Array[SimEvent]) -> void:
	if _active == null:
		if _spawn_wait > 0:
			_spawn_wait -= 1
		if _spawn_wait == 0:
			_spawn(_queue.pop_front(), events)
			_fill_queue()
		return
	if pressed & Commands.HOLD:
		if not _hold_available:
			events.append(SimEvent.new(SimEvent.HOLD_DENIED))
		else:
			_do_hold(events)
			if _topped_out:
				return
	if pressed & Commands.HARD:
		_hard_drop(events)
		return
	if pressed & Commands.CW:
		_rotate(Srs.CW, events)
	if pressed & Commands.CCW:
		_rotate(Srs.CCW, events)
	_apply_shift(fresh_shift, events)
	_apply_gravity(held_mask & Commands.SOFT != 0)
	_update_lock(events)


## Termina a Partida se a regra do modo mandar. Devolve true se terminou.
func _check_finished(events: Array[SimEvent]) -> bool:
	if not Modes.is_finished(_config, _rules, _lines, game_ticks()):
		return false
	_finished = true
	_active = null
	events.append(SimEvent.new(SimEvent.MODE_FINISHED, {"won": true}))
	return true


## Recebe um ataque de Lixo. Ele espera na fila até uma Peça travar sem limpar linha.
func receive_garbage(lines: int) -> void:
	if lines <= 0:
		return
	_pending.append(Vector2i(lines, _garbage_prng.next_below(Board.WIDTH)))


func pending_garbage() -> int:
	var total := 0
	for attack in _pending:
		total += attack.x
	return total


func hold_piece() -> int:
	return _hold


func lines() -> int:
	return _lines


func level() -> int:
	return _level


func is_topped_out() -> bool:
	return _topped_out


## A Partida terminou pela regra do modo (por exemplo, vitória na Maratona).
func is_finished() -> bool:
	return _finished


## Ticks jogados desde o início (o primeiro step é o tick 1).
func tick() -> int:
	return _tick


## Ticks de jogo desde o GO (0 durante a contagem). É o tempo do Sprint e do Ultra.
func game_ticks() -> int:
	return maxi(0, _tick - _countdown_len)


func rules_version() -> int:
	return _rules.rules_version


func config() -> MatchConfig:
	return _config


func pieces() -> int:
	return _pieces


func score() -> int:
	return _score


func board() -> Board:
	return _board


## Quanto do lock delay já correu (0 a 1) com a Peça apoiada; a Apresentação escurece a Peça.
func lock_progress() -> float:
	return float(_lock_ticks) / _rules.lock_delay


func active_piece() -> ActivePiece:
	return _active


func next_pieces(count: int) -> Array[int]:
	return _queue.slice(0, count)


func _apply_gravity(soft: bool) -> void:
	var g: int = _rules.gravity[mini(_level, _rules.gravity.size()) - 1]
	if soft:
		g = Board.HEIGHT * ONE_ROW if _config.soft_drop_factor == 0 else g * _config.soft_drop_factor
	_fall += g
	while _fall >= ONE_ROW:
		var below := _active.moved(0, -1)
		if not _board.fits(below):
			_fall = 0
			return
		_active = below
		_last_was_rotation = false
		_check_lowest()
		_fall -= ONE_ROW
		if soft:
			_score += 1


func _rotate(direction: int, events: Array[SimEvent]) -> void:
	var result := Srs.try_rotate(_board, _active, direction, _rules)
	if result.kick_index < 0:
		return
	_active = result.piece
	_consume_reset()
	_last_was_rotation = true
	_last_kick = result.kick_index
	events.append(SimEvent.new(SimEvent.ROTATED, {"kick": result.kick_index}))


## Atualiza a direção e o contador do DAS. Devolve true quando a direção acabou de ser apertada.
func _update_shift(held: int, pressed: int) -> bool:
	if pressed & Commands.RIGHT:
		_shift_dir = 1
	elif pressed & Commands.LEFT:
		_shift_dir = -1
	else:
		var key := Commands.RIGHT if _shift_dir == 1 else Commands.LEFT
		if _shift_dir == 0 or held & key:
			if _shift_dir != 0:
				_shift_ticks += 1
			return false
		# Soltou a direção atual: se a outra continua segurada, ela assume como um aperto novo.
		if held & Commands.LEFT:
			_shift_dir = -1
		elif held & Commands.RIGHT:
			_shift_dir = 1
		else:
			_shift_dir = 0
			return false
	_shift_ticks = 0
	return true


func _apply_shift(fresh: bool, events: Array[SimEvent]) -> void:
	if _shift_dir == 0:
		return
	var moved := 0
	if fresh:
		moved = _try_move(_shift_dir)
	elif _shift_ticks < _config.das:
		return
	elif _config.arr == 0:
		while _try_move(_shift_dir):
			moved += 1
	elif (_shift_ticks - _config.das) % _config.arr == 0:
		moved = _try_move(_shift_dir)
	if moved > 0:
		events.append(SimEvent.new(SimEvent.MOVED, {"dx": _shift_dir * moved}))


## Devolve 1 se moveu e 0 se bateu.
func _try_move(dx: int) -> int:
	var moved := _active.moved(dx, 0)
	if not _board.fits(moved):
		return 0
	_active = moved
	_consume_reset()
	_last_was_rotation = false
	return 1


func _bottom_row(piece: ActivePiece) -> int:
	var low := Board.HEIGHT
	for c in piece.cells():
		low = mini(low, c.y)
	return low


func _check_lowest() -> void:
	var row := _bottom_row(_active)
	if row < _lowest_row:
		_lowest_row = row
		_resets_left = _rules.lock_resets
		_lock_ticks = 0
		_touched = false


## Um movimento ou rotação depois de encostar reinicia o lock delay, enquanto houver resets.
func _consume_reset() -> void:
	if _touched and _resets_left > 0:
		_resets_left -= 1
		_lock_ticks = 0


func _update_lock(events: Array[SimEvent]) -> void:
	if _board.fits(_active.moved(0, -1)):
		return
	_touched = true
	_lock_ticks += 1
	if _resets_left == 0 or _lock_ticks >= _rules.lock_delay:
		_lock(events)


func _do_hold(events: Array[SimEvent]) -> void:
	var current := _active.kind
	_hold_available = false
	events.append(SimEvent.new(SimEvent.HELD, {"kind": current}))
	if _hold < 0:
		_hold = current
		_spawn(_queue.pop_front(), events)
		_fill_queue()
	else:
		var out := _hold
		_hold = current
		_spawn(out, events)


func _hard_drop(events: Array[SimEvent]) -> void:
	var rows := 0
	while _board.fits(_active.moved(0, -1)):
		_active = _active.moved(0, -1)
		rows += 1
	_score += 2 * rows
	if rows > 0:
		# Cair depois de girar desfaz o T-spin: a última ação passa a ser a queda.
		_last_was_rotation = false
	events.append(SimEvent.new(SimEvent.HARD_DROPPED, {"rows": rows}))
	_lock(events)


func _lock(events: Array[SimEvent]) -> void:
	var piece := _active
	var tspin := TSpin.detect(_board, piece, _last_was_rotation, _last_kick)
	_board.place(piece)
	_active = null
	_pieces += 1
	_hold_available = true
	events.append(SimEvent.new(SimEvent.LOCKED, {"kind": piece.kind, "cells": piece.cells()}))
	if _bottom_row(piece) >= SPAWN_ROW:
		_top_out(events, "lock_out")
		return
	var rows := _board.full_rows()
	var row_cells: Array = rows.map(func(y: int) -> Array[int]: return _board.row_cells(y))
	var cleared := _board.clear_full_rows()
	var pc := cleared > 0 and _board.is_empty()
	var award := Scoring.award(_rules, cleared, tspin, pc, _level, _b2b, _combo)
	var b2b_applied := cleared > 0 and award.b2b and _b2b
	_score += award.points
	_b2b = award.b2b
	_combo = award.combo
	_spawn_wait = _rules.are
	var sent := Garbage.lines_sent(_rules, cleared, tspin, b2b_applied, _combo, pc)
	var canceled := _cancel_garbage(sent)
	if cleared > 0 or tspin != TSpin.NONE:
		events.append(SimEvent.new(SimEvent.LINES_CLEARED, {
			"lines": cleared, "tspin": tspin, "b2b": b2b_applied,
			"combo": _combo, "perfect_clear": pc, "points": award.points,
			"sent": sent - canceled, "canceled": canceled,
			# Só para a Apresentação (estilhaços): quais linhas saíram e o que havia nelas.
			"rows": rows, "cells": row_cells,
		}))
	if cleared == 0 and not _pending.is_empty():
		if not _insert_garbage(events):
			_top_out(events, "garbage_out")
			return
	if cleared > 0:
		_spawn_wait += _rules.line_clear_delay
		_lines += cleared
		if _check_finished(events):
			return
		var new_level := Modes.level_for(_config, _rules, _lines)
		if new_level > _level:
			_level = new_level
			events.append(SimEvent.new(SimEvent.LEVEL_UP, {"level": _level}))


func _top_out(events: Array[SimEvent], reason: String) -> void:
	if _config.mode == MatchConfig.Mode.INFINITE:
		_dissolve(events, reason)
		return
	_topped_out = true
	_active = null
	events.append(SimEvent.new(SimEvent.TOP_OUT, {"reason": reason}))


## Gasta as linhas mandadas no Lixo pendente, do ataque mais antigo. Devolve quanto cancelou.
func _cancel_garbage(sent: int) -> int:
	var canceled := 0
	while sent > 0 and not _pending.is_empty():
		var take := mini(sent, _pending[0].x)
		sent -= take
		canceled += take
		_pending[0].x -= take
		if _pending[0].x == 0:
			_pending.pop_front()
	return canceled


## Todo o Lixo pendente sobe por baixo. Devolve false se empurrou blocos para fora do topo.
func _insert_garbage(events: Array[SimEvent]) -> bool:
	var fits := true
	var total := 0
	for attack in _pending:
		fits = _board.insert_garbage(attack.x, attack.y) and fits
		total += attack.x
	_pending.clear()
	events.append(SimEvent.new(SimEvent.GARBAGE_INSERTED, {"lines": total}))
	return fits


## Infinito: o Tabuleiro se dissolve inteiro e a Partida segue depois da espera.
## As linhas dissolvidas não contam.
func _dissolve(events: Array[SimEvent], reason: String) -> void:
	var cells := _board.to_bytes()
	_board = Board.new()
	_active = null
	_spawn_wait = _rules.dissolve_ticks
	_combo = Scoring.NO_COMBO
	events.append(SimEvent.new(SimEvent.BOARD_DISSOLVED, {"reason": reason, "cells": cells}))


func _fill_queue() -> void:
	while _queue.size() < PREVIEW_SIZE:
		_queue.append(_bag.next_piece())


func _spawn(kind: int, events: Array[SimEvent]) -> void:
	var lowest := 99
	for c: Vector2i in Piece.SHAPES[kind]:
		lowest = mini(lowest, c.y)
	var x := 4 if kind == Piece.Kind.O else 3
	var piece := ActivePiece.new(kind, 0, x, SPAWN_ROW - lowest)
	if not _board.fits(piece):
		if _config.mode == MatchConfig.Mode.INFINITE:
			# A Peça que não coube nasce depois da dissolução.
			_queue.push_front(kind)
		_top_out(events, "block_out")
		return
	var below := piece.moved(0, -1)
	if _board.fits(below):
		piece = below
	_active = piece
	_fall = 0
	_lock_ticks = 0
	_resets_left = _rules.lock_resets
	_touched = false
	_lowest_row = _bottom_row(piece)
	_last_was_rotation = false
	_last_kick = -1
	events.append(SimEvent.new(SimEvent.PIECE_SPAWNED, {"kind": kind}))


## Campos inteiros do estado, na ordem em que entram no state_hash.
const _INT_FIELDS := [
	"tick", "countdown_len", "level", "fall", "score", "prev_mask", "spawn_wait",
	"shift_dir", "shift_ticks", "last_was_rotation", "last_kick", "lock_ticks", "resets_left",
	"touched", "lowest_row", "hold", "hold_available", "lines", "b2b", "combo",
	"topped_out", "finished", "pieces",
]


## Todo o estado da Partida em tipos simples (int, bool, Array, PackedByteArray).
## Simulation.restore(snapshot(), rules) continua a Partida exatamente do mesmo ponto.
func snapshot() -> Dictionary:
	return {
		"config": {
			"mode": _config.mode, "start_level": _config.start_level, "das": _config.das,
			"arr": _config.arr, "soft_drop_factor": _config.soft_drop_factor,
			"countdown": _config.countdown,
		},
		"bag": _bag.state(),
		"garbage_prng": _garbage_prng.state(),
		"pending": _flat_pending(),
		"queue": _queue.duplicate(),
		"board": _board.to_bytes(),
		"active": [] if _active == null else [_active.kind, _active.rotation, _active.x, _active.y],
		"tick": _tick, "countdown_len": _countdown_len, "level": _level, "fall": _fall,
		"score": _score, "prev_mask": _prev_mask, "spawn_wait": _spawn_wait,
		"shift_dir": _shift_dir, "shift_ticks": _shift_ticks,
		"last_was_rotation": _last_was_rotation, "last_kick": _last_kick,
		"lock_ticks": _lock_ticks, "resets_left": _resets_left, "touched": _touched,
		"lowest_row": _lowest_row, "hold": _hold, "hold_available": _hold_available,
		"lines": _lines, "b2b": _b2b, "combo": _combo, "topped_out": _topped_out,
		"finished": _finished, "pieces": _pieces,
	}


static func restore(snap: Dictionary, rules: Rules) -> Simulation:
	var c: Dictionary = snap.config
	var config := MatchConfig.new()
	config.mode = c.mode as MatchConfig.Mode
	config.start_level = c.start_level
	config.das = c.das
	config.arr = c.arr
	config.soft_drop_factor = c.soft_drop_factor
	config.countdown = c.countdown
	var sim := Simulation.new(0, rules, config)
	sim._bag = PieceBag.from_state(snap.bag)
	var g: Array = snap.garbage_prng
	sim._garbage_prng = Prng.from_state(g[0], g[1], g[2], g[3])
	var pending: Array = snap.pending
	for i in range(0, pending.size(), 2):
		sim._pending.append(Vector2i(pending[i], pending[i + 1]))
	sim._queue.assign(snap.queue)
	sim._board = Board.from_bytes(snap.board)
	var a: Array = snap.active
	sim._active = null if a.is_empty() else ActivePiece.new(a[0], a[1], a[2], a[3])
	sim._tick = snap.tick
	sim._countdown_len = snap.countdown_len
	sim._level = snap.level
	sim._fall = snap.fall
	sim._score = snap.score
	sim._prev_mask = snap.prev_mask
	sim._spawn_wait = snap.spawn_wait
	sim._shift_dir = snap.shift_dir
	sim._shift_ticks = snap.shift_ticks
	sim._last_was_rotation = snap.last_was_rotation
	sim._last_kick = snap.last_kick
	sim._lock_ticks = snap.lock_ticks
	sim._resets_left = snap.resets_left
	sim._touched = snap.touched
	sim._lowest_row = snap.lowest_row
	sim._hold = snap.hold
	sim._hold_available = snap.hold_available
	sim._lines = snap.lines
	sim._b2b = snap.b2b
	sim._combo = snap.combo
	sim._topped_out = snap.topped_out
	sim._finished = snap.finished
	sim._pieces = snap.pieces
	return sim


## FNV-1a 32 do estado codificado byte a byte: inteiros em 64 bits little-endian, na ordem fixa.
func state_hash() -> int:
	var snap := snapshot()
	var out := StreamPeerBuffer.new()
	var c: Dictionary = snap.config
	for key in ["mode", "start_level", "das", "arr", "soft_drop_factor", "countdown"]:
		out.put_64(int(c[key]))
	var bag: Dictionary = snap.bag
	for v: int in bag.prng:
		out.put_64(v)
	_put_list(out, bag.queue)
	_put_list(out, snap.garbage_prng)
	_put_list(out, snap.pending)
	_put_list(out, snap.queue)
	out.put_data(snap.board)
	_put_list(out, snap.active)
	for key: String in _INT_FIELDS:
		out.put_64(int(snap[key]))
	return Fnv.hash32(out.data_array)


## Ataques pendentes como [linhas, buraco, linhas, buraco, ...].
func _flat_pending() -> Array[int]:
	var out: Array[int] = []
	for attack in _pending:
		out.append_array([attack.x, attack.y])
	return out


static func _put_list(out: StreamPeerBuffer, values: Array) -> void:
	out.put_64(values.size())
	for v: int in values:
		out.put_64(v)
