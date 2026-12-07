class_name FxLayer
extends Node2D
## Partículas e rastros por cima do Tabuleiro (ticket 15): pixel-perfect (1 px ou 2×2, posições
## inteiras, sem rotação nem borrão), na cor da Peça, só sobre o Tabuleiro e a moldura. No máximo
## CAP vivas; quando lota, a mais antiga dá lugar à nova. Treme junto com o Tabuleiro.

const CAP := 256
const GRAVITY := 240.0
## Rastro do hard drop: 6 frames.
const TRAIL_SECONDS := 6.0 / 60.0
## Onde as partículas podem aparecer: o Tabuleiro mais a moldura de 16 px.
const AREA := Rect2(BoardView.ORIGIN.x - Frames.BOARD_BORDER, BoardView.ORIGIN.y,
		Board.WIDTH * BoardView.CELL + 2 * Frames.BOARD_BORDER, BoardView.VISIBLE_ROWS * BoardView.CELL + Frames.BOARD_BORDER)

## Opções › Acessibilidade › Flashes: desligado, nada acende em branco.
var flashes := true
var _particles: Array[Dictionary] = []
var _streaks: Array[Dictionary] = []


func spawn(pos: Vector2, vel: Vector2, color: Color, size: int, life: float, gravity := 0.0) -> void:
	if _particles.size() >= CAP:
		_particles.pop_front()
	_particles.append({"pos": pos, "vel": vel, "color": color, "size": size, "life": life, "age": 0.0, "gravity": gravity})


## Partícula que voa até `target` em `seconds` (dissolução do Infinito: os pixels sobem até as
## estrelas). É a única que pode sair do Tabuleiro.
func spawn_to(pos: Vector2, target: Vector2, color: Color, seconds: float) -> void:
	if _particles.size() >= CAP:
		_particles.pop_front()
	_particles.append({"pos": pos, "vel": Vector2.ZERO, "color": color, "size": 2, "life": seconds, "age": 0.0,
		"gravity": 0.0, "from": pos, "to": target})


func alive_count() -> int:
	return _particles.size()


## Cópia das partículas vivas, da mais antiga para a mais nova.
func particles() -> Array[Dictionary]:
	return _particles.duplicate()


func advance(delta: float) -> void:
	var alive: Array[Dictionary] = []
	for p in _particles:
		p.age += delta
		if p.age >= p.life:
			continue
		if p.has("to"):
			# Sai devagar, acelera e pousa na estrela.
			var t: float = p.age / p.life
			p.pos = p.from.lerp(p.to, smoothstep(0.0, 1.0, t))
			alive.append(p)
			continue
		p.vel.y += p.gravity * delta
		p.pos += p.vel * delta
		if AREA.has_point(p.pos):
			alive.append(p)
	_particles = alive
	_streaks = _streaks.filter(func(s: Dictionary) -> bool:
		s.age += delta
		return s.age < s.life)


func _process(delta: float) -> void:
	advance(delta)
	queue_redraw()


func _draw() -> void:
	for s in _streaks:
		var k: float = 1.0 - s.age / s.life
		draw_rect(s.rect, Color(s.color, 0.5 * k))
	for p in _particles:
		var fade: float = 1.0 if p.has("to") else clampf((p.life - p.age) / (p.life * 0.3), 0.0, 1.0)
		draw_rect(Rect2(p.pos.floor(), Vector2(p.size, p.size)), Color(p.color, p.color.a * fade))


# --- Emissores ---------------------------------------------------------------------------------

static func _cell_rect(c: Vector2i) -> Rect2:
	var pos := BoardView.ORIGIN + Vector2(c.x * BoardView.CELL, (BoardView.VISIBLE_ROWS - 1 - c.y) * BoardView.CELL)
	return Rect2(pos, Vector2(BoardView.CELL, BoardView.CELL))


static func cell_color(value: int) -> Color:
	return Palette.GARBAGE if value == Board.GARBAGE else Palette.BASE[value - 1]


## Estilhaços de cristal das linhas limpas: cada bloco se parte em 2–3 pedaços que voam do centro
## para as bordas. `big` (Quadra, perfect clear) dá pedaços maiores e mais rápidos; `tspin` mistura roxo.
func shatter(rows: Array, cells: Array, big: bool, tspin: bool) -> void:
	var center_x := BoardView.ORIGIN.x + Board.WIDTH * BoardView.CELL / 2.0
	for i in rows.size():
		var y: int = rows[i]
		if y >= BoardView.VISIBLE_ROWS:
			continue
		var row: Array = cells[i]
		for x in Board.WIDTH:
			var rect := _cell_rect(Vector2i(x, y))
			var base := cell_color(row[x])
			var count := 3 if big else 2 + (x + y) % 2
			for k in count:
				var start := rect.position + Vector2(randi_range(2, 12), randi_range(2, 12))
				var side := signf(start.x - center_x + 0.1)
				var speed := (90.0 if big else 60.0) * randf_range(0.6, 1.3)
				var vel := Vector2(side * speed * randf_range(0.5, 1.0), -randf_range(30.0, 110.0) * (1.4 if big else 1.0))
				var color := base
				if tspin and k == 0:
					color = base.lerp(Palette.TSPIN_TEXT, 0.6)
				elif k % 2 == 1 and flashes:
					color = Palette.light(row_kind(row[x]))
				spawn(start, vel, color, 2 if big or k == 0 else 1, randf_range(0.45, 0.75), GRAVITY)


static func row_kind(value: int) -> int:
	return 0 if value == Board.GARBAGE else value - 1


## Rastro vertical do hard drop: uma faixa acima de cada coluna da Peça, do topo da queda até ela.
func trail(cells: Array, rows: int, kind: int) -> void:
	var top := {}
	for c: Vector2i in cells:
		if not top.has(c.x) or c.y > top[c.x]:
			top[c.x] = c.y
	for x: int in top:
		var bottom := _cell_rect(Vector2i(x, top[x]))
		var height := mini(rows, BoardView.VISIBLE_ROWS - 1 - top[x]) * BoardView.CELL
		if height <= 0:
			continue
		var rect := Rect2(bottom.position.x + 3, bottom.position.y - height, BoardView.CELL - 6, height)
		_streaks.append({"rect": rect, "color": Palette.BASE[kind], "age": 0.0, "life": TRAIL_SECONDS})


## Poeira de cristal no impacto: pixels saindo de baixo da Peça para os lados.
func dust(cells: Array, kind: int) -> void:
	var low := {}
	for c: Vector2i in cells:
		if not low.has(c.x) or c.y < low[c.x]:
			low[c.x] = c.y
	for x: int in low:
		var rect := _cell_rect(Vector2i(x, low[x]))
		for k in 3:
			var start := Vector2(rect.position.x + randi_range(0, 15), rect.end.y - 1)
			var vel := Vector2(randf_range(-50.0, 50.0), -randf_range(20.0, 60.0))
			spawn(start, vel, Palette.light(kind) if flashes else Palette.BASE[kind], 1, randf_range(0.2, 0.4), GRAVITY)
