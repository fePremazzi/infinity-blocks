extends GdUnitTestSuite
## Juice da fatia 7b: ClearAnimation (o Tabuleiro de antes da limpeza), Shake, JuiceMap e FxLayer.


func _board_with_gaps() -> Board:
	# Linhas 0 e 2 cheias (cores diferentes), linhas 1 e 3 com buracos, e um bloco solto na 4.
	var b := Board.new()
	for x in Board.WIDTH:
		b.set_cell(x, 0, 1 + x % 7)
		b.set_cell(x, 2, 7 - x % 7)
		if x != 4:
			b.set_cell(x, 1, 3)
		if x < 3:
			b.set_cell(x, 3, 5)
	b.set_cell(6, 4, 2)
	return b


func test_board_before_puts_the_cleared_rows_back_in_place() -> void:
	var before := _board_with_gaps()
	var after := Board.from_bytes(before.to_bytes())
	var rows := after.full_rows()
	var cells: Array = rows.map(func(y: int) -> Array[int]: return after.row_cells(y))
	after.clear_full_rows()
	var rebuilt := ClearAnimation.board_before(after, rows, cells)
	assert_array(Array(rebuilt.to_bytes())).is_equal(Array(before.to_bytes()))
	# O Tabuleiro de depois não muda: a Apresentação só lê.
	assert_int(after.cell(0, 0)).is_equal(3)


func _magnitudes(px: int, frames: int, dir: Vector2i) -> Array:
	var out := []
	for f in frames + 1:
		var o := Shake.offset(px, frames, f, dir)
		out.append(maxi(absi(o.x), absi(o.y)))
	return out


func test_shake_falls_linearly_in_whole_pixels_and_ends_at_zero() -> void:
	assert_array(_magnitudes(2, 10, Vector2i.ZERO)).is_equal([2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 0])
	assert_array(_magnitudes(3, 15, Vector2i.ZERO)).is_equal([3, 3, 3, 3, 3, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 0])


func test_hard_drop_shake_pushes_down_for_two_frames() -> void:
	assert_that(Shake.offset(1, 2, 0, Vector2i.DOWN)).is_equal(Vector2i(0, 1))
	assert_that(Shake.offset(1, 2, 1, Vector2i.DOWN)).is_equal(Vector2i(0, 1))
	assert_that(Shake.offset(1, 2, 2, Vector2i.DOWN)).is_equal(Vector2i.ZERO)


func test_free_shake_changes_side_every_frame() -> void:
	var a := Shake.offset(2, 10, 0, Vector2i.ZERO)
	var b := Shake.offset(2, 10, 1, Vector2i.ZERO)
	assert_bool(a != b).is_true()


func test_a_weaker_shake_does_not_cut_a_stronger_one() -> void:
	var s := Shake.new()
	s.start(3, 15)
	s.advance()
	s.start(1, 2, Vector2i.DOWN)
	assert_int(maxi(absi(s.current().x), absi(s.current().y))).is_equal(3)
	s.start(3, 15)
	assert_int(s.elapsed).is_equal(0)


# --- JuiceMap ---------------------------------------------------------------------------------

const ALL_ON := {"shake": true, "flashes": true, "vibration": 100}


func _ev(type: int, data := {}) -> SimEvent:
	return SimEvent.new(type, data)


