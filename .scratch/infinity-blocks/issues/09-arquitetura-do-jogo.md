# Arquitetura do jogo: Simulação, Apresentação e Comandos

Type: grilling
Status: resolved
Blocked by: 04

## Question

Qual é a arquitetura de módulos do Infinity Blocks? Partindo de [Arquitetura determinística no Godot 4.4 pronta para versus online](04-arquitetura-deterministica-godot.md), é preciso decidir:
- a fronteira e a interface entre Simulação, Apresentação e a camada de entrada que gera Comandos
- como a Simulação emite eventos (sinais ou fila de eventos por tick) para a Apresentação tocar animações e sons
- a organização de cenas e autoloads (gerenciador de áudio, de entrada, de configurações e de saves)
- a estrutura de pastas do projeto Godot
- onde ficam os "ganchos" para o online futuro (fila de Lixo e replays)
- a estratégia de testes automatizados da Simulação
- se trocamos o editor mono pelo editor Godot 4.4.1 padrão, como recomendou [Exportação Windows e publicação no itch.io](06-distribuicao-itch-io.md)

Avaliar se cabe um ADR.

## Answer

Decidido com o humano em 2026-12-03. A base é [`research/arquitetura-deterministica-godot.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/arquitetura-deterministica-godot/research/arquitetura-deterministica-godot.md). O ADR é [0001 Simulação determinística com Tabuleiros independentes](../../../docs/adr/0001-simulacao-deterministica-com-tabuleiros-independentes.md).

- **Editor:** o projeto passa para o **Godot 4.4.1 padrão (sem mono)** e os templates padrão. Instalar os dois é um passo da implementação.
- **Simulação:**
  - Classe `RefCounted` pura, sem Node, sem `Input` e sem `delta`.
  - É criada com `Simulation.new(seed, rules, match_config)`.
  - Avança com `step(held_mask) -> Array[SimEvent]`.
  - Também expõe `receive_garbage(...)`, `snapshot()`/`restore()` e `state_hash()`.
  - O estado usa só `int`, e o Tabuleiro é um `PackedByteArray`.
- **Driver:** um Node fino que é dono da Simulação e chama `step` 60 vezes por segundo pelo `_physics_process` (`physics_ticks_per_second = 60`). Esse é o único ponto a trocar por um acumulador próprio quando o versus chegar.
- **Comandos:** um bitmask com o estado de cada Comando em cada tick.
  - O **InputMapper** é o único que conhece teclado e controle e converte o `InputMap` em bitmask.
  - DAS, ARR e soft drop rodam **dentro** da Simulação. Os valores do jogador vão no `match_config` e ficam no Replay.
- **PRNG:** xoshiro128** próprio, em operações de 32 bits mascaradas, com **dois fluxos derivados da Seed**: Peças (7-bag) e Lixo (buraco). Um teste golden trava a sequência.
- **Eventos:** o Driver emite um único sinal `sim_events(tick, events)`.
  - Exemplos de evento: `PieceSpawned`, `Moved`, `Rotated(kick)`, `Locked`, `LinesCleared(n, tspin, b2b, combo, pc)`, `LevelUp`, `GarbageQueued`, `TopOut`, `ModeFinished`.
  - A Apresentação escuta esse sinal e só lê o estado, nunca o altera.
- **Regras:** um `Resource` imutável (`.tres`) com `rules_version` e as tabelas de kick, pontuação, gravidade, Lixo e modos. O `match_config` define modo, nível inicial e DAS/ARR.
- **Autoloads:** `Settings`, `SaveStore`, `AudioDirector`, `InputDevices` (último dispositivo e ícones de botão) e `SceneRouter`. A Simulação não acessa nenhum deles.
- **Pastas:** `res://sim/` (proibido referenciar fora dela), `res://sim/rules/`, `res://game/`, `res://presentation/`, `res://ui/`, `res://autoload/`, `res://assets/{sprites,audio,fonts,regions}`, `res://locale/`, `res://test/`. Os fontes `.aseprite` ficam em `/art`, fora de `res://`.
- **Testes:** **gdUnit4**, rodando no GitHub Actions. Testes obrigatórios:
  - golden do PRNG e do bag;
  - hash de Replay;
  - round-trip de snapshot;
  - "Lixo não altera a fila de Peças";
  - tabelas de kick e de pontuação (parametrizados);
  - T-spin.
- **Replays:** toda partida grava o Replay em memória, e só os de recorde pessoal vão para `user://`. A v1 **não tem tela de visualização de Replay**.

**Atualização (2026-12-05, montagem do GDD):** o **Perigo** é calculado pela Apresentação lendo o Tabuleiro (pilha a 4 linhas ou menos do topo visível). Não é evento da Simulação nem entra no Replay.
