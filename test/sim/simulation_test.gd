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


func _board_row(sim: Simulation, y: int) -> String:
	var out := ""
	for x in Board.WIDTH:
		out += "." if sim.board().cell(x, y) == 0 else "X"
	return out


func test_hard_drop_locks_at_bottom_and_scores_two_per_row() -> void:
	var sim := _sim()
	sim.step(0)

	var events := sim.step(Commands.HARD)

	assert_array(_types(events)).contains([SimEvent.HARD_DROPPED, SimEvent.LOCKED])
	assert_str(_board_row(sim, 0)).is_equal("...XXXX...")
	assert_int(sim.score()).is_equal(2 * 19)
	assert_object(sim.active_piece()).is_null()


func test_locked_reports_the_cells_where_the_piece_landed() -> void:
	var sim := _sim()
	sim.step(0)
	var locked := _find(sim.step(Commands.HARD), SimEvent.LOCKED)
	var cells: Array = locked.data.cells
	cells.sort()
	assert_array(cells).is_equal([Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0)])


# ARE de 6 ticks entre travar e a próxima Peça nascer.
func test_next_piece_spawns_after_are() -> void:
	var sim := _sim()
	sim.step(0)
	sim.step(Commands.HARD)
	_steps(sim, 5)
	assert_object(sim.active_piece()).is_null()
	var events := sim.step(0)
	assert_array(_types(events)).contains([SimEvent.PIECE_SPAWNED])
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.L)


func test_holding_hard_drop_does_not_drop_the_next_piece() -> void:
	var sim := _sim()
	sim.step(0)
	_steps(sim, 10, Commands.HARD)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.L)
	assert_int(sim.score()).is_equal(2 * 19)


# DAS 10, ARR 2: move ao apertar, de novo 10 ticks depois e então a cada 2 ticks.
func test_holding_left_uses_das_then_arr() -> void:
	var sim := _sim()
	sim.step(0)
	sim.step(Commands.LEFT)
	assert_int(sim.active_piece().x).is_equal(2)
	_steps(sim, 9, Commands.LEFT)
	assert_int(sim.active_piece().x).is_equal(2)
	sim.step(Commands.LEFT)
	assert_int(sim.active_piece().x).is_equal(1)
	sim.step(Commands.LEFT)
	assert_int(sim.active_piece().x).is_equal(1)
	sim.step(Commands.LEFT)
	assert_int(sim.active_piece().x).is_equal(0)
	_steps(sim, 10, Commands.LEFT)
	assert_int(sim.active_piece().x).is_equal(0)


func test_tapping_moves_one_column_per_press() -> void:
	var sim := _sim()
	sim.step(0)
	for i in 3:
		sim.step(Commands.RIGHT)
		sim.step(0)
	assert_int(sim.active_piece().x).is_equal(6)


func test_arr_zero_slides_to_the_wall_when_das_charges() -> void:
	var config := MatchConfig.new()
	config.arr = 0
	var sim := _sim(config)
	sim.step(0)
	sim.step(Commands.RIGHT)
	assert_int(sim.active_piece().x).is_equal(4)
	_steps(sim, 10, Commands.RIGHT)
	assert_int(sim.active_piece().x).is_equal(6)


func test_last_pressed_direction_wins() -> void:
	var sim := _sim()
	sim.step(0)
	sim.step(Commands.LEFT)
	sim.step(Commands.LEFT | Commands.RIGHT)
	assert_int(sim.active_piece().x).is_equal(3)


func test_rotation_fires_once_per_press() -> void:
	var sim := _sim()
	sim.step(0)
	var events := sim.step(Commands.CW)
	assert_array(_types(events)).contains([SimEvent.ROTATED])
	assert_int(sim.active_piece().rotation).is_equal(1)
	_steps(sim, 5, Commands.CW)
	assert_int(sim.active_piece().rotation).is_equal(1)
	sim.step(Commands.CCW)
	assert_int(sim.active_piece().rotation).is_equal(0)


# Soft drop 20x a gravidade do nível 1: 1 linha a cada 3 ticks, 1 ponto por linha.
func test_soft_drop_is_twenty_times_gravity_and_scores_one_per_row() -> void:
	var sim := _sim()
	sim.step(0)
	_steps(sim, 30, Commands.SOFT)
	assert_int(sim.active_piece().y).is_equal(17 - 10)
	assert_int(sim.score()).is_equal(10)


func test_instant_soft_drop_reaches_the_floor_in_one_tick_without_locking() -> void:
	var config := MatchConfig.new()
	config.soft_drop_factor = 0
	var sim := _sim(config)
	sim.step(0)
	sim.step(Commands.SOFT)
	assert_int(sim.active_piece().y).is_equal(-2)
	assert_int(sim.score()).is_equal(19)


