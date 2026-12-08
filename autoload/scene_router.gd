extends CanvasLayer
## Troca de tela com fade de 0,25 s. A próxima tela lê os parâmetros em SceneRouter.params.

const FADE_SECONDS := 0.25

const SPLASH := "res://ui/splash.tscn"
const MENU := "res://ui/main_menu.tscn"
const MODE_SELECT := "res://ui/mode_select.tscn"
const MATCH := "res://game/match_screen.tscn"
const RESULTS := "res://ui/results.tscn"
const RECORDS := "res://ui/records_screen.tscn"
const OPTIONS := "res://ui/options_screen.tscn"
const CREDITS := "res://ui/credits_screen.tscn"
const FIRST_BOOT := "res://ui/first_boot.tscn"

var params := {}
var _fade: ColorRect
var _busy := false


func _ready() -> void:
	# Primeira linha do log: identifica o build (o teste de fumaça do build confere).
	print("Infinity Blocks v%s" % ProjectSettings.get_setting("application/config/version", ""))
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color(Palette.BACKGROUND, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)


func goto(scene: String, p_params := {}) -> void:
	if _busy:
		return
	_busy = true
	params = p_params
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var out := create_tween()
	out.tween_property(_fade, "color:a", 1.0, FADE_SECONDS)
	await out.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(scene)
	var back := create_tween()
	back.tween_property(_fade, "color:a", 0.0, FADE_SECONDS)
	await back.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
