extends Control
## Resultados (ticket 16): título, número principal, extras do modo, Quadras, T-spins e maior combo,
## e o selo NOVO RECORDE #N. Jogar de novo · Trocar modo · Menu.

const M := MatchConfig.Mode


func _ready() -> void:
	UiKit.setup(self)
	var p := SceneRouter.params
	var rec: Dictionary = p.get("record", {})
	var config: MatchConfig = p.get("config", MatchConfig.new())
	var mode := config.mode
	var children: Array = [UiKit.label(tr(p.get("title", "RESULT_END")), 24)]
	var main := ""
	var extras: Array[String] = []
	var time_ms: int = rec.get("time_ms", 0)
	var pieces: int = rec.get("pieces", 0)
	match mode:
		M.SPRINT:
			main = UiKit.clock_ms(time_ms)
			extras = [tr("RESULT_PIECES") % pieces, "PPS %s" % UiKit.pps(pieces, time_ms)]
		M.ULTRA:
			main = tr("RESULT_POINTS") % rec.get("score", 0)
			extras = [tr("RESULT_LINES") % rec.get("lines", 0), "PPS %s" % UiKit.pps(pieces, time_ms)]
		M.INFINITE:
			main = tr("RESULT_LINES_TOTAL") % rec.get("lines", 0)
			extras = [tr("RESULT_PIECES") % pieces, tr("RESULT_TIME") % UiKit.clock_ms(time_ms)]
		_:
			main = tr("RESULT_POINTS") % rec.get("score", 0)
			extras = [tr("RESULT_LEVEL") % rec.get("level", 1), tr("RESULT_LINES") % rec.get("lines", 0),
				tr("RESULT_TIME") % UiKit.clock_ms(time_ms)]
	children.append(UiKit.label(main, 20, Palette.QUAD_TEXT))
	var rank: int = p.get("rank", 0)
	if rank > 0:
		AudioDirector.play("jingle_record")
		children.append(UiKit.label(tr("RESULT_NEW_RECORD") % rank, 12, Palette.B2B_TEXT))
	children.append(UiKit.label("   ·   ".join(extras), 10, Palette.LABEL))
	children.append(UiKit.label(tr("RESULT_SUMMARY") % [
		rec.get("quads", 0), rec.get("tspins", 0), rec.get("max_combo", 0)], 10, Palette.LABEL))
	children.append(Control.new())
	var again := UiKit.button(tr("RESULT_AGAIN"), func() -> void: SceneRouter.goto(SceneRouter.MATCH, {"config": config}))
	children.append(again)
	children.append(UiKit.button(tr("RESULT_CHANGE_MODE"), func() -> void: SceneRouter.goto(SceneRouter.MODE_SELECT, {"mode": mode})))
	children.append(UiKit.button(tr("RESULT_MENU"), func() -> void: SceneRouter.goto(SceneRouter.MENU)))
	for c: Control in children:
		if c is Button:
			c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UiKit.centered_column(self, children, 6)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	again.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if UiKit.is_back(event):
		accept_event()
		SceneRouter.goto(SceneRouter.MENU)
