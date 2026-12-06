class_name Regions
## As Regiões do cosmos (ticket 07): qual cenário cada modo mostra conforme o progresso.
## Maratona: uma a cada 3 níveis. Sprint: a cada 8 linhas. Ultra: a cada 24 s. Infinito: Deriva.
## Cada Região tem 3 camadas de parallax em assets/regions/<id>_<camada>.png.

const IDS: Array[String] = ["nursery", "rings", "fractal", "supernova", "horizon", "drift"]
## As 5 da progressão, do calmo ao intenso; a Deriva é só do Infinito.
const PROGRESSION: Array[String] = ["nursery", "rings", "fractal", "supernova", "horizon"]
const LAYERS: Array[String] = ["far", "mid", "near"]
const NAMES := {
	"nursery": "BERÇÁRIO ESTELAR", "rings": "CINTURÃO DE ANÉIS", "fractal": "CAMPO FRACTAL",
	"supernova": "SUPERNOVA", "horizon": "HORIZONTE DE EVENTOS", "drift": "DERIVA",
}
const LEVELS_PER_REGION := 3
## Estrelas da constelação ∞ da Deriva; uma acende a cada LINES_PER_STAR linhas.
const CONSTELLATION_STARS := 40
const LINES_PER_STAR := 5


static func for_progress(mode: int, level: int, lines: int, game_ticks: int, rules: Rules) -> String:
	var n := PROGRESSION.size()
	var index := 0
	match mode:
		MatchConfig.Mode.INFINITE:
			return "drift"
		MatchConfig.Mode.SPRINT:
			index = lines * n / rules.sprint_lines
		MatchConfig.Mode.ULTRA:
			index = game_ticks * n / rules.ultra_ticks
		_:
			index = (level - 1) / LEVELS_PER_REGION
	return PROGRESSION[clampi(index, 0, n - 1)]


static func constellation_lit(lines: int) -> int:
	return mini(CONSTELLATION_STARS, lines / LINES_PER_STAR)


static func layer_path(id: String, layer: String) -> String:
	return "res://assets/regions/%s_%s.png" % [id, layer]


## Pontos da lemniscata de Bernoulli, largos o bastante para os laços aparecerem dos dois lados do Tabuleiro.
static func constellation_points() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var n := Regions.CONSTELLATION_STARS
	for i in n:
		var t := TAU * i / n
		var d := 1.0 + sin(t) * sin(t)
		out.append(Vector2(320 + 290 * cos(t) / d, 180 + 290 * sin(t) * cos(t) / d).round())
	return out
