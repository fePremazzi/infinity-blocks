class_name HudView
extends Node2D
## HUD placeholder (layout variante A): hold e estatísticas à esquerda, próximas Peças e
## nome do modo à direita, texto de ação efêmero embaixo à esquerda e os overlays.
## Usa a fonte padrão do Godot até a Micro e a monogram chegarem (fatia 6).

enum Overlay { NONE, PAUSED, GAME_OVER, VICTORY }

const HOLD_RECT := Rect2(160, 24, 56, 48)
const NEXT_RECT := Rect2(424, 24, 72, 160)
const STATS_RIGHT := 216.0
const ACTION_TOP := 270.0
const ACTION_SECONDS := 1.5
const LINE_NAMES := ["", "SIMPLES", "DUPLA", "TRIPLA", "QUADRA"]

var simulation: Simulation
var mode_name := "MARATONA"
var overlay := Overlay.NONE
## Progresso de "segure R para reiniciar", de 0 a 1.
var restart_progress := 0.0

var _font: Font
var _action_lines: Array = []
var _action_time := 0.0


func _ready() -> void:
	_font = ThemeDB.fallback_font


func _process(delta: float) -> void:
	_action_time = maxf(0.0, _action_time - delta)
	queue_redraw()


func on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.LINES_CLEARED:
			_show_action(e.data)


func _show_action(d: Dictionary) -> void:
	var lines: Array = []
	var name: String = LINE_NAMES[d.lines]
	if d.tspin != TSpin.NONE:
		var spin := "MINI T-SPIN" if d.tspin == TSpin.MINI else "T-SPIN"
		lines.append([(spin + " " + name).strip_edges(), Palette.TSPIN_TEXT])
	elif d.lines > 0:
		lines.append([name, Palette.QUAD_TEXT if d.lines == 4 else Palette.VALUE])
	if d.b2b:
		lines.append(["B2B", Palette.B2B_TEXT])
	if d.combo >= 1:
		lines.append(["COMBO x%d" % d.combo, Palette.VALUE])
	if d.perfect_clear:
		lines.append(["PERFECT CLEAR", Palette.QUAD_TEXT])
	_action_lines = lines
	_action_time = ACTION_SECONDS


func _text(pos: Vector2, text: String, size: int, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	draw_string(_font, pos + Vector2(1, 1), text, align, width, size, Palette.OUTLINE)
	draw_string(_font, pos, text, align, width, size, color)


func _panel(rect: Rect2) -> void:
	draw_rect(rect, Palette.BOARD_PANEL)
	var r := rect.grow(8)
	var x := r.position.x
	while x < r.end.x:
		BlockPainter.frame_block(self, Vector2(x, r.position.y), 8)
		BlockPainter.frame_block(self, Vector2(x, r.end.y - 8), 8)
		x += 8
	var y := r.position.y + 8
	while y < r.end.y - 8:
		BlockPainter.frame_block(self, Vector2(r.position.x, y), 8)
		BlockPainter.frame_block(self, Vector2(r.end.x - 8, y), 8)
		y += 8


func _draw() -> void:
	_panel(HOLD_RECT)
	_panel(NEXT_RECT)
	if simulation == null:
		return
	if simulation.hold_piece() >= 0:
		BlockPainter.piece_centered(self, HOLD_RECT.get_center(), 8, simulation.hold_piece())
	var next := simulation.next_pieces(5)
	BlockPainter.piece_centered(self, Vector2(NEXT_RECT.get_center().x, NEXT_RECT.position.y + 22), 16, next[0])
	for i in range(1, next.size()):
		BlockPainter.piece_centered(self, Vector2(NEXT_RECT.get_center().x, NEXT_RECT.position.y + 40 + i * 24), 8, next[i])
	_text(Vector2(NEXT_RECT.position.x - 8, NEXT_RECT.end.y + 28), mode_name, 10, Palette.LABEL, HORIZONTAL_ALIGNMENT_CENTER, NEXT_RECT.size.x + 16)
	_draw_stats()
	_draw_action()
	_draw_overlay()


func _draw_stats() -> void:
	var seconds := simulation.tick() / 60
	var centis := (simulation.tick() % 60) * 100 / 60
	var stats := [
		["PONTOS", str(simulation.score())],
		["NÍVEL", str(simulation.level())],
		["LINHAS", str(simulation.lines())],
		["TEMPO", "%d:%02d.%02d" % [seconds / 60, seconds % 60, centis]],
	]
	var y := 100.0
	for s: Array in stats:
		_text(Vector2(0, y), s[0], 8, Palette.LABEL, HORIZONTAL_ALIGNMENT_RIGHT, STATS_RIGHT)
		_text(Vector2(0, y + 16), s[1], 16, Palette.VALUE, HORIZONTAL_ALIGNMENT_RIGHT, STATS_RIGHT)
		y += 36.0


func _draw_action() -> void:
	if _action_time <= 0.0:
		return
	var alpha := minf(1.0, _action_time / 0.4)
	var y := ACTION_TOP
	for line: Array in _action_lines:
		var c: Color = line[1]
		_text(Vector2(0, y), line[0], 12, Color(c, alpha), HORIZONTAL_ALIGNMENT_RIGHT, STATS_RIGHT)
		y += 16.0


func _draw_overlay() -> void:
	if overlay == Overlay.NONE and restart_progress <= 0.0:
		return
	var title := ""
	match overlay:
		Overlay.PAUSED:
			title = "PAUSADO"
		Overlay.GAME_OVER:
			title = "FIM DE JOGO"
		Overlay.VICTORY:
			title = "VITÓRIA!"
	if overlay != Overlay.NONE:
		var a := 0.92 if overlay == Overlay.PAUSED else 0.6
		draw_rect(Rect2(BoardView.ORIGIN, Vector2(160, 320)), Color(Palette.BACKGROUND, a))
		_text(Vector2(240, 170), title, 16, Palette.VALUE, HORIZONTAL_ALIGNMENT_CENTER, 160)
		_text(Vector2(240, 196), "segure R para reiniciar", 8, Palette.LABEL, HORIZONTAL_ALIGNMENT_CENTER, 160)
	if restart_progress > 0.0:
		draw_rect(Rect2(240, 348, 160 * restart_progress, 2), Palette.VALUE)
