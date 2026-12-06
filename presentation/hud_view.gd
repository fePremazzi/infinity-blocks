class_name HudView
extends Node2D
## HUD placeholder (layout variante A): hold e estatísticas à esquerda, próximas Peças e
## nome do modo à direita, texto de ação efêmero embaixo à esquerda e os overlays.
## Texto na Micro (só maiúsculas): ×1 nos rótulos, ×2 nos números e no texto de ação, ×3 na contagem.

enum Overlay { NONE, PAUSED, GAME_OVER, VICTORY, CONFIRM_RESTART, CONFIRM_QUIT }

const HOLD_RECT := Rect2(160, 24, 56, 48)
const NEXT_RECT := Rect2(424, 24, 72, 160)
const STATS_RIGHT := 216.0
const ACTION_TOP := 270.0
const ACTION_SECONDS := 1.5
const LINE_NAMES := ["", "SIMPLES", "DUPLA", "TRIPLA", "QUADRA"]
const MODE_NAMES := {
	MatchConfig.Mode.MARATHON: "MARATONA", MatchConfig.Mode.SPRINT: "SPRINT",
	MatchConfig.Mode.ULTRA: "ULTRA", MatchConfig.Mode.INFINITE: "INFINITO",
}
const GO_SECONDS := 0.5
const COUNT_CENTER := Vector2(320, 170)

var simulation: Simulation
var rules: Rules
var mode := MatchConfig.Mode.MARATHON
var overlay := Overlay.NONE
## Progresso de "segure R para reiniciar", de 0 a 1.
var restart_progress := 0.0
## Esconde o hold e as próximas (pausa fora do Infinito).
var concealed := false
## Contagem de volta da pausa (3, 2, 1; 0 = nada), controlada pela tela.
var resume_count := 0
## Quantas próximas Peças mostrar, de 1 a 6 (Opções › Geral).
var next_count := 5

## Contagem de início vinda da Simulação: 3, 2, 1, 0 (GO) e há quanto tempo o GO apareceu.
var _countdown := -1
var _go_time := 0.0

const MICRO: Font = preload("res://assets/fonts/micro.png")
## Tamanhos da Micro: a célula tem 8 px, então ×1 = 8, ×2 = 16 e ×3 = 24.
const X1 := 8
const X2 := 16
const X3 := 24

var _font: Font = MICRO
var _action_lines: Array = []
var _action_time := 0.0


func _process(delta: float) -> void:
	_action_time = maxf(0.0, _action_time - delta)
	if _countdown == 0:
		_go_time += delta
		if _go_time >= GO_SECONDS:
			_countdown = -1
	queue_redraw()


