extends GdUnitTestSuite
## Simulação tick a tick, a partir de um Tabuleiro vazio.
## Com a Seed 12345 o bag sai "ILZTSJO TSZLJOI ..." (golden do bag).
## Linhas 21-22 do spawn (contando de 1) são y = 20 e 21; a Peça desce 1 linha logo ao nascer.

const SEED := 12345

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _sim(config: MatchConfig = MatchConfig.new()) -> Simulation:
	return Simulation.new(SEED, rules, config)


func _cells(piece: ActivePiece) -> Array[Vector2i]:
	var out := piece.cells()
	out.sort()
	return out


func _types(events: Array[SimEvent]) -> Array[int]:
	var out: Array[int] = []
	for e in events:
		out.append(e.type)
	return out


func test_first_step_spawns_first_piece_one_row_below_spawn() -> void:
	var sim := _sim()

	var events := sim.step(0)

	assert_array(_types(events)).contains([SimEvent.PIECE_SPAWNED])
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.I)
	assert_array(_cells(sim.active_piece())).is_equal([Vector2i(3, 19), Vector2i(4, 19), Vector2i(5, 19), Vector2i(6, 19)])
	assert_array(sim.next_pieces(5)).is_equal([Piece.Kind.L, Piece.Kind.Z, Piece.Kind.T, Piece.Kind.S, Piece.Kind.J])


func _steps(sim: Simulation, count: int, mask: int = 0) -> Array[SimEvent]:
	var events: Array[SimEvent] = []
	for i in count:
		events.append_array(sim.step(mask))
	return events


func _level(n: int) -> MatchConfig:
	var config := MatchConfig.new()
	config.start_level = n
	return config


# Nível 1: 1 s por linha = 60 ticks.
func test_level_one_falls_one_row_every_sixty_ticks() -> void:
	var sim := _sim()
	sim.step(0)
	_steps(sim, 59)
	assert_int(sim.active_piece().y).is_equal(17)
	sim.step(0)
	assert_int(sim.active_piece().y).is_equal(16)
	_steps(sim, 60)
	assert_int(sim.active_piece().y).is_equal(15)


# Nível 5: (0,8 - 4*0,007)^4 = 0,3552 s = 21,3 ticks por linha.
func test_level_five_falls_after_twenty_two_ticks() -> void:
	var sim := _sim(_level(5))
	sim.step(0)
	_steps(sim, 21)
	assert_int(sim.active_piece().y).is_equal(17)
	sim.step(0)
	assert_int(sim.active_piece().y).is_equal(16)


# Nível 15: 0,702^14 = 0,00704 s = 0,42 tick por linha, ou seja, 2,37 linhas por tick.
func test_level_fifteen_falls_several_rows_per_tick() -> void:
	var sim := _sim(_level(15))
	sim.step(0)
	_steps(sim, 3)
	assert_int(sim.active_piece().y).is_equal(17 - 7)
