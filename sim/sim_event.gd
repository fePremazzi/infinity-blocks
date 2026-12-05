class_name SimEvent
extends RefCounted
## Algo que aconteceu num tick, para a Apresentação reagir. Não altera regras.

enum { PIECE_SPAWNED, MOVED, ROTATED, HELD, HARD_DROPPED, LOCKED, LINES_CLEARED, LEVEL_UP, TOP_OUT, MODE_FINISHED }

var type: int
var data: Dictionary


func _init(p_type: int, p_data: Dictionary = {}) -> void:
	type = p_type
	data = p_data
