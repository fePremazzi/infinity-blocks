extends GdUnitTestSuite
## Driver: um step da Simulação por frame de física, repassando os eventos.

var ticks: Array[int] = []


## A máscara vale a partir do 2º tick (o 1º é o do spawn).
func _driver(mask: int) -> Driver:
	ticks.clear()
	var sim := Simulation.new(12345, Rules.v1(), MatchConfig.new())
	var driver: Driver = auto_free(Driver.new())
	driver.start(sim, func() -> int: return mask if sim.tick() >= 1 else 0)
	driver.sim_events.connect(func(tick: int, _events: Array[SimEvent]) -> void: ticks.append(tick))
	add_child(driver)
	return driver


func _physics_frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func test_steps_once_per_physics_frame_with_consecutive_ticks() -> void:
	var driver := _driver(0)
	await _physics_frames(10)
	assert_int(ticks.size()).is_greater_equal(9)
	for i in ticks.size():
		assert_int(ticks[i]).is_equal(i + 1)
	assert_int(driver.simulation.tick()).is_equal(ticks.size())


func test_mask_source_reaches_the_simulation() -> void:
	var driver := _driver(Commands.HARD)
	await _physics_frames(3)
	assert_int(driver.simulation.score()).is_equal(2 * 19)


func test_paused_driver_does_not_step() -> void:
	var driver := _driver(0)
	await _physics_frames(3)
	driver.paused = true
	var before := driver.simulation.tick()
	await _physics_frames(5)
	assert_int(driver.simulation.tick()).is_equal(before)


func test_records_every_tick_into_the_replay() -> void:
	var sim := Simulation.new(12345, Rules.v1(), MatchConfig.new())
	var replay := Replay.new(12345, 1, MatchConfig.new())
	var driver: Driver = auto_free(Driver.new())
	driver.start(sim, func() -> int: return Commands.HARD if sim.tick() % 2 == 1 else 0, replay)
	add_child(driver)
	await _physics_frames(20)
	driver.paused = true

	replay.final_hash = sim.state_hash()

	assert_int(replay.total_ticks()).is_equal(sim.tick())
	assert_bool(replay.verify(Rules.v1())).is_true()
