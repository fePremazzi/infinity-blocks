extends Control
## Menu principal: JOGAR · RECORDES · OPÇÕES · CRÉDITOS · SAIR. Opções e Créditos chegam na fatia 5b.


func _ready() -> void:
	UiKit.setup(self)
	var options := UiKit.button("OPÇÕES", func() -> void: pass)
	options.disabled = true
	var credits := UiKit.button("CRÉDITOS", func() -> void: pass)
	credits.disabled = true
	var play := UiKit.button("JOGAR", func() -> void: SceneRouter.goto(SceneRouter.MODE_SELECT))
	UiKit.centered_column(self, [
		UiKit.label("∞ INFINITY BLOCKS", 24),
		Control.new(),
		play,
		UiKit.button("RECORDES", func() -> void: SceneRouter.goto(SceneRouter.RECORDS)),
		options,
		credits,
		UiKit.button("SAIR", func() -> void: get_tree().quit()),
	])
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play.grab_focus()
