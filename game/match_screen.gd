extends Node2D
## Tela de uma Partida. A configuração vem da Seleção de modo (SceneRouter.params.config).
## Pausa (Esc/F1/Menu): Continuar · Reiniciar · Opções · Sair para o menu. Voltar tem contagem 3-2-1.
## As Opções da Pausa só têm Vídeo, Áudio e Acessibilidade.
## Segurar R/View por 0,5 s reinicia (não no Infinito). Na Maratona, depois de 2 min, pede confirmação.
## Perder o foco pausa; no Infinito, sem mostrar a pausa. No fim: salva e vai para os Resultados.

const RESTART_HOLD_SECONDS := 0.5
const RESUME_STEP_SECONDS := 0.5
## Na Maratona, reiniciar depois de 2 min de jogo pede confirmação.
const CONFIRM_AFTER_TICKS := 2 * 60 * 60
## Tempo mostrando o fim no Tabuleiro antes dos Resultados.
const END_SECONDS := 1.5
const M := MatchConfig.Mode

var _rules := Rules.v1()
var _config: MatchConfig
var _driver: Driver
var _tally: MatchTally
var _mapper := InputMapper.new()
var _board_view: BoardView
var _fx: FxLayer
var _shake := Shake.new()
var _hud: HudView
var _menu: VBoxContainer
## Opções abertas por cima da Pausa (null quando fechadas).
var _options: OptionsPanel
var _restart_held := 0.0
## Segundos que faltam na contagem de volta da pausa (0 = sem contagem).
var _resume_left := 0.0
## Pausa silenciosa do Infinito ao perder o foco.
var _silent_pause := false
var _ended := false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Palette.BACKGROUND)
	_config = SceneRouter.params.get("config", MatchConfig.new())
	_board_view = BoardView.new()
	_hud = HudView.new()
	_hud.rules = _rules
	_hud.next_count = Settings.data.get_value("next_count")
	_board_view.show_ghost = Settings.data.get_value("ghost")
	_fx = FxLayer.new()
	_board_view.fx = _fx
	AudioDirector.heartbeat.connect(_board_view.on_heartbeat)
	add_child(_board_view)
	add_child(_fx)
	add_child(_hud)
	_build_menu()
	_new_match()


func _new_match() -> void:
	if _driver != null:
		_abandon()
		_driver.queue_free()
	var seed_value := randi() & 0xFFFFFFFF
	var sim := Simulation.new(seed_value, _rules, _config)
	var replay := Replay.new(seed_value, _rules.rules_version, _config, ProjectSettings.get_setting("application/config/version", ""))
	_tally = MatchTally.new()
	_driver = Driver.new()
	_driver.start(sim, _mapper.read_mask, replay)
	_driver.sim_events.connect(_hud.on_sim_events)
	_driver.sim_events.connect(_board_view.on_sim_events)
	_driver.sim_events.connect(_on_sim_events)
	add_child(_driver)
	_board_view.simulation = sim
	_board_view.concealed = false
	_update_background(sim, true)
	_hud.simulation = sim
	_hud.mode = _config.mode
	_hud.overlay = HudView.Overlay.NONE
	_hud.concealed = false
	_resume_left = 0.0
	_hud.resume_count = 0
	_ended = false
	_show_menu([])
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


## A Região acompanha o progresso; no Infinito, a constelação ∞ acende com as linhas.
func _update_background(sim: Simulation, entering: bool) -> void:
	var region := Regions.for_progress(_config.mode, sim.level(), sim.lines(), sim.game_ticks(), _rules)
	if region != Background.region and not entering:
		AudioDirector.play("jump")
	Background.set_region(region, true)
	AudioDirector.music(region)
	Background.set_constellation(Regions.constellation_lit(sim.lines()) if _config.mode == M.INFINITE else 0)
	if entering:
		Background.pulse()


## A Partida em curso foi largada (reiniciar ou sair): só as Estatísticas contam.
func _abandon() -> void:
	var sim := _driver.simulation
	if not _ended and sim.game_ticks() > 0:
		SaveStore.abandon_match(sim, _tally)


