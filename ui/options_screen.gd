extends Control
## Opções aberta pelo Menu: todas as abas. Voltar salva e retorna ao Menu.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := OptionsPanel.new()
	panel.closed.connect(func() -> void: SceneRouter.goto(SceneRouter.MENU, {"focus": "options"}))
	add_child(panel)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