func on_sim_events(_tick: int, events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.LINES_CLEARED:
			_show_action(e.data)
		elif e.type == SimEvent.COUNTDOWN:
			_countdown = e.data.n
			_go_time = 0.0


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
	draw_style_box(Frames.panel(), rect.grow(Frames.PANEL_BORDER))


## Véus atrás dos números e do texto de ação, com o mesmo vidro do Tabuleiro: o fundo rola e pode
## passar algo claro atrás.
const STATS_VEIL := Rect2(144, 90, 80, 250)
const MODE_VEIL := Rect2(416, 196, 88, 24)


func _draw() -> void:
	draw_rect(STATS_VEIL, Palette.BOARD_GLASS)
	draw_rect(MODE_VEIL, Palette.BOARD_GLASS)
	_panel(HOLD_RECT)
	_panel(NEXT_RECT)
	if simulation == null:
		return
	if concealed:
		_draw_overlay()
		return
	if simulation.hold_piece() >= 0:
		BlockPainter.piece_centered(self, HOLD_RECT.get_center(), 8, simulation.hold_piece())
	var next := simulation.next_pieces(next_count)
	BlockPainter.piece_centered(self, Vector2(NEXT_RECT.get_center().x, NEXT_RECT.position.y + 22), 16, next[0])
	for i in range(1, next.size()):
		BlockPainter.piece_centered(self, Vector2(NEXT_RECT.get_center().x, NEXT_RECT.position.y + 42 + i * 22), 8, next[i])
	_text(Vector2(NEXT_RECT.position.x - 8, NEXT_RECT.end.y + 28), MODE_NAMES[mode], X1, Palette.LABEL, HORIZONTAL_ALIGNMENT_CENTER, NEXT_RECT.size.x + 16)
	_draw_stats()
	_draw_action()
	_draw_overlay()
	_draw_countdown()


static func _clock(ticks: int) -> String:
	var seconds := ticks / 60
	var centis := (ticks % 60) * 100 / 60
	return "%d:%02d.%02d" % [seconds / 60, seconds % 60, centis]


func _stats() -> Array:
	var t := simulation.game_ticks()
	var sim := simulation
	match mode:
		MatchConfig.Mode.SPRINT:
			return [["RESTAM", str(maxi(0, rules.sprint_lines - sim.lines()))],
				["PEÇAS", str(sim.pieces())], ["TEMPO", _clock(t)]]
		MatchConfig.Mode.ULTRA:
			return [["PONTOS", str(sim.score())], ["LINHAS", str(sim.lines())],
				["TEMPO", _clock(maxi(0, rules.ultra_ticks - t))]]
		MatchConfig.Mode.INFINITE:
			return [["LINHAS", str(sim.lines())], ["PEÇAS", str(sim.pieces())],
				["NÍVEL", str(sim.level())], ["TEMPO", _clock(t)]]
	return [["PONTOS", str(sim.score())], ["NÍVEL", str(sim.level())],
		["LINHAS", str(sim.lines())], ["TEMPO", _clock(t)]]


func _draw_stats() -> void:
	var stats := _stats()
	var y := 100.0
	for s: Array in stats:
		_text(Vector2(0, y), s[0], X1, Palette.LABEL, HORIZONTAL_ALIGNMENT_RIGHT, STATS_RIGHT)
		_text(Vector2(0, y + 16), s[1], X2, Palette.VALUE, HORIZONTAL_ALIGNMENT_RIGHT, STATS_RIGHT)
		y += 36.0


func _draw_action() -> void:
	if _action_time <= 0.0:
		return
	var alpha := minf(1.0, _action_time / 0.4)
	var y := ACTION_TOP
	for line: Array in _action_lines:
		var c: Color = line[1]
		_text(Vector2(0, y), line[0], X2, Color(c, alpha), HORIZONTAL_ALIGNMENT_RIGHT, STATS_RIGHT)
		y += 16.0


func _draw_overlay() -> void:
	if overlay == Overlay.NONE and restart_progress <= 0.0:
		return
	var title := ""
	var detail := ""
	var hint := ""
	match overlay:
		Overlay.PAUSED:
			title = "PAUSADO"
		Overlay.CONFIRM_QUIT:
			title = "SAIR DA PARTIDA?"
		Overlay.GAME_OVER:
			title = "FIM DE JOGO"
			detail = "%d PONTOS" % simulation.score() if mode == MatchConfig.Mode.ULTRA else ""
		Overlay.VICTORY:
			match mode:
				MatchConfig.Mode.SPRINT:
					title = "COMPLETO!"
					detail = _clock(simulation.game_ticks())
				MatchConfig.Mode.ULTRA:
					title = "TEMPO!"
					detail = "%d PONTOS" % simulation.score()
				_:
					title = "VITÓRIA!"
		Overlay.CONFIRM_RESTART:
			title = "REINICIAR?"
			hint = "R CONFIRMA - ESC VOLTA"
	if overlay != Overlay.NONE:
		var a := 0.92 if overlay in [Overlay.PAUSED, Overlay.CONFIRM_RESTART, Overlay.CONFIRM_QUIT] else 0.6
		draw_rect(Rect2(BoardView.ORIGIN, Vector2(160, 320)), Color(Palette.BACKGROUND, a))
		_text(Vector2(240, 170), title, X2, Palette.VALUE, HORIZONTAL_ALIGNMENT_CENTER, 160)
		if detail != "":
			_text(Vector2(240, 192), detail, X2, Palette.VALUE, HORIZONTAL_ALIGNMENT_CENTER, 160)
		if hint != "":
			_text(Vector2(240, 214), hint, X1, Palette.LABEL, HORIZONTAL_ALIGNMENT_CENTER, 160)
	if restart_progress > 0.0:
		draw_rect(Rect2(240, 348, 160 * restart_progress, 2), Palette.VALUE)


## 3-2-1-GO do início (da Simulação) ou 3-2-1 da volta da pausa (da tela), no centro do Tabuleiro.
func _draw_countdown() -> void:
	var text := ""
	if resume_count > 0:
		text = str(resume_count)
	elif _countdown > 0:
		text = str(_countdown)
	elif _countdown == 0:
		text = "GO!"
	if text != "":
		_text(Vector2(COUNT_CENTER.x - 80, COUNT_CENTER.y), text, X3, Palette.VALUE, HORIZONTAL_ALIGNMENT_CENTER, 160)
