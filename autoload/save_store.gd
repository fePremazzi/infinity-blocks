extends Node
## Recordes, Estatísticas e Replays em user:// (= %APPDATA%\Infinity Blocks). Ticket 17.
## Salva no fim de cada Partida. O Replay só fica em disco enquanto o recorde estiver no top 10.

const RECORDS_FILE := "records.json"
const SCHEMA_VERSION := 1
## Migrações de records.json: MIGRATIONS[i] leva da versão i+1 para i+2.
const MIGRATIONS: Array[Callable] = []

var files := SaveFiles.new("user://")
var records := Records.new()
var stats := Stats.new()


func _ready() -> void:
	load_all()


func load_all() -> void:
	var data := SaveFiles.migrate(files.load_json(RECORDS_FILE, {"schema_version": SCHEMA_VERSION}), MIGRATIONS)
	records = Records.from_dict(data.get("records", {}))
	stats = Stats.from_dict(data.get("stats", {}))


func save_all() -> void:
	files.save_json(RECORDS_FILE, {
		"schema_version": SCHEMA_VERSION, "records": records.to_dict(), "stats": stats.to_dict(),
	})


func best(mode: int) -> Dictionary:
	var top := records.top(mode)
	return top[0] if not top.is_empty() else {}


## Fim de uma Partida que terminou (top-out, meta ou tempo): soma nas Estatísticas e tenta o top 10.
## Devolve o registro e a posição (0 se não entrou).
func finish_match(sim: Simulation, tally: MatchTally, replay: Replay) -> Dictionary:
	tally.add_to(stats, sim)
	var rec := tally.record(sim, Time.get_datetime_string_from_system(true) + "Z", _new_id(), _game_version())
	var rank := 0
	if Records.KEYS.has(sim.config().mode):
		rec.replay = "replays/%s.ibr" % rec.id
		var result := records.insert(sim.config().mode, rec)
		rank = result.rank
		if rank > 0:
			replay.final_hash = sim.state_hash()
			files.save_bytes(rec.replay, replay.encode())
		if not result.evicted.is_empty() and result.evicted.id != rec.id:
			files.delete(result.evicted.get("replay", ""))
		if rank == 0:
			rec.replay = ""
	save_all()
	return {"record": rec, "rank": rank}


## O jogador saiu no meio: só as Estatísticas contam.
func abandon_match(sim: Simulation, tally: MatchTally) -> void:
	tally.add_to(stats, sim)
	save_all()


static func _new_id() -> String:
	return "%08x%08x" % [randi(), randi()]


static func _game_version() -> String:
	return ProjectSettings.get_setting("application/config/version", "")
