extends Control
## Seleção de modo: 4 cartões com o melhor recorde. Na Maratona (nível inicial) e no Infinito
## (velocidade), ←/→ muda o nível com o cartão em foco.

const M := MatchConfig.Mode
const MODES := [M.MARATHON, M.SPRINT, M.ULTRA, M.INFINITE]
const RULE_TEXT := {
	M.MARATHON: "MODE_RULE_MARATHON",
	M.SPRINT: "MODE_RULE_SPRINT",
	M.ULTRA: "MODE_RULE_ULTRA",
	M.INFINITE: "MODE_RULE_INFINITE",
}

## Último nível escolhido em cada modo, entre visitas à tela.
static var levels := {M.MARATHON: 1, M.INFINITE: 1}

var _cards := {}


func _ready() -> void:
	UiKit.setup(self)
	var children: Array = [UiKit.label(tr("SELECT_TITLE"), 16), Control.new()]
	for mode: int in MODES:
		var card := UiKit.button("", _start.bind(mode), 300)
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.focus_entered.connect(_refresh)
		_cards[mode] = card
		children.append(card)
	UiKit.centered_column(self, children, 4)
	var preselect: int = SceneRouter.params.get("mode", M.MARATHON)
	_cards[preselect].grab_focus()
	_refresh()


func _refresh() -> void:
	for mode: int in MODES:
		var text: String = "%s  ·  %s" % [tr(UiKit.MODE_NAMES[mode]), tr(RULE_TEXT[mode])]
		if levels.has(mode):
			var word := tr("SELECT_LEVEL") if mode == M.MARATHON else tr("SELECT_SPEED")
			text += "\n%s ◀ %d ▶" % [word, levels[mode]]
		var best := _best_text(mode)
		if best != "":
			text += "\n" + tr("SELECT_BEST") % best
		_cards[mode].text = text


static func _best_text(mode: int) -> String:
	var best: Dictionary = SaveStore.best(mode)
	if best.is_empty():
		return ""
	if mode == M.SPRINT:
		return UiKit.clock_ms(best.time_ms)
	return Loc.f("SELECT_POINTS", [best.score])


func _focused_mode() -> int:
	for mode: int in MODES:
		if _cards[mode].has_focus():
			return mode
	return -1


func _unhandled_input(event: InputEvent) -> void:
	if UiKit.is_back(event):
		accept_event()
		SceneRouter.goto(SceneRouter.MENU)
		return
	var mode := _focused_mode()
	if not levels.has(mode):
		return
	var step := 0
	if event.is_action_pressed("ui_left"):
		step = -1
	elif event.is_action_pressed("ui_right"):
		step = 1
	if step != 0:
		accept_event()
		levels[mode] = clampi(levels[mode] + step, 1, 15)
		_refresh()


func _start(mode: int) -> void:
	var config := MatchConfig.new()
	config.mode = mode as MatchConfig.Mode
	config.start_level = levels.get(mode, 1)
	config.countdown = true
	Settings.data.apply_to(config)
	SceneRouter.goto(SceneRouter.MATCH, {"config": config})
