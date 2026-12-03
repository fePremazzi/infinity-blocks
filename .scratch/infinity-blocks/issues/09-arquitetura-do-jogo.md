# Arquitetura do jogo: Simulação, Apresentação e Comandos

Type: grilling
Status: claimed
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