## Lock delay de 30 ticks com 15 resets. Para chegar logo ao chão, usa soft drop instantâneo.
## O tick em que a Peça encosta já conta como o 1º dos 30.
func _instant_soft() -> MatchConfig:
	var config := MatchConfig.new()
	config.soft_drop_factor = 0
	return config


func _tap(sim: Simulation, mask: int) -> void:
	sim.step(mask)
	sim.step(0)


func test_grounded_piece_locks_after_thirty_ticks() -> void:
	var sim := _sim(_instant_soft())
	sim.step(0)
	sim.step(Commands.SOFT)
	_steps(sim, 28)
	assert_object(sim.active_piece()).is_not_null()
	var events := sim.step(0)
	assert_array(_types(events)).contains([SimEvent.LOCKED])
	assert_object(sim.active_piece()).is_null()


func test_moving_on_the_ground_restarts_the_lock_timer() -> void:
	var sim := _sim(_instant_soft())
	sim.step(0)
	sim.step(Commands.SOFT)
	_steps(sim, 20)
	sim.step(Commands.LEFT)
	_steps(sim, 28)
	assert_object(sim.active_piece()).is_not_null()
	sim.step(0)
	assert_object(sim.active_piece()).is_null()


func test_fifteenth_reset_locks_the_grounded_piece() -> void:
	var sim := _sim(_instant_soft())
	sim.step(0)
	sim.step(Commands.SOFT)
	for i in 14:
		_tap(sim, Commands.LEFT if i % 2 == 0 else Commands.RIGHT)
	assert_object(sim.active_piece()).is_not_null()
	sim.step(Commands.LEFT)
	assert_object(sim.active_piece()).is_null()


# I no canto esquerdo; o L pousa em cima dele, gasta 14 resets e cai da borda para o chão.
# Ao alcançar uma linha mais baixa, os 15 resets voltam.
func test_reaching_a_lower_row_recharges_resets() -> void:
	var sim := _sim(_instant_soft())
	sim.step(0)
	for i in 3:
		_tap(sim, Commands.LEFT)
	sim.step(Commands.HARD)
	_steps(sim, 6)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.L)
	sim.step(Commands.SOFT)
	assert_int(sim.active_piece().y).is_equal(0)
	for i in 14:
		_tap(sim, Commands.LEFT if i % 2 == 0 else Commands.RIGHT)
	sim.step(Commands.RIGHT | Commands.SOFT)
	sim.step(0)
	assert_int(sim.active_piece().y).is_equal(-1)
	for i in 14:
		_tap(sim, Commands.RIGHT if i % 2 == 0 else Commands.LEFT)
	assert_object(sim.active_piece()).is_not_null()
	sim.step(Commands.RIGHT)
	assert_object(sim.active_piece()).is_null()


func test_first_hold_stores_piece_and_spawns_next() -> void:
	var sim := _sim()
	sim.step(0)
	assert_int(sim.hold_piece()).is_equal(-1)
	var events := sim.step(Commands.HOLD)
	assert_array(_types(events)).contains([SimEvent.HELD, SimEvent.PIECE_SPAWNED])
	assert_int(sim.hold_piece()).is_equal(Piece.Kind.I)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.L)
	assert_int(sim.active_piece().y).is_equal(18)


func test_hold_is_blocked_until_the_piece_locks() -> void:
	var sim := _sim()
	sim.step(0)
	_tap(sim, Commands.HOLD)
	_tap(sim, Commands.HOLD)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.L)
	assert_int(sim.hold_piece()).is_equal(Piece.Kind.I)


func test_denied_hold_emits_hold_denied_and_changes_nothing() -> void:
	var sim := _sim()
	sim.step(0)
	_tap(sim, Commands.HOLD)
	var events := sim.step(Commands.HOLD)
	assert_array(_types(events)).contains([SimEvent.HOLD_DENIED])
	assert_array(_types(events)).not_contains([SimEvent.HELD])
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.L)


func test_hold_after_lock_swaps_with_held_piece() -> void:
	var sim := _sim()
	sim.step(0)
	_tap(sim, Commands.HOLD)
	sim.step(Commands.HARD)
	_steps(sim, 6)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.Z)
	sim.step(Commands.HOLD)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.I)
	assert_int(sim.active_piece().y).is_equal(17)
	assert_int(sim.hold_piece()).is_equal(Piece.Kind.Z)


func _tap_times(sim: Simulation, mask: int, times: int) -> void:
	for i in times:
		_tap(sim, mask)


