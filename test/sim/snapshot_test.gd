extends GdUnitTestSuite
## snapshot()/restore(): ida e volta exata, e estados montados à mão para testar
## o que é caro de alcançar jogando (subida de nível, fim da Maratona e do Sprint, dissolução do Infinito).

const SEED := 12345
const HashScript := preload("res://test/sim/state_hash_test.gd")

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _config(mode: MatchConfig.Mode = MatchConfig.Mode.MARATHON) -> MatchConfig:
	var config := MatchConfig.new()
	config.mode = mode
	return config


func _types(events: Array[SimEvent]) -> Array[int]:
	var out: Array[int] = []
	for e in events:
		out.append(e.type)
	return out


func test_restored_simulation_continues_exactly_like_the_original() -> void:
	var original := Simulation.new(SEED, rules, _config())
	HashScript.play(original, 0, 500)

	var copy := Simulation.restore(original.snapshot(), rules)
	assert_int(copy.state_hash()).is_equal(original.state_hash())
	HashScript.play(original, 500, 1200)
	HashScript.play(copy, 500, 1200)

	assert_int(copy.state_hash()).is_equal(original.state_hash())
	assert_int(copy.score()).is_equal(original.score())


func test_restored_simulation_does_not_share_state_with_the_original() -> void:
	var original := Simulation.new(SEED, rules, _config())
	original.step(0)
	var before := original.state_hash()

	var copy := Simulation.restore(original.snapshot(), rules)
	copy.step(Commands.HARD)

	assert_int(original.state_hash()).is_equal(before)


## Depois do tick 1 (I nascido nas colunas 3-6), deixa a linha 0 cheia exceto 3-6,
## então um hard drop do I limpa 1 linha.
func _single_ready(config: MatchConfig, lines: int) -> Simulation:
	var sim := Simulation.new(SEED, rules, config)
	sim.step(0)
	var snap := sim.snapshot()
	var board: PackedByteArray = snap.board
	for x in [0, 1, 2, 7, 8, 9]:
		board[x] = Piece.Kind.O + 1
	snap.board = board
	snap.lines = lines
	return Simulation.restore(snap, rules)


func test_marathon_levels_up_on_the_tenth_line() -> void:
	var sim := _single_ready(_config(), 9)

	var events := sim.step(Commands.HARD)

	assert_array(_types(events)).contains([SimEvent.LEVEL_UP])
	assert_int(sim.level()).is_equal(2)


func test_marathon_is_won_on_line_150() -> void:
	var sim := _single_ready(_config(), 149)

	var events := sim.step(Commands.HARD)

	assert_array(_types(events)).contains([SimEvent.MODE_FINISHED])
	assert_bool(sim.is_finished()).is_true()
	assert_bool(sim.is_topped_out()).is_false()


func test_sprint_finishes_on_line_40_and_never_levels_up() -> void:
	var sim := _single_ready(_config(MatchConfig.Mode.SPRINT), 39)

	var events := sim.step(Commands.HARD)

	assert_array(_types(events)).contains([SimEvent.MODE_FINISHED])
	assert_array(_types(events)).not_contains([SimEvent.LEVEL_UP])
	assert_int(sim.level()).is_equal(1)


## Linhas 0-19 cheias exceto a coluna 0 (nenhuma linha completa) e o I erguido para a linha 20:
## ao travar ali é lock out.
func _stacked(config: MatchConfig) -> Simulation:
	var sim := Simulation.new(SEED, rules, config)
	sim.step(0)
	var snap := sim.snapshot()
	var board: PackedByteArray = snap.board
	for y in 20:
		for x in range(1, Board.WIDTH):
			board[y * Board.WIDTH + x] = Piece.Kind.O + 1
	snap.board = board
	snap.active[3] += 1
	snap.lines = 7
	return Simulation.restore(snap, rules)


func test_marathon_tops_out_when_the_stack_reaches_the_spawn_rows() -> void:
	var sim := _stacked(_config())
	sim.step(Commands.HARD)
	assert_bool(sim.is_topped_out()).is_true()


func test_infinite_dissolves_the_board_instead_of_topping_out() -> void:
	var sim := _stacked(_config(MatchConfig.Mode.INFINITE))

	var events := sim.step(Commands.HARD)

	assert_array(_types(events)).contains([SimEvent.BOARD_DISSOLVED])
	assert_array(_types(events)).not_contains([SimEvent.TOP_OUT])
	assert_bool(sim.is_topped_out()).is_false()
	assert_bool(sim.board().is_empty()).is_true()
	assert_int(sim.lines()).is_equal(7)


func test_infinite_spawns_the_next_piece_after_the_dissolve_wait() -> void:
	var sim := _stacked(_config(MatchConfig.Mode.INFINITE))
	sim.step(Commands.HARD)
	for i in 59:
		sim.step(0)
	assert_object(sim.active_piece()).is_null()

	sim.step(0)

	assert_object(sim.active_piece()).is_not_null()


# Block out no Infinito: a Peça que não coube volta para a frente da fila e nasce depois da dissolução.
func test_infinite_block_out_dissolves_and_retries_the_same_piece() -> void:
	var sim := Simulation.new(SEED, rules, _config(MatchConfig.Mode.INFINITE))
	sim.step(0)
	var next: int = sim.next_pieces(1)[0]
	var snap := sim.snapshot()
	var board: PackedByteArray = snap.board
	for x in range(3, 7):
		board[19 * Board.WIDTH + x] = 0
		board[20 * Board.WIDTH + x] = Piece.Kind.O + 1
		board[21 * Board.WIDTH + x] = Piece.Kind.O + 1
	snap.board = board
	sim = Simulation.restore(snap, rules)
	sim.step(Commands.HARD)
	var events: Array[SimEvent] = []
	for i in rules.are + 60:
		events.append_array(sim.step(0))

	assert_array(_types(events)).contains([SimEvent.BOARD_DISSOLVED])
	assert_bool(sim.is_topped_out()).is_false()
	assert_int(sim.active_piece().kind).is_equal(next)
