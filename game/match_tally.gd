class_name MatchTally
extends RefCounted
## Conta a Partida pelos eventos da Simulação. No fim gera o registro de recorde (ticket 17)
## e soma nas Estatísticas.

const MODE_KEYS := {
	MatchConfig.Mode.MARATHON: "marathon", MatchConfig.Mode.SPRINT: "sprint",
	MatchConfig.Mode.ULTRA: "ultra", MatchConfig.Mode.INFINITE: "infinite",
}
const TSPIN_KEYS := ["zero", "single", "double", "triple"]

var quads := 0
var tspins := {"zero": 0, "mini": 0, "single": 0, "double": 0, "triple": 0}
var perfect_clears := 0
var max_combo := 0
## Maior sequência de limpezas difíceis seguidas com bônus de B2B.
var max_b2b := 0
var _b2b_streak := 0


func on_events(events: Array[SimEvent]) -> void:
	for e in events:
		if e.type == SimEvent.LINES_CLEARED:
			_count(e.data)


func _count(d: Dictionary) -> void:
	var lines: int = d.lines
	if lines == 4:
		quads += 1
	if d.tspin == TSpin.MINI:
		tspins.mini += 1
	elif d.tspin == TSpin.FULL:
		tspins[TSPIN_KEYS[lines]] += 1
	if d.perfect_clear:
		perfect_clears += 1
	max_combo = maxi(max_combo, d.combo)
	if lines == 0:
		return
	if d.b2b:
		_b2b_streak += 1
		max_b2b = maxi(max_b2b, _b2b_streak)
	elif lines < 4 and d.tspin == TSpin.NONE:
		_b2b_streak = 0


func tspin_total() -> int:
	var total := 0
	for v: int in tspins.values():
		total += v
	return total


static func time_ms(sim: Simulation) -> int:
	return sim.game_ticks() * 1000 / 60


## Registro para o top 10. O campo replay fica vazio até o Replay ser salvo.
func record(sim: Simulation, date: String, id: String, game_version: String) -> Dictionary:
	var config := sim.config()
	return {
		"id": id, "mode": config.mode, "score": sim.score(), "level": sim.level(),
		"start_level": config.start_level, "lines": sim.lines(), "time_ms": time_ms(sim),
		"pieces": sim.pieces(), "quads": quads, "tspins": tspin_total(), "max_combo": max_combo,
		"date": date, "rules_version": sim.rules_version(), "game_version": game_version,
		"replay": "",
	}


func add_to(stats: Stats, sim: Simulation) -> void:
	var d := stats.data
	var mode: int = sim.config().mode
	d.matches[MODE_KEYS[mode]] += 1
	d.lines += sim.lines()
	d.pieces += sim.pieces()
	d.time_ms += time_ms(sim)
	d.quads += quads
	for key: String in tspins:
		d.tspins[key] += tspins[key]
	d.perfect_clears += perfect_clears
	d.max_combo = maxi(d.max_combo, max_combo)
	d.max_b2b = maxi(d.max_b2b, max_b2b)
