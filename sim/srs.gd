class_name Srs
## Rotação SRS com as tabelas de kick das Regras.

const CW := 1
const CCW := -1


class RotateResult:
	extends RefCounted
	var piece: ActivePiece
	## Índice do teste de kick que funcionou (0..4), ou -1 se a rotação falhou.
	var kick_index: int

	func _init(p_piece: ActivePiece, p_kick_index: int) -> void:
		piece = p_piece
		kick_index = p_kick_index


static func try_rotate(board: Board, piece: ActivePiece, direction: int, rules: Rules) -> RotateResult:
	var to := (piece.rotation + direction + 4) % 4
	var kicks: Array = [Vector2i.ZERO]
	if piece.kind != Piece.Kind.O:
		var table: Array = rules.kicks_i if piece.kind == Piece.Kind.I else rules.kicks_jlstz
		kicks = table[piece.rotation * 2 + (0 if direction == CW else 1)]
	for i in kicks.size():
		var k: Vector2i = kicks[i]
		var candidate := piece.rotated(to, k.x, k.y)
		if board.fits(candidate):
			return RotateResult.new(candidate, i)
	return RotateResult.new(piece, -1)
