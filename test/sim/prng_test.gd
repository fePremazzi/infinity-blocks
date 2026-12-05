extends GdUnitTestSuite

# Valores de referência: implementação oficial em C de xoshiro128**
# (https://prng.di.unimi.it/xoshiro128starstar.c) com estado {1, 2, 3, 4},
# o mesmo vetor usado nos testes do crate rand_xoshiro.
func test_from_state_matches_reference_vector() -> void:
	var prng := Prng.from_state(1, 2, 3, 4)
	var got: Array[int] = []
	for i in 8:
		got.append(prng.next_u32())
	assert_array(got).is_equal([11520, 0, 5927040, 70819200, 2031721883, 1637235492, 1287239034, 3734860849])


# Semeadura: 4 saídas de splitmix32 (soma 0x9E3779B9; mistura 0x21F0AAAD/0x735A2D97)
# formam o estado. Valores calculados pelo porte em Python do C de referência.
func test_from_seed_is_golden() -> void:
	var prng := Prng.from_seed(12345)
	var got: Array[int] = []
	for i in 5:
		got.append(prng.next_u32())
	assert_array(got).is_equal([1093274547, 203003357, 3741353573, 3803725158, 4178738660])


# Inteiro uniforme em [0, n) por rejeição (descarta r >= 2^32 - (2^32 % n)).
func test_next_below_is_golden_and_in_range() -> void:
	var prng := Prng.from_seed(12345)
	var got: Array[int] = []
	for i in 10:
		got.append(prng.next_below(7))
	assert_array(got).is_equal([1, 4, 6, 2, 5, 5, 0, 1, 5, 0])
