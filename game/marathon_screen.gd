extends Node2D
## Tela de jogo da Maratona (fatia 3): começa direto no nível 1.
## Ações de interface: pausar (Esc/F1/Menu), segurar R/View por 1 s para reiniciar.
## Perder o foco da janela pausa.

const RESTART_HOLD_SECONDS := 1.0

var _driver: Driver
var _mapper := InputMapper.new()
var _board_view: BoardView
var _hud: HudView
var _restart_held := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Palette.BACKGROUND)
	_board_view = BoardView.new()
	_hud = HudView.new()
	add_child(_board_view)
	add_child(_hud)
	_new_match()


func _new_match() -> void:
	if _driver != null:
		_driver.queue_free()
	var config := MatchConfig.new()
	config.mode = MatchConfig.Mode.MARATHON
	var sim := Simulation.new(randi() & 0xFFFFFFFF, Rules.v1(), config)
	_driver = Driver.new()
	_driver.start(sim, _mapper.read_mask)
	_driver.sim_events.connect(_hud.on_sim_events)
	_driver.sim_events.connect(_on_sim_events)
	add_child(_driver)
	_board_view.simulation = sim
	_hud.simulation = sim
	_hud.overlay = HudView.Overlay.NONE


func _on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.TOP_OUT:
			_hud.overlay = HudView.Overlay.GAME_OVER
		elif e.type == SimEvent.MODE_FINISHED:
			_hud.overlay = HudView.Overlay.VICTORY


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		_set_paused(not _driver.paused)
	if Input.is_action_pressed("restart"):
		_restart_held += delta
		if _restart_held >= RESTART_HOLD_SECONDS:
			_restart_held = 0.0
			_new_match()
	else:
		_restart_held = 0.0
	_hud.restart_progress = _restart_held / RESTART_HOLD_SECONDS


func _set_paused(value: bool) -> void:
	if _hud.overlay in [HudView.Overlay.GAME_OVER, HudView.Overlay.VICTORY]:
		return
	_driver.paused = value
	_hud.overlay = HudView.Overlay.PAUSED if value else HudView.Overlay.NONE


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _driver != null:
		_set_paused(true)
