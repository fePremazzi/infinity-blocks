class_name Replay
extends RefCounted
## Gravação de uma Partida: Seed, MatchConfig e os Comandos de cada tick (só quando mudam).
## Reproduzir com as mesmas Regras chega ao mesmo state_hash final. Formato .ibr em test/sim/replay_test.gd.

const MAGIC := "IBRP"
const FORMAT_VERSION := 1
## Tamanho mínimo: cabeçalho fixo com versão do jogo vazia, zero mudanças, CRC.
const _MIN_SIZE := 4 + 2 + 2 + 1 + 4 + 6 + 4 + 4 + 1 + 4

var seed: int
var rules_version: int
var game_version: String
var config: MatchConfig
var final_hash := 0
## Mudanças de Comandos como (tick, máscara), em ordem de tick.
var _changes: Array[Vector2i] = []
var _ticks := 0
var _last_mask := 0


func _init(p_seed: int, p_rules_version: int, p_config: MatchConfig, p_game_version: String = "") -> void:
	seed = p_seed & 0xFFFFFFFF
	rules_version = p_rules_version
	config = p_config
	game_version = p_game_version


## Grava os Comandos do próximo tick.
func record(mask: int) -> void:
	if mask != _last_mask:
		_changes.append(Vector2i(_ticks, mask))
		_last_mask = mask
	_ticks += 1


func total_ticks() -> int:
	return _ticks


func mask_at(tick: int) -> int:
	var mask := 0
	for change in _changes:
		if change.x > tick:
			break
		mask = change.y
	return mask


## Joga a Partida inteira de novo e devolve a Simulação no fim.
func play(rules: Rules) -> Simulation:
	var sim := Simulation.new(seed, rules, config)
	var mask := 0
	var next := 0
	for t in _ticks:
		if next < _changes.size() and _changes[next].x == t:
			mask = _changes[next].y
			next += 1
		sim.step(mask)
	return sim


func verify(rules: Rules) -> bool:
	return rules.rules_version == rules_version and play(rules).state_hash() == final_hash


func encode() -> PackedByteArray:
	var out := StreamPeerBuffer.new()
	out.put_data(MAGIC.to_ascii_buffer())
	out.put_u16(FORMAT_VERSION)
	out.put_u16(rules_version)
	var version := game_version.to_utf8_buffer()
	out.put_u8(version.size())
	out.put_data(version)
	out.put_u32(seed)
	for v in [config.mode, config.start_level, config.das, config.arr, config.soft_drop_factor, int(config.countdown)]:
		out.put_u8(v)
	out.put_u32(_ticks)
	out.put_u32(final_hash)
	Codec.put_varint(out, _changes.size())
	var prev := 0
	for change in _changes:
		Codec.put_varint(out, change.x - prev)
		out.put_u16(change.y)
		prev = change.x
	out.put_u32(Codec.crc32(out.data_array))
	return out.data_array


## Devolve null se os bytes não forem um Replay válido desta versão do formato.
static func decode(bytes: PackedByteArray) -> Replay:
	if bytes.size() < _MIN_SIZE or bytes.slice(0, 4).get_string_from_ascii() != MAGIC:
		return null
	var body := bytes.slice(0, bytes.size() - 4)
	var src := StreamPeerBuffer.new()
	src.data_array = bytes
	src.seek(bytes.size() - 4)
	if src.get_u32() != Codec.crc32(body):
		return null
	src.data_array = body
	src.seek(4)
	if src.get_u16() != FORMAT_VERSION:
		return null
	var p_rules_version := src.get_u16()
	var version_size := src.get_u8()
	if src.get_available_bytes() < version_size + 4 + 6 + 8 + 1:
		return null
	var version_bytes: PackedByteArray = src.get_data(version_size)[1]
	var p_game_version := version_bytes.get_string_from_utf8()
	var p_seed := src.get_u32()
	var p_config := MatchConfig.new()
	p_config.mode = src.get_u8() as MatchConfig.Mode
	p_config.start_level = src.get_u8()
	p_config.das = src.get_u8()
	p_config.arr = src.get_u8()
	p_config.soft_drop_factor = src.get_u8()
	p_config.countdown = src.get_u8() != 0
	var replay := Replay.new(p_seed, p_rules_version, p_config, p_game_version)
	var ticks := src.get_u32()
	replay.final_hash = src.get_u32()
	var count := Codec.get_varint(src)
	if count < 0:
		return null
	var tick := 0
	for i in count:
		var delta := Codec.get_varint(src)
		if delta < 0 or src.get_available_bytes() < 2:
			return null
		tick += delta
		var mask := src.get_u16()
		replay._changes.append(Vector2i(tick, mask))
		replay._last_mask = mask
	replay._ticks = ticks
	return replay
