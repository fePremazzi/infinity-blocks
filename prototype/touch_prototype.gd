extends CanvasLayer
## PROTÓTIPO DESCARTÁVEL (ticket #32 do mapa de plataformas). Nunca vai para a main.
## Três variantes de Controles de toque, trocadas por ?variant=A|B|C na URL ou pela barra no canto
## superior direito. Também liga `aspect = expand` e centraliza as cenas de 640×360 na tela larga.

const BASE := Vector2(640, 360)
const VARIANTS: Array[String] = ["A", "B", "C"]
const NAMES := {"A": "Cruz", "B": "Fileiras", "C": "Zonas"}
const MARGIN := 10.0

var variant := "A"
var opacity := 60
var size_pct := 100
var integer_scale := true

var _pad: Node2D
var _bar: HBoxContainer
var _label: Button
var _panel: VBoxContainer
var _info: Label
var _opacity_btn: Button
var _size_btn: Button
var _scale_btn: Button
var _last_scene: Node
var _last_mode := ""
var _offset := Vector2.ZERO


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_read_url()
	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	_apply_scale()
	get_tree().root.size_changed.connect(_relayout)
	_pad = Node2D.new()
	add_child(_pad)
	_build_bar()
	if OS.get_environment("PROTO_SHOT") != "":
		_shoot.call_deferred()


## Só para conferir o layout no PC: PROTO_SHOT=pasta, PROTO_SCENE=match.
func _shoot() -> void:
	var dir := OS.get_environment("PROTO_SHOT")
	await get_tree().create_timer(1.0).timeout
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1560, 720))
	for v in VARIANTS:
		variant = v
		if OS.get_environment("PROTO_SCENE") == "match" and get_tree().current_scene.scene_file_path != SceneRouter.MATCH:
			SceneRouter.goto(SceneRouter.MATCH)
		await get_tree().create_timer(2.5).timeout
		_panel.visible = v == "A"
		_relayout()
		await get_tree().create_timer(0.3).timeout
		get_viewport().get_texture().get_image().save_png(dir + "/%s_%s.png" % [OS.get_environment("PROTO_SCENE"), v])
	get_tree().quit()


func _process(_delta: float) -> void:
	var scene := get_tree().current_scene
	var mode := "match" if _in_match() else "menu"
	if scene != _last_scene or mode != _last_mode:
		_last_scene = scene
		_last_mode = mode
		_relayout()


func _in_match() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path == SceneRouter.MATCH and not get_tree().paused


func _vp() -> Vector2:
	return get_tree().root.get_visible_rect().size


# --- Centralizar as cenas de 640×360 -----------------------------------------------------------

func _center_scene() -> void:
	var vp := _vp()
	_offset = ((vp - BASE) / 2.0).floor()
	var scene := get_tree().current_scene
	if scene is Control:
		var c := scene as Control
		c.set_anchors_preset(Control.PRESET_TOP_LEFT)
		c.position = _offset
		c.size = BASE
	elif scene is Node2D:
		(scene as Node2D).position = _offset
	var s := maxf(vp.x / BASE.x, vp.y / BASE.y)
	Background.scale = Vector2(s, s)
	Background.offset = ((vp - BASE * s) / 2.0).floor()


# --- Botões ------------------------------------------------------------------------------------

func _relayout() -> void:
	if _pad == null:
		return
	_center_scene()
	for child in _pad.get_children():
		child.queue_free()
	var vp := _vp()
	var k := size_pct / 100.0
	if _in_match():
		_add(Rect2(MARGIN, MARGIN, 28, 24), "pause", "pause")
		match variant:
			"A": _layout_cross(vp, k)
			"B": _layout_rows(vp, k)
			"C": _layout_zones(vp)
	else:
		_layout_menu(vp, k)
	_bar.position = Vector2(vp.x - _bar.size.x - 4, 4)
	_panel.position = Vector2(vp.x - _panel.size.x - 4, 4 + _bar.size.y + 2)
	_update_info()


func _rect_at(center: Vector2, size: Vector2) -> Rect2:
	return Rect2((center - size / 2.0).round(), size.round())


