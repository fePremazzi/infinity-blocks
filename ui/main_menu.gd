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
	# Versão pequena no canto, para relatos de bug.
	var version := UiKit.label("v" + str(ProjectSettings.get_setting("application/config/version", "")), 8, Palette.LABEL, HORIZONTAL_ALIGNMENT_RIGHT)
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version.position -= Vector2(6, 4)
	add_child(version)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	buttons.get(SceneRouter.params.get("focus", "play"), buttons.play).grab_focus()
