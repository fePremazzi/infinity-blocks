class_name Garbage
## Lixo: quantas linhas uma limpeza manda. As tabelas ficam nas Regras.


## combo é o contador depois desta limpeza (0 na primeira limpeza seguida).
## b2b é o Back-to-Back aplicado nesta limpeza.
static func lines_sent(rules: Rules, lines: int, tspin: int, b2b: bool, combo: int, perfect_clear: bool) -> int:
	if lines <= 0:
		return 0
	var sent := 0
	var bonus := 0
	match tspin:
		TSpin.FULL:
			sent = rules.garbage_tspin[lines]
			bonus = rules.garbage_b2b_tspin[lines]
		TSpin.MINI:
			sent = rules.garbage_tspin_mini[lines]
			bonus = rules.garbage_b2b_tspin_mini[lines]
		_:
			sent = rules.garbage_lines[lines]
			bonus = rules.garbage_b2b_lines[lines]
	if b2b:
		sent += bonus
	if combo >= 0:
		sent += rules.garbage_combo[mini(combo, rules.garbage_combo.size() - 1)]
	if perfect_clear:
		sent += rules.garbage_perfect_clear
	return sent
