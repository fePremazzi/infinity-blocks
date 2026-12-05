extends GdUnitTestSuite
## Lixo na Simulação: receive_garbage enfileira um ataque (buraco sorteado pelo fluxo de Lixo);
## o pendente entra por baixo quando uma Peça trava sem limpar linha; o que a limpeza manda
## cancela primeiro o pendente.

const SEED := 12345
const GARBAGE := Board.GARBAGE
const HashScript := preload("res://test/sim/state_hash_test.gd")

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _sim() -> Simulation:
	var sim := Simulation.new(SEED, rules, MatchConfig.new())
	sim.step(0)
	return sim


func _find(events: Array[SimEvent], type: int) -> SimEvent:
	for e in events:
		if e.type == type:
			return e
	return null


func _holes(board: Board, y: int) -> Array[int]:
	var out: Array[int] = []
	for x in Board.WIDTH:
		if board.cell(x, y) == 0:
			out.append(x)
	return out


func test_received_garbage_waits_until_a_piece_locks() -> void:
	var sim := _sim()

	sim.receive_garbage(3)

	assert_int(sim.pending_garbage()).is_equal(3)
	assert_bool(sim.board().is_empty()).is_true()


func test_pending_garbage_rises_from_below_when_a_piece_locks_without_clearing() -> void:
	var sim := _sim()
	sim.receive_garbage(3)

	var events := sim.step(Commands.HARD)

	assert_object(_find(events, SimEvent.GARBAGE_INSERTED)).is_not_null()
	assert_int(sim.pending_garbage()).is_equal(0)
	var hole := _holes(sim.board(), 0)
	assert_int(hole.size()).is_equal(1)
	for y in 3:
		assert_array(_holes(sim.board(), y)).is_equal(hole)
		assert_int(sim.board().cell((hole[0] + 1) % Board.WIDTH, y)).is_equal(GARBAGE)
	# O I travado na linha 0 subiu para a linha 3.
	assert_int(sim.board().cell(3, 3)).is_equal(Piece.Kind.I + 1)


func _spawned(events: Array[SimEvent]) -> Array[int]:
	var out: Array[int] = []
	for e in events:
		if e.type == SimEvent.PIECE_SPAWNED:
			out.append(e.data.kind)
	return out


func test_garbage_never_changes_the_piece_queue() -> void:
	var plain := Simulation.new(SEED, rules, MatchConfig.new())
	var attacked := Simulation.new(SEED, rules, MatchConfig.new())
	var plain_kinds: Array[int] = []
	var attacked_kinds: Array[int] = []
	for t in 140:
		if t % 60 == 10:
			attacked.receive_garbage(2)
		var mask := Commands.HARD if t % 20 == 19 else 0
		plain_kinds.append_array(_spawned(plain.step(mask)))
		attacked_kinds.append_array(_spawned(attacked.step(mask)))
	assert_bool(attacked.is_topped_out()).is_false()
	assert_int(attacked.pending_garbage()).is_equal(0)
	assert_array(attacked_kinds).is_equal(plain_kinds)
	assert_array(attacked.next_pieces(6)).is_equal(plain.next_pieces(6))
	assert_int(attacked.state_hash()).is_not_equal(plain.state_hash())


## Linha 0 cheia exceto as colunas 3-6 do I: o hard drop limpa tudo (perfect clear, manda 10).
func _perfect_clear_ready() -> Simulation:
	var sim := _sim()
	var snap := sim.snapshot()
	var board: PackedByteArray = snap.board
	for x in [0, 1, 2, 7, 8, 9]:
		board[x] = GARBAGE
	snap.board = board
	return Simulation.restore(snap, rules)


func test_sent_lines_cancel_pending_garbage_first() -> void:
	var sim := _perfect_clear_ready()
	sim.receive_garbage(3)

	var cleared := _find(sim.step(Commands.HARD), SimEvent.LINES_CLEARED)

	assert_int(cleared.data.canceled).is_equal(3)
	assert_int(cleared.data.sent).is_equal(7)
	assert_int(sim.pending_garbage()).is_equal(0)


func test_cancel_consumes_the_oldest_attack_first_and_keeps_the_rest() -> void:
	var sim := _perfect_clear_ready()
	sim.receive_garbage(5)
	sim.receive_garbage(7)

	var events := sim.step(Commands.HARD)
	var cleared := _find(events, SimEvent.LINES_CLEARED)

	assert_int(cleared.data.canceled).is_equal(10)
	assert_int(cleared.data.sent).is_equal(0)
	assert_int(sim.pending_garbage()).is_equal(2)
	# Limpou linha: o que sobrou não entra agora.
	assert_object(_find(events, SimEvent.GARBAGE_INSERTED)).is_null()


func test_garbage_pushing_blocks_past_the_top_is_garbage_out() -> void:
	var sim := _sim()
	var snap := sim.snapshot()
	var board: PackedByteArray = snap.board
	board[(Board.HEIGHT - 1) * Board.WIDTH] = GARBAGE
	snap.board = board
	sim = Simulation.restore(snap, rules)
	sim.receive_garbage(1)

	var top_out := _find(sim.step(Commands.HARD), SimEvent.TOP_OUT)

	assert_object(top_out).is_not_null()
	assert_str(top_out.data.reason).is_equal("garbage_out")
	assert_bool(sim.is_topped_out()).is_true()


func test_snapshot_keeps_pending_garbage_and_the_garbage_stream() -> void:
	var original := _sim()
	original.receive_garbage(2)
	original.receive_garbage(4)

	var copy := Simulation.restore(original.snapshot(), rules)
	assert_int(copy.pending_garbage()).is_equal(6)
	for sim in [original, copy]:
		sim.receive_garbage(1)
		HashScript.play(sim, 0, 400)

	assert_int(copy.state_hash()).is_equal(original.state_hash())
