extends Control
## Menu principal: JOGAR · RECORDES · OPÇÕES · CRÉDITOS · SAIR. Voltando de uma tela, o foco
## fica no botão dela (SceneRouter.params.focus).


func _ready() -> void:
	UiKit.setup(self)
	var buttons := {
		"play": UiKit.button(tr("MENU_PLAY"), func() -> void: SceneRouter.goto(SceneRouter.MODE_SELECT)),
		"records": UiKit.button(tr("MENU_RECORDS"), func() -> void: SceneRouter.goto(SceneRouter.RECORDS)),
		"options": UiKit.button(tr("MENU_OPTIONS"), func() -> void: SceneRouter.goto(SceneRouter.OPTIONS)),
		"credits": UiKit.button(tr("MENU_CREDITS"), func() -> void: SceneRouter.goto(SceneRouter.CREDITS)),
		"quit": UiKit.button(tr("MENU_QUIT"), func() -> void: AudioDirector.quit_game()),
	}
	UiKit.centered_column(self, [LogoView.make(1), Control.new()] + buttons.values())
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	buttons.get(SceneRouter.params.get("focus", "play"), buttons.play).grab_focus()
