# Arquitetura determinística no Godot 4.4 pronta para versus online

Pesquisa do ticket `.scratch/infinity-blocks/issues/04-arquitetura-deterministica-godot.md`.
Termos em **negrito** seguem o `GLOSSARY.md` (Simulação, Apresentação, Comando, Seed, Peça, Tabuleiro, Lixo).

> Data da pesquisa: 2026-11-29. Versão-alvo: Godot **4.4.1-stable**, GDScript.
> As fontes primárias são a documentação oficial do Godot 4.4 e o código-fonte na tag `4.4.1-stable`.
> Sobre o netcode de jogos comerciais do gênero não existe documentação oficial. Essas partes usam
> engenharia reversa da comunidade e um relato de terceiros, e estão marcadas assim.

---

## TL;DR: abordagem recomendada

1. **A Simulação é um `RefCounted` puro (`class_name`), sem Node, sem `SceneTree`, sem `Input` e sem `delta`.**
   A interface é `step(commands_do_tick) -> Array[Evento]`. Um Node "Driver" fino é o dono dela e a avança.
2. **Tick fixo de 60/s contado em inteiros.** A Simulação não conhece o tempo real, só "tick N". O Driver
   decide quantos ticks rodar por frame. Para o solo, `_physics_process` com
   `physics_ticks_per_second = 60` basta. Deixe o ponto de chamada isolado no Driver para trocar depois
   por um acumulador próprio (ou por um relógio sincronizado com o oponente) sem tocar na Simulação.
3. **Só `int` no estado da Simulação.** Nada de `float`, `Vector2` nem `Vector2i` vindo da física.
   Gravidade, lock delay, DAS e ARR ficam em ticks ou em unidades de ponto fixo (por exemplo, 1/256 de célula).
4. **PRNG próprio em GDScript**, puramente inteiro e com o algoritmo fixado no nosso código. Exemplos:
   xorshift32, xoshiro128** ou o LCG Park-Miller que o TETR.IO usa segundo engenharia reversa. Use-o para
   o bag de 7 Peças e para a coluna do buraco do Lixo. **Não dependa do `RandomNumberGenerator` para nada
   que precise ser reproduzível entre versões.** Detalhes na seção 2.
5. **Comandos são dados (enum ou bitmask int) por tick.** O *input buffer* é um log
   `tick -> bitmask de Comandos` (ou eventos press/release com tick), e **replay = Seed + versão das
   regras + esse log**.
6. **Modelo de rede futuro: "Tabuleiros independentes".** Cada cliente simula só o próprio Tabuleiro e
   envia **eventos de ataque (Lixo)**, não estado nem input frame a frame. É o modelo que os jogos do
   gênero usam. Hoje a Simulação só precisa de uma fila de Lixo pendente com IDs, de uma API
   `receber_lixo(id, linhas, coluna_seed)` e de emitir eventos `ataque_enviado`. Lockstep e rollback ficam
   como opção, e a arquitetura acima não os impede.
7. **Transporte no futuro:** ENet (`ENetMultiplayerPeer`) com servidor relay ou host, ou WebRTC
   (`WebRTCMultiplayerPeer.create_mesh`) para P2P. No desktop, WebRTC exige o GDExtension `webrtc-native`
   e um servidor de sinalização.
8. **Testes:** GUT 9.4.0 (Godot 4.3–4.4) ou gdUnit4 v5.x (Godot 4.3–4.4.1), ambos MIT. Como a Simulação
   é `RefCounted`, os testes instanciam, chamam `step()` e conferem o resultado, sem cena. Inclua um teste
   "golden" de sequência do PRNG e um teste de replay que compara o hash do estado final.

---

## 1. Passo fixo de 60 ticks/s

### O que o Godot oferece

- `_physics_process` "runs at fixed time intervals as much as possible". O padrão é 60 vezes por segundo.
  <https://docs.godotengine.org/en/4.4/tutorials/scripting/idle_and_physics_processing.html>
- Padrões do `ProjectSettings`: `physics/common/physics_ticks_per_second = 60`,
  `max_physics_steps_per_frame = 8`, `physics_jitter_fix = 0.5`, `physics_interpolation = false`.
  <https://docs.godotengine.org/en/4.4/classes/class_projectsettings.html>