func _on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	_tally.on_events(events)
	_play_juice(events)
	AudioDirector.on_sim_events(events)
	var in_danger := not _ended and Danger.active(_driver.simulation.board())
	AudioDirector.set_danger(in_danger)
	_board_view.danger = in_danger
	_update_background(_driver.simulation, false)
	for e in events:
		if e.type == SimEvent.LINES_CLEARED and e.data.lines > 0:
			Background.pulse()
		elif e.type == SimEvent.LEVEL_UP:
			Background.glow()
		if e.type == SimEvent.TOP_OUT:
			_hud.overlay = HudView.Overlay.GAME_OVER
			_end("RESULT_GAME_OVER")
		elif e.type == SimEvent.MODE_FINISHED:
			_hud.overlay = HudView.Overlay.VICTORY
			_end({M.MARATHON: "RESULT_VICTORY", M.ULTRA: "RESULT_TIME_UP"}.get(_config.mode, "RESULT_END"))


## Efeitos visuais e vibração dos eventos (JuiceMap), com as opções do momento.
func _play_juice(events: Array[SimEvent]) -> void:
	var flashes: bool = Settings.data.get_value("flashes")
	var effects := JuiceMap.for_events(events, {
		"shake": Settings.data.get_value("shake"), "flashes": flashes,
		"vibration": Settings.data.get_value("vibration"),
	})
	_board_view.flashes = flashes
	_fx.flashes = flashes
	_hud.flashes = flashes
	_board_view.apply(effects)
	_hud.apply(effects)
	for e in effects:
		match e.kind:
			"shake":
				_shake.start(e.px, e.frames, e.dir)
			"trail":
				_fx.trail(e.cells, e.rows, e.piece)
			"dust":
				_fx.dust(e.cells, e.piece)
			"celebrate":
				if e.type == "pc" and flashes:
					Background.star_burst()
			"rumble":
				for device in Input.get_connected_joypads():
					Input.start_joy_vibration(device, e.strength, e.strength, e.ms / 1000.0)


func _end(title: String) -> void:
	_ended = true
	AudioDirector.set_danger(false)
	_board_view.danger = false
	_check_replay()
	var saved := SaveStore.finish_match(_driver.simulation, _tally, _driver.replay)
	await get_tree().create_timer(END_SECONDS).timeout
	SceneRouter.goto(SceneRouter.RESULTS, {
		"config": _config, "record": saved.record, "rank": saved.rank, "title": title,
	})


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


# --- Menu da pausa -------------------------------------------------------------------------

func _build_menu() -> void:
	var layer := Control.new()
	layer.theme = UiKit.theme()
	layer.position = Vector2(BoardView.ORIGIN.x, 196)
	layer.size = Vector2(160, 140)
	add_child(layer)
	_menu = VBoxContainer.new()
	_menu.add_theme_constant_override("separation", 4)
	_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_menu)


func _show_menu(buttons: Array) -> void:
	for c in _menu.get_children():
		_menu.remove_child(c)
		c.queue_free()
	for b: Button in buttons:
		b.custom_minimum_size = Vector2(150, 0)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_menu.add_child(b)
	if not buttons.is_empty():
		buttons[0].grab_focus.call_deferred()


func _pause_buttons() -> Array:
	var buttons: Array = [UiKit.button(tr("PAUSE_CONTINUE"), _start_resume)]
	if _config.mode != M.INFINITE:
		buttons.append(UiKit.button(tr("ACT_RESTART"), _new_match))
	buttons.append(UiKit.button(tr("MENU_OPTIONS"), _open_options))
	buttons.append(UiKit.button(tr("PAUSE_QUIT"), _ask_quit))
	return buttons


func _open_options() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	_options = OptionsPanel.new()
	_options.in_match = true
	_options.closed.connect(_close_options.bind(layer))
	layer.add_child(_options)


func _close_options(layer: CanvasLayer) -> void:
	layer.queue_free()
	_options = null
	_pause()


