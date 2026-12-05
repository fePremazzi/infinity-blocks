extends GdUnitTestSuite
## A Simulação aplicando as regras de cada modo: contagem 3-2-1-GO, fim do Ultra e do Sprint,
## dissolução do Infinito. A contagem dura 90 ticks (3 passos de 30); o GO é o tick 91,
## quando nasce a primeira Peça e o tempo da Partida começa.

const SEED := 12345

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _config(mode: MatchConfig.Mode, countdown: bool = true) -> MatchConfig:
	var config := MatchConfig.new()
	config.mode = mode
	config.countdown = countdown
	return config


func _steps(sim: Simulation, count: int, mask: int = 0) -> Array[SimEvent]:
	var events: Array[SimEvent] = []
	for i in count:
		events.append_array(sim.step(mask))
	return events


func _countdowns(events: Array[SimEvent]) -> Array[int]:
	var out: Array[int] = []
	for e in events:
		if e.type == SimEvent.COUNTDOWN:
			out.append(e.data.n)
	return out


func test_countdown_announces_three_two_one_then_go_with_first_piece() -> void:
	var sim := Simulation.new(SEED, rules, _config(MatchConfig.Mode.SPRINT))

	assert_array(_countdowns(sim.step(0))).is_equal([3])
	assert_array(_countdowns(_steps(sim, 29))).is_empty()
	assert_array(_countdowns(sim.step(0))).is_equal([2])
	assert_array(_countdowns(_steps(sim, 30))).is_equal([1])
	_steps(sim, 29)
	assert_object(sim.active_piece()).is_null()
	assert_int(sim.game_ticks()).is_equal(0)

	var go := sim.step(0)

	assert_array(_countdowns(go)).is_equal([0])
	assert_object(sim.active_piece()).is_not_null()
	assert_int(sim.tick()).is_equal(91)
	assert_int(sim.game_ticks()).is_equal(1)


func test_without_countdown_game_time_matches_ticks() -> void:
	var sim := Simulation.new(SEED, rules, _config(MatchConfig.Mode.SPRINT, false))
	_steps(sim, 5)
	assert_int(sim.game_ticks()).is_equal(5)


func test_infinite_never_counts_down() -> void:
	var sim := Simulation.new(SEED, rules, _config(MatchConfig.Mode.INFINITE))
	sim.step(0)
	assert_object(sim.active_piece()).is_not_null()


# Segurar a direção durante a contagem carrega o DAS: com ARR 0 a Peça vai à parede no 1º tick de jogo.
func test_das_charges_during_countdown() -> void:
	var config := _config(MatchConfig.Mode.SPRINT)
	config.arr = 0
	var sim := Simulation.new(SEED, rules, config)
	_steps(sim, 92, Commands.RIGHT)
	var max_x := 0
	for c in sim.active_piece().cells():
		max_x = maxi(max_x, c.x)
	assert_int(max_x).is_equal(Board.WIDTH - 1)


func test_ultra_finishes_exactly_two_minutes_after_go() -> void:
	var sim := Simulation.new(SEED, rules, _config(MatchConfig.Mode.ULTRA))
	_steps(sim, 90 + 7199)
	assert_bool(sim.is_finished()).is_false()

	var events := sim.step(0)

	assert_bool(sim.is_finished()).is_true()
	assert_int(sim.game_ticks()).is_equal(7200)
	var finished := events.filter(func(e: SimEvent) -> bool: return e.type == SimEvent.MODE_FINISHED)
	assert_int(finished.size()).is_equal(1)
