extends GdUnitTestSuite
## Kicks do SRS. Os valores esperados vêm das tabelas oficiais (y para cima):
##   JLSTZ 0->R: (0,0) (-1,0) (-1,+1) (0,-2) (-1,-2)
##   JLSTZ R->0: (0,0) (+1,0) (+1,-1) (0,+2) (+1,+2)
##   I     R->2: (0,0) (-1,0) (+2,0)  (-1,+2) (+2,-1)
## A posição da Peça é o canto inferior esquerdo da sua caixa (3x3, ou 4x4 para o I).

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func _cells(piece: ActivePiece) -> Array[Vector2i]:
	var out := piece.cells()
	out.sort()
	return out


func test_rotation_in_open_space_uses_first_test() -> void:
	var board := Board.new()
	var t := ActivePiece.new(Piece.Kind.T, 0, 3, 10)

	var result := Srs.try_rotate(board, t, Srs.CW, rules)

	assert_int(result.kick_index).is_equal(0)
	assert_int(result.piece.rotation).is_equal(1)
	# T apontando para a direita: coluna do meio mais o bico à direita.
	assert_array(_cells(result.piece)).is_equal([Vector2i(4, 10), Vector2i(4, 11), Vector2i(4, 12), Vector2i(5, 11)])


func test_ccw_against_left_wall_kicks_right() -> void:
	var board := Board.new()
	# T em R encostado na parede: caixa em x = -1, células nas colunas 0 e 1.
	var t := ActivePiece.new(Piece.Kind.T, 1, -1, 10)

	var result := Srs.try_rotate(board, t, Srs.CCW, rules)

	assert_int(result.kick_index).is_equal(1)
	assert_int(result.piece.rotation).is_equal(0)
	assert_int(result.piece.x).is_equal(0)
	assert_int(result.piece.y).is_equal(10)


func test_i_against_right_wall_kicks_left() -> void:
	var board := Board.new()
	# I vertical (R) na coluna 9: caixa 4x4 em x = 7.
	var i := ActivePiece.new(Piece.Kind.I, 1, 7, 10)

	var result := Srs.try_rotate(board, i, Srs.CW, rules)

	assert_int(result.kick_index).is_equal(1)
	assert_int(result.piece.rotation).is_equal(2)
	assert_array(_cells(result.piece)).is_equal([Vector2i(6, 11), Vector2i(7, 11), Vector2i(8, 11), Vector2i(9, 11)])


func test_t_twists_down_with_fifth_test() -> void:
	# T em 0 com a caixa em (3, 2). Os testes 1-4 batem em (4,2) ou (3,4); o 5º, (-1,-2), entra.
	var board := Board.from_rows([
		"...X......",
		"..........",
		"....X.....",
		"..........",
		"..........",
	])
	var t := ActivePiece.new(Piece.Kind.T, 0, 3, 2)

	var result := Srs.try_rotate(board, t, Srs.CW, rules)

	assert_int(result.kick_index).is_equal(4)
	assert_int(result.piece.x).is_equal(2)
	assert_int(result.piece.y).is_equal(0)
	assert_array(_cells(result.piece)).is_equal([Vector2i(3, 0), Vector2i(3, 1), Vector2i(3, 2), Vector2i(4, 1)])


func test_blocked_rotation_fails_and_keeps_piece() -> void:
	# Poço de 1 coluna: o I vertical não tem para onde girar.
	var rows: Array[String] = []
	for r in 6:
		rows.append("XXXX.XXXXX")
	var board := Board.from_rows(rows)
	var i := ActivePiece.new(Piece.Kind.I, 1, 2, 0)

	var result := Srs.try_rotate(board, i, Srs.CW, rules)

	assert_int(result.kick_index).is_equal(-1)
	assert_object(result.piece).is_same(i)