- `Engine`: "Only `max_physics_steps_per_frame` physics ticks may be simulated per rendered frame at most.
  If more physics ticks have to be simulated per rendered frame to keep up with rendering, the project
  will appear to slow down". Sobre o `physics_jitter_fix`: "Higher values cause the in-game clock to
  deviate more from the real clock". O mesmo documento traz `get_physics_interpolation_fraction()` para
  interpolar a Apresentação.
  <https://docs.godotengine.org/en/4.4/classes/class_engine.html>

### Opções

| Opção | Prós | Contras |
|---|---|---|
| **A. `_physics_process` chama `sim.step()`** | Zero código. O Godot já cuida do *catch-up* (até 8 ticks por frame). | O relógio é do motor: com o `jitter_fix` ele pode desviar do tempo real, e abaixo de 60/8 = 7,5 fps o jogo "desacelera". Fica acoplado a uma configuração global de física. |
| **B. Acumulador próprio em `_process`** usando `Time.get_ticks_usec()` (inteiro) | Controle total: limite de *catch-up*, pausa e, no futuro, ajuste fino para acompanhar o relógio do oponente/servidor. O tick é um `int` que nós contamos. | Algumas linhas a mais. Sem cuidado é fácil reintroduzir `float` no acumulador. |
| **C. Simulação sem relógio nenhum** (só `step()`) | É o que permite testes headless e replays em velocidade máxima. | Não é uma alternativa a A/B: é o requisito de base. |

**Recomendação:** C sempre. A no começo e B quando o versus chegar. Em nenhum caso a Simulação recebe
`delta`. Os tempos das regras (gravidade, *lock delay*, DAS/ARR, *entry delay*, atraso do Lixo) ficam
em ticks inteiros. Para a Apresentação suave, interpole com
`Engine.get_physics_interpolation_fraction()` (opção A) ou com a fração do acumulador (opção B). Isso é
só visual e nunca volta para o estado.

**Amostragem de input:** quando o Driver roda dois ou mais ticks no mesmo frame, todos veem o mesmo
estado de teclas. Isso é aceitável e determinístico, porque o que importa é o log de Comandos por tick,
não o *timing* do hardware. Se quiser precisão abaixo do tick, como o TETR.IO (eventos com `frame` e
`subframe`, ver seção 6), registre *press/release* com o tick em que caem em `_unhandled_input`. Existe a
opção `input_devices/buffering/agile_event_flushing` (padrão `false`) no ProjectSettings.

---

## 2. Riscos de determinismo no GDScript

### `int` e `float`

- `int` é inteiro com sinal de 64 bits (`int64_t`) e o overflow "wrap around".
  `%` usa divisão truncada (`-5 % 3 == -2`). Use `posmod()` para o módulo matemático.
  <https://docs.godotengine.org/en/4.4/classes/class_int.html>
- `float` é `double` de 64 bits, mas `Vector2`, `Vector3` e `PackedFloat32Array` usam 32 bits.
  `int / int` é divisão inteira.
  <https://docs.godotengine.org/en/4.4/tutorials/scripting/gdscript/gdscript_basics.html>
- As operações IEEE-754 básicas em `double` costumam ser reproduzíveis no mesmo binário. Já funções
  transcendentais (`sin`, `cos`, `log`, `sqrt` da libm) e builds com compiladores ou flags diferentes não
  garantem bits idênticos. O próprio `randfn` do Godot usa `cos`, `sqrt` e `log` (ver abaixo).
  **Conclusão: o estado da Simulação é 100% `int`.** Um *falling-block* não precisa de mais que isso.
- Evite *wrap* de 64 bits intencional em hashes ou PRNG. A doc diz que dá a volta, mas em C++ o overflow
  de inteiro com sinal é comportamento indefinido. Prefira aritmética de 32 bits mascarada
  (`& 0xFFFFFFFF`) cujo produto caiba em 63 bits.

### Ordem de iteração de `Dictionary`

- "Dictionaries will preserve the insertion order when adding new entries." O `==` ignora a ordem, mas
  "Dictionaries with the same entries but in a different order will not have the same hash." Existe
  `sort()` para normalizar.
  <https://docs.godotengine.org/en/4.4/classes/class_dictionary.html>
