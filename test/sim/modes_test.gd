extends GdUnitTestSuite
## Fim e nível de cada modo.
## Maratona: vitória ao completar o nível 15, com meta fixa de 10 linhas por nível.
## Começando no nível N, faltam (16 - N) níveis: (16 - N) * 10 linhas.
## Sprint: 40 linhas. Ultra: 2:00 (7200 ticks) contados a partir do GO. Infinito: nunca acaba.

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _config(mode: MatchConfig.Mode, start_level: int = 1) -> MatchConfig:
	var config := MatchConfig.new()
	config.mode = mode
	config.start_level = start_level
	return config


func _marathon(start_level: int) -> MatchConfig:
	return _config(MatchConfig.Mode.MARATHON, start_level)


func test_marathon_from_level_one_ends_at_150_lines() -> void:
	assert_bool(Modes.is_finished(_marathon(1), rules, 149, 0)).is_false()
	assert_bool(Modes.is_finished(_marathon(1), rules, 150, 0)).is_true()


func test_marathon_from_level_fifteen_ends_at_10_lines() -> void:
	assert_bool(Modes.is_finished(_marathon(15), rules, 9, 0)).is_false()
	assert_bool(Modes.is_finished(_marathon(15), rules, 10, 0)).is_true()


func test_marathon_from_level_ten_ends_at_60_lines() -> void:
	assert_bool(Modes.is_finished(_marathon(10), rules, 59, 0)).is_false()
	assert_bool(Modes.is_finished(_marathon(10), rules, 62, 0)).is_true()


func test_sprint_ends_at_40_lines() -> void:
	var sprint := _config(MatchConfig.Mode.SPRINT)
	assert_bool(Modes.is_finished(sprint, rules, 39, 99999)).is_false()
	assert_bool(Modes.is_finished(sprint, rules, 40, 0)).is_true()


func test_ultra_ends_two_minutes_after_go() -> void:
	var ultra := _config(MatchConfig.Mode.ULTRA)
	assert_bool(Modes.is_finished(ultra, rules, 500, 7199)).is_false()
	assert_bool(Modes.is_finished(ultra, rules, 0, 7200)).is_true()


func test_infinite_never_ends() -> void:
	var infinite := _config(MatchConfig.Mode.INFINITE, 15)
	assert_bool(Modes.is_finished(infinite, rules, 100000, 10000000)).is_false()


func test_marathon_level_rises_every_ten_lines_from_start_level() -> void:
	assert_int(Modes.level_for(_marathon(3), rules, 0)).is_equal(3)
	assert_int(Modes.level_for(_marathon(3), rules, 19)).is_equal(4)
	assert_int(Modes.level_for(_marathon(3), rules, 20)).is_equal(5)


# Sprint e Ultra jogam sempre na gravidade do nível 1; o Infinito fica no nível escolhido.
func test_sprint_ultra_and_infinite_keep_a_fixed_level() -> void:
	assert_int(Modes.level_for(_config(MatchConfig.Mode.SPRINT, 7), rules, 35)).is_equal(1)
	assert_int(Modes.level_for(_config(MatchConfig.Mode.ULTRA, 7), rules, 90)).is_equal(1)
	assert_int(Modes.level_for(_config(MatchConfig.Mode.INFINITE, 7), rules, 90)).is_equal(7)
