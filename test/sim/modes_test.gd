extends GdUnitTestSuite
## Maratona: vitória ao completar o nível 15, com meta fixa de 10 linhas por nível.
## Começando no nível N, faltam (16 - N) níveis: (16 - N) * 10 linhas.

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _marathon(start_level: int) -> MatchConfig:
	var config := MatchConfig.new()
	config.mode = MatchConfig.Mode.MARATHON
	config.start_level = start_level
	return config


func test_marathon_from_level_one_ends_at_150_lines() -> void:
	assert_bool(Modes.is_finished(_marathon(1), rules, 149)).is_false()
	assert_bool(Modes.is_finished(_marathon(1), rules, 150)).is_true()


func test_marathon_from_level_fifteen_ends_at_10_lines() -> void:
	assert_bool(Modes.is_finished(_marathon(15), rules, 9)).is_false()
	assert_bool(Modes.is_finished(_marathon(15), rules, 10)).is_true()


func test_marathon_from_level_ten_ends_at_60_lines() -> void:
	assert_bool(Modes.is_finished(_marathon(10), rules, 59)).is_false()
	assert_bool(Modes.is_finished(_marathon(10), rules, 62)).is_true()
