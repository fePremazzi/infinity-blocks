class_name Board
extends RefCounted
## Tabuleiro 10x40. A linha 0 é a de baixo. Cada célula guarda 0 (vazia), o tipo da Peça + 1
## ou GARBAGE.

const WIDTH := 10
const HEIGHT := 40
const GARBAGE := Piece.COUNT + 1

var _cells := PackedByteArray()


func _init() -> void:
	_cells.resize(WIDTH * HEIGHT)


## Monta um Tabuleiro a partir de linhas em texto, de cima para baixo; a última é a linha 0.
## "." é vazio; qualquer outro caractere é uma célula ocupada.
static func from_rows(rows: Array) -> Board:
	var board := Board.new()
	var count := rows.size()
	for i in count:
		var row: String = rows[i]
		var y := count - 1 - i
		for x in WIDTH:
			if row[x] != ".":
				board.set_cell(x, y, 1)
	return board


func cell(x: int, y: int) -> int:
	return _cells[y * WIDTH + x]


func set_cell(x: int, y: int, value: int) -> void:
	_cells[y * WIDTH + x] = value


func is_free(x: int, y: int) -> bool:
	if x < 0 or x >= WIDTH or y < 0 or y >= HEIGHT:
		return false
	return _cells[y * WIDTH + x] == 0


func fits(piece: ActivePiece) -> bool:
	for c in piece.cells():
		if not is_free(c.x, c.y):
			return false
	return true


## Grava a Peça no Tabuleiro (tipo + 1 em cada célula).
func place(piece: ActivePiece) -> void:
	for c in piece.cells():
		set_cell(c.x, c.y, piece.kind + 1)


## Remove as linhas cheias e desce as de cima. Devolve quantas foram removidas.
## Linhas cheias, de baixo para cima, e o conteúdo delas (antes de limpar).
func full_rows() -> Array[int]:
	var rows: Array[int] = []
	for y in HEIGHT:
		var full := true
		for x in WIDTH:
			if _cells[y * WIDTH + x] == 0:
				full = false
				break
		if full:
			rows.append(y)
	return rows


func row_cells(y: int) -> Array[int]:
	var out: Array[int] = []
	for x in WIDTH:
		out.append(_cells[y * WIDTH + x])
	return out


func clear_full_rows() -> int:
	var cleared := 0
	var write := 0
	for y in HEIGHT:
		var full := true
		for x in WIDTH:
			if _cells[y * WIDTH + x] == 0:
				full = false
				break
		if full:
			cleared += 1
			continue
		if write != y:
			for x in WIDTH:
				_cells[write * WIDTH + x] = _cells[y * WIDTH + x]
		write += 1
	for y in range(write, HEIGHT):
		for x in WIDTH:
			_cells[y * WIDTH + x] = 0
	return cleared


func is_empty() -> bool:
	for v in _cells:
		if v != 0:
			return false
	return true


## Cópia das células, linha 0 primeiro (WIDTH * HEIGHT bytes).
func to_bytes() -> PackedByteArray:
	return _cells.duplicate()


static func from_bytes(bytes: PackedByteArray) -> Board:
	assert(bytes.size() == WIDTH * HEIGHT, "Tabuleiro com tamanho errado")
	var board := Board.new()
	board._cells = bytes.duplicate()
	return board


## Sobe tudo `lines` linhas e preenche as de baixo com Lixo, deixando o buraco na coluna `hole`.
## Devolve false se algum bloco foi empurrado para fora do topo (garbage out).
func insert_garbage(lines: int, hole: int) -> bool:
	var fits := true
	for y in range(HEIGHT - lines, HEIGHT):
		for x in WIDTH:
			if _cells[y * WIDTH + x] != 0:
				fits = false
	for y in range(HEIGHT - 1, lines - 1, -1):
		for x in WIDTH:
			_cells[y * WIDTH + x] = _cells[(y - lines) * WIDTH + x]
	for y in lines:
		for x in WIDTH:
			_cells[y * WIDTH + x] = 0 if x == hole else GARBAGE
	return fits
