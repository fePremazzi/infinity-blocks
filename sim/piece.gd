class_name Piece
## As sete Peças. A ordem é a base do 7-bag e também o índice das tabelas de regras.
## As formas estão no estado 0 (spawn), com y para cima, dentro de uma caixa quadrada.

enum Kind { I, O, T, S, Z, J, L }

const COUNT := 7

const BOX_SIZE: Array[int] = [4, 2, 3, 3, 3, 3, 3]

const SHAPES: Array = [
	[Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2)],  # I
	[Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)],  # O
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)],  # T
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2)],  # S
	[Vector2i(0, 2), Vector2i(1, 2), Vector2i(1, 1), Vector2i(2, 1)],  # Z
	[Vector2i(0, 2), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],  # J
	[Vector2i(2, 2), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)],  # L
]


## Células da Peça na rotação dada (0..3, sentido horário), relativas à caixa.
static func cells(kind: int, rotation: int) -> Array[Vector2i]:
	var n: int = BOX_SIZE[kind]
	var out: Array[Vector2i] = []
	for c: Vector2i in SHAPES[kind]:
		var p := c
		for i in rotation:
			p = Vector2i(p.y, n - 1 - p.x)
		out.append(p)
	return out