func _ask_quit() -> void:
	if _config.mode == M.INFINITE:
		_quit_to_results()
		return
	_hud.overlay = HudView.Overlay.CONFIRM_QUIT
	_show_menu([UiKit.button(tr("PAUSE_NO"), _pause), UiKit.button(tr("PAUSE_YES_QUIT"), _quit_to_menu)])


func _quit_to_menu() -> void:
	_abandon()
	_ended = true
	SceneRouter.goto(SceneRouter.MENU)


## O Infinito não tem fim: sair mostra os Resultados (linhas, Peças e tempo), sem recorde.
func _quit_to_results() -> void:
	_ended = true
	var sim := _driver.simulation
	_tally.add_to(SaveStore.stats, sim)
	SaveStore.save_all()
	SceneRouter.goto(SceneRouter.RESULTS, {
		"config": _config, "record": _tally.record(sim, "", "", ""), "rank": 0, "title": "RESULT_END",
	})


# --- Pausa, contagem e reinício --------------------------------------------------------------

func _process(delta: float) -> void:
	# O tremor mexe só no Tabuleiro e nas partículas, em pixels inteiros.
	var offset := Vector2(_shake.current())
	_board_view.position = offset
	_fx.position = offset
	_shake.advance()
	if _ended or _options != null:
		return
	if _hud.overlay == HudView.Overlay.CONFIRM_RESTART:
		if Input.is_action_just_pressed("restart"):
			_new_match()
		return
	_update_resume(delta)
	_update_restart(delta)


## Pausa por evento (não por polling): o Esc que as Opções da Pausa usaram para fechar já foi
## consumido por elas e não chega aqui.
func _unhandled_input(event: InputEvent) -> void:
	if _ended or _options != null or not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if _hud.overlay in [HudView.Overlay.PAUSED, HudView.Overlay.CONFIRM_RESTART]:
		_start_resume()
	else:
		_pause()


func _update_resume(delta: float) -> void:
	if _resume_left <= 0.0:
		return
	_resume_left -= delta
	if _resume_left <= 0.0:
		_resume_left = 0.0
		_driver.paused = false
		_hud.resume_count = 0
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		_hud.resume_count = ceili(_resume_left / RESUME_STEP_SECONDS)


func _update_restart(delta: float) -> void:
	if _config.mode == M.INFINITE or not Input.is_action_pressed("restart"):
		_restart_held = 0.0
	else:
		_restart_held += delta
		if _restart_held >= RESTART_HOLD_SECONDS:
			_restart_held = 0.0
			if _needs_confirmation():
				_pause()
				_hud.overlay = HudView.Overlay.CONFIRM_RESTART
				_show_menu([])
			else:
				_new_match()
	_hud.restart_progress = _restart_held / RESTART_HOLD_SECONDS


func _needs_confirmation() -> bool:
	var sim := _driver.simulation
	return _config.mode == M.MARATHON and sim.game_ticks() >= CONFIRM_AFTER_TICKS


func _pause() -> void:
	_driver.paused = true
	AudioDirector.set_paused(true)
	_resume_left = 0.0
	_hud.resume_count = 0
	_hud.overlay = HudView.Overlay.PAUSED
	# Na Maratona, no Sprint e no Ultra, a pausa esconde o Tabuleiro, o hold e as próximas.
	var conceal := _config.mode != M.INFINITE
	_board_view.concealed = conceal
	_hud.concealed = conceal
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show_menu(_pause_buttons())


func _start_resume() -> void:
	AudioDirector.set_paused(false)
	_hud.overlay = HudView.Overlay.NONE
	_board_view.concealed = false
	_hud.concealed = false
	_show_menu([])
	if _config.mode == M.INFINITE:
		_driver.paused = false
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		return
	_resume_left = 3 * RESUME_STEP_SECONDS
	_hud.resume_count = 3


func _notification(what: int) -> void:
	if _driver == null or _ended:
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and _hud.overlay == HudView.Overlay.NONE:
		if _config.mode == M.INFINITE:
			_silent_pause = true
			_driver.paused = true
		else:
			_pause()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN and _silent_pause:
		_silent_pause = false
		_driver.paused = false
