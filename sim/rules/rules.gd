class_name Rules
extends Resource
## Regras imutáveis de uma versão. Cada versão publicada fica congelada no seu .tres.
## Tabelas de kick: índice = rotação_de_origem * 2 + (0 horário, 1 anti-horário); y para cima.

@export var rules_version: int
@export var kicks_jlstz: Array
@export var kicks_i: Array


static func v1() -> Rules:
	return load("res://sim/rules/rules_v1.tres")

## Pontuação (multiplicada pelo nível). Índice = linhas limpas.
@export var score_lines: PackedInt32Array
@export var score_tspin: PackedInt32Array
@export var score_tspin_mini: PackedInt32Array
@export var score_perfect_clear: PackedInt32Array
@export var score_perfect_clear_b2b_quad: int
## Back-to-Back como fração inteira: pontos * num / den.
@export var b2b_num: int
@export var b2b_den: int
@export var combo_points: int

## Gravidade em 1/65536 de linha por tick, índice = nível - 1. Vem de
## (0,8 - (n-1)*0,007)^(n-1) s por linha, arredondada para cima e com teto de 20G.
@export var gravity: PackedInt32Array

## Tempos fixos, em ticks.
@export var are: int
@export var lock_delay: int
@export var lock_resets: int
@export var line_clear_delay: int
## Linhas por nível (meta fixa).
@export var lines_per_level: int
## Último nível da Maratona: completá-lo é a vitória.
@export var marathon_last_level: int
## Sprint: linhas para terminar. Ultra: duração em ticks a partir do GO.
@export var sprint_lines: int
@export var ultra_ticks: int
## Contagem 3-2-1, em ticks (3 passos iguais). O GO coincide com o nascimento da primeira Peça.
@export var countdown_ticks: int
## Infinito: espera da dissolução do Tabuleiro, em ticks.
@export var dissolve_ticks: int
## Lixo enviado, índice = linhas limpas. Bônus de B2B somado quando o B2B se aplica.
@export var garbage_lines: PackedInt32Array
@export var garbage_tspin: PackedInt32Array
@export var garbage_tspin_mini: PackedInt32Array
@export var garbage_b2b_lines: PackedInt32Array
@export var garbage_b2b_tspin: PackedInt32Array
@export var garbage_b2b_tspin_mini: PackedInt32Array
@export var garbage_perfect_clear: int
## Bônus de combo (Puyo Puyo Tetris 2), índice = contador; o último vale para os maiores.
@export var garbage_combo: PackedInt32Array
