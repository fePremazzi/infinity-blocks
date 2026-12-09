# Infinity Blocks

Jogo original de quebra-cabeça do gênero *falling-block* para PC Desktop. Só tem modo solo offline, mas foi pensado para virar multiplayer online no futuro.

## Language

**Infinity Blocks**:
O nome do jogo. É uma criação original do gênero: não usa marca, música nem visual de nenhum jogo existente.
_Avoid_: Tetris, clone

**Simulação** (Simulation):
O estado do jogo e as regras que o fazem avançar, de forma determinística e sem nenhuma dependência de tela, som ou dispositivo de entrada.
_Avoid_: lógica, engine do jogo

**Apresentação** (Presentation):
Tudo que mostra a Simulação ao jogador (gráficos, animação, música, efeitos sonoros) sem alterar o estado dela.
_Avoid_: view, front

**Comando** (Command):
Uma ação do jogador já abstraída do dispositivo, como "mover para a esquerda" ou "girar no sentido horário". É a única forma de a entrada chegar à Simulação.
_Avoid_: input, tecla, botão

**Ação de interface** (UI action):
Uma ação do jogador que não chega à Simulação nem entra no Replay, como pausar, reiniciar a partida ou navegar nos menus.
_Avoid_: Comando (Comando é só o que a Simulação recebe)

**Seed**:
O valor inicial que determina toda a sequência de peças de uma partida, de modo que a mesma seed com os mesmos Comandos reproduz a mesma partida.
_Avoid_: semente aleatória

**Partida** (Match):
Uma jogada de um modo, do "GO" até o fim (top-out, meta cumprida, tempo esgotado ou saída do jogador); reiniciar começa uma Partida nova.
_Avoid_: jogo, rodada, sessão

**Peça** (Piece):
Uma das sete formas de quatro blocos que caem no Tabuleiro, identificadas pelas letras I, O, T, S, Z, J e L.
_Avoid_: Tetrimino, tetromino, bloco (bloco é cada quadrado de uma Peça)

**Tabuleiro** (Board):
A grade onde as Peças caem e as linhas são limpas.
_Avoid_: matrix, playfield, poço

**Lixo** (Garbage):
Linhas incompletas que sobem no Tabuleiro de um jogador como penalidade gerada pelo oponente no modo versus.
_Avoid_: ataque, penalidade

**Região** (Region):
Um dos cenários do cosmos (fundo, paleta do fundo e música) em que a partida acontece; a Região muda em marcos de progresso, nunca as cores das Peças.
_Avoid_: tema, skin, fase, mundo

**Quadra** (Quad):
A limpeza de quatro linhas de uma vez com uma única Peça, a maior limpeza possível.
_Avoid_: Tetris

**Perigo** (Danger):
O estado em que a pilha do Tabuleiro chega perto do topo visível (4 linhas ou menos), sinalizado ao jogador pelo som e pela imagem até a pilha baixar.
_Avoid_: alerta, pânico

**Replay**:
O registro de uma partida (Seed, versão das regras, configuração da partida e Comandos por tick) que basta para reproduzi-la exatamente.
_Avoid_: gravação, vídeo

## Modos

**Maratona** (Marathon):
Modo com níveis que aceleram, com um último nível definido.

**Sprint**:
Modo em que o jogador limpa um número fixo de linhas no menor tempo.

**Ultra**:
Modo em que o jogador faz a maior pontuação possível num tempo fixo.

**Infinito** (Infinity):
Modo zen, sem *game over* nem limite.
_Avoid_: zen, endless

## Plataformas

**Plataforma** (Platform):
O sistema em que o jogo roda: Windows, macOS, Linux, Web, Android ou iOS.
_Avoid_: versão Android, build mobile (versão é o número de release)

**Capacidade** (Capability):
Algo que uma Plataforma permite ou não ao jogo, como sair, ter janela, receber toque ou ter um botão Voltar do sistema.
_Avoid_: feature, suporte

**Porte** (Port):
O trabalho de levar o jogo a uma Plataforma nova.
_Avoid_: conversão, adaptação

**Controles de toque** (Touch controls):
Os botões desenhados na tela do celular, que apertam as mesmas ações do teclado e do controle.
_Avoid_: joystick virtual, gamepad virtual
