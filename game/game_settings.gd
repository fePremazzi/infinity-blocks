class_name GameSettings
extends RefCounted
## Valores das Opções (ticket 16) com padrão, limites e seção no settings.cfg (ticket 17).
## Valor inválido vira o padrão; número fora da faixa é preso aos limites.

const SCHEMA_VERSION := 1
const WINDOWED := 0
const BORDERLESS := 1
const EXCLUSIVE := 2

## chave: {section, default, e "range" [min, max, passo] ou "options" [valores]}. bool não precisa de mais nada.
const SPECS := {
	"language": {"section": "general", "default": "pt_BR", "options": ["pt_BR", "en"]},
	"das": {"section": "general", "default": 10, "range": [4, 20, 1]},
	"arr": {"section": "general", "default": 2, "range": [0, 5, 1]},
	"soft_drop": {"section": "general", "default": 20, "options": [5, 10, 20, 40, 0]},
	"next_count": {"section": "general", "default": 5, "range": [1, 6, 1]},
	"ghost": {"section": "general", "default": true},
	"vibration": {"section": "controls", "default": 100, "range": [0, 100, 10]},
	"window_mode": {"section": "video", "default": WINDOWED, "options": [WINDOWED, BORDERLESS, EXCLUSIVE]},
	## 0 = automático (a maior escala inteira que cabe no monitor).
	"scale": {"section": "video", "default": 0, "range": [0, 8, 1]},
	"vsync": {"section": "video", "default": true},
	"show_fps": {"section": "video", "default": false},
	"master_volume": {"section": "audio", "default": 80, "range": [0, 100, 10]},
	"music_volume": {"section": "audio", "default": 70, "range": [0, 100, 10]},
	"sfx_volume": {"section": "audio", "default": 80, "range": [0, 100, 10]},
	"move_sound": {"section": "audio", "default": true},
	"colorblind": {"section": "accessibility", "default": false},
	"shake": {"section": "accessibility", "default": true},
	"flashes": {"section": "accessibility", "default": true},
	"plain_background": {"section": "accessibility", "default": false},
	"first_boot_done": {"section": "meta", "default": false},
}

var _values := {}


func _init() -> void:
	for key: String in SPECS:
		_values[key] = SPECS[key].default


func get_value(key: String) -> Variant:
	return _values[key]


func set_value(key: String, value: Variant) -> void:
	_values[key] = _valid(SPECS[key], value)


static func _valid(spec: Dictionary, value: Variant) -> Variant:
	var default: Variant = spec.default
	if default is bool:
		return value if value is bool else default
	if default is int:
		if value is float and value == floorf(value):
			value = int(value)
		if not value is int:
			return default
		if spec.has("range"):
			return clampi(value, spec.range[0], spec.range[1])
	if spec.has("options") and not spec.options.has(value):
		return default
	return value


## ◄ (-1) ou ► (+1) nas Opções: anda um passo na faixa ou uma opção na lista, sem dar a volta;
## bool alterna.
func step(key: String, direction: int) -> void:
	var spec: Dictionary = SPECS[key]
	var value: Variant = _values[key]
	if value is bool:
		set_value(key, not value)
	elif spec.has("range"):
		set_value(key, value + direction * spec.range[2])
	else:
		var options: Array = spec.options
		set_value(key, options[clampi(options.find(value) + direction, 0, options.size() - 1)])


## DAS, ARR e soft drop vão para a Partida (e com ela para o Replay).
func apply_to(config: MatchConfig) -> void:
	config.das = _values.das
	config.arr = _values.arr
	config.soft_drop_factor = _values.soft_drop


func to_config() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "schema_version", SCHEMA_VERSION)
	for key: String in SPECS:
		cfg.set_value(SPECS[key].section, key, _values[key])
	return cfg


## O que faltar ou estiver quebrado no arquivo fica com o padrão.
static func from_config(cfg: ConfigFile) -> GameSettings:
	var s := GameSettings.new()
	for key: String in SPECS:
		var section: String = SPECS[key].section
		if cfg.has_section_key(section, key):
			s.set_value(key, cfg.get_value(section, key))
	return s
