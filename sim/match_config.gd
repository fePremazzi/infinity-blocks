class_name MatchConfig
extends RefCounted
## Configuração de uma Partida: o que o jogador escolheu. Vai inteira para o Replay.

var start_level := 1
## DAS em ticks (4..20) e ARR em ticks (0..5; 0 é instantâneo).
var das := 10
var arr := 2
## Multiplicador da gravidade no soft drop; 0 é instantâneo.
var soft_drop_factor := 20

enum Mode { MARATHON, SPRINT, ULTRA, INFINITE }

var mode := Mode.MARATHON
## Contagem 3-2-1-GO antes da primeira Peça. O Infinito nunca tem contagem.
var countdown := false
