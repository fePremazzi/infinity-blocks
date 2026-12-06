class_name Shake
extends RefCounted
## Tremor do Tabuleiro (ticket 15): em pixels inteiros, com queda linear. Só o Tabuleiro e a
## moldura tremem; o HUD e o fundo ficam parados. Um tremor mais fraco não corta um mais forte.

## Lados do tremor livre, um por frame.
const SIDES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var px := 0
var frames := 0
var dir := Vector2i.ZERO
var elapsed := 0


## Deslocamento no frame `elapsed` de um tremor de `px` pixels que dura `frames` frames.
## `dir` fixa a direção (o hard drop empurra para baixo); ZERO troca de lado a cada frame.
static func offset(p_px: int, p_frames: int, p_elapsed: int, p_dir: Vector2i) -> Vector2i:
	if p_elapsed >= p_frames or p_frames <= 0:
		return Vector2i.ZERO
	var size := ceili(float(p_px * (p_frames - p_elapsed)) / p_frames)
	var side := p_dir if p_dir != Vector2i.ZERO else SIDES[p_elapsed % SIDES.size()]
	return side * size


func start(p_px: int, p_frames: int, p_dir := Vector2i.ZERO) -> void:
	if offset(px, frames, elapsed, dir).length() > p_px:
		return
	px = p_px
	frames = p_frames
	dir = p_dir
	elapsed = 0


func current() -> Vector2i:
	return offset(px, frames, elapsed, dir)


func advance() -> void:
	elapsed += 1
