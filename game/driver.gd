class_name Driver
extends Node
## Avança a Simulação 1 tick por frame de física (60/s) e repassa os eventos à Apresentação.

signal sim_events(tick: int, events: Array[SimEvent])

var simulation: Simulation
var paused := false
var _mask_source: Callable


func start(sim: Simulation, mask_source: Callable) -> void:
	simulation = sim
	_mask_source = mask_source


func _physics_process(_delta: float) -> void:
	if paused or simulation == null:
		return
	var events := simulation.step(_mask_source.call())
	sim_events.emit(simulation.tick(), events)
