extends Control
## Menu principal: JOGAR · RECORDES · OPÇÕES · CRÉDITOS · SAIR. Voltando de uma tela, o foco
## fica no botão dela (SceneRouter.params.focus).


func _ready() -> void:
	UiKit.setup(self)
	var buttons := {
		"play": UiKit.button("JOGAR", func() -> void: SceneRouter.goto(SceneRouter.MODE_SELECT)),
		"records": UiKit.button("RECORDES", func() -> void: SceneRouter.goto(SceneRouter.RECORDS)),
		"options": UiKit.button("OPÇÕES", func() -> void: SceneRouter.goto(SceneRouter.OPTIONS)),
		"credits": UiKit.button("CRÉDITOS", func() -> void: SceneRouter.goto(SceneRouter.CREDITS)),
		"quit": UiKit.button("SAIR", func() -> void: get_tree().quit()),
	}
	UiKit.centered_column(self, [UiKit.label("∞ INFINITY BLOCKS", 24), Control.new()] + buttons.values())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	buttons.get(SceneRouter.params.get("focus", "play"), buttons.play).grab_focus()