## A, Cruz: o que foi decidido. Cruz de 4 no polegar esquerdo; ↻ grande, ↺ e HOLD no direito.
func _layout_cross(vp: Vector2, k: float) -> void:
	var b := Vector2(40, 40) * k
	var step := 44.0 * k
	var c := Vector2(MARGIN + b.x / 2 + step, vp.y - MARGIN - b.y / 2 - step)
	_add(_rect_at(c + Vector2(-step, 0), b), "move_left", "left", true)
	_add(_rect_at(c + Vector2(step, 0), b), "move_right", "right", true)
	_add(_rect_at(c + Vector2(0, step), b), "soft_drop", "down", true)
	_add(_rect_at(c + Vector2(0, -step), b), "hard_drop", "hard")
	var big := Vector2(56, 56) * k
	var cw := Vector2(vp.x - MARGIN - big.x / 2, vp.y - MARGIN - big.y / 2 - 20 * k)
	_add(_rect_at(cw, big), "rotate_cw", "cw", false, true)
	_add(_rect_at(cw + Vector2(-58, 26) * k, b), "rotate_ccw", "ccw", false, true)
	_add(_rect_at(cw + Vector2(-20, -66) * k, Vector2(56, 28) * k), "hold", "hold")


## B, Fileiras: ◀ ▶ lado a lado e grandes, ▼ largo em cima; à direita ↺ ↻ embaixo, HOLD e ▲ em cima.
func _layout_rows(vp: Vector2, k: float) -> void:
	var b := Vector2(52, 52) * k
	var gap := 6.0 * k
	var y := vp.y - MARGIN - b.y / 2
	var lx := MARGIN + b.x / 2
	_add(_rect_at(Vector2(lx, y), b), "move_left", "left", true)
	_add(_rect_at(Vector2(lx + b.x + gap, y), b), "move_right", "right", true)
	var wide := Vector2(b.x * 2 + gap, 34 * k)
	_add(_rect_at(Vector2(MARGIN + wide.x / 2, y - b.y / 2 - gap - wide.y / 2), wide), "soft_drop", "down", true)
	var rx := vp.x - MARGIN - b.x / 2
	_add(_rect_at(Vector2(rx, y), b), "rotate_cw", "cw", false, true)
	_add(_rect_at(Vector2(rx - b.x - gap, y), b), "rotate_ccw", "ccw", false, true)
	var top := Vector2(b.x, 34 * k)
	var ty := y - b.y / 2 - gap - top.y / 2
	_add(_rect_at(Vector2(rx, ty), top), "hard_drop", "hard")
	_add(_rect_at(Vector2(rx - b.x - gap, ty), top), "hold", "hold")


## C, Zonas: as faixas laterais inteiras viram áreas de toque grandes, sem botões redondos.
func _layout_zones(vp: Vector2) -> void:
	var w := _offset.x + 140.0
	var top := 44.0
	var band := 64.0
	var mid := vp.y - band
	_add(Rect2(0, top, w, 40), "hard_drop", "hard")
	_add(Rect2(0, top + 40, w / 2, mid - top - 40), "move_left", "left", true)
	_add(Rect2(w / 2, top + 40, w / 2, mid - top - 40), "move_right", "right", true)
	_add(Rect2(0, mid, w, band), "soft_drop", "down", true)
	var x := vp.x - w
	_add(Rect2(x, top, w, 40), "hold", "hold")
	var half := (vp.y - top - 40) / 2.0
	_add(Rect2(x, top + 40, w, half), "rotate_ccw", "ccw")
	_add(Rect2(x, top + 40 + half, w, half), "rotate_cw", "cw")


## Menus: cruz de navegação à esquerda; OK, VOLTAR e as abas à direita.
func _layout_menu(vp: Vector2, k: float) -> void:
	var b := Vector2(36, 36) * k
	var step := 40.0 * k
	var c := Vector2(MARGIN + b.x / 2 + step, vp.y - MARGIN - b.y / 2 - step)
	_add(_rect_at(c + Vector2(-step, 0), b), "ui_left", "left")
	_add(_rect_at(c + Vector2(step, 0), b), "ui_right", "right")
	_add(_rect_at(c + Vector2(0, step), b), "ui_down", "down")
	_add(_rect_at(c + Vector2(0, -step), b), "ui_up", "up")
	var ok := Vector2(50, 50) * k
	var okc := Vector2(vp.x - MARGIN - ok.x / 2, vp.y - MARGIN - ok.y / 2 - 16 * k)
	_add(_rect_at(okc, ok), "ui_accept", "ok", false, true)
	_add(_rect_at(okc + Vector2(-56, 24) * k, Vector2(52, 28) * k), "ui_cancel", "back")
	_add(_rect_at(okc + Vector2(-56, -40) * k, Vector2(24, 22) * k), "tab_prev", "tabl")
	_add(_rect_at(okc + Vector2(-26, -40) * k, Vector2(24, 22) * k), "tab_next", "tabr")