- Ou seja, a iteração é determinística se a ordem de inserção for determinística. Ainda assim, um hash
  de estado sobre `Dictionary` quebra quando dois caminhos inserem em ordens diferentes. **Recomendação:**
  Tabuleiro como `PackedByteArray` ou `PackedInt32Array` linear (`y * largura + x`) e filas como `Array`.
  Use `Dictionary` só em dados de configuração, nunca no estado com hash.

### `RandomNumberGenerator` com seed é reproduzível?

O que a doc **garante**: "A given seed will give a reproducible sequence of pseudo-random numbers."
O que ela também diz: "It currently uses PCG32. **The underlying algorithm is an implementation detail
and should not be depended upon.**" E sobre `state`: "Do not set state to arbitrary values".
<https://docs.godotengine.org/en/4.4/classes/class_randomnumbergenerator.html>

O que o **código 4.4.1** mostra:

- `randi()` → `pcg32_random_r`, e `randi_range`/limites → `pcg32_boundedrand_r` (rejeição sem viés).
  É **aritmética puramente inteira** (`uint64`/`uint32`), portável.
  <https://raw.githubusercontent.com/godotengine/godot/4.4.1-stable/core/math/random_pcg.h>,
  <https://raw.githubusercontent.com/godotengine/godot/4.4.1-stable/thirdparty/misc/pcg.cpp>
- `randi_range(from, to)` = `int(rand(uint32_t(abs(from - to)) + 1U)) + MIN(from, to)`.
  <https://raw.githubusercontent.com/godotengine/godot/4.4.1-stable/core/math/random_pcg.cpp>
- `randf()` usa `LDEXPF` e `CLZ32`, que dependem do compilador (`__builtin_clz` no GCC/Clang,
  `_BitScanReverse` no MSVC). Há um *fallback* com outra fórmula quando `CLZ32` não está definido.
  `randfn` usa Box-Muller com `cos`, `sqrt` e `log`. `randf_range` = `randf() * (to - from) + from`.
- **Histórico de mudanças de saída** (commits em `core/math/random_pcg.cpp`):
  `randf` mudou em 2019, `rand_weighted` mudou em 2024-03 e 2024-07, e `random(int,int)` teve correção
  de overflow em **2025-05**, depois do 4.4.1.
  <https://api.github.com/repos/godotengine/godot/commits?path=core/math/random_pcg.cpp>

**Conclusão:** entre máquinas com o mesmo binário 4.4.1, `seed` + `randi()`/`randi_range()` é
reproduzível na prática. Entre versões do Godot não há garantia: a doc diz explicitamente para não
depender do algoritmo e o código já mudou várias vezes. Como replays e versus precisam sobreviver a
upgrades do motor (e cliente e servidor podem rodar builds diferentes), **escreva o PRNG em GDScript**.
São cerca de 20 linhas de inteiros 32 bits mascarados. Faça o embaralhamento Fisher-Yates do bag com ele,
usando um `next_below(n)` próprio sem `float`. Fixe o comportamento com um teste "golden": a seed X gera
exatamente estes 50 números e estes 14 primeiros Peças.

Tradeoff: perde-se o PCG32 nativo, que é rápido. Para cerca de 1 número por Peça, o custo do GDScript é
irrelevante.

---

## 3. Simulação: `RefCounted`, `Resource` ou `Node`?

- `Resource` herda de `RefCounted` e acrescenta cache por caminho no `ResourceLoader`. Em
  `duplicate(true)`, "Subresources inside Array and Dictionary properties are never duplicated".
  <https://docs.godotengine.org/en/4.4/classes/class_resource.html>
- `Node` exige `SceneTree` para `_process` e `_physics_process` e puxa o ciclo de vida da cena.

| Opção | Prós | Contras |
|---|---|---|
| **`RefCounted`** | Liberado automaticamente. Sem árvore e sem *callbacks* do motor. Testável instanciando com `new()`. Várias instâncias (dois Tabuleiros, replays, IA, *rollback*) são triviais. | `snapshot()` e `restore()` são manuais. |
| `Resource` | Serialização `.tres` grátis e inspetor. | Cache por caminho e `duplicate` raso em Array/Dictionary são armadilhas para snapshot e *rollback*. Mistura dado de config com estado. |
| `Node` | Familiar. | Acopla a Simulação ao tempo e à cena e dificulta rodar N simulações *headless*. Viola a definição de Simulação do GLOSSARY ("sem nenhuma dependência de tela, som ou dispositivo de entrada"). |

