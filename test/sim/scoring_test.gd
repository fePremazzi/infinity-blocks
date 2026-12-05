extends GdUnitTestSuite
## Pontuação padrão do gênero (GDD §2 / ticket 08). Valores esperados calculados à mão:
##   linhas 100/300/500/800 x nível; T-spin 400/800/1200/1600; mini 100/200/400;
##   B2B 1,5x em Quadra e T-spin com linhas; combo 50 x contador x nível;
##   perfect clear 800/1200/1800/2000 (3200 para Quadra B2B), somado à limpeza.
## O combo começa em -1; cada Peça que limpa soma 1 e conta a partir de 1.

const NO_COMBO := -1

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _award(lines: int, tspin: int, level: int, b2b: bool = false, combo: int = NO_COMBO, pc: bool = false) -> Scoring.Award:
	return Scoring.award(rules, lines, tspin, pc, level, b2b, combo)


func test_line_clears_scale_with_level() -> void:
	assert_int(_award(1, TSpin.NONE, 1).points).is_equal(100)
	assert_int(_award(2, TSpin.NONE, 3).points).is_equal(900)
	assert_int(_award(3, TSpin.NONE, 1).points).is_equal(500)
	assert_int(_award(4, TSpin.NONE, 2).points).is_equal(1600)


func test_tspins_and_minis() -> void:
	assert_int(_award(0, TSpin.FULL, 2).points).is_equal(800)
	assert_int(_award(1, TSpin.FULL, 1).points).is_equal(800)
	assert_int(_award(2, TSpin.FULL, 1).points).is_equal(1200)
	assert_int(_award(3, TSpin.FULL, 1).points).is_equal(1600)
	assert_int(_award(0, TSpin.MINI, 1).points).is_equal(100)
	assert_int(_award(1, TSpin.MINI, 1).points).is_equal(200)
	assert_int(_award(2, TSpin.MINI, 1).points).is_equal(400)


func test_quad_and_line_tspins_start_back_to_back() -> void:
	assert_bool(_award(4, TSpin.NONE, 1).b2b).is_true()
	assert_bool(_award(1, TSpin.MINI, 1).b2b).is_true()
	assert_bool(_award(3, TSpin.NONE, 1).b2b).is_false()


func test_back_to_back_multiplies_by_one_and_a_half() -> void:
	assert_int(_award(4, TSpin.NONE, 1, true).points).is_equal(1200)
	assert_int(_award(2, TSpin.FULL, 1, true).points).is_equal(1800)


func test_ordinary_clear_breaks_back_to_back_without_bonus() -> void:
	var a := _award(1, TSpin.NONE, 1, true)
	assert_int(a.points).is_equal(100)
	assert_bool(a.b2b).is_false()


func test_tspin_without_lines_keeps_back_to_back_and_resets_combo() -> void:
	var a := _award(0, TSpin.FULL, 1, true, 3)
	assert_bool(a.b2b).is_true()
	assert_int(a.combo).is_equal(NO_COMBO)


func test_combo_counts_from_second_clear() -> void:
	var first := _award(1, TSpin.NONE, 1)
	assert_int(first.combo).is_equal(0)
	assert_int(first.points).is_equal(100)
	var second := _award(1, TSpin.NONE, 1, false, 0)
	assert_int(second.combo).is_equal(1)
	assert_int(second.points).is_equal(150)
	assert_int(_award(2, TSpin.NONE, 2, false, 2).points).is_equal(900)


func test_lock_without_clear_scores_nothing_and_resets_combo() -> void:
	var a := _award(0, TSpin.NONE, 5, true, 4)
	assert_int(a.points).is_equal(0)
	assert_int(a.combo).is_equal(NO_COMBO)
	assert_bool(a.b2b).is_true()


func test_perfect_clear_adds_bonus() -> void:
	assert_int(_award(1, TSpin.NONE, 1, false, NO_COMBO, true).points).is_equal(900)
	assert_int(_award(4, TSpin.NONE, 1, false, NO_COMBO, true).points).is_equal(2800)
	assert_int(_award(4, TSpin.NONE, 1, true, NO_COMBO, true).points).is_equal(4400)
