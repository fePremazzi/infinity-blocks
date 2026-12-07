extends CanvasLayer
## Fundo do jogo inteiro (ticket 07), atrás de tudo e contínuo entre as telas: a Região atual em
## 3 camadas de parallax. Troca de Região com o "salto" (~1 s: estrelas viram riscos, depois fade);
## com flashes desligados, só fade. Reage à Partida: pulso ao limpar linha, brilho ao subir de nível.
## "Fundo simples" para o parallax e as reações. Na Deriva, desenha a constelação ∞.

const SPEEDS := [2.0, 6.0, 12.0]
const JUMP_SECONDS := 1.0
## Parte do salto em que as estrelas esticam; o resto é o fade para a Região nova.
const STREAK_PART := 0.4
const PULSE_SECONDS := 0.3
const GLOW_SECONDS := 0.6
## Perfect clear: estrelas estouram do centro da tela.
const BURST_SECONDS := 1.2
const BURST_STARS := 48
## O fundo fica um pouco escurecido para o Tabuleiro e o texto se destacarem.
const DIM := 0.85
## Região dos menus.
const MENU_REGION := "nursery"

var region := ""
var _layers: Array[Texture2D] = []
var _old_layers: Array[Texture2D] = []
var _offsets := [0.0, 0.0, 0.0]
var _jump_left := 0.0
var _pulse_left := 0.0
var _glow_left := 0.0
var _burst_left := 0.0
var _constellation_lit := 0
var _canvas: Node2D


func _ready() -> void:
	layer = -10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_background)
	add_child(_canvas)
	set_region(MENU_REGION, false)


func _simple() -> bool:
	return Settings.data.get_value("plain_background")


func _flashes() -> bool:
	return Settings.data.get_value("flashes")


## Troca de Região; `jump` faz o salto (ou o fade, sem flashes). A mesma Região não faz nada.
func set_region(id: String, jump := true) -> void:
	if id == region:
		return
	_old_layers = _layers
	_layers = []
	for name in Regions.LAYERS:
		_layers.append(load(Regions.layer_path(id, name)))
	region = id
	_jump_left = JUMP_SECONDS if jump and not _old_layers.is_empty() else 0.0
	if _jump_left == 0.0:
		_old_layers = []


func show_menu() -> void:
	set_region(MENU_REGION)
	_constellation_lit = 0


## Linha limpa: a nebulosa acende um tom por um instante.
func pulse() -> void:
	if not _simple():
		_pulse_left = PULSE_SECONDS


## Subiu de nível: o fundo inteiro brilha.
func glow() -> void:
	if not _simple():
		_glow_left = GLOW_SECONDS


## Perfect clear: um anel de estrelas estoura do centro (só com flashes; quem chama decide).
func star_burst() -> void:
	if not _simple():
		_burst_left = BURST_SECONDS


func set_constellation(lit: int) -> void:
	_constellation_lit = lit


func _process(delta: float) -> void:
	if not _simple():
		var boost := 1.0
		if _jump_left > JUMP_SECONDS * (1.0 - STREAK_PART) and _flashes():
			boost = 40.0  # as estrelas disparam enquanto esticam
		for i in _offsets.size():
			_offsets[i] = fposmod(_offsets[i] + SPEEDS[i] * boost * delta, 640.0)
	_jump_left = maxf(0.0, _jump_left - delta)
	if _jump_left == 0.0:
		_old_layers = []
	_pulse_left = maxf(0.0, _pulse_left - delta)
	_glow_left = maxf(0.0, _glow_left - delta)
	_burst_left = maxf(0.0, _burst_left - delta)
	_canvas.queue_redraw()


