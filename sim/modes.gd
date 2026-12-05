class_name Modes
## Regras de fim de cada modo.


static func is_finished(config: MatchConfig, rules: Rules, lines: int) -> bool:
	match config.mode:
		MatchConfig.Mode.MARATHON:
			var levels_to_play := rules.marathon_last_level - config.start_level + 1
			return lines >= levels_to_play * rules.lines_per_level
	return false
