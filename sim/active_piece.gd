class_name ActivePiece
extends RefCounted
## Uma Peça posicionada: tipo, rotação (0..3) e o canto inferior esquerdo da caixa.
## É imutável: mover ou girar cria outra.

var kind: int
var rotation: int
var x: int
var y: int


func _init(p_kind: int, p_rotation: int, p_x: int, p_y: int) -> void:
	kind = p_kind
	rotation = p_rotation
	x = p_x
	y = p_y


func cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in Piece.cells(kind, rotation):
		out.append(Vector2i(x + c.x, y + c.y))
	return out


func moved(dx: int, dy: int) -> ActivePiece:
	return ActivePiece.new(kind, rotation, x + dx, y + dy)


func rotated(new_rotation: int, dx: int, dy: int) -> ActivePiece:
	return ActivePiece.new(kind, new_rotation, x + dx, y + dy)