func _clear(lines: int, tspin := TSpin.NONE, pc := false) -> SimEvent:
	var rows: Array[int] = []
	var cells: Array = []
	for y in lines:
		rows.append(y)
		cells.append([1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	return _ev(SimEvent.LINES_CLEARED, {"lines": lines, "tspin": tspin, "combo": 0, "b2b": false, "perfect_clear": pc, "rows": rows, "cells": cells})


func _of(effects: Array[Dictionary], kind: String) -> Array[Dictionary]:
	return effects.filter(func(e: Dictionary) -> bool: return e.kind == kind)


func _shake(events: Array[SimEvent], settings := ALL_ON) -> Array:
	var found := _of(JuiceMap.for_events(events, settings), "shake")
	return [] if found.is_empty() else [found[0].px, found[0].frames, found[0].dir]


func test_shake_table() -> void:
	assert_array(_shake([_ev(SimEvent.HARD_DROPPED, {"rows": 5}), _ev(SimEvent.LOCKED, {"kind": 0})])).is_equal([1, 2, Vector2i.DOWN])
	assert_array(_shake([_clear(4)])).is_equal([2, 10, Vector2i.ZERO])
	assert_array(_shake([_clear(2, TSpin.FULL)])).is_equal([2, 10, Vector2i.ZERO])
	assert_array(_shake([_clear(3, TSpin.FULL)])).is_equal([2, 10, Vector2i.ZERO])
	assert_array(_shake([_clear(4, TSpin.NONE, true)])).is_equal([3, 15, Vector2i.ZERO])
	assert_array(_shake([_ev(SimEvent.TOP_OUT, {"reason": "block_out"})])).is_equal([3, 15, Vector2i.ZERO])


func test_small_clears_do_not_shake() -> void:
	assert_array(_shake([_clear(1)])).is_empty()
	assert_array(_shake([_clear(3)])).is_empty()
	assert_array(_shake([_clear(1, TSpin.FULL)])).is_empty()
	assert_array(_shake([_clear(2, TSpin.MINI)])).is_empty()


func test_the_strongest_shake_of_the_tick_wins() -> void:
	var events: Array[SimEvent] = [_ev(SimEvent.HARD_DROPPED, {"rows": 3}), _ev(SimEvent.LOCKED, {"kind": 0}), _clear(4)]
	assert_array(_shake(events)).is_equal([2, 10, Vector2i.ZERO])
	assert_int(_of(JuiceMap.for_events(events, ALL_ON), "shake").size()).is_equal(1)


func test_shake_off_means_no_shake() -> void:
	var off := ALL_ON.duplicate()
	off.shake = false
	assert_array(_shake([_clear(4, TSpin.NONE, true)], off)).is_empty()
	assert_array(_shake([_ev(SimEvent.HARD_DROPPED, {"rows": 5})], off)).is_empty()


func test_clear_shatters_its_rows_bigger_for_quadra_and_pc_and_purple_for_tspin() -> void:
	var single: Dictionary = _of(JuiceMap.for_events([_clear(1)], ALL_ON), "shards")[0]
	assert_array(single.rows).is_equal([0])
	assert_bool(single.big).is_false()
	assert_bool(single.tspin).is_false()
	assert_bool(_of(JuiceMap.for_events([_clear(4)], ALL_ON), "shards")[0].big).is_true()
	assert_bool(_of(JuiceMap.for_events([_clear(2, TSpin.NONE, true)], ALL_ON), "shards")[0].big).is_true()
	assert_bool(_of(JuiceMap.for_events([_clear(2, TSpin.FULL)], ALL_ON), "shards")[0].tspin).is_true()


func test_tspin_without_lines_does_not_shatter() -> void:
	assert_array(_of(JuiceMap.for_events([_clear(0, TSpin.FULL)], ALL_ON), "shards")).is_empty()


func test_hard_drop_leaves_a_trail_and_dust() -> void:
	var cells: Array[Vector2i] = [Vector2i(3, 0), Vector2i(4, 0), Vector2i(4, 1), Vector2i(5, 0)]
	var effects := JuiceMap.for_events([_ev(SimEvent.HARD_DROPPED, {"rows": 7}), _ev(SimEvent.LOCKED, {"kind": 2, "cells": cells})], ALL_ON)
	assert_int(_of(effects, "trail")[0].rows).is_equal(7)
	assert_array(_of(effects, "trail")[0].cells).is_equal(cells)
	assert_array(_of(effects, "dust")[0].cells).is_equal(cells)
	assert_int(_of(effects, "lock_flash")[0].piece).is_equal(2)
	assert_array(_of(effects, "lock_flash")[0].cells).is_equal(cells)


func test_a_drop_of_zero_rows_has_no_trail() -> void:
	var effects := JuiceMap.for_events([_ev(SimEvent.HARD_DROPPED, {"rows": 0}), _ev(SimEvent.LOCKED, {"kind": 2})], ALL_ON)
	assert_array(_of(effects, "trail")).is_empty()


func _rumble(events: Array[SimEvent], vibration := 100) -> Array:
	var settings := ALL_ON.duplicate()
	settings.vibration = vibration
	var found := _of(JuiceMap.for_events(events, settings), "rumble")
	return [] if found.is_empty() else [found[0].strength, found[0].ms]


func test_only_strong_events_vibrate_scaled_by_the_setting() -> void:
	assert_array(_rumble([_ev(SimEvent.HARD_DROPPED, {"rows": 5})])).is_empty()
	assert_array(_rumble([_clear(3)])).is_empty()
	assert_array(_rumble([_clear(4)])).is_equal([0.6, 200])
	assert_array(_rumble([_clear(2, TSpin.FULL)])).is_equal([0.6, 200])
	assert_array(_rumble([_clear(1, TSpin.NONE, true)])).is_equal([1.0, 400])
	assert_array(_rumble([_ev(SimEvent.TOP_OUT, {"reason": "block_out"})])).is_equal([1.0, 500])
	assert_array(_rumble([_clear(4)], 50)).is_equal([0.3, 200])
	assert_array(_rumble([_clear(4)], 0)).is_empty()


# --- FxLayer ----------------------------------------------------------------------------------

func _fx() -> FxLayer:
	return auto_free(FxLayer.new())


func test_particles_are_capped_and_the_oldest_give_way() -> void:
	var fx := _fx()
	for i in FxLayer.CAP:
		fx.spawn(Vector2(i, 0), Vector2.ZERO, Color.RED, 1, 1.0)
	fx.spawn(Vector2(999, 0), Vector2.ZERO, Color.BLUE, 1, 1.0)
	assert_int(fx.alive_count()).is_equal(FxLayer.CAP)
	var xs: Array = fx.particles().map(func(p: Dictionary) -> float: return p.pos.x)
	assert_bool(xs.has(0.0)).is_false()
	assert_bool(xs.has(999.0)).is_true()


func test_particles_move_and_die_when_their_life_ends() -> void:
	var fx := _fx()
	fx.spawn(Vector2(300, 100), Vector2(0, -20), Color.WHITE, 1, 0.5)
	fx.advance(0.25)
	assert_float(fx.particles()[0].pos.y).is_equal_approx(95.0, 0.001)
	fx.advance(0.3)
	assert_int(fx.alive_count()).is_equal(0)


func test_particles_that_leave_the_board_and_frame_disappear() -> void:
	var fx := _fx()
	fx.spawn(Vector2(300, 100), Vector2(-2000, 0), Color.WHITE, 1, 5.0)
	fx.advance(0.1)
	assert_int(fx.alive_count()).is_equal(0)
