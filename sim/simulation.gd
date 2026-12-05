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


func _init(seed_value: int, rules: Rules, config: MatchConfig) -> void:
	_rules = rules
	_config = config
	_level = config.start_level
	_bag = PieceBag.new(RngStreams.from_seed(seed_value).pieces)
	_fill_queue()


func step(held_mask: int) -> Array[SimEvent]:
	var events: Array[SimEvent] = []
	var pressed := held_mask & ~_prev_mask
	_prev_mask = held_mask
	if _topped_out or _finished:
		return events
	_tick += 1
	var fresh_shift := _update_shift(held_mask, pressed)
	if _active == null:
		if _spawn_wait > 0:
			_spawn_wait -= 1
		if _spawn_wait == 0:
			_spawn(_queue.pop_front(), events)
			_fill_queue()
		return events
	if pressed & Commands.HOLD and _hold_available:
		_do_hold(events)
		if _topped_out:
			return events
	if pressed & Commands.HARD:
		_hard_drop(events)
		return events
	if pressed & Commands.CW:
		_rotate(Srs.CW, events)
	if pressed & Commands.CCW:
		_rotate(Srs.CCW, events)
	_apply_shift(fresh_shift, events)
	_apply_gravity(held_mask & Commands.SOFT != 0)
	_update_lock(events)
	return events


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


func score() -> int:
	return _score


func board() -> Board:
	return _board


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
	_hold_available = true
	events.append(SimEvent.new(SimEvent.LOCKED, {"kind": piece.kind}))
	if _bottom_row(piece) >= SPAWN_ROW:
		_top_out(events, "lock_out")
		return
	var cleared := _board.clear_full_rows()
	var pc := cleared > 0 and _board.is_empty()
	var award := Scoring.award(_rules, cleared, tspin, pc, _level, _b2b, _combo)
	var b2b_applied := cleared > 0 and award.b2b and _b2b
	_score += award.points
	_b2b = award.b2b
	_combo = award.combo
	_spawn_wait = _rules.are
	if cleared > 0 or tspin != TSpin.NONE:
		events.append(SimEvent.new(SimEvent.LINES_CLEARED, {
			"lines": cleared, "tspin": tspin, "b2b": b2b_applied,
			"combo": _combo, "perfect_clear": pc, "points": award.points,
		}))
	if cleared > 0:
		_spawn_wait += _rules.line_clear_delay
		_lines += cleared
		if Modes.is_finished(_config, _rules, _lines):
			_finished = true
			events.append(SimEvent.new(SimEvent.MODE_FINISHED, {"won": true}))
			return
		var new_level := _config.start_level + _lines / _rules.lines_per_level
		if new_level > _level:
			_level = new_level
			events.append(SimEvent.new(SimEvent.LEVEL_UP, {"level": _level}))


func _top_out(events: Array[SimEvent], reason: String) -> void:
	_topped_out = true
	_active = null
	events.append(SimEvent.new(SimEvent.TOP_OUT, {"reason": reason}))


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
