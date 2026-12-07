class_name SimEvent
extends RefCounted
## Algo que aconteceu num tick, para a Apresentação reagir. Não altera regras.
## BOARD_DISSOLVED: {reason} do top-out que o Infinito trocou pela dissolução e {cells}, o
## Tabuleiro de antes (Board.to_bytes) para a animação.
## LINES_CLEARED também traz {sent} (Lixo mandado depois de cancelar) e {canceled}.
## GARBAGE_INSERTED: {lines} que subiram por baixo.
## LOCKED: {kind} e {cells}, onde a Peça travou (para o brilho e o rastro do hard drop).
## HOLD_DENIED: hold apertado quando ainda não pode (já usou nesta Peça).
## COUNTDOWN: {n} com 3, 2, 1 e 0 (GO, no tick em que nasce a primeira Peça).

enum { PIECE_SPAWNED, MOVED, ROTATED, HELD, HARD_DROPPED, LOCKED, LINES_CLEARED, LEVEL_UP, TOP_OUT, MODE_FINISHED, COUNTDOWN, BOARD_DISSOLVED, GARBAGE_INSERTED, HOLD_DENIED }

var type: int
var data: Dictionary


func _init(p_type: int, p_data: Dictionary = {}) -> void:
	type = p_type
	data = p_data
