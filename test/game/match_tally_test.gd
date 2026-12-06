extends GdUnitTestSuite
## MatchTally: conta a Partida a partir dos eventos da Simulação e, no fim, gera o registro
## de recorde e soma nas Estatísticas (ticket 17).

const M := MatchConfig.Mode

var tally: MatchTally


func before_test() -> void:
	tally = MatchTally.new()


func _clear(lines: int, tspin := TSpin.NONE, b2b := false, combo := 0, pc := false) -> SimEvent:
	return SimEvent.new(SimEvent.LINES_CLEARED, {
		"lines": lines, "tspin": tspin, "b2b": b2b, "combo": combo, "perfect_clear": pc,
		"points": 0, "sent": 0, "canceled": 0,
	})


func _feed(events: Array) -> void:
	var typed: Array[SimEvent] = []
	typed.assign(events)
	tally.on_events(typed)


func test_counts_quads_tspins_by_kind_and_perfect_clears() -> void:
	_feed([_clear(4), _clear(4, TSpin.NONE, true), _clear(2, TSpin.FULL), _clear(0, TSpin.FULL),
		_clear(1, TSpin.MINI), _clear(3, TSpin.FULL), _clear(1, TSpin.NONE, false, 0, true)])

	assert_int(tally.quads).is_equal(2)
	assert_dict(tally.tspins).is_equal({"zero": 1, "mini": 1, "single": 0, "double": 1, "triple": 1})
	assert_int(tally.tspin_total()).is_equal(4)
	assert_int(tally.perfect_clears).is_equal(1)


func test_tracks_the_highest_combo() -> void:
	_feed([_clear(1, TSpin.NONE, false, 0), _clear(1, TSpin.NONE, false, 1), _clear(1, TSpin.NONE, false, 2),
		_clear(1, TSpin.NONE, false, 0), _clear(1, TSpin.NONE, false, 1)])
	assert_int(tally.max_combo).is_equal(2)


# Sequência de B2B: quantas limpezas difíceis seguidas ganharam o bônus. Uma limpeza comum zera.
func test_tracks_the_longest_back_to_back_streak() -> void:
	_feed([_clear(4), _clear(4, TSpin.NONE, true), _clear(2, TSpin.FULL, true), _clear(1),
		_clear(4), _clear(4, TSpin.NONE, true), _clear(0, TSpin.FULL)])
	assert_int(tally.max_b2b).is_equal(2)


func _played_sprint() -> Simulation:
	var config := MatchConfig.new()
	config.mode = M.SPRINT
	var sim := Simulation.new(12345, Rules.v1(), config)
	for t in 120:
		tally.on_events(sim.step(Commands.HARD if t % 20 == 19 else 0))
	assert_bool(sim.is_topped_out()).is_false()
	return sim


func test_record_has_every_field_of_the_ticket() -> void:
	var sim := _played_sprint()

	var rec := tally.record(sim, "2026-12-05T10:00:00Z", "ab12", "0.1.0")

	assert_dict(rec).contains_keys(["id", "mode", "score", "level", "start_level", "lines", "time_ms",
		"pieces", "quads", "tspins", "max_combo", "date", "rules_version", "game_version", "replay"])
	assert_str(rec.id).is_equal("ab12")
	assert_int(rec.mode).is_equal(M.SPRINT)
	assert_int(rec.pieces).is_equal(sim.pieces())
	# 120 ticks de jogo (sem contagem) = 2 s.
	assert_int(rec.time_ms).is_equal(2000)
	assert_str(rec.date).is_equal("2026-12-05T10:00:00Z")
	assert_int(rec.rules_version).is_equal(1)
	assert_str(rec.replay).is_equal("")


func test_adds_the_match_to_lifetime_statistics() -> void:
	var stats := Stats.new()
	_feed([_clear(4), _clear(4, TSpin.NONE, true), _clear(2, TSpin.FULL, false, 3)])
	var sim := _played_sprint()

	tally.add_to(stats, sim)
	tally.add_to(stats, sim)

	assert_int(stats.data.matches.sprint).is_equal(2)
	assert_int(stats.data.matches.marathon).is_equal(0)
	assert_int(stats.data.pieces).is_equal(2 * sim.pieces())
	assert_int(stats.data.lines).is_equal(2 * sim.lines())
	assert_int(stats.data.time_ms).is_equal(4000)
	assert_int(stats.data.quads).is_equal(4)
	assert_int(stats.data.tspins.double).is_equal(2)
	assert_int(stats.data.max_combo).is_equal(3)
	assert_int(stats.data.max_b2b).is_equal(1)


func test_statistics_round_trip_and_fill_missing_keys() -> void:
	var stats := Stats.from_dict({"lines": 7, "matches": {"ultra": 2}})
	assert_int(stats.data.lines).is_equal(7)
	assert_int(stats.data.matches.ultra).is_equal(2)
	assert_int(stats.data.matches.infinite).is_equal(0)
	assert_int(stats.data.tspins.mini).is_equal(0)
