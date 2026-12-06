extends GdUnitTestSuite
## BlockPainter: onde cada bloco fica no atlas (8 linhas: I O T S Z J L e Lixo; 4 colunas).


func test_regions_by_kind_and_variant() -> void:
	assert_object(BlockPainter.region(0, BlockPainter.BLOCK)).is_equal(Rect2(0, 0, 16, 16))
	assert_object(BlockPainter.region(2, BlockPainter.SMALL)).is_equal(Rect2(16, 32, 8, 8))
	assert_object(BlockPainter.region(6, BlockPainter.GHOST)).is_equal(Rect2(32, 96, 16, 16))
	assert_object(BlockPainter.region(3, BlockPainter.SYMBOL)).is_equal(Rect2(48, 48, 16, 16))


func test_garbage_is_the_last_row() -> void:
	assert_object(BlockPainter.region(BlockPainter.GARBAGE_ROW, BlockPainter.BLOCK)).is_equal(Rect2(0, 112, 16, 16))
	assert_int(BlockPainter.row_of_cell(Board.GARBAGE)).is_equal(BlockPainter.GARBAGE_ROW)
	assert_int(BlockPainter.row_of_cell(3)).is_equal(2)


func test_atlas_covers_every_region() -> void:
	var atlas: Texture2D = load(BlockPainter.ATLAS_PATH)
	assert_object(atlas).is_not_null()
	assert_int(atlas.get_width()).is_equal(64)
	assert_int(atlas.get_height()).is_equal(128)
