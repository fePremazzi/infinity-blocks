extends GdUnitTestSuite
## Linhas de Lixo enviadas por uma limpeza (pesquisa regras-do-genero §15, ticket 08):
## 0/1/2/4 por linhas; T-spin 2/4/6; mini 0/1; B2B +1 (TSMS, TSMD, TSS), +2 (TSD, Quadra), +3 (TST);
## perfect clear +10; combo pela coluna do Puyo Puyo Tetris 2.

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _sent(lines: int, tspin := TSpin.NONE, b2b := false, combo := 0, pc := false) -> int:
	return Garbage.lines_sent(rules, lines, tspin, b2b, combo, pc)


func test_plain_clears_send_zero_one_two_four() -> void:
	assert_int(_sent(1)).is_equal(0)
	assert_int(_sent(2)).is_equal(1)
	assert_int(_sent(3)).is_equal(2)
	assert_int(_sent(4)).is_equal(4)


func test_tspins_send_two_four_six_and_minis_zero_one() -> void:
	assert_int(_sent(1, TSpin.FULL)).is_equal(2)
	assert_int(_sent(2, TSpin.FULL)).is_equal(4)
	assert_int(_sent(3, TSpin.FULL)).is_equal(6)
	assert_int(_sent(1, TSpin.MINI)).is_equal(0)
	assert_int(_sent(2, TSpin.MINI)).is_equal(1)


func test_nothing_is_sent_without_lines() -> void:
	assert_int(_sent(0)).is_equal(0)
	assert_int(_sent(0, TSpin.FULL)).is_equal(0)


func test_back_to_back_bonus() -> void:
	assert_int(_sent(1, TSpin.MINI, true)).is_equal(1)
	assert_int(_sent(2, TSpin.MINI, true)).is_equal(2)
	assert_int(_sent(1, TSpin.FULL, true)).is_equal(3)
	assert_int(_sent(2, TSpin.FULL, true)).is_equal(6)
	assert_int(_sent(3, TSpin.FULL, true)).is_equal(9)
	assert_int(_sent(4, TSpin.NONE, true)).is_equal(6)


func test_perfect_clear_adds_ten() -> void:
	assert_int(_sent(1, TSpin.NONE, false, 0, true)).is_equal(10)
	assert_int(_sent(4, TSpin.NONE, false, 0, true)).is_equal(14)


# PPT2: 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 4, 4, 4, e 5 do combo 13 em diante.
func test_combo_bonus_follows_puyo_puyo_tetris_2() -> void:
	var expected := [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 4, 4, 4, 5, 5, 5]
	for combo in expected.size():
		assert_int(_sent(1, TSpin.NONE, false, combo)).is_equal(expected[combo])
	assert_int(_sent(2, TSpin.NONE, false, 4)).is_equal(1 + 2)
