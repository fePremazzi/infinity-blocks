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
	if _active == null:
		if _spawn_wait > 0:
			_spawn_wait -= 1
		if _spawn_wait == 0:
			_spawn(_queue.pop_front(), events)
			_fill_queue()
		return events
	if pressed & Commands.HARD:
		_hard_drop(events)
		return events
	_apply_gravity()
	return events


func score() -> int:
	return _score


func board() -> Board:
	return _board


func active_piece() -> ActivePiece:
	return _active


func next_pieces(count: int) -> Array[int]:
	return _queue.slice(0, count)


func _apply_gravity() -> void:
	_fall += _rules.gravity[mini(_level, _rules.gravity.size()) - 1]
	while _fall >= ONE_ROW:
		var below := _active.moved(0, -1)
		if not _board.fits(below):
			_fall = 0
			return
		_active = below
		_fall -= ONE_ROW


func _hard_drop(events: Array[SimEvent]) -> void:
	var rows := 0
	while _board.fits(_active.moved(0, -1)):
		_active = _active.moved(0, -1)
		rows += 1
	_score += 2 * rows
	events.append(SimEvent.new(SimEvent.HARD_DROPPED, {"rows": rows}))
	_lock(events)


func _lock(events: Array[SimEvent]) -> void:
	_board.place(_active)
	events.append(SimEvent.new(SimEvent.LOCKED, {"kind": _active.kind}))
	_active = null
	_spawn_wait = _rules.are


func _fill_queue() -> void:
	while _queue.size() < PREVIEW_SIZE:
		_queue.append(_bag.next_piece())


func _spawn(kind: int, events: Array[SimEvent]) -> void:
	var lowest := 99
	for c: Vector2i in Piece.SHAPES[kind]:
		lowest = mini(lowest, c.y)
	var x := 4 if kind == Piece.Kind.O else 3
	var piece := ActivePiece.new(kind, 0, x, SPAWN_ROW - lowest)
	var below := piece.moved(0, -1)
	if _board.fits(below):
		piece = below
	_active = piece
	_fall = 0
	events.append(SimEvent.new(SimEvent.PIECE_SPAWNED, {"kind": kind}))
