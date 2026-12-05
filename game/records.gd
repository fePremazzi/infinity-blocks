class_name Records
extends RefCounted
## Top 10 de Maratona, Sprint e Ultra. Cada recorde é um Dictionary simples (vai para o records.json).
## O Infinito não tem ranking.

const SIZE := 10
const KEYS := {
	MatchConfig.Mode.MARATHON: "marathon",
	MatchConfig.Mode.SPRINT: "sprint",
	MatchConfig.Mode.ULTRA: "ultra",
}


class InsertResult:
	## Posição de 1 a 10, ou 0 se não entrou.
	var rank := 0
	## O recorde que ficou de fora (o 11º), ou {} se ninguém saiu.
	var evicted := {}


var _tables := {}


func _init() -> void:
	for key: String in KEYS.values():
		_tables[key] = []


func top(mode: int) -> Array:
	if not KEYS.has(mode):
		return []
	return _tables[KEYS[mode]].duplicate()


func insert(mode: int, record: Dictionary) -> InsertResult:
	var result := InsertResult.new()
	if not KEYS.has(mode):
		return result
	var table: Array = _tables[KEYS[mode]]
	var at := table.size()
	for i in table.size():
		if _better(mode, record, table[i]):
			at = i
			break
	table.insert(at, record)
	if table.size() > SIZE:
		result.evicted = table.pop_back()
	if at < SIZE:
		result.rank = at + 1
	return result


## a vem antes de b? Em empate total, quem já estava fica na frente.
static func _better(mode: int, a: Dictionary, b: Dictionary) -> bool:
	var keys: Array
	match mode:
		MatchConfig.Mode.SPRINT:
			keys = [[a.time_ms, b.time_ms, -1], [a.pieces, b.pieces, -1]]
		MatchConfig.Mode.ULTRA:
			keys = [[a.score, b.score, 1], [a.lines, b.lines, 1]]
		_:
			keys = [[a.score, b.score, 1], [a.time_ms, b.time_ms, -1]]
	keys.append([a.date, b.date, -1])
	for k: Array in keys:
		if k[0] != k[1]:
			return (k[0] > k[1]) == (k[2] == 1)
	return false


func to_dict() -> Dictionary:
	return _tables.duplicate(true)


static func from_dict(data: Dictionary) -> Records:
	var records := Records.new()
	for key: String in KEYS.values():
		if data.get(key) is Array:
			records._tables[key] = data[key].duplicate(true)
	return records