# Monta uma Simples com as 3 primeiras Peças da Seed: I nas colunas 0-3, L em 4-6 e,
# depois de guardar o Z, T em 7-9. Cada hard drop cai 19 linhas (38 pontos).
func _play_single(sim: Simulation) -> Array[SimEvent]:
	sim.step(0)
	_tap_times(sim, Commands.LEFT, 3)
	sim.step(Commands.HARD)
	_steps(sim, 6)
	_tap(sim, Commands.RIGHT)
	sim.step(Commands.HARD)
	_steps(sim, 6)
	_tap(sim, Commands.HOLD)
	_tap_times(sim, Commands.RIGHT, 4)
	return sim.step(Commands.HARD)


func _find(events: Array[SimEvent], type: int) -> SimEvent:
	for e in events:
		if e.type == type:
			return e
	return null


func test_full_row_clears_and_scores() -> void:
	var sim := _sim()

	var events := _play_single(sim)

	var cleared := _find(events, SimEvent.LINES_CLEARED)
	assert_object(cleared).is_not_null()
	assert_int(cleared.data.lines).is_equal(1)
	assert_int(cleared.data.tspin).is_equal(TSpin.NONE)
	assert_bool(cleared.data.perfect_clear).is_false()
	assert_str(_board_row(sim, 0)).is_equal("......X.X.")
	assert_str(_board_row(sim, 1)).is_equal("..........")
	assert_int(sim.lines()).is_equal(1)
	assert_int(sim.score()).is_equal(3 * 38 + 100)


# Depois de limpar, a próxima Peça espera o atraso de limpeza (20) mais o ARE (6).
func test_line_clear_delay_comes_before_are() -> void:
	var sim := _sim()
	_play_single(sim)
	_steps(sim, 25)
	assert_object(sim.active_piece()).is_null()
	sim.step(0)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.S)


func test_stacking_in_the_middle_tops_out_and_stops() -> void:
	var sim := _sim()
	var topped := false
	for i in 400:
		var events := sim.step(Commands.HARD if i % 2 == 0 else 0)
		if SimEvent.TOP_OUT in _types(events):
			topped = true
			break
	assert_bool(topped).is_true()
	assert_bool(sim.is_topped_out()).is_true()
	assert_array(_steps(sim, 30, Commands.HARD)).is_empty()


# I deitado nas colunas 1-4, L fora do caminho em 7-9, Z guardado. O T pousa sobre o I com a
# caixa em (0, 0) e gira no horário: o 1º teste bate no I e o 2º, (-1, 0), encaixa o T em pé na
# coluna 0. Cantos: 2 de parede + o I em (1, 0) = 3, com só 1 da frente: T-spin mini, sem linhas.
func test_tspin_through_commands_is_detected_and_scored() -> void:
	var sim := _sim()
	sim.step(0)
	_tap_times(sim, Commands.LEFT, 2)
	sim.step(Commands.HARD)
	_steps(sim, 6)
	_tap_times(sim, Commands.RIGHT, 4)
	sim.step(Commands.HARD)
	_steps(sim, 6)
	_tap(sim, Commands.HOLD)
	assert_int(sim.active_piece().kind).is_equal(Piece.Kind.T)
	_tap_times(sim, Commands.LEFT, 3)
	while sim.active_piece().y > 0:
		sim.step(Commands.SOFT)
	sim.step(Commands.CW)
	assert_int(sim.active_piece().x).is_equal(-1)

	var events := sim.step(Commands.HARD)

	var spin := _find(events, SimEvent.LINES_CLEARED)
	assert_object(spin).is_not_null()
	assert_int(spin.data.tspin).is_equal(TSpin.MINI)
	assert_int(spin.data.lines).is_equal(0)
	assert_int(sim.score()).is_equal(38 + 38 + 18 + 100)


func test_successful_move_emits_moved_and_wall_does_not() -> void:
	var config := MatchConfig.new()
	config.arr = 0
	var sim := _sim(config)
	sim.step(0)
	assert_array(_types(sim.step(Commands.LEFT))).contains([SimEvent.MOVED])
	_steps(sim, 10, Commands.LEFT)
	assert_array(_types(sim.step(Commands.LEFT))).not_contains([SimEvent.MOVED])


# A Apresentação precisa saber quais linhas saíram e o que havia nelas (para os estilhaços).
func test_line_clear_reports_rows_and_their_cells() -> void:
	var sim := _sim()

	var cleared := _find(_play_single(sim), SimEvent.LINES_CLEARED)

	assert_array(cleared.data.rows).is_equal([0])
	assert_array(cleared.data.cells).is_equal([[1, 1, 1, 1, 7, 7, 7, 3, 3, 3]])


func test_lock_progress_goes_from_zero_to_one_while_resting_on_the_floor() -> void:
	var sim := _sim(_instant_soft())
	sim.step(0)
	assert_float(sim.lock_progress()).is_equal(0.0)
	sim.step(Commands.SOFT)
	_steps(sim, 15, Commands.SOFT)
	assert_float(sim.lock_progress()).is_greater(0.4)
	assert_float(sim.lock_progress()).is_less(0.7)
