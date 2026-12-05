class_name Scoring
## Pontuação de uma Peça travada: limpeza, T-spin, Back-to-Back, combo e perfect clear.

const NO_COMBO := -1


class Award:
	extends RefCounted
	var points: int
	## Back-to-Back ativo depois desta Peça.
	var b2b: bool
	## Contador de combo depois desta Peça (-1 sem combo).
	var combo: int

	func _init(p_points: int, p_b2b: bool, p_combo: int) -> void:
		points = p_points
		b2b = p_b2b
		combo = p_combo


static func award(rules: Rules, lines: int, tspin: int, perfect_clear: bool, level: int, b2b: bool, combo: int) -> Award:
	var base: int
	match tspin:
		TSpin.FULL:
			base = rules.score_tspin[lines]
		TSpin.MINI:
			base = rules.score_tspin_mini[lines]
		_:
			base = rules.score_lines[lines]
	var points := base * level

	if lines == 0:
		return Award.new(points, b2b, NO_COMBO)

	var difficult := lines == 4 or tspin != TSpin.NONE
	var b2b_bonus := difficult and b2b
	if b2b_bonus:
		points = points * rules.b2b_num / rules.b2b_den

	var new_combo := combo + 1
	points += rules.combo_points * new_combo * level

	if perfect_clear:
		var pc: int = rules.score_perfect_clear_b2b_quad if (b2b_bonus and lines == 4) else rules.score_perfect_clear[lines]
		points += pc * level

	return Award.new(points, difficult, new_combo)