func _add(rect: Rect2, action: String, icon: String, passby := false, round := false) -> void:
	var btn := TouchButton.new()
	btn.setup(rect, action, icon, passby, round, opacity / 100.0)
	_pad.add_child(btn)


# --- Barra de troca e ajustes -------------------------------------------------------------------

func _build_bar() -> void:
	_bar = HBoxContainer.new()
	_bar.add_theme_constant_override("separation", 1)
	add_child(_bar)
	_bar.add_child(_mk_button("◀", func(): _cycle(-1)))
	_label = _mk_button("", _toggle_panel)
	_bar.add_child(_label)
	_bar.add_child(_mk_button("▶", func(): _cycle(1)))
	_panel = VBoxContainer.new()
	_panel.visible = false
	_panel.add_theme_constant_override("separation", 1)
	add_child(_panel)
	_opacity_btn = _mk_button("", func(): opacity = _next_in([25, 40, 60, 80, 100], opacity); _changed())
	_size_btn = _mk_button("", func(): size_pct = _next_in([80, 100, 120, 140], size_pct); _changed())
	_scale_btn = _mk_button("", func(): integer_scale = not integer_scale; _apply_scale(); _changed())
	_panel.add_child(_opacity_btn)
	_panel.add_child(_size_btn)
	_panel.add_child(_scale_btn)
	_panel.add_child(_mk_button("tela cheia", _fullscreen))
	_info = Label.new()
	_info.add_theme_font_size_override("font_size", 8)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.8)
	bg.set_content_margin_all(3)
	_info.add_theme_stylebox_override("normal", bg)
	_panel.add_child(_info)
	_update_info()


func _mk_button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 10)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 0.85, 0.2, 0.92)
	sb.set_content_margin_all(3)
	sb.set_corner_radius_all(4)
	for s in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(s, sb)
	for s in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(s, Color.BLACK)
	b.pressed.connect(cb)
	return b


func _next_in(values: Array, current: int) -> int:
	return values[(values.find(current) + 1) % values.size()]


func _cycle(dir: int) -> void:
	variant = VARIANTS[(VARIANTS.find(variant) + dir + VARIANTS.size()) % VARIANTS.size()]
	_changed()


func _toggle_panel() -> void:
	_panel.visible = not _panel.visible
	_relayout.call_deferred()


func _changed() -> void:
	_write_url()
	_relayout()


func _apply_scale() -> void:
	get_tree().root.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER if integer_scale else Window.CONTENT_SCALE_STRETCH_FRACTIONAL


func _fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _update_info() -> void:
	if _label == null:
		return
	_label.text = "%s · %s" % [variant, NAMES[variant]]
	_opacity_btn.text = "opacidade %d%%" % opacity
	_size_btn.text = "tamanho %d%%" % size_pct
	_scale_btn.text = "escala %s" % ("inteira" if integer_scale else "fracionária")
	var vp := _vp()
	var win := Vector2(get_tree().root.size)
	var lines := ["tela %dx%d px  jogo %dx%d  escala %.2f" % [win.x, win.y, vp.x, vp.y, win.y / vp.y],
		"faixa lateral %d px do jogo" % (_offset.x + 140)]
	for b in _pad.get_children():
		if b is TouchButton and not b.is_queued_for_deletion():
			var r: Rect2 = b.rect
			lines.append("%-6s %dx%d em (%d,%d)" % [b.icon, r.size.x, r.size.y, r.position.x, r.position.y])
	_info.text = "\n".join(lines)


# --- URL ---------------------------------------------------------------------------------------

