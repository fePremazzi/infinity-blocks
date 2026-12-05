class_name Prng
extends RefCounted
## xoshiro128** (Blackman & Vigna), em inteiros de 32 bits emulados com máscara.
## Determinístico em qualquer plataforma: nenhuma multiplicação passa de 2^40.

const MASK := 0xFFFFFFFF

var _s0: int
var _s1: int
var _s2: int
var _s3: int


static func from_state(s0: int, s1: int, s2: int, s3: int) -> Prng:
	var prng := Prng.new()
	prng._s0 = s0 & MASK
	prng._s1 = s1 & MASK
	prng._s2 = s2 & MASK
	prng._s3 = s3 & MASK
	return prng


## Semeia o estado com 4 saídas de splitmix32 a partir de uma Seed de 32 bits.
## Os produtos ficam abaixo de 2^62, então cabem no int de 64 bits sem estourar.
static func from_seed(seed: int) -> Prng:
	var x := seed & MASK
	var state: Array[int] = []
	for i in 4:
		x = (x + 0x9E3779B9) & MASK
		var z := x
		z = ((z ^ (z >> 16)) * 0x21F0AAAD) & MASK
		z = ((z ^ (z >> 15)) * 0x735A2D97) & MASK
		z ^= z >> 15
		state.append(z)
	return from_state(state[0], state[1], state[2], state[3])


func state() -> Array[int]:
	return [_s0, _s1, _s2, _s3]


func next_u32() -> int:
	var result := (_rotl((_s1 * 5) & MASK, 7) * 9) & MASK
	var t := (_s1 << 9) & MASK
	_s2 ^= _s0
	_s3 ^= _s1
	_s1 ^= _s2
	_s0 ^= _s3
	_s2 ^= t
	_s3 = _rotl(_s3, 11)
	return result


## Inteiro uniforme em [0, n), sem viés: rejeita o resto que não cabe em múltiplos de n.
func next_below(n: int) -> int:
	assert(n > 0 and n <= 0x100000000, "n fora de (0, 2^32]")
	var limit := 0x100000000 - (0x100000000 % n)
	var r := next_u32()
	while r >= limit:
		r = next_u32()
	return r % n


## Avança 2^64 passos (polinômio de jump oficial). Gera um fluxo que não se sobrepõe ao original.
func jump() -> void:
	const JUMP := [0x8764000b, 0xf542d2d3, 0x6fa035c3, 0x77f2db5b]
	var a0 := 0
	var a1 := 0
	var a2 := 0
	var a3 := 0
	for word: int in JUMP:
		for b in 32:
			if word & (1 << b):
				a0 ^= _s0
				a1 ^= _s1
				a2 ^= _s2
				a3 ^= _s3
			next_u32()
	_s0 = a0
	_s1 = a1
	_s2 = a2
	_s3 = a3


static func _rotl(x: int, k: int) -> int:
	return ((x << k) | (x >> (32 - k))) & MASK
