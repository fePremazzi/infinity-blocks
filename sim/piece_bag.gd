class_name PieceBag
extends RefCounted
## 7-bag: cada grupo de 7 Peças contém cada uma exatamente uma vez, em ordem sorteada.

var _prng: Prng
var _queue: Array[int] = []


func _init(prng: Prng) -> void:
	_prng = prng


## Estado em tipos simples: o PRNG e o que sobrou do bag atual.
func state() -> Dictionary:
	return {"prng": _prng.state(), "queue": _queue.duplicate()}


static func from_state(state: Dictionary) -> PieceBag:
	var s: Array = state.prng
	var bag := PieceBag.new(Prng.from_state(s[0], s[1], s[2], s[3]))
	bag._queue.assign(state.queue)
	return bag


func next_piece() -> int:
	if _queue.is_empty():
		_refill()
	return _queue.pop_front()


func _refill() -> void:
	var bag: Array[int] = []
	for kind in Piece.COUNT:
		bag.append(kind)
	for i in range(Piece.COUNT - 1, 0, -1):
		var j := _prng.next_below(i + 1)
		var tmp := bag[i]
		bag[i] = bag[j]
		bag[j] = tmp
	_queue.append_array(bag)
