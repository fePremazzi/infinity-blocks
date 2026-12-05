extends GdUnitTestSuite


# O fluxo de Lixo é o fluxo de Peças depois do jump() oficial do xoshiro128** (2^64 passos).
# Valores calculados pelo porte em Python do C de referência.
func test_garbage_stream_is_pieces_stream_after_jump() -> void:
	var streams := RngStreams.from_seed(12345)
	var got: Array[int] = []
	for i in 3:
		got.append(streams.garbage.next_u32())
	assert_array(got).is_equal([385742286, 525880074, 1483992506])


func test_drawing_garbage_does_not_change_piece_sequence() -> void:
	var quiet := RngStreams.from_seed(777)
	var noisy := RngStreams.from_seed(777)
	var quiet_bag := PieceBag.new(quiet.pieces)
	var noisy_bag := PieceBag.new(noisy.pieces)
	var expected: Array[int] = []
	var got: Array[int] = []
	for i in 70:
		expected.append(quiet_bag.next_piece())
		got.append(noisy_bag.next_piece())
		for k in 5:
			noisy.garbage.next_below(10)
	assert_array(got).is_equal(expected)
