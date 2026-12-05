class_name InputMapper
extends RefCounted
## Único ponto que conhece teclado e controle: converte o estado das ações em bitmask de Comandos.

const COMMAND_ACTIONS := {
	"move_left": Commands.LEFT,
	"move_right": Commands.RIGHT,
	"soft_drop": Commands.SOFT,
	"hard_drop": Commands.HARD,
	"rotate_cw": Commands.CW,
	"rotate_ccw": Commands.CCW,
	"hold": Commands.HOLD,
}


func read_mask() -> int:
	var mask := 0
	for action: String in COMMAND_ACTIONS:
		if Input.is_action_pressed(action):
			mask |= COMMAND_ACTIONS[action]
	return mask | _stick_mask()


## Analógico: só o eixo mais forte vale (sem diagonais), e o ↑ não faz nada.
func _stick_mask() -> int:
	var x := Input.get_action_strength("stick_right") - Input.get_action_strength("stick_left")
	var y := Input.get_action_strength("stick_down") - Input.get_action_strength("stick_up")
	if maxf(absf(x), absf(y)) < DefaultBindings.STICK_DEAD_ZONE:
		return 0
	if absf(x) >= absf(y):
		return Commands.RIGHT if x > 0.0 else Commands.LEFT
	return Commands.SOFT if y > 0.0 else 0
