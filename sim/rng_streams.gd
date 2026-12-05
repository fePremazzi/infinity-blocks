class_name RngStreams
extends RefCounted
## Os fluxos aleatórios de uma Partida, todos derivados da Seed.
## Peças e Lixo são independentes: sortear Lixo nunca altera a fila de Peças.

var pieces: Prng
var garbage: Prng


static func from_seed(seed: int) -> RngStreams:
	var streams := RngStreams.new()
	streams.pieces = Prng.from_seed(seed)
	streams.garbage = Prng.from_seed(seed)
	streams.garbage.jump()
	return streams
