extends Control
## Splash: logo por ~2 s; qualquer tecla, botão ou clique pula. No primeiro boot, vai antes
## para a tela de idioma e aviso de fotossensibilidade, que volta para cá.

const SECONDS := 2.0

var _left := SECONDS


func _ready() -> void:
	UiKit.setup(self)
	if not Settings.data.get_value("first_boot_done"):
		set_process(false)
		set_process_input(false)
		SceneRouter.goto(SceneRouter.FIRST_BOOT)
		return
	UiKit.centered_column(self, [
		UiKit.label("∞", 48, Palette.QUAD_TEXT),
		UiKit.label("INFINITY BLOCKS", 24),
	], 0)


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_leave()


func _input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton):
		_leave()


func _leave() -> void:
	set_process(false)
	set_process_input(false)
	SceneRouter.goto(SceneRouter.MENU)
