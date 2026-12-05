extends GdUnitTestSuite
## Replay .ibr: binário little-endian.
##   "IBRP" · u16 versão do formato · u16 rules_version · u8 tamanho + versão do jogo (UTF-8)
##   · u32 Seed · MatchConfig (u8 mode, start_level, das, arr, soft_drop_factor, countdown)
##   · u32 total de ticks · u32 state_hash final
##   · varint quantidade de mudanças · por mudança: varint ticks desde a anterior + u16 Comandos
##   · u32 CRC32 de tudo o que vem antes.
## Os Comandos começam em 0 e só entram quando mudam.

const SEED := 12345
const HashScript := preload("res://test/sim/state_hash_test.gd")

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


func test_crc32_matches_reference_vector() -> void:
	assert_int(Codec.crc32("123456789".to_ascii_buffer())).is_equal(0xCBF43926)


func test_varint_uses_seven_bits_per_byte() -> void:
	for case: Array in [[0, [0x00]], [127, [0x7F]], [128, [0x80, 0x01]], [300, [0xAC, 0x02]]]:
		var out := StreamPeerBuffer.new()
		Codec.put_varint(out, case[0])
		assert_array(Array(out.data_array)).is_equal(case[1])
		out.seek(0)
		assert_int(Codec.get_varint(out)).is_equal(case[0])


func _tiny() -> Replay:
	var replay := Replay.new(7, 1, MatchConfig.new(), "0.1")
	for mask in [0, Commands.LEFT, Commands.LEFT, 0, Commands.HARD]:
		replay.record(mask)
	replay.final_hash = 0xDEADBEEF
	return replay


# Bytes calculados à mão; o CRC veio do zlib.crc32 do Python.
func test_tiny_replay_encodes_to_the_documented_bytes() -> void:
	var expected := [
		0x49, 0x42, 0x52, 0x50,  # IBRP
		0x01, 0x00,  # formato 1
		0x01, 0x00,  # rules_version 1
		0x03, 0x30, 0x2E, 0x31,  # "0.1"
		0x07, 0x00, 0x00, 0x00,  # Seed 7
		0x00, 0x01, 0x0A, 0x02, 0x14, 0x00,  # Maratona, nível 1, DAS 10, ARR 2, soft 20, sem contagem
		0x05, 0x00, 0x00, 0x00,  # 5 ticks
		0xEF, 0xBE, 0xAD, 0xDE,  # hash final
		0x03,  # 3 mudanças
		0x01, 0x01, 0x00,  # tick 1: LEFT
		0x02, 0x00, 0x00,  # tick 3: nada
		0x01, 0x08, 0x00,  # tick 4: HARD
		0x29, 0x41, 0x71, 0xAA,  # CRC32
	]
	assert_array(Array(_tiny().encode())).is_equal(expected)


func test_decode_reads_back_what_encode_wrote() -> void:
	var config := MatchConfig.new()
	config.mode = MatchConfig.Mode.SPRINT
	config.start_level = 4
	config.das = 7
	config.arr = 0
	config.soft_drop_factor = 0
	config.countdown = true
	var replay := Replay.new(0xFEDCBA98, 1, config, "1.2.3")
	for t in 1000:
		replay.record(HashScript.scripted_mask(t))
	replay.final_hash = 0x01020304

	var back := Replay.decode(replay.encode())

	assert_object(back).is_not_null()
	assert_int(back.seed).is_equal(0xFEDCBA98)
	assert_int(back.rules_version).is_equal(1)
	assert_str(back.game_version).is_equal("1.2.3")
	assert_int(back.config.mode).is_equal(MatchConfig.Mode.SPRINT)
	assert_int(back.config.start_level).is_equal(4)
	assert_int(back.config.das).is_equal(7)
	assert_int(back.config.arr).is_equal(0)
	assert_int(back.config.soft_drop_factor).is_equal(0)
	assert_bool(back.config.countdown).is_true()
	assert_int(back.total_ticks()).is_equal(1000)
	assert_int(back.final_hash).is_equal(0x01020304)
	for t in 1000:
		assert_int(back.mask_at(t)).is_equal(HashScript.scripted_mask(t))


func test_decode_rejects_a_corrupted_file() -> void:
	var bytes := _tiny().encode()
	bytes[13] ^= 0x01
	assert_object(Replay.decode(bytes)).is_null()


func test_decode_rejects_a_file_that_is_not_a_replay() -> void:
	assert_object(Replay.decode("not a replay at all".to_utf8_buffer())).is_null()
	assert_object(Replay.decode(PackedByteArray())).is_null()


## Grava uma Partida enquanto joga, como o Driver fará.
func _recorded_match() -> Replay:
	var config := MatchConfig.new()
	config.mode = MatchConfig.Mode.SPRINT
	config.countdown = true
	var sim := Simulation.new(SEED, rules, config)
	var replay := Replay.new(SEED, rules.rules_version, config)
	for t in 1500:
		var mask := HashScript.scripted_mask(t)
		replay.record(mask)
		sim.step(mask)
	replay.final_hash = sim.state_hash()
	return replay


func test_a_recorded_match_replays_to_the_same_final_state() -> void:
	var replay := Replay.decode(_recorded_match().encode())
	assert_bool(replay.verify(rules)).is_true()


func test_verify_fails_when_the_replay_diverges() -> void:
	var replay := _recorded_match()
	replay.final_hash ^= 1
	assert_bool(replay.verify(rules)).is_false()
