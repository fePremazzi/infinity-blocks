# Arquitetura determinística no Godot 4.4 pronta para versus online

Type: research
Status: open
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
