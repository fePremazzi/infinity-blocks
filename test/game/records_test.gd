extends GdUnitTestSuite
## Records: top 10 por modo (ticket 17).
##   Maratona: maior pontuação · menor tempo · data mais antiga
##   Sprint:   menor tempo · menos Peças · data mais antiga
##   Ultra:    maior pontuação · mais linhas · data mais antiga
## O Infinito não tem ranking.

const M := MatchConfig.Mode

var records: Records


func before_test() -> void:
	records = Records.new()


func _rec(id: String, score := 0, time_ms := 0, lines := 0, pieces := 0, date := "2026-12-01T00:00:00Z") -> Dictionary:
	return {"id": id, "score": score, "time_ms": time_ms, "lines": lines, "pieces": pieces, "date": date}


func _ids(mode: int) -> Array:
	return records.top(mode).map(func(r: Dictionary) -> String: return r.id)


func test_marathon_ranks_by_score_then_faster_time_then_older_date() -> void:
	records.insert(M.MARATHON, _rec("a", 1000, 90000))
	records.insert(M.MARATHON, _rec("b", 2000, 90000))
	records.insert(M.MARATHON, _rec("c", 1000, 80000))
	records.insert(M.MARATHON, _rec("d", 1000, 80000, 0, 0, "2026-11-30T00:00:00Z"))
	assert_array(_ids(M.MARATHON)).is_equal(["b", "d", "c", "a"])


func test_sprint_ranks_by_time_then_fewer_pieces_then_older_date() -> void:
	records.insert(M.SPRINT, _rec("a", 0, 60000, 40, 100))
	records.insert(M.SPRINT, _rec("b", 0, 50000, 40, 110))
	records.insert(M.SPRINT, _rec("c", 0, 60000, 40, 95))
	records.insert(M.SPRINT, _rec("d", 0, 60000, 40, 95, "2026-11-30T00:00:00Z"))
	assert_array(_ids(M.SPRINT)).is_equal(["b", "d", "c", "a"])


func test_ultra_ranks_by_score_then_more_lines_then_older_date() -> void:
	records.insert(M.ULTRA, _rec("a", 5000, 0, 30))
	records.insert(M.ULTRA, _rec("b", 6000, 0, 10))
	records.insert(M.ULTRA, _rec("c", 5000, 0, 35))
	records.insert(M.ULTRA, _rec("d", 5000, 0, 35, 0, "2026-11-30T00:00:00Z"))
	assert_array(_ids(M.ULTRA)).is_equal(["b", "d", "c", "a"])


func test_insert_returns_the_rank_from_one() -> void:
	assert_int(records.insert(M.MARATHON, _rec("a", 100)).rank).is_equal(1)
	assert_int(records.insert(M.MARATHON, _rec("b", 300)).rank).is_equal(1)
	assert_int(records.insert(M.MARATHON, _rec("c", 200)).rank).is_equal(2)


# Um recorde igual a um antigo fica atrás dele (data mais antiga ganha; aqui as datas empatam e vale quem chegou antes).
func test_a_tie_in_everything_keeps_the_older_entry_first() -> void:
	records.insert(M.MARATHON, _rec("old", 100))
	assert_int(records.insert(M.MARATHON, _rec("new", 100)).rank).is_equal(2)


func test_top_keeps_ten_and_reports_the_record_that_left() -> void:
	for i in 10:
		records.insert(M.MARATHON, _rec("r%d" % i, (i + 1) * 100))

	var result := records.insert(M.MARATHON, _rec("top", 5000))

	assert_int(result.rank).is_equal(1)
	assert_str(result.evicted.id).is_equal("r0")
	assert_int(records.top(M.MARATHON).size()).is_equal(10)


func test_a_record_below_the_tenth_does_not_enter() -> void:
	for i in 10:
		records.insert(M.MARATHON, _rec("r%d" % i, (i + 1) * 100))

	var result := records.insert(M.MARATHON, _rec("low", 50))

	assert_int(result.rank).is_equal(0)
	assert_str(result.evicted.id).is_equal("low")
	assert_array(_ids(M.MARATHON)).not_contains(["low"])


func test_infinite_has_no_ranking() -> void:
	var result := records.insert(M.INFINITE, _rec("x", 999))
	assert_int(result.rank).is_equal(0)
	assert_array(records.top(M.INFINITE)).is_empty()


func test_round_trips_through_a_plain_dictionary() -> void:
	records.insert(M.SPRINT, _rec("s", 0, 50000, 40, 100))
	records.insert(M.ULTRA, _rec("u", 7000, 0, 20))

	var back := Records.from_dict(records.to_dict())

	assert_array(back.top(M.SPRINT)).is_equal(records.top(M.SPRINT))
	assert_array(back.top(M.ULTRA)).is_equal(records.top(M.ULTRA))
