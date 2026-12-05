class_name Modes
## Regras de fim e de nível de cada modo.


## game_ticks conta a partir do GO (a contagem 3-2-1 não entra).
static func is_finished(config: MatchConfig, rules: Rules, lines: int, game_ticks: int) -> bool:
	match config.mode:
		MatchConfig.Mode.MARATHON:
			var levels_to_play := rules.marathon_last_level - config.start_level + 1
			return lines >= levels_to_play * rules.lines_per_level
		MatchConfig.Mode.SPRINT:
			return lines >= rules.sprint_lines
		MatchConfig.Mode.ULTRA:
			return game_ticks >= rules.ultra_ticks
	return false


static func level_for(config: MatchConfig, rules: Rules, lines: int) -> int:
	match config.mode:
		MatchConfig.Mode.MARATHON:
			return config.start_level + lines / rules.lines_per_level
		MatchConfig.Mode.SPRINT, MatchConfig.Mode.ULTRA:
			return 1
	return config.start_level
