class_name Stats
extends RefCounted
## Estatísticas da vida inteira (ticket 17). Atualizadas no fim de toda Partida, inclusive no
## Infinito e quando o jogador sai no meio.

var data := defaults()


static func defaults() -> Dictionary:
	return {
		"matches": {"marathon": 0, "sprint": 0, "ultra": 0, "infinite": 0},
		"lines": 0, "pieces": 0, "time_ms": 0, "quads": 0,
		"tspins": {"zero": 0, "mini": 0, "single": 0, "double": 0, "triple": 0},
		"perfect_clears": 0, "max_combo": 0, "max_b2b": 0,
	}


## Lê o que vier e completa as chaves que faltarem com os padrões.
static func from_dict(source: Dictionary) -> Stats:
	var stats := Stats.new()
	_merge(stats.data, source)
	return stats


static func _merge(into: Dictionary, source: Dictionary) -> void:
	for key: String in into:
		if not source.has(key):
			continue
		if into[key] is Dictionary and source[key] is Dictionary:
			_merge(into[key], source[key])
		elif not into[key] is Dictionary:
			into[key] = int(source[key])


func to_dict() -> Dictionary:
	return data.duplicate(true)
