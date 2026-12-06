class_name Pentatonic
## Escala pentatônica maior fixa (ticket 11): o combo sobe uma nota por passo e para no 8º.

const STEPS := [0, 2, 4, 7, 9]
const LAST_STEP := 8


## Semitons acima da nota base para o passo de combo (1 = a base).
static func semitones(step: int) -> int:
	var i := clampi(step, 1, LAST_STEP) - 1
	return STEPS[i % STEPS.size()] + 12 * (i / STEPS.size())


static func pitch_scale(step: int) -> float:
	return pow(2.0, semitones(step) / 12.0)
