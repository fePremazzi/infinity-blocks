extends GdUnitTestSuite

const LETTERS := "IOTSZJL"


func _draw_letters(bag: PieceBag, count: int) -> String:
	var out := ""
	for i in count:
		out += LETTERS[bag.next_piece()]
	return out


# Bag de 7 embaralhado por Fisher-Yates (i de 6 a 1, j = next_below(i + 1)) a partir
# da ordem base I O T S Z J L. Sequência calculada pelo porte em Python do C de referência.
func test_sequence_is_golden_for_known_seed() -> void:
	var bag := PieceBag.new(Prng.from_seed(12345))
	assert_str(_draw_letters(bag, 21)).is_equal("ILZTSJOTSZLJOIIJTZOLS")


func test_every_group_of_seven_has_each_piece_once() -> void:
	for seed in [0, 1, 42, 12345, 0xFFFFFFFF]:
		var bag := PieceBag.new(Prng.from_seed(seed))
		for group in 20:
			var seen := {}
			for i in Piece.COUNT:
				seen[bag.next_piece()] = true
			assert_int(seen.size()).override_failure_message("seed %d, grupo %d" % [seed, group]).is_equal(Piece.COUNT)