func _read_url() -> void:
	if not OS.has_feature("web"):
		return
	var q: String = JavaScriptBridge.eval("location.search", true)
	for part in q.trim_prefix("?").split("&", false):
		var kv := part.split("=")
		if kv.size() != 2:
			continue
		match kv[0]:
			"variant":
				if kv[1] in VARIANTS:
					variant = kv[1]
			"op": opacity = clampi(kv[1].to_int(), 25, 100)
			"sz": size_pct = clampi(kv[1].to_int(), 80, 140)
			"int": integer_scale = kv[1] != "0"


func _write_url() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("history.replaceState(null,'','?variant=%s&op=%d&sz=%d&int=%d')" % [variant, opacity, size_pct, int(integer_scale)], true)


# --- Um botão de toque desenhado à mão ----------------------------------------------------------

class TouchButton extends TouchScreenButton:
	var rect: Rect2
	var icon: String
	var round_shape := false
	var alpha := 0.6

	func setup(r: Rect2, p_action: String, p_icon: String, passby: bool, p_round: bool, p_alpha: float) -> void:
		rect = r
		icon = p_icon
		round_shape = p_round
		alpha = p_alpha
		action = p_action
		passby_press = passby
		position = r.position + r.size / 2.0
		if p_round:
			var cs := CircleShape2D.new()
			cs.radius = minf(r.size.x, r.size.y) / 2.0
			shape = cs
		else:
			var rs := RectangleShape2D.new()
			rs.size = r.size
			shape = rs
		shape_visible = false
		pressed.connect(queue_redraw)
		released.connect(queue_redraw)

	func _draw() -> void:
		var on := is_pressed()
		var fill := Color(1, 1, 1, alpha * (0.45 if on else 0.18))
		var line := Color(1, 1, 1, alpha)
		var half := rect.size / 2.0
		if round_shape:
			var rad := minf(half.x, half.y)
			draw_circle(Vector2.ZERO, rad, fill)
			draw_arc(Vector2.ZERO, rad, 0, TAU, 40, line, 1.0)
		else:
			var r := Rect2(-half, rect.size)
			draw_rect(r, fill)
			draw_rect(r, line, false, 1.0)
		var u := minf(half.x, half.y) * 0.45
		match icon:
			"left": _tri(Vector2(-u, 0), Vector2(u * 0.6, -u), Vector2(u * 0.6, u), line)
			"right": _tri(Vector2(u, 0), Vector2(-u * 0.6, -u), Vector2(-u * 0.6, u), line)
			"down": _tri(Vector2(0, u), Vector2(-u, -u * 0.6), Vector2(u, -u * 0.6), line)
			"up": _tri(Vector2(0, -u), Vector2(-u, u * 0.6), Vector2(u, u * 0.6), line)
			"hard":
				_tri(Vector2(0, -u), Vector2(-u, u * 0.3), Vector2(u, u * 0.3), line)
				draw_rect(Rect2(-u, u * 0.55, u * 2, 2), line)
			"cw": _rot(u, 1.0, line)
			"ccw": _rot(u, -1.0, line)
			"pause":
				draw_rect(Rect2(-u * 0.6, -u * 0.8, u * 0.4, u * 1.6), line)
				draw_rect(Rect2(u * 0.2, -u * 0.8, u * 0.4, u * 1.6), line)
			"hold": _text("HOLD", line)
			"ok": _text("OK", line)
			"back": _text("VOLTAR", line)
			"tabl": _text("<", line)
			"tabr": _text(">", line)

	func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
		draw_colored_polygon(PackedVector2Array([a, b, c]), col)

	func _rot(u: float, dir: float, col: Color) -> void:
		var start := -PI * 0.5 + dir * 0.35
		var end := start + dir * PI * 1.5
		draw_arc(Vector2.ZERO, u, start, end, 24, col, 2.0)
		var tip := Vector2(cos(end), sin(end)) * u
		var tangent := Vector2(-sin(end), cos(end)) * dir
		var normal := Vector2(cos(end), sin(end))
		_tri(tip + tangent * u * 0.6, tip - normal * u * 0.45, tip + normal * u * 0.45, col)

	func _text(t: String, col: Color) -> void:
		var f: Font = UiKit.MONOGRAM
		var fs := 16
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, Vector2(-w / 2.0, 5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
