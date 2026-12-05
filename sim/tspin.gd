class_name TSpin
## Detecção de T-spin pela regra dos 3 cantos.

const NONE := 0
const MINI := 1
const FULL := 2

## Índice do kick 1x2 (5º teste), que promove um mini para T-spin cheio.
const PROMOTING_KICK := 4

const CORNERS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 2), Vector2i(2, 2)]

## Os dois cantos do lado do bico, por rotação (0 cima, 1 direita, 2 baixo, 3 esquerda).
const FRONT: Array = [
	[Vector2i(0, 2), Vector2i(2, 2)],
	[Vector2i(2, 0), Vector2i(2, 2)],
	[Vector2i(0, 0), Vector2i(2, 0)],
	[Vector2i(0, 0), Vector2i(0, 2)],
]


static func detect(board: Board, piece: ActivePiece, last_action_was_rotation: bool, kick_index: int) -> int:
	if piece.kind != Piece.Kind.T or not last_action_was_rotation:
		return NONE
	var occupied := 0
	for c in CORNERS:
		if not board.is_free(piece.x + c.x, piece.y + c.y):
			occupied += 1
	if occupied < 3:
		return NONE
	var front := 0
	for c: Vector2i in FRONT[piece.rotation]:
		if not board.is_free(piece.x + c.x, piece.y + c.y):
			front += 1
	if front == 2 or kick_index == PROMOTING_KICK:
		return FULL
	return MINI
