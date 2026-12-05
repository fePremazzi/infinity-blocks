extends GdUnitTestSuite
## T-spin pela regra dos 3 cantos da caixa 3x3 do T. Parede e chão contam como ocupados.
## Cheio: 3+ cantos com os dois cantos da frente (o lado do bico) ocupados.
## Mini: 3+ cantos com só um da frente, a não ser que a rotação tenha usado o 5º kick (o 1x2),
## que promove para cheio. Só conta se a última ação foi uma rotação.


# T apontando para baixo (estado 2) encaixado num slot de T-spin double.
func _tsd_board() -> Board:
	return Board.from_rows([
		"XXXX......",
		"XXX...XXXX",
		"XXXX.XXXXX",
	])


func test_tsd_slot_after_rotation_is_full() -> void:
	var t := ActivePiece.new(Piece.Kind.T, 2, 3, 0)
	assert_int(TSpin.detect(_tsd_board(), t, true, 0)).is_equal(TSpin.FULL)


func test_same_slot_without_rotation_is_none() -> void:
	var t := ActivePiece.new(Piece.Kind.T, 2, 3, 0)
	assert_int(TSpin.detect(_tsd_board(), t, false, 0)).is_equal(TSpin.NONE)


# T apontando para cima no chão: os 2 cantos de baixo são o chão, e só 1 canto da frente está ocupado.
func _mini_board() -> Board:
	return Board.from_rows([
		"X.........",
		"..........",
	])


func test_one_front_corner_is_mini() -> void:
	var t := ActivePiece.new(Piece.Kind.T, 0, 0, -1)
	assert_int(TSpin.detect(_mini_board(), t, true, 0)).is_equal(TSpin.MINI)


func test_fifth_kick_promotes_mini_to_full() -> void:
	var t := ActivePiece.new(Piece.Kind.T, 0, 0, -1)
	assert_int(TSpin.detect(_mini_board(), t, true, 4)).is_equal(TSpin.FULL)


func test_two_corners_is_none() -> void:
	var t := ActivePiece.new(Piece.Kind.T, 0, 3, 5)
	var board := Board.from_rows([
		"...X.X....",  # linha 5: os 2 cantos de baixo da caixa
		"..........",
		"..........",
		"..........",
		"..........",
		"..........",
	])
	assert_int(TSpin.detect(board, t, true, 0)).is_equal(TSpin.NONE)


func test_other_pieces_never_spin() -> void:
	var s := ActivePiece.new(Piece.Kind.S, 2, 3, 0)
	assert_int(TSpin.detect(_tsd_board(), s, true, 0)).is_equal(TSpin.NONE)
