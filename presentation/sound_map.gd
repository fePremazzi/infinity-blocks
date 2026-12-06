class_name SoundMap
## Quais sons os eventos de um tick da Simulação tocam (ticket 11). Ids dos sons em AudioDirector.
## O combo vira "combo_<passo>" (tom na escala pentatônica); B2B e perfect clear são camadas por cima.


static func for_events(events: Array[SimEvent]) -> Array[String]:
	var out: Array[String] = []
	var hard := events.any(func(e: SimEvent) -> bool: return e.type == SimEvent.HARD_DROPPED)
	for e in events:
		match e.type:
			SimEvent.MOVED:
				out.append("move")
			SimEvent.ROTATED:
				out.append("rotate")
			SimEvent.HELD:
				out.append("hold")
			SimEvent.HARD_DROPPED:
				out.append("hard_drop")
			SimEvent.LOCKED:
				if not hard:
					out.append("lock")
			SimEvent.LINES_CLEARED:
				out.append_array(_clear(e.data))
			SimEvent.COUNTDOWN:
				out.append("go" if e.data.n == 0 else "count")
			SimEvent.LEVEL_UP:
				out.append("level_up")
			SimEvent.TOP_OUT:
				out.append("jingle_game_over")
			SimEvent.MODE_FINISHED:
				out.append("jingle_victory")
			SimEvent.BOARD_DISSOLVED:
				out.append("dissolve")
	return out


static func _clear(d: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if d.tspin == TSpin.MINI:
		out.append("tspin_mini")
	elif d.tspin == TSpin.FULL:
		out.append("tspin_clear" if d.lines > 0 else "tspin")
	elif d.lines > 0:
		out.append("clear_%d" % d.lines)
	if d.combo >= 1:
		out.append("combo_%d" % d.combo)
	if d.b2b:
		out.append("b2b")
	if d.perfect_clear:
		out.append("perfect_clear")
	return out
