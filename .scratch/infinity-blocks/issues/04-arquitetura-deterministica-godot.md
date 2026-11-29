# Arquitetura determinística no Godot 4.4 pronta para versus online

Type: research
Status: resolved
Blocked by: —
Research branch: `research/arquitetura-deterministica-godot` (arquivo `research/arquitetura-deterministica-godot.md`)

## Question

Como estruturar no **Godot 4.4.1 com GDScript** uma Simulação de *falling-block* que seja determinística e desacoplada da Apresentação, e que permita multiplayer versus online no futuro? Os pontos a cobrir são:
- passo fixo de 60 ticks/s (`_physics_process`, um acumulador próprio, ou separar tick da Simulação do fps)
- riscos de determinismo no GDScript (float versus int, ordem de iteração de Dictionary) e se `RandomNumberGenerator` com seed é reproduzível entre máquinas e versões
- se a Simulação deve ser `RefCounted`/`Resource` puro ou Node
- como representar Comandos e o *input buffer* por tick
- replays a partir de Seed + Comandos
- quais modelos de rede os jogos versus do gênero usam (cada cliente simula o próprio Tabuleiro e troca só ataques de Lixo, ou lockstep/rollback) e o que isso exige da Simulação hoje
- o que o Godot oferece (`MultiplayerAPI`, ENet, WebSocket, WebRTC)
- como testar a Simulação de forma isolada (GUT ou gdUnit4)

## Answer

Os achados estão em [`research/arquitetura-deterministica-godot.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/arquitetura-deterministica-godot/research/arquitetura-deterministica-godot.md), no branch `research/arquitetura-deterministica-godot`. A recomendação:

- **Forma da Simulação:** um `RefCounted` puro, sem Node e sem `delta`. A interface é `step(command_bitmask) -> Array[SimEvent]`, junto com `receive_garbage`, `snapshot`/`restore` e `state_hash`. As regras ficam em `Resource` imutáveis. Não usar `Resource.duplicate(true)` para snapshot, porque ele não copia sub-resources em Array ou Dictionary.
- **Tick:** fixo a 60/s, como contador inteiro, avançado por um Node driver fino. Começa com `_physics_process` e passa para um acumulador próprio sobre `Time.get_ticks_usec()` quando o versus chegar. DAS, ARR, gravidade e lock delay contam em ticks.
- **Tipos numéricos:** só `int` no estado, nunca float. Usar `posmod` para resto não negativo. O Tabuleiro é um `PackedByteArray`, porque o hash de Dictionary depende da ordem de inserção.
- **RNG:** usar um **PRNG próprio, inteiro, em GDScript**, travado por um teste golden. O `RandomNumberGenerator` não serve: a própria documentação diz que o algoritmo não é garantido, e a saída já mudou entre versões.
- **Replay:** versão das regras + Seed + log de Comandos por tick + Lixo recebido com o tick em que chegou. A validação é feita pelo hash do estado final.
- **Rede futura:** Tabuleiros independentes que trocam eventos de ataque de Lixo, como no TETR.IO. Não há documentação oficial; a fonte é engenharia reversa (Triangle.js). Em Godot, o caminho sugerido é um relay ENet ou WebSocket que re-simula para validar. WebRTC P2P no desktop exige GDExtension e servidor de sinalização.
- **Testes:** GUT 9.4.0 e gdUnit4 v5.x suportam o 4.4.1. Testes recomendados: sequência golden do PRNG e do bag, hash de replay, round-trip de snapshot, e Lixo recebido que não altera a fila de Peças.
