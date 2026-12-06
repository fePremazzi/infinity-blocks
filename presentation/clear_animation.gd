class_name ClearAnimation
## A limpeza de linha na tela (ticket 15), dentro dos 20 ticks de atraso de limpeza:
##   ticks 0–4   as linhas acendem no tom claro de cada bloco;
##   ticks 4–16  os blocos se partem em estilhaços, do centro para as bordas;
##   ticks 16–20 as linhas de cima descem de uma vez e assentam com quique de 1 px.
## A Simulação já tirou as linhas no travamento; até o tick 16 a Apresentação desenha o Tabuleiro
## de antes, montado com as linhas e células que o evento LINES_CLEARED traz.

const LIGHT_END := 4
const SHATTER_END := 16
const TICKS := 20


## O Tabuleiro como estava antes da limpeza: devolve as linhas `rows` (com as células `cells`)
## ao seu lugar. Não mexe no Tabuleiro recebido.
static func board_before(after: Board, rows: Array, cells: Array) -> Board:
	var out := Board.new()
	var src := 0
	var removed := {}
	for i in rows.size():
		removed[rows[i]] = cells[i]
	for y in Board.HEIGHT:
		if removed.has(y):
			var row: Array = removed[y]
			for x in Board.WIDTH:
				out.set_cell(x, y, row[x])
		else:
			if src < Board.HEIGHT:
				for x in Board.WIDTH:
					out.set_cell(x, y, after.cell(x, src))
			src += 1
	return out
