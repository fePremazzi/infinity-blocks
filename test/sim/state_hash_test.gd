extends GdUnitTestSuite
## state_hash: FNV-1a de 32 bits sobre uma codificação canônica do estado (inteiros little-endian).
## Serve para comparar duas Partidas (Replay, ida e volta do snapshot, CI em plataformas diferentes).

const SEED := 12345

var rules: Rules


func before_test() -> void:
	rules = Rules.v1()


# Vetores publicados do FNV-1a 32 (draft-eastlake-fnv).
func test_fnv1a_32_matches_reference_vectors() -> void:
	assert_int(Fnv.hash32("".to_utf8_buffer())).is_equal(0x811c9dc5)
	assert_int(Fnv.hash32("a".to_utf8_buffer())).is_equal(0xe40c292c)
	assert_int(Fnv.hash32("foobar".to_utf8_buffer())).is_equal(0xbf9cf968)


## Roteiro fixo de Comandos: anda, gira e larga Peças em ritmos diferentes.
static func scripted_mask(t: int) -> int:
	var mask := 0
	if t % 40 == 39:
		mask |= Commands.HARD
	if t % 13 == 3:
		mask |= Commands.CW
	if t % 17 == 5:
		mask |= Commands.HOLD
	if t % 9 < 3:
		mask |= Commands.LEFT if (t / 40) % 2 == 0 else Commands.RIGHT
	if t % 23 < 4:
		mask |= Commands.SOFT
	return mask


static func play(sim: Simulation, from_tick: int, to_tick: int) -> void:
	for t in range(from_tick, to_tick):
		sim.step(scripted_mask(t))


func test_same_seed_and_inputs_give_the_same_hash() -> void:
	var a := Simulation.new(SEED, rules, MatchConfig.new())
	var b := Simulation.new(SEED, rules, MatchConfig.new())
	play(a, 0, 600)
	play(b, 0, 600)
	assert_int(a.state_hash()).is_equal(b.state_hash())


func test_a_different_input_changes_the_hash() -> void:
	var a := Simulation.new(SEED, rules, MatchConfig.new())
	var b := Simulation.new(SEED, rules, MatchConfig.new())
	play(a, 0, 100)
	play(b, 0, 100)
	a.step(Commands.LEFT)
	b.step(0)
	assert_int(a.state_hash()).is_not_equal(b.state_hash())


# Trava de regressão: muda só se a Simulação mudar de comportamento (ou a codificação do estado).
func test_golden_hash_for_seed_12345_and_the_script() -> void:
	var sim := Simulation.new(SEED, rules, MatchConfig.new())
	play(sim, 0, 1200)
	assert_int(sim.pieces()).is_greater(15)
	assert_int(sim.state_hash()).is_equal(2038772086)
