class_name Driver
extends Node
## Avança a Simulação 1 tick por frame de física (60/s) e repassa os eventos à Apresentação.
## Com um Replay, grava os Comandos de cada tick antes de aplicá-los.

signal sim_events(tick: int, events: Array[SimEvent])

var simulation: Simulation
var replay: Replay
var paused := false
var _mask_source: Callable


func start(sim: Simulation, mask_source: Callable, p_replay: Replay = null) -> void:
	simulation = sim
	_mask_source = mask_source
	replay = p_replay


func _physics_process(_delta: float) -> void:
	if paused or simulation == null or simulation.is_topped_out() or simulation.is_finished():
		return
	var mask: int = _mask_source.call()
	if replay != null:
		replay.record(mask)
	var events := simulation.step(mask)
	sim_events.emit(simulation.tick(), events)
