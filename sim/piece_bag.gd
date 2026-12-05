class_name PieceBag
extends RefCounted
## 7-bag: cada grupo de 7 Peças contém cada uma exatamente uma vez, em ordem sorteada.

var _prng: Prng
var _queue: Array[int] = []


func _init(prng: Prng) -> void:
	_prng = prng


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
