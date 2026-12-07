class_name TSpinHint
## Contorno roxo no T ao detectar o giro (ticket 15): logo depois de um ROTATED, a Apresentação
## pergunta à regra de T-spin, só lendo, se a Peça ativa travaria como T-spin (mini incluído).


static func after_rotation(sim: Simulation, kick: int) -> bool:
	var piece := sim.active_piece()
	if piece == null or piece.kind != Piece.Kind.T:
		return false
	return TSpin.detect(sim.board(), piece, true, kick) != TSpin.NONE
