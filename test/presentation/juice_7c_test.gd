extends GdUnitTestSuite
## Juice da fatia 7c: ActionText (linhas e animação), banners e celebrações no JuiceMap,
## TSpinHint, batimento do AudioDirector e partículas com alvo.


func before_test() -> void:
	TranslationServer.set_locale("pt_BR")


func _clear(lines: int, tspin := TSpin.NONE, b2b := false, combo := 0, pc := false) -> Dictionary:
	return {"lines": lines, "tspin": tspin, "b2b": b2b, "combo": combo, "perfect_clear": pc}


func _texts(d: Dictionary, chain := 0) -> Array:
	return ActionText.lines(d, chain).map(func(l: Array) -> String: return l[0])


func test_line_names_without_single() -> void:
	assert_array(_texts(_clear(1))).is_empty()
	assert_array(_texts(_clear(2))).is_equal(["DUPLA"])
	assert_array(_texts(_clear(3))).is_equal(["TRIPLA"])
	assert_array(_texts(_clear(4))).is_equal(["QUADRA"])


func test_tspins_name_the_spin_and_then_the_lines() -> void:
	assert_array(_texts(_clear(0, TSpin.FULL))).is_equal(["T-SPIN"])
	assert_array(_texts(_clear(1, TSpin.FULL))).is_equal(["T-SPIN", "SIMPLES"])
	assert_array(_texts(_clear(2, TSpin.FULL))).is_equal(["T-SPIN", "DUPLA"])
	assert_array(_texts(_clear(1, TSpin.MINI))).is_equal(["T-SPIN MINI", "SIMPLES"])


func test_b2b_shows_the_chain_and_combo_gets_its_own_line() -> void:
	assert_array(_texts(_clear(4, TSpin.NONE, true, 0), 1)).is_equal(["QUADRA", "B2B"])
	assert_array(_texts(_clear(4, TSpin.NONE, true, 0), 3)).is_equal(["QUADRA", "B2B X3"])
	assert_array(_texts(_clear(2, TSpin.NONE, false, 2))).is_equal(["DUPLA", "COMBO 2"])
	assert_array(_texts(_clear(1, TSpin.NONE, false, 1))).is_equal(["COMBO 1"])


func test_colors_follow_the_kind_of_clear() -> void:
	assert_that(ActionText.lines(_clear(4), 0)[0][1]).is_equal(Palette.QUAD_TEXT)
	assert_that(ActionText.lines(_clear(2, TSpin.FULL), 0)[0][1]).is_equal(Palette.TSPIN_TEXT)
	assert_that(ActionText.lines(_clear(2, TSpin.FULL), 0)[1][1]).is_equal(Palette.TSPIN_TEXT)
	assert_that(ActionText.lines(_clear(4, TSpin.NONE, true), 2)[1][1]).is_equal(Palette.B2B_TEXT)


func test_perfect_clear_is_not_in_the_side_text() -> void:
	assert_array(_texts(_clear(4, TSpin.NONE, false, 0, true))).is_equal(["QUADRA"])


func test_pose_slides_in_glints_holds_and_dissolves() -> void:
	assert_bool(ActionText.pose(0).dx < 0).is_true()
	assert_int(ActionText.pose(6).dx).is_equal(0)
	assert_bool(ActionText.pose(6).glint).is_true()
	assert_bool(ActionText.pose(7).glint).is_false()
	assert_float(ActionText.pose(40).alpha).is_equal(1.0)
	assert_bool(ActionText.pose(85).alpha < 1.0).is_true()
	assert_float(ActionText.pose(ActionText.FRAMES).alpha).is_equal(0.0)


func test_b2b_chain_counts_consecutive_b2b_clears() -> void:
	var chain := ActionText.Chain.new()
	assert_int(chain.on_clear(_clear(4))).is_equal(0)
	assert_int(chain.on_clear(_clear(4, TSpin.NONE, true))).is_equal(1)
	assert_int(chain.on_clear(_clear(2, TSpin.FULL, true))).is_equal(2)
	# T-spin sem linha não quebra nem soma.
	assert_int(chain.on_clear(_clear(0, TSpin.FULL))).is_equal(2)
	assert_int(chain.on_clear(_clear(1))).is_equal(0)


# --- JuiceMap: banners, celebrações e hold ------------------------------------------------------

const ALL_ON := {"shake": true, "flashes": true, "vibration": 100}


func _ev(type: int, data := {}) -> SimEvent:
	return SimEvent.new(type, data)


func _clear_ev(lines: int, pc := false) -> SimEvent:
	var d := _clear(lines, TSpin.NONE, false, 0, pc)
	d.rows = range(lines)
	d.cells = []
	for i in lines:
		d.cells.append([1, 1, 1, 1, 1, 1, 1, 1, 1, 1])
	return _ev(SimEvent.LINES_CLEARED, d)


