extends Control
## Recordes: abas Maratona, Sprint, Ultra (top 10) e Estatísticas. LB/RB, Q/E ou ←/→ trocam de aba.

const M := MatchConfig.Mode
const TABS := ["MODE_MARATHON", "MODE_SPRINT", "MODE_ULTRA", "REC_TAB_STATS"]
const TAB_MODES := [M.MARATHON, M.SPRINT, M.ULTRA]

var _tab := 0
var _header: Label
var _body: GridContainer


func _ready() -> void:
	UiKit.setup(self)
	_header = UiKit.label("", 14)
	_body = GridContainer.new()
	_body.add_theme_constant_override("h_separation", 18)
	_body.add_theme_constant_override("v_separation", 2)
	var column := UiKit.centered_column(self, [_header, _body, Control.new(),
		UiKit.label(tr("REC_FOOTER"), 8, Palette.LABEL)], 8)
	_body.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.custom_minimum_size = Vector2(420, 0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_show()


func _unhandled_input(event: InputEvent) -> void:
	if UiKit.is_back(event):
		accept_event()
		SceneRouter.goto(SceneRouter.MENU, {"focus": "records"})
	elif event.is_action_pressed("tab_prev") or event.is_action_pressed("ui_left"):
		accept_event()
		_tab = (_tab + TABS.size() - 1) % TABS.size()
		_show()
	elif event.is_action_pressed("tab_next") or event.is_action_pressed("ui_right"):
		accept_event()
		_tab = (_tab + 1) % TABS.size()
		_show()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tab = (_tab + 1) % TABS.size()
		_show()


func _show() -> void:
	var parts: Array[String] = []
	for i in TABS.size():
		parts.append("[%s]" % tr(TABS[i]) if i == _tab else tr(TABS[i]))
	_header.text = "   ".join(parts)
	for c in _body.get_children():
		c.queue_free()
	if _tab < TAB_MODES.size():
		_show_top(TAB_MODES[_tab])
	else:
		_show_stats()


func _row(cells: Array, color := Palette.VALUE) -> void:
	for text: String in cells:
		_body.add_child(UiKit.label(text, 10, color, HORIZONTAL_ALIGNMENT_RIGHT))


func _show_top(mode: int) -> void:
	var headers: Array
	match mode:
		M.SPRINT:
			headers = ["#", tr("REC_TIME"), "PPS", tr("REC_DATE")]
		M.ULTRA:
			headers = ["#", tr("REC_SCORE"), tr("REC_LINES"), tr("REC_DATE")]
		_:
			headers = ["#", tr("REC_SCORE"), tr("REC_LEVEL"), tr("REC_LINES"), tr("REC_DATE")]
	_body.columns = headers.size()
	_row(headers, Palette.LABEL)
	var top := SaveStore.records.top(mode)
	for i in Records.SIZE:
		if i >= top.size():
			var empty: Array = ["%d" % (i + 1)]
			for k in headers.size() - 1:
				empty.append("—")
			_row(empty, Palette.LABEL.darkened(0.3))
			continue
		var r: Dictionary = top[i]
		var date: String = r.get("date", "").substr(0, 10)
		match mode:
			M.SPRINT:
				_row(["%d" % (i + 1), UiKit.clock_ms(r.time_ms), UiKit.pps(r.pieces, r.time_ms), date])
			M.ULTRA:
				_row(["%d" % (i + 1), str(r.score), str(r.lines), date])
			_:
				_row(["%d" % (i + 1), str(r.score), str(r.level), str(r.lines), date])


func _show_stats() -> void:
	var d := SaveStore.stats.data
	var m: Dictionary = d.matches
	var t: Dictionary = d.tspins
	_body.columns = 2
	for line: Array in [
		[tr("STAT_MATCHES"), "%d  (M %d · S %d · U %d · ∞ %d)" % [m.marathon + m.sprint + m.ultra + m.infinite, m.marathon, m.sprint, m.ultra, m.infinite]],
		[tr("REC_LINES"), str(d.lines)],
		[tr("STAT_PIECES"), str(d.pieces)],
		[tr("STAT_PLAYTIME"), UiKit.clock_ms(d.time_ms)],
		[tr("STAT_QUADS"), str(d.quads)],
		["T-SPINS", "%d  (0: %d · MINI %d · 1: %d · 2: %d · 3: %d)" % [t.zero + t.mini + t.single + t.double + t.triple, t.zero, t.mini, t.single, t.double, t.triple]],
		["PERFECT CLEARS", str(d.perfect_clears)],
		[tr("STAT_MAX_COMBO"), str(d.max_combo)],
		[tr("STAT_MAX_B2B"), str(d.max_b2b)],
	]:
		_body.add_child(UiKit.label(line[0], 10, Palette.LABEL, HORIZONTAL_ALIGNMENT_RIGHT))
		_body.add_child(UiKit.label(line[1], 10, Palette.VALUE, HORIZONTAL_ALIGNMENT_LEFT))
