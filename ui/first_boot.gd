extends Control
## Primeiro boot (ticket 16): confirma o idioma (detectado do sistema) e mostra o aviso de
## fotossensibilidade com um botão para desligar os flashes. Uma vez só; depois, tudo fica nas Opções.

const WARNING := {
	"pt_BR": ["AVISO DE FOTOSSENSIBILIDADE",
		"Este jogo tem luzes piscando e padrões que podem causar\nconvulsões em pessoas com epilepsia fotossensível.\nSe sentir tontura, visão alterada ou espasmos, pare de jogar\ne procure um médico. Os flashes podem ser desligados abaixo\ne a qualquer momento nas Opções."],
	"en": ["PHOTOSENSITIVITY WARNING",
		"This game contains flashing lights and patterns that may\ntrigger seizures in people with photosensitive epilepsy.\nIf you feel dizzy, have altered vision or twitching, stop\nplaying and see a doctor. Flashes can be turned off below\nand at any time in the Options."],
}
const TEXT := {
	"pt_BR": {"language": "IDIOMA", "flashes_on": "FLASHES: LIGADOS", "flashes_off": "FLASHES: DESLIGADOS", "continue": "CONTINUAR"},
	"en": {"language": "LANGUAGE", "flashes_on": "FLASHES: ON", "flashes_off": "FLASHES: OFF", "continue": "CONTINUE"},
}

var _language: Button
var _title: Label
var _warning: Label
var _flashes: Button
var _continue: Button


func _ready() -> void:
	UiKit.setup(self)
	Settings.data.set_value("language", detect_language(OS.get_locale_language()))
	Settings.apply()
	_language = UiKit.button("", _step_language.bind(1), 260)
	_title = UiKit.label("", 14, Palette.QUAD_TEXT)
	_warning = UiKit.label("", 10)
	_flashes = UiKit.button("", _toggle_flashes, 260)
	_continue = UiKit.button("", _finish, 260)
	UiKit.centered_column(self, [_language, Control.new(), _title, _warning, Control.new(), _flashes, _continue], 6)
	for b: Button in [_language, _flashes, _continue]:
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh()
	_continue.grab_focus()


## Português para qualquer sistema em português; inglês para o resto.
static func detect_language(system_language: String) -> String:
	return "pt_BR" if system_language == "pt" else "en"


func _refresh() -> void:
	var lang: String = Settings.data.get_value("language")
	var t: Dictionary = TEXT[lang]
	_language.text = "%s: ◀ %s ▶" % [t.language, OptionsPanel.LANGUAGES[lang]]
	_title.text = WARNING[lang][0]
	_warning.text = WARNING[lang][1]
	_flashes.text = t.flashes_on if Settings.data.get_value("flashes") else t.flashes_off
	_continue.text = t.continue


func _step_language(direction: int) -> void:
	var options: Array = GameSettings.SPECS.language.options
	var i: int = options.find(Settings.data.get_value("language"))
	Settings.data.set_value("language", options[(i + direction + options.size()) % options.size()])
	Settings.apply()
	_refresh()


func _toggle_flashes() -> void:
	Settings.data.step("flashes", 1)
	_refresh()


func _finish() -> void:
	Settings.data.set_value("first_boot_done", true)
	Settings.save()
	SceneRouter.goto(SceneRouter.SPLASH)


func _unhandled_input(event: InputEvent) -> void:
	if _language.has_focus() and (event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")):
		accept_event()
		_step_language(-1 if event.is_action_pressed("ui_left") else 1)
