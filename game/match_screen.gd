extends Node2D
## Tela de uma Partida. Até os menus (fatia 5), o modo e o nível vêm da linha de comando:
##   godot -- --mode=sprint --level=5     (maratona | sprint | ultra | infinito)
## Ações de interface: pausar (Esc/F1/Menu); voltar da pausa tem contagem 3-2-1.
## Segurar R/View por 0,5 s reinicia (não no Infinito). Na Maratona, depois de 2 min, pede confirmação.
## Perder o foco da janela pausa. Em build de debug, o Replay é conferido no fim da Partida.

const RESTART_HOLD_SECONDS := 0.5
const RESUME_STEP_SECONDS := 0.5
## Na Maratona, reiniciar depois de 2 min de jogo pede confirmação.
const CONFIRM_AFTER_TICKS := 2 * 60 * 60
const MODE_ARGS := {
	"maratona": MatchConfig.Mode.MARATHON, "sprint": MatchConfig.Mode.SPRINT,
	"ultra": MatchConfig.Mode.ULTRA, "infinito": MatchConfig.Mode.INFINITE,
}

var _rules := Rules.v1()
var _config: MatchConfig
var _driver: Driver
var _mapper := InputMapper.new()
var _board_view: BoardView
var _hud: HudView
var _restart_held := 0.0
## Segundos que faltam na contagem de volta da pausa (0 = sem contagem).
var _resume_left := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Palette.BACKGROUND)
	_config = _config_from_args(OS.get_cmdline_user_args())
	_board_view = BoardView.new()
	_hud = HudView.new()
	_hud.rules = _rules
	add_child(_board_view)
	add_child(_hud)
	_new_match()


static func _config_from_args(args: PackedStringArray) -> MatchConfig:
	var config := MatchConfig.new()
	config.countdown = true
	for arg in args:
		if arg.begins_with("--mode="):
			config.mode = MODE_ARGS.get(arg.trim_prefix("--mode="), MatchConfig.Mode.MARATHON)
		elif arg.begins_with("--level="):
			config.start_level = clampi(arg.trim_prefix("--level=").to_int(), 1, 15)
	return config


func _new_match() -> void:
	if _driver != null:
		_driver.queue_free()
	var seed_value := randi() & 0xFFFFFFFF
	var sim := Simulation.new(seed_value, _rules, _config)
	var replay := Replay.new(seed_value, _rules.rules_version, _config, ProjectSettings.get_setting("application/config/version", ""))
	_driver = Driver.new()
	_driver.start(sim, _mapper.read_mask, replay)
	_driver.sim_events.connect(_hud.on_sim_events)
	_driver.sim_events.connect(_board_view.on_sim_events)
	_driver.sim_events.connect(_on_sim_events)
	add_child(_driver)
	_board_view.simulation = sim
	_hud.simulation = sim
	_hud.mode = _config.mode
	_hud.overlay = HudView.Overlay.NONE
	_resume_left = 0.0


func _on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.TOP_OUT:
			_hud.overlay = HudView.Overlay.GAME_OVER
			_check_replay()
		elif e.type == SimEvent.MODE_FINISHED:
			_hud.overlay = HudView.Overlay.VICTORY
			_check_replay()


## Debug: joga o Replay gravado de novo e compara o estado final. Pega não-determinismo jogando.
func _check_replay() -> void:
	if not OS.is_debug_build():
		return
	var replay := _driver.replay
	replay.final_hash = _driver.simulation.state_hash()
	var bytes := replay.encode()
	var back := Replay.decode(bytes)
	if back != null and back.verify(_rules):
		print("Replay OK: %d ticks, %d bytes" % [replay.total_ticks(), bytes.size()])
	else:
		push_error("Replay divergiu: seed %d, %d ticks" % [replay.seed, replay.total_ticks()])


func _process(delta: float) -> void:
	if _hud.overlay == HudView.Overlay.CONFIRM_RESTART:
		if Input.is_action_just_pressed("restart"):
			_new_match()
		elif Input.is_action_just_pressed("pause"):
			_hud.overlay = HudView.Overlay.NONE
			_start_resume()
		return
	if Input.is_action_just_pressed("pause"):
		if _hud.overlay == HudView.Overlay.PAUSED:
			_start_resume()
		else:
			_pause()
	_update_resume(delta)
	_update_restart(delta)


func _update_resume(delta: float) -> void:
	if _resume_left <= 0.0:
		return
	_resume_left -= delta
	if _resume_left <= 0.0:
		_resume_left = 0.0
		_driver.paused = false
		_hud.resume_count = 0
	else:
		_hud.resume_count = ceili(_resume_left / RESUME_STEP_SECONDS)


func _update_restart(delta: float) -> void:
	if _config.mode == MatchConfig.Mode.INFINITE or not Input.is_action_pressed("restart"):
		_restart_held = 0.0
	else:
		_restart_held += delta
		if _restart_held >= RESTART_HOLD_SECONDS:
			_restart_held = 0.0
			if _needs_confirmation():
				_driver.paused = true
				_resume_left = 0.0
				_hud.resume_count = 0
				_hud.overlay = HudView.Overlay.CONFIRM_RESTART
			else:
				_new_match()
	_hud.restart_progress = _restart_held / RESTART_HOLD_SECONDS


func _needs_confirmation() -> bool:
	var sim := _driver.simulation
	return (_config.mode == MatchConfig.Mode.MARATHON and not sim.is_topped_out()
			and not sim.is_finished() and sim.game_ticks() >= CONFIRM_AFTER_TICKS)


func _is_over() -> bool:
	return _hud.overlay in [HudView.Overlay.GAME_OVER, HudView.Overlay.VICTORY]


func _pause() -> void:
	if _is_over():
		return
	_driver.paused = true
	_resume_left = 0.0
	_hud.resume_count = 0
	_hud.overlay = HudView.Overlay.PAUSED


func _start_resume() -> void:
	_hud.overlay = HudView.Overlay.NONE
	_resume_left = 3 * RESUME_STEP_SECONDS
	_hud.resume_count = 3


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _driver != null and _hud.overlay == HudView.Overlay.NONE:
		_pause()
