class_name Danger
## Perigo (GDD §15): a pilha chegou a 4 linhas ou menos do topo visível. A Apresentação calcula
## lendo o Tabuleiro; não é regra, então fica fora da Simulação e do Replay.

const VISIBLE_ROWS := 20
const MARGIN := 4


static func active(board: Board) -> bool:
	for y in range(VISIBLE_ROWS - MARGIN, Board.HEIGHT):
		for x in Board.WIDTH:
			if board.cell(x, y) != 0:
				return true
	return false