**Recomendação:** a Simulação e os sub-objetos (Tabuleiro, Fila de Peças, PRNG, Fila de Lixo) são
`RefCounted`. **Regras e configuração** (tabela de gravidade por nível, *kicks*, tabela de ataque) podem
ser `Resource` imutáveis carregados e injetados no construtor. O snapshot é explícito
(`to_bytes()`/`from_bytes()` ou `Dictionary` com ordem fixa). Isso dá *save state*, hash para detectar
dessync e, se algum dia for preciso, *rollback*.

O addon de rollback do Godot (snopek-games) exige exatamente isto dos nós: `_save_state() -> Dictionary`,
`_load_state()`, `_network_process(input)` no lugar de `_physics_process`, nenhuma referência a Node no
estado e um RNG com seed comum restaurado no rollback. É uma boa confirmação de que o contrato
"step + snapshot" é o certo.
<https://gitlab.com/snopek-games/godot-rollback-netcode/-/raw/main/README.md>

Esboço da fronteira:

```gdscript
class_name Simulation extends RefCounted
func _init(seed: int, rules: Rules) -> void
func step(commands: int) -> Array[SimEvent]   # bitmask de Comandos deste tick
func receive_garbage(id: int, lines: int, hole_seed: int) -> void
func snapshot() -> PackedByteArray
func restore(data: PackedByteArray) -> void
func state_hash() -> int
var tick: int  # somente leitura
```

A Apresentação consome os `SimEvent` (peça travou, linhas limpas, ataque enviado, game over) e lê o
estado para desenhar. Ela nunca escreve no estado.

---

## 4. Comandos e *input buffer* por tick

- Um `enum Command { LEFT, RIGHT, SOFT_DROP, HARD_DROP, ROT_CW, ROT_CCW, ROT_180, HOLD }`, com cada
  Comando sendo um bit de um `int`.
