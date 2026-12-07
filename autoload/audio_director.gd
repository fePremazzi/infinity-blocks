extends Node
## Áudio do jogo (ticket 11): música por Região com crossfade, jingles, SFX dos eventos da
## Simulação e dos menus, e o Perigo (passa-baixa na música + batimento em loop). A Pausa abafa a
## música com o mesmo filtro. Arquivo que ainda não existe fica em silêncio.
##
## Onde os sons ficam:
##   assets/audio/sfx/sfx_<id>.wav                  sintetizados (tools/audio/sfxr.py)
##   assets/audio/sfx/thirdparty/sfx_<id>.wav       Kenney, convertidos por tools/audio/convert.ps1
##   assets/audio/music/thirdparty/mus_<slot>.ogg   música (slots: menu e as 6 Regiões)

## Cada batida do Perigo, mesmo sem o som: a moldura do Tabuleiro pulsa junto (ticket 15).
signal heartbeat

const CROSSFADE_SECONDS := 1.0
const SILENT_DB := -60.0
const MUFFLE_HZ := 900.0
const OPEN_HZ := 20500.0
const MUFFLE_SECONDS := 0.6
const HEARTBEAT_SECONDS := 1.0
const SFX_VOICES := 12
## No máximo 2 vozes do som de mover ao mesmo tempo (ticket 11).
const MOVE_VOICES := 2
const QUIT_DELAY_SECONDS := 0.1

var music_slot := ""
var _music: Array[AudioStreamPlayer] = []
var _current := 0
var _sfx: Array[AudioStreamPlayer] = []
var _streams := {}
var _lowpass: AudioEffectLowPassFilter
var _paused := false
var _danger := false
var _heartbeat_left := 0.0
var _filter_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Music"
		p.volume_db = SILENT_DB
		add_child(p)
		_music.append(p)
	for i in SFX_VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx.append(p)
	var bus := AudioServer.get_bus_index("Music")
	if bus >= 0:
		_lowpass = AudioEffectLowPassFilter.new()
		_lowpass.cutoff_hz = OPEN_HZ
		AudioServer.add_bus_effect(bus, _lowpass)


## Fechar o jogo passa por aqui (botão SAIR e o X da janela): para o áudio e espera a thread de
## áudio largar as faixas antes de sair; sair com música tocando faz o Godot acusar recurso vazado.
func quit_game() -> void:
	for p in _music + _sfx:
		p.stop()
	await get_tree().create_timer(QUIT_DELAY_SECONDS, true, false, true).timeout
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


# --- Música ---------------------------------------------------------------------------------

## Troca a faixa com crossfade (menu ou o id de uma Região). A mesma faixa continua tocando.
func music(slot: String) -> void:
	if slot == music_slot:
		return
	music_slot = slot
	var stream := _stream("res://assets/audio/music/thirdparty/mus_%s.ogg" % slot)
	var old := _music[_current]
	_current = 1 - _current
	var new := _music[_current]
	var tween := create_tween().set_parallel()
	tween.tween_property(old, "volume_db", SILENT_DB, CROSSFADE_SECONDS)
	if stream != null:
		if stream is AudioStreamOggVorbis:
			stream.loop = true
		new.stream = stream
		new.volume_db = SILENT_DB
		new.play()
		tween.tween_property(new, "volume_db", 0.0, CROSSFADE_SECONDS)
	tween.chain().tween_callback(old.stop)


func set_paused(paused: bool) -> void:
	_paused = paused
	_update_filter()


## Perigo: a música abafa aos poucos e o batimento grave toca em loop até o Perigo passar.
func set_danger(active: bool) -> void:
	if active == _danger:
		return
	_danger = active
	_heartbeat_left = 0.0
	_update_filter()


func _update_filter() -> void:
	if _lowpass == null:
		return
	if _filter_tween != null:
		_filter_tween.kill()
	_filter_tween = create_tween()
	_filter_tween.tween_property(_lowpass, "cutoff_hz", MUFFLE_HZ if _paused or _danger else OPEN_HZ, MUFFLE_SECONDS)


func _process(delta: float) -> void:
	if not _danger or _paused:
		return
	_heartbeat_left -= delta
	if _heartbeat_left <= 0.0:
		_heartbeat_left = HEARTBEAT_SECONDS
		heartbeat.emit()
		play("heartbeat")


# --- Efeitos --------------------------------------------------------------------------------

## Sons dos eventos de um tick da Simulação.
func on_sim_events(events: Array[SimEvent]) -> void:
	for id in SoundMap.for_events(events):
		if id.begins_with("combo_"):
			play("combo", Pentatonic.pitch_scale(int(id.trim_prefix("combo_"))))
		else:
			play(id)


func play(id: String, pitch := 1.0) -> void:
	if id == "move" and not Settings.data.get_value("move_sound"):
		return
	var stream := _sfx_stream(id)
	if stream == null:
		return
	if id == "move" and _sfx.filter(func(p: AudioStreamPlayer) -> bool: return p.playing and p.get_meta("id", "") == "move").size() >= MOVE_VOICES:
		return
	var player := _free_voice()
	player.stream = stream
	player.pitch_scale = pitch
	player.set_meta("id", id)
	player.play()


func _free_voice() -> AudioStreamPlayer:
	for p in _sfx:
		if not p.playing:
			return p
	# Todas ocupadas: reaproveita a que está tocando há mais tempo.
	var oldest := _sfx[0]
	for p in _sfx:
		if p.get_playback_position() > oldest.get_playback_position():
			oldest = p
	return oldest


func _sfx_stream(id: String) -> AudioStream:
	for path in ["res://assets/audio/sfx/sfx_%s.wav" % id, "res://assets/audio/sfx/thirdparty/sfx_%s.wav" % id]:
		var s := _stream(path)
		if s != null:
			return s
	return null


func _stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	return _streams[path]
