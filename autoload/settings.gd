extends CanvasLayer
## Opções do jogador em user://settings.cfg (ticket 17). Carrega ao abrir, aplica vídeo, áudio e
## idioma, e salva ao sair das Opções e no primeiro boot. Também desenha o contador de FPS.

const FILE := "settings.cfg"
const BASE_SIZE := Vector2i(640, 360)
const BUSES := {"master_volume": "Master", "music_volume": "Music", "sfx_volume": "SFX"}

var files := SaveFiles.new("user://")
var data := GameSettings.new()
var bindings := Bindings.defaults()
var _fps: Label


func _ready() -> void:
	layer = 101
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fps = Label.new()
	_fps.position = Vector2(4, 2)
	_fps.add_theme_font_override("font", UiKit.MONOGRAM)
	_fps.add_theme_font_size_override("font_size", UiKit.TEXT)
	_fps.add_theme_color_override("font_color", Palette.LABEL)
	add_child(_fps)
	var cfg := files.load_config(FILE)
	data = GameSettings.from_config(cfg)
	bindings = Bindings.from_config(cfg)
	bindings.apply_to_input_map()
	apply()


func _process(_delta: float) -> void:
	if _fps.visible:
		_fps.text = "%d FPS" % Engine.get_frames_per_second()


func save() -> void:
	var cfg := data.to_config()
	bindings.to_config(cfg)
	files.save_config(FILE, cfg)


## Leva tudo o que não é da Partida para o motor: idioma, volumes, janela, VSync e FPS.
func apply() -> void:
	TranslationServer.set_locale(data.get_value("language"))
	for key: String in BUSES:
		var bus := AudioServer.get_bus_index(BUSES[key])
		if bus >= 0:
			var volume: int = data.get_value(key)
			AudioServer.set_bus_mute(bus, volume == 0)
			AudioServer.set_bus_volume_db(bus, linear_to_db(volume / 100.0))
	_fps.visible = data.get_value("show_fps")
	BlockPainter.colorblind = data.get_value("colorblind")
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if data.get_value("vsync") else DisplayServer.VSYNC_DISABLED)
	_apply_window()


func _apply_window() -> void:
	var window := get_window()
	match data.get_value("window_mode"):
		GameSettings.BORDERLESS:
			window.mode = Window.MODE_FULLSCREEN
		GameSettings.EXCLUSIVE:
			window.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		_:
			window.mode = Window.MODE_WINDOWED
			window.size = BASE_SIZE * window_scale()
			window.move_to_center()


## Escala da janela: a escolhida, limitada ao que cabe no monitor; 0 (automático) é a maior que cabe.
func window_scale() -> int:
	var chosen: int = data.get_value("scale")
	var biggest := max_scale()
	return biggest if chosen == 0 else mini(chosen, biggest)


## Maior escala inteira em que a janela ainda cabe na área útil do monitor (com folga para a barra de título).
func max_scale() -> int:
	var usable := DisplayServer.screen_get_usable_rect(get_window().current_screen).size - Vector2i(0, 40)
	return maxi(1, mini(usable.x / BASE_SIZE.x, usable.y / BASE_SIZE.y))