func _draw_background() -> void:
	var light := DIM
	if _glow_left > 0.0:
		light += (0.25 if _flashes() else 0.08) * _glow_left / GLOW_SECONDS
	if _jump_left > 0.0:
		# Primeiro as estrelas esticam na Região velha; depois a nova aparece por cima.
		var t := 1.0 - _jump_left / JUMP_SECONDS
		if t < STREAK_PART or not _flashes():
			_draw_layers(_old_layers, light, 1.0, t / STREAK_PART if _flashes() else 0.0)
		var fade := clampf((t - STREAK_PART) / (1.0 - STREAK_PART), 0.0, 1.0) if _flashes() else t
		_draw_layers(_layers, light, fade, 0.0)
	else:
		_draw_layers(_layers, light, 1.0, 0.0)
	if region == "drift":
		_draw_constellation()
	if _burst_left > 0.0:
		_draw_burst()


func _draw_burst() -> void:
	var t := 1.0 - _burst_left / BURST_SECONDS
	# Começa já fora do Tabuleiro (o vidro esconderia) e se abre até as bordas da tela.
	var radius := 90.0 + t * 260.0
	var alpha := 1.0 - t * t
	for i in BURST_STARS:
		var dir := Vector2.from_angle(TAU * i / BURST_STARS + (i % 2) * 0.05)
		var r := radius * (0.8 if i % 3 == 0 else 1.0)
		var p := (Vector2(320, 184) + dir * r).round()
		var c := Color(Palette.QUAD_TEXT if i % 2 == 0 else Color.WHITE, alpha)
		# Cabeça em cruz de 3 px e um risco de 8 px para o centro, que vai apagando.
		_canvas.draw_rect(Rect2(p + Vector2(-1, 0), Vector2(3, 1)), c)
		_canvas.draw_rect(Rect2(p + Vector2(0, -1), Vector2(1, 3)), c)
		for k in range(1, 9):
			var q := (p - dir * k * 2.0).round()
			_canvas.draw_rect(Rect2(q, Vector2(1, 1)), Color(c, alpha * (1.0 - k / 9.0)))


func _draw_layers(layers: Array[Texture2D], light: float, alpha: float, streak: float) -> void:
	for i in layers.size():
		var tint := Color(light, light, light, alpha)
		if i == 1 and _pulse_left > 0.0:
			var up := (0.2 if _flashes() else 0.08) * _pulse_left / PULSE_SECONDS
			tint = Color(light + up, light + up, light + up, alpha)
		var x := -floorf(_offsets[i])
		_canvas.draw_texture(layers[i], Vector2(x, 0), tint)
		_canvas.draw_texture(layers[i], Vector2(x + 640, 0), tint)
		if i == 0 and streak > 0.0:
			# Riscos: a camada de estrelas repetida atrás de si, cada vez mais apagada.
			for k in range(1, 8):
				var c := Color(tint, alpha * streak * (1.0 - k / 8.0) * 0.6)
				_canvas.draw_texture(layers[i], Vector2(x - k * 3 * streak, 0), c)
				_canvas.draw_texture(layers[i], Vector2(x + 640 - k * 3 * streak, 0), c)


## Constelação ∞ da Deriva: uma lemniscata de estrelas que acende aos poucos.
func _draw_constellation() -> void:
	var points := Regions.constellation_points()
	for i in points.size():
		var lit := i < _constellation_lit
		if lit and i > 0 and i - 1 < _constellation_lit:
			_canvas.draw_line(points[i - 1], points[i], Color(Palette.FRAME, 0.6))
		var p: Vector2 = points[i]
		if lit:
			_canvas.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color.WHITE)
			_canvas.draw_rect(Rect2(p + Vector2(-2, 0), Vector2(1, 1)), Palette.QUAD_TEXT)
			_canvas.draw_rect(Rect2(p + Vector2(1, 0), Vector2(1, 1)), Palette.QUAD_TEXT)
		else:
			_canvas.draw_rect(Rect2(p, Vector2(1, 1)), Palette.LABEL.darkened(0.3))
	if _constellation_lit >= Regions.CONSTELLATION_STARS:
		var shine := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 600.0)
		for p: Vector2 in points:
			_canvas.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(Palette.QUAD_TEXT, shine * 0.5))
