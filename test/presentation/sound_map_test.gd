extends GdUnitTestSuite
## SoundMap: eventos da Simulação -> sons. Pentatonic: a escala do combo. Danger: pilha perto do topo.


func _ev(type: int, data := {}) -> SimEvent:
	return SimEvent.new(type, data)


func _clear(lines: int, tspin := TSpin.NONE, combo := 0, b2b := false, pc := false) -> SimEvent:
	return _ev(SimEvent.LINES_CLEARED, {"lines": lines, "tspin": tspin, "combo": combo, "b2b": b2b, "perfect_clear": pc})


func _ids(events: Array[SimEvent]) -> Array[String]:
	return SoundMap.for_events(events)


func test_piece_actions() -> void:
	assert_array(_ids([_ev(SimEvent.MOVED)])).is_equal(["move"])
	assert_array(_ids([_ev(SimEvent.ROTATED)])).is_equal(["rotate"])
	assert_array(_ids([_ev(SimEvent.HELD)])).is_equal(["hold"])
	assert_array(_ids([_ev(SimEvent.LOCKED)])).is_equal(["lock"])


func test_hard_drop_covers_the_lock_of_the_same_tick() -> void:
	assert_array(_ids([_ev(SimEvent.HARD_DROPPED), _ev(SimEvent.LOCKED)])).is_equal(["hard_drop"])


func test_clears_get_heavier_with_more_lines() -> void:
	assert_array(_ids([_clear(1)])).is_equal(["clear_1"])
	assert_array(_ids([_clear(4)])).is_equal(["clear_4"])


func test_tspins() -> void:
	assert_array(_ids([_clear(0, TSpin.FULL)])).is_equal(["tspin"])
	assert_array(_ids([_clear(2, TSpin.FULL)])).is_equal(["tspin_clear"])
	assert_array(_ids([_clear(1, TSpin.MINI)])).is_equal(["tspin_mini"])


func test_combo_b2b_and_perfect_clear_layer_on_top() -> void:
	assert_array(_ids([_clear(4, TSpin.NONE, 3, true, true)])).is_equal(["clear_4", "combo_3", "b2b", "perfect_clear"])


func test_progress_and_end() -> void:
	assert_array(_ids([_ev(SimEvent.COUNTDOWN, {"n": 3})])).is_equal(["count"])
	assert_array(_ids([_ev(SimEvent.COUNTDOWN, {"n": 0})])).is_equal(["go"])
	assert_array(_ids([_ev(SimEvent.LEVEL_UP, {"level": 2})])).is_equal(["level_up"])
	assert_array(_ids([_ev(SimEvent.TOP_OUT)])).is_equal(["jingle_game_over"])
	assert_array(_ids([_ev(SimEvent.MODE_FINISHED)])).is_equal(["jingle_victory"])
	assert_array(_ids([_ev(SimEvent.BOARD_DISSOLVED)])).is_equal(["dissolve"])


func test_combo_climbs_the_pentatonic_scale_and_stops_after_the_eighth_step() -> void:
	assert_array([1, 2, 3, 4, 5, 6, 7, 8].map(Pentatonic.semitones)).is_equal([0, 2, 4, 7, 9, 12, 14, 16])
	assert_int(Pentatonic.semitones(12)).is_equal(16)


func test_danger_when_the_stack_reaches_the_top_four_visible_rows() -> void:
	var board := Board.new()
	assert_bool(Danger.active(board)).is_false()
	board.set_cell(3, 15, 1)
	assert_bool(Danger.active(board)).is_false()
	board.set_cell(3, 16, 1)
	assert_bool(Danger.active(board)).is_true()


func test_audio_director_plays_known_sounds_and_ignores_missing_ones() -> void:
	AudioDirector.play("clear_4")
	AudioDirector.play("som_que_nao_existe")
	var ids: Array = AudioDirector._sfx.filter(func(p: AudioStreamPlayer) -> bool: return p.stream != null).map(func(p: AudioStreamPlayer) -> String: return p.get_meta("id", ""))
	assert_array(ids).contains(["clear_4"])
	assert_array(ids).not_contains(["som_que_nao_existe"])
	AudioDirector.music("menu")
	assert_str(AudioDirector.music_slot).is_equal("menu")
