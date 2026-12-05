class_name Rules
extends Resource
## Regras imutáveis de uma versão. Cada versão publicada fica congelada no seu .tres.
## Tabelas de kick: índice = rotação_de_origem * 2 + (0 horário, 1 anti-horário); y para cima.

@export var rules_version: int
@export var kicks_jlstz: Array
@export var kicks_i: Array


static func v1() -> Rules:
	return load("res://sim/rules/rules_v1.tres")