func _kinds(events: Array[SimEvent]) -> Array:
	return JuiceMap.for_events(events, ALL_ON).map(func(e: Dictionary) -> String: return e.kind)


func _first(events: Array[SimEvent], kind: String) -> Dictionary:
	for e in JuiceMap.for_events(events, ALL_ON):
		if e.kind == kind:
			return e
	return {}


func test_perfect_clear_has_a_banner_and_its_own_celebration() -> void:
	var banner := _first([_clear_ev(4, true)], "banner")
	assert_str(banner.text).is_equal("PERFECT CLEAR")
	assert_float(banner.seconds).is_equal(2.0)
	assert_str(_first([_clear_ev(4, true)], "celebrate").type).is_equal("pc")
	assert_int(_kinds([_clear_ev(4, true)]).count("celebrate")).is_equal(1)


func test_quadra_celebrates_and_smaller_clears_do_not() -> void:
	assert_str(_first([_clear_ev(4)], "celebrate").type).is_equal("quad")
	assert_bool(_kinds([_clear_ev(3)]).has("celebrate")).is_false()
	assert_bool(_kinds([_clear_ev(4)]).has("banner")).is_false()


func test_level_up_shows_the_new_level() -> void:
	var banner := _first([_ev(SimEvent.LEVEL_UP, {"level": 5})], "banner")
	assert_str(banner.text).is_equal("NÍVEL 5")
	assert_float(banner.seconds).is_equal(1.0)


func test_hold_glows_and_a_denied_hold_shakes_the_panel() -> void:
	assert_bool(_kinds([_ev(SimEvent.HELD, {"kind": 0})]).has("hold_glow")).is_true()
	assert_bool(_kinds([_ev(SimEvent.HOLD_DENIED)]).has("hold_shake")).is_true()


# --- TSpinHint --------------------------------------------------------------------------------

func _tap(sim: Simulation, mask: int, times := 1) -> void:
	for i in times:
		sim.step(mask)
		sim.step(0)


func _wait(sim: Simulation, ticks: int) -> void:
	for i in ticks:
		sim.step(0)


## A mesma montagem do teste de T-spin da Simulação: o T fica pronto para girar no canto.
func _t_ready_to_spin() -> Simulation:
	var sim := Simulation.new(12345, Rules.v1(), MatchConfig.new())
	sim.step(0)
	_tap(sim, Commands.LEFT, 2)
	sim.step(Commands.HARD)
	_wait(sim, 6)
	_tap(sim, Commands.RIGHT, 4)
	sim.step(Commands.HARD)
	_wait(sim, 6)
	_tap(sim, Commands.HOLD)
	_tap(sim, Commands.LEFT, 3)
	return sim


func _kick_of(events: Array[SimEvent]) -> int:
	for e in events:
		if e.type == SimEvent.ROTATED:
			return e.data.kick
	return -1


func test_a_rotation_into_a_tspin_slot_is_hinted() -> void:
	var sim := _t_ready_to_spin()
	while sim.active_piece().y > 0:
		sim.step(Commands.SOFT)
	var events := sim.step(Commands.CW)
	assert_bool(TSpinHint.after_rotation(sim, _kick_of(events))).is_true()


func test_a_rotation_in_the_open_is_not_hinted() -> void:
	var sim := _t_ready_to_spin()
	var events := sim.step(Commands.CW)
	assert_bool(TSpinHint.after_rotation(sim, _kick_of(events))).is_false()


# --- Batimento do Perigo ------------------------------------------------------------------------

func test_heartbeat_signal_beats_once_a_second_during_danger_and_stops_after() -> void:
	var beats := [0]
	var count := func() -> void: beats[0] += 1
	AudioDirector.heartbeat.connect(count)
	AudioDirector.set_danger(true)
	for i in 5:
		AudioDirector._process(0.5)
	assert_int(beats[0]).is_equal(3)
	AudioDirector.set_danger(false)
	for i in 4:
		AudioDirector._process(0.5)
	assert_int(beats[0]).is_equal(3)
	AudioDirector.heartbeat.disconnect(count)


# --- Partículas com alvo (dissolução do Infinito) -----------------------------------------------

func test_a_targeted_particle_reaches_its_target_even_outside_the_board() -> void:
	var fx: FxLayer = auto_free(FxLayer.new())
	var target := Vector2(40, 20)  # uma estrela fora do Tabuleiro
	fx.spawn_to(Vector2(300, 300), target, Color.WHITE, 1.0)
	fx.advance(0.5)
	assert_int(fx.alive_count()).is_equal(1)
	fx.advance(0.49)
	assert_float(fx.particles()[0].pos.distance_to(target)).is_less(1.0)
	fx.advance(0.02)
	assert_int(fx.alive_count()).is_equal(0)