- Existem duas formas, e ambas cabem na mesma fronteira:
  1. **Nível (estado das teclas por tick):** `step(held_mask)`. A Simulação deriva as bordas
     (pressionou ou soltou) e roda DAS/ARR internamente em ticks. Assim DAS/ARR viram regra
     determinística, gravada no replay de graça.
  2. **Eventos (press/release com tick):** é o que o TETR.IO parece usar. Os eventos têm `frame` e
     `subframe` (`{frame, type: "keydown"|"keyup", data: {key, subframe}}`), segundo o cliente de
     engenharia reversa Triangle.js (<https://github.com/halp1/triangle>). Um documento da comunidade
     sobre replays do TETR.IO informa que "timestamps are stored as frames" de 16,66 ms.
- **Recomendação:** forma 1 para começar, porque é mais simples e o log é comprimível com RLE.
  A camada de entrada (Node `InputMapper`) traduz `InputMap` em bitmask. É a única que conhece teclado
  e controle. DAS/ARR ficam **dentro** da Simulação, já que o versus precisa que o replay ou o verificador
  reproduza o movimento exato.
- O *buffer* é `PackedInt32Array` indexado por tick (ou uma lista RLE `[tick, mask]`). Para a rede futura
  ele também serve de *ring buffer* para retransmissão ou rollback.

---

## 5. Replays a partir de Seed + Comandos

Formato mínimo: `{versao_regras, seed, modo, config, log_de_comandos, eventos_de_lixo_recebidos, hash_final}`.

- `versao_regras` é **obrigatória**: qualquer mudança em regra ou PRNG invalida replays antigos.
  Ela também é a razão para o PRNG ser nosso e não do motor.
- No versus, o replay de um lado inclui **os Lixos recebidos com o tick em que foram aplicados**.
  É o mesmo dado que chega pela rede.
- Teste de regressão: rodar o replay *headless* em velocidade máxima e comparar `state_hash()` final
  (e, opcionalmente, um hash a cada N ticks para achar o primeiro tick divergente).
- Tick com `int` de 64 bits não estoura na prática (60 ticks/s dão cerca de 4,8 bilhões de anos).

---

## 6. Modelos de rede dos jogos versus do gênero

**Tabuleiros independentes + eventos de ataque.** Cada jogador simula o próprio Tabuleiro localmente,
sem atraso de input. Uma limpeza de linhas envia um evento de ataque, o oponente enfileira esse Lixo e o
aplica num momento seguro (ao travar uma Peça sem limpar linha). O autor de um *devlog* (Chris
Cantwell, Quantum Native, 2026) atribui esse modelo a "TETR.IO, Tetris 99, Puyo Puyo Champions, and
basically every other competitive falling-block game". Ele diz que o modelo só funciona porque a
interação é "additive and queueable". O jogo dele, com interação subtrativa entre torres, precisou de
rollback com *ring buffer* de 20 frames de snapshot.
<https://quantum-native-site.pages.dev/blog/quantris-is-a-fighting-game/> (fonte secundária, não oficial)

Evidências do TETR.IO:

- **Lixo com tempo de viagem e cancelamento:** "Garbage takes 20 frames, or 0.333 seconds, to travel
  to another player". Havia *passthrough*, hoje desligado por padrão desde o Alpha 6.1.2. Ainda havia
  "lagthrough" por atraso de rede, corrigido com "Zero Passthrough" na 6.3.3. Isso mostra que o
  cancelamento depende de saber o que cada lado já tinha visto.
  <https://tetris.wiki/TETR.IO>
- **Cancelamento com IDs e ACK (engenharia reversa):** o Triangle.js mantém por oponente uma lista
  `outgoing` de ataques em voo `{iid, amount}`. Cada Lixo recebido traz `ackiid` ("o último ataque meu
  que o outro já viu"). O Lixo recebido cancela só os ataques com `iid > ackiid`, e o resto entra no
  Tabuleiro. <https://raw.githubusercontent.com/halp1/triangle/main/src/engine/multiplayer/ige.ts>
- **Fila de Peças por seed (engenharia reversa):** o bag de 7 é embaralhado com Fisher-Yates sobre um
  LCG Park-Miller (`16807`, módulo `2147483647`) com seed por partida.
  <https://raw.githubusercontent.com/halp1/triangle/main/src/engine/utils/rng/index.ts>,
  <https://raw.githubusercontent.com/halp1/triangle/main/src/engine/queue/rng/bag7.ts>
- O cliente envia ao servidor os eventos de input com `frame`/`subframe` (Triangle.js README). Isso é
  consistente com o servidor ou os espectadores re-simularem para validar ou retransmitir, mas **não
  encontrei documentação oficial** da arquitetura do TETR.IO. O mesmo vale para Jstris e Puyo Puyo
  Tetris: não há *writeup* primário público do netcode deles. Jstris expõe replays por API
  (<https://jezevec10.github.io/jstris-api-docs>), mas não documenta o formato.

**Comparação para o Infinity Blocks:**

| Modelo | Latência de input | Exigência da Simulação | Complexidade |
|---|---|---|---|
| **Tabuleiros independentes + Lixo** | Zero | Determinismo local (replay/anticheat) e fila de Lixo com IDs | Baixa |
| Lockstep | Igual ao RTT do pior jogador | Determinismo bit a bit entre máquinas | Média; *feel* ruim para jogo rápido |
| Rollback (estilo GGPO) | Zero | Determinismo, snapshot e restore baratos, re-simular N ticks por frame | Alta; só se a interação for "subtrativa" |

**Recomendação:** tabuleiros independentes. O que isso exige da Simulação **hoje**, ainda no solo:

1. Saída `SimEvent.AttackSent(id, linhas)` calculada pelas regras (tabela de ataque, combo, B2B). Fica
   desligada no solo.
2. Entrada `receive_garbage(id, linhas, hole_seed)` que só **enfileira**. A aplicação acontece em ponto
   definido pela regra (ao travar sem limpar e após N ticks de atraso), para ser determinística no
   replay local.
3. Cancelamento ataque × Lixo pendente dentro da Simulação, com o protocolo de `ackiid` fora dela, na
   camada de rede.
4. O buraco do Lixo é gerado por um PRNG separado do PRNG das Peças, para que receber Lixo não altere a
   fila de Peças.
5. `snapshot`/`restore`/`state_hash`, que já servem para testes e mantêm o rollback possível depois.

---

## 7. O que o Godot oferece para rede

- A API de alto nível (`MultiplayerAPI`, `@rpc`) "only uses UDP". O modelo é servidor e cliente: o
  servidor tem peer ID 1 e `@rpc("any_peer")` permite cliente → servidor. Os modos de transferência são
  `reliable`, `unreliable` e `unreliable_ordered`, com canais. Para conexões pela Internet, a doc lembra
  de fazer *port forwarding* UDP.
  <https://docs.godotengine.org/en/4.4/tutorials/networking/high_level_multiplayer.html>
- Implementações de `MultiplayerPeer`: **ENet** (`ENetMultiplayerPeer`), **WebSocket** e **WebRTC**.
- `WebRTCMultiplayerPeer.create_mesh(id)` liga todos os peers entre si (P2P). `create_server` e
  `create_client` ativam o relay pelo servidor. A classe "will not create offers nor set descriptions",
  então a sinalização é nossa.
  <https://docs.godotengine.org/en/4.4/classes/class_webrtcmultiplayerpeer.html>
- WebRTC precisa de servidor de sinalização (por exemplo, via WebSocket) e as classes "require an
  external GDExtension plugin on native (non-HTML5) platforms" (`webrtc-native`).
  <https://docs.godotengine.org/en/4.4/tutorials/networking/webrtc.html>

**Para o versus 1v1 com Lixo:** o tráfego é minúsculo (eventos de ataque, ACKs, opcionalmente o log de
Comandos para espectar ou validar). Um servidor relay ENet ou WebSocket que também valide re-simulando é
o caminho mais simples e resolve NAT. WebRTC mesh evita servidor de jogo mas acrescenta sinalização,
STUN/TURN e um GDExtension. Nada disso afeta a Simulação de hoje, porque a rede é só mais uma fonte de
`receive_garbage` e mais um consumidor de `AttackSent`. **Não use RPC dentro da Simulação.**

---

## 8. Testar a Simulação isoladamente

- **GUT:** a v9.4.0 suporta Godot 4.3.x–4.4.x, sob licença MIT.
  <https://github.com/bitwes/Gut>. Linha de comando:
  `godot -s addons/gut/gut_cmdln.gd -d --path "$PWD" -gdir=res://test/unit -gexit`, que retorna 0 se tudo
  passa e 1 se algo falha (adicione `--headless` para CI).
  <https://gut.readthedocs.io/en/latest/Command-Line.html>
- **gdUnit4:** a v5.x suporta Godot 4.3, 4.4 e 4.4.1, sob licença MIT. Testa GDScript e C#, tem testes
  parametrizados, ferramenta de linha de comando e uma GitHub Action.
  <https://github.com/MikeSchulze/gdUnit4>
- **Escolha:** ambos servem. O GUT é mais simples e só GDScript. O gdUnit4 tem testes parametrizados
  (úteis para tabelas de *kicks* e pontuação) e integração de CI pronta. Como a Simulação é `RefCounted`,
  qualquer um dos dois testa sem cena: `var s := Simulation.new(42, rules); s.step(mask); assert...`.
- Testes que a arquitetura viabiliza:
  - **Golden do PRNG e do bag:** sequência fixa para uma seed fixa. Detecta mudança acidental de algoritmo.
  - **Replay:** log gravado → `state_hash` final esperado.
  - **Snapshot round-trip:** `restore(snapshot())` seguido de N ticks dá o mesmo hash que N ticks sem
    restore.
  - **Ordem de Lixo:** receber Lixo não altera a fila de Peças.

---

## Tradeoffs e riscos remanescentes

- **PRNG próprio × `RandomNumberGenerator`:** o próprio custa um pouco de código e de CPU (desprezível)
  e dá estabilidade entre versões do Godot. O nativo é estável só dentro de uma versão e tem histórico de
  mudanças.
- **`_physics_process` × acumulador:** o primeiro é mais simples mas desacelera abaixo de 7,5 fps e
  desvia do relógio real com `jitter_fix`. O segundo dá controle para sincronizar relógios no versus.
  A Simulação é neutra nos dois casos.
- **Tabuleiros independentes:** são simples e sem latência, mas o cancelamento sob latência exige o
  protocolo `iid`/`ackiid`, e o anticheat exige re-simulação no servidor (que o determinismo permite).
- **Pendências não verificadas em fonte primária:** a arquitetura de rede oficial do TETR.IO, do Jstris e
  do Puyo Puyo Tetris. As afirmações sobre o TETR.IO vêm da wiki da comunidade e de engenharia reversa
  (Triangle.js).
