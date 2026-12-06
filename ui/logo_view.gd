class_name LogoView
extends Control
## O logo (assets/sprites/logo.png) em escala inteira, com brilho estelar animado: algumas
## estrelinhas de 4 pontas acendem e apagam sobre as gemas do ∞.

const TEXTURE: Texture2D = preload("res://assets/sprites/logo.png")
## Pontos do ∞ onde as estrelinhas aparecem (em pixels do logo) e a fase de cada uma.
const SPARKLES := [Vector2(69, 3), Vector2(130, 4), Vector2(100, 20), Vector2(59, 27), Vector2(139, 11)]
const PERIOD := 2.4

var pixel_scale := 1
var _time := 0.0


static func make(p_scale: int) -> LogoView:
	var logo := LogoView.new()
	logo.pixel_scale = p_scale
	logo.custom_minimum_size = Vector2(TEXTURE.get_size() * p_scale)
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return logo


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(TEXTURE, Rect2(Vector2.ZERO, TEXTURE.get_size() * pixel_scale), false)
	for i in SPARKLES.size():
		var phase := fposmod(_time / PERIOD + i / float(SPARKLES.size()), 1.0)
		# Cada estrelinha acende no começo do ciclo e passa o resto apagada.
		var a := maxf(0.0, sin(phase * TAU * 2.0)) if phase < 0.5 else 0.0
		if a > 0.0:
			_sparkle(SPARKLES[i] * pixel_scale, a)


func _sparkle(center: Vector2, alpha: float) -> void:
	var s := float(pixel_scale)
	var c := Color(1, 1, 1, alpha)
	draw_rect(Rect2(center - Vector2(s, s) / 2.0, Vector2(s, s)), c)
	var arm := roundi(1 + 2 * alpha)
	for k in range(1, arm + 1):
		var fade := Color(1, 1, 1, alpha * (1.0 - k / float(arm + 1)))
		for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			draw_rect(Rect2(center + d * k * s - Vector2(s, s) / 2.0, Vector2(s, s)), fade)
