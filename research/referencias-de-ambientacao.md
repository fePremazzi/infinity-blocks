# Referências de ambientação, telas e sonorização

Pesquisa do ticket `02-referencias-de-ambientacao`. A pergunta é como outros jogos *falling-block*, sobretudo os de pixel art, resolvem **ambientação**, **tela de menu**, **tela de jogo (HUD em 16:9)** e **sonorização**. A meta é inspirar uma identidade **original** para o **Infinity Blocks**. Nada aqui deve ser copiado: nem música, nem marca, nem layout idêntico.

> **Como ler as fontes:** as fontes primárias consultadas nesta pesquisa (páginas oficiais, lojas, repositórios e wiki) aparecem como links. As descrições de telas e de som vêm de conhecimento geral dos jogos e não de capturas verificadas nesta sessão. Elas estão marcadas com *(descrição)* e devem ser conferidas jogando ou vendo vídeos antes de virar decisão.

## 1. Referências

| Jogo | Link | Por que importa |
|---|---|---|
| Tetris Effect: Connected | [Steam 1003590](https://store.steampowered.com/app/1003590/Tetris_Effect_Connected/) · [site](https://www.tetriseffect.game/) | Referência máxima de "tema que muda com o progresso" e de som ligado aos Comandos. Na página da Steam, o desenvolvedor é Monstars Inc. e a editora é Enhance; há o modo "Zone". |
| Lumines Remastered | [Steam 851670](https://store.steampowered.com/app/851670) · [trilha (DLC, app 4816450)](https://store.steampowered.com/app/4816450/) | Cada *skin* reúne fundo, paleta, música e SFX. A troca de skin é o "nível" visual. A trilha à venda tem 39 faixas. |
| Puyo Puyo Tetris | [Steam 546050](https://store.steampowered.com/app/546050/) | Referência de menu com muitos modos e de HUD com dois tabuleiros em 16:9. |
| TETR.IO | [tetr.io](https://tetr.io/) | É o padrão moderno de HUD competitivo: estatísticas ao vivo (PPS, APM, tempo) e muitas opções de som e visual. |
| Jstris | [jstris.jezevec10.com](https://jstris.jezevec10.com/) | Mostra o mínimo funcional, com HUD denso e quase sem ambientação. Serve de contraponto. |
| Techmino | [GitHub 26F-Studio/Techmino](https://github.com/26F-Studio/Techmino) | Código aberto (LGPL-3.0, em Lua). Reúne dezenas de modos e fundos procedurais e é uma boa referência de organização de menus de modos. |
| Apotris | [akouzoukos.com/apotris](https://akouzoukos.com/apotris) | Nasceu no GBA, então é **pixel art em baixa resolução de verdade**. Tem 14 modos (Marathon, Sprint, Ultra, Zen etc.), 3 músicas de menu e 6 de jogo vindas do The Mod Archive (estilo *tracker*/chiptune) e muitas opções. É a referência mais próxima da escala de 640x360. |
| Tetris Guideline (wiki) | [tetris.wiki/Tetris_Guideline](https://tetris.wiki/Tetris_Guideline) | Convenções de mercado: Tabuleiro 10x20 com zona oculta acima, uma lasca da 21ª linha visível, fila de *next* à direita ou no topo (até 6), hold com uma Peça e ghost piece. A wiki **exige Korobeiniki**, o que o Infinity Blocks deve **evitar**: não usar essa música nem nada derivado dela. |
| itch.io: tags *tetris* / *falling block* | [tag tetris](https://itch.io/games/tag-tetris) · [tetris + Aseprite](https://itch.io/games/newest/made-with-aseprite/tag-tetris) · [coleção falling block](https://itch.io/c/3944968/falling-block) | Inventário de indies em pixel art. Exemplo: [Tinyfall](https://ukupnik-io.itch.io/leapfall), feito em Godot e marcado como pixel art. Mostram como pequenos projetos ganham identidade com um *twist* temático. |

Paletas Lospec candidatas (todas com licença livre de uso, conforme o Lospec):
- [Sweetie 16](https://lospec.com/palette-list/sweetie-16): 16 cores vivas, boa para as 7 Peças mais a UI.
- [Endesga 32](https://lospec.com/palette-list/endesga-32): 32 cores, dá folga para fundos por tema.
- [Resurrect 64](https://lospec.com/palette-list/resurrect-64): 64 cores, para temas variados com rampas de sombreamento.
- [Apollo](https://lospec.com/palette-list/apollo): rampas longas e frias/quentes, boa para fundos em camadas.
- [SLSO8](https://lospec.com/palette-list/slso8) e [Nyx8](https://lospec.com/palette-list/nyx8): 8 cores, para um tema monocromático ou noturno.
- [PICO-8](https://lospec.com/palette-list/pico-8): muito reconhecível, o que é bom como estudo e ruim como identidade.

## 2. Ambientação: temas, fundos, paleta

O que cada referência faz *(descrição)*:
- **Tetris Effect:** cada fase é um "mundo" (fundo do mar, deserto, espaço, cidade) com fundo animado, partículas e paleta próprios. Os blocos também mudam de *skin* para combinar. A troca acontece a cada N linhas, com uma transição suave.
- **Lumines:** a skin (fundo, cor dos blocos, música e SFX) troca a cada X linhas. A troca é o marco de progresso que o jogador sente.
- **TETR.IO / Jstris:** fundo neutro, escuro ou com imagem opcional. A prioridade é a legibilidade, e a ambientação fica em segundo plano.
- **Techmino:** fundos procedurais simples (grade, estrelas, ondas) escolhidos por modo.
- **Apotris / GBA:** fundo quase chapado ou com padrões em *tile*, porque a paleta é pequena. A identidade vem da skin dos blocos e da música *tracker*.

**Padrões recorrentes**
1. **O tema troca por marcos de progresso** (nível ou N linhas), nunca no meio de uma jogada, e quase sempre com transição (fade ou varredura).
2. **O fundo é menos saturado e mais escuro que as Peças.** Contraste alto entre Peça e fundo é regra de legibilidade em todos.
3. **As 7 Peças mantêm cores distintas e estáveis.** Mesmo quando a skin muda, o jogador continua reconhecendo cada uma pela cor, ou pelo padrão quando há opção para daltonismo.
4. **Há movimento sutil no fundo** (parallax, partículas, ondas) que reage a eventos como limpeza de linha ou subida de nível, sem competir com o Tabuleiro.
5. **Os modos competitivos ou "sérios" usam fundo mínimo** ou deixam o jogador desligá-lo.

Sugestão para o Infinity Blocks: uma **paleta mestra** (por exemplo, Endesga 32 ou Resurrect 64) de onde cada tema tira um subconjunto. As cores das Peças ficam fixas, e os temas variam só no fundo e na moldura.

## 3. Tela de menu

*(descrição)*
- **Tetris Effect:** o título aparece sobre um fundo vivo. A "Journey" (campanha) é separada dos "Effect Modes", agrupados por sensação (Relax, Classic, Focus, Adventure). O melhor resultado aparece no cartão de cada modo.
- **Puyo Puyo Tetris:** menu em *tiles* grandes (Adventure, Solo, Multiplayer, Online, Options, Shop) com submenus por modo.
- **TETR.IO:** menu em barras horizontais empilhadas (Multi, Solo, Config…). Os recordes pessoais aparecem dentro de cada modo solo (40L, Blitz, Zen).
- **Techmino:** um mapa de modos em grafo, onde completar um modo desbloqueia os vizinhos.
- **Apotris:** listas verticais simples navegáveis pelo direcional, com opções em várias páginas.

**Padrões recorrentes**
1. **Título → menu principal com 4 a 6 itens** (Jogar/Solo, Opções, Recordes, Sair). Os modos ficam num submenu.
2. **Cada modo mostra seu melhor resultado ao lado do nome** (Sprint: tempo; Ultra/Maratona: pontos; Infinito: linhas ou tempo jogado).
3. **As opções se dividem em abas:** Controles (remapear, DAS/ARR), Áudio (música e SFX separados), Vídeo (escala, tela cheia), Jogabilidade (ghost, número de previews).
4. **A navegação funciona só no teclado ou controle**, com cursor bem visível e um SFX para mover, confirmar e voltar.
5. **O fundo animado do menu prévia o tema do jogo**, muitas vezes o mesmo fundo do primeiro nível.

Para os modos do glossário (Maratona, Sprint, Ultra, Infinito), cabe uma lista vertical de quatro "cartões" em 640x360 com recorde e descrição curta, mais espaço reservado para "Versus" no futuro.

## 4. Tela de jogo: HUD em 16:9

*(descrição)* Em quase todos, o **Tabuleiro fica centralizado na horizontal**:
- **Hold à esquerda, no alto.**
- **Next à direita, empilhado de cima para baixo** (de 1 a 6 Peças, com a próxima maior ou destacada).
- **Placar e estatísticas** ficam embaixo do hold, à esquerda, ou embaixo da fila, à direita.
- **TETR.IO / Jstris:** estatísticas densas (tempo, PPS, APM, linhas, finesse) em texto pequeno ao redor do Tabuleiro. Os textos de ação ("T-SPIN DOUBLE", "B2B x3", "COMBO 4") aparecem à esquerda e somem rápido.
- **Tetris Effect:** HUD mínimo e translúcido, com o Tabuleiro ocupando quase toda a altura e o fundo enchendo as laterais.
- **Puyo Puyo Tetris (versus):** dois Tabuleiros lado a lado, cada um com hold e next próprios. A lateral vira espaço disputado, o que importa para o multiplayer futuro.

**Padrões recorrentes**
1. **O Tabuleiro ocupa de 85% a 95% da altura da tela**, com um pouco das linhas ocultas visível acima (Guideline).
2. **A ordem de leitura é fixa:** hold à esquerda, Tabuleiro, next à direita. As estatísticas são secundárias e ficam embaixo.
3. **A densidade de informação depende do modo:** Sprint destaca o tempo e as linhas restantes, Ultra o tempo restante e os pontos, Maratona o nível, as linhas e os pontos, e o Infinito mostra quase nada.
4. **Os textos de ação são efêmeros** (cerca de 1 s) e ficam fora do Tabuleiro.
5. **Contagem regressiva "3-2-1-GO"** sobre o Tabuleiro antes de começar.

**Conta para 640x360:** com células de 16 px, um Tabuleiro 10x20 mede 160x320 px. Centralizado, ocupa x = 240–400 e y = 20–340, o que deixa 240 px livres de cada lado para hold, next e estatísticas, cerca de 89% da altura. As Peças da fila e do hold podem usar células de 8 px. No modo versus futuro, dois Tabuleiros de 160 px cabem com folga (2x160 = 320 dos 640 px).

## 5. Sonorização

### SFX por evento
*(descrição; o conjunto é praticamente universal nos jogos modernos)*

| Evento | Comum? | Observação |
|---|---|---|
| Mover lateral | Sim | Clique curto e baixo. Muitos jogos deixam desligar, porque repete demais. |
| Girar | Sim | Distinto do mover. Às vezes muda o tom conforme o sentido. |
| Soft drop | Às vezes | Tique por célula descida, bem baixo. |
| Hard drop | Sim | Impacto forte, com tremida leve de tela em vários jogos. |
| Travar (lock) | Sim | Mais suave que o hard drop. |
| Hold | Sim | "Whoosh" curto. Um som de erro se o hold não está disponível. |
| Limpar 1 / 2 / 3 / 4 linhas | Sim | **Um som por quantidade**, crescendo em peso. O de 4 linhas é o mais marcante. |
| T-spin (e mini) | Sim (moderno) | Um som próprio para o giro que detecta o T-spin e outro para a limpeza. |
| Combo | Sim | O tom sobe a cada combo (escala), recurso muito eficaz. |
| Back-to-Back | Sim | Variante "mais brilhante" do som de limpeza. |
| Perfect clear | Sim (moderno) | Fanfarra curta. |
| Subida de nível | Sim | Jingle curto, muitas vezes junto da troca de tema. |
| Contagem 3-2-1-GO | Sim | Bipes com tons subindo e um "GO" mais longo. |
| Perigo (pilha alta) | Comum | Batida de alarme ou coração, e às vezes um filtro na música. |
| Game over / fim de modo | Sim | O game over desce, a vitória (Sprint ou Ultra concluído) sobe. |
| Menu: mover / confirmar / voltar | Sim | Três sons distintos e curtos. |
| Lixo recebido (futuro versus) | Sim | Som grave de "subida". |

### Música
- **Tetris Effect / Lumines:** a música é **reativa**. Cada Comando dispara uma nota ou percussão dentro da escala e do andamento da faixa, e a música muda junto com o tema.
- **Clássicos (Guideline):** a música **acelera ou troca para uma versão mais tensa** quando a pilha chega perto do topo e volta ao normal quando o perigo passa.
- **Apotris:** faixas *tracker* (módulos do The Mod Archive), loops longos, 3 músicas de menu e 6 de jogo, sem reatividade.
- **TETR.IO:** um conjunto de faixas eletrônicas tocadas em aleatório, sem relação com o estado do jogo.

**Padrões recorrentes**
1. **Volume de música e de SFX separados**, porque muitos jogadores tiram a música e mantêm o SFX.
2. **O peso do SFX cresce com o valor da jogada** (1 < 2 < 3 < 4 linhas, T-spin, PC).
3. **O perigo muda a música** (andamento, filtro ou camada extra) ou toca um som de alerta.
4. **Gêneros que funcionam:** chiptune ou *tracker*, eletrônica ambiente/*chill* e synthwave, sempre em loop longo e sem vocal.
5. **Os SFX afinados na escala da música** (Lumines e Tetris Effect) dão a sensação de "tocar" a música enquanto se joga.

Para manter a Apresentação separada da Simulação, a Simulação emite eventos (limpeza, lock, level-up, perigo) e a Apresentação escolhe o som e a música.

## 6. Temas candidatos para "Infinity Blocks"

1. **Cosmos / horizonte infinito:** espaço profundo com estrelas em parallax. A cada nível muda o "lugar" (nebulosa, anel planetário, buraco negro). O modo Infinito fica numa deriva calma entre estrelas. Paleta fria (Apollo ou Endesga 32), música synth ambiente.
2. **Fractal / geometria recursiva:** fundos de padrões que se repetem em escalas menores (Mandelbrot em pixel, mosaicos, espirais), com zoom infinito lento. Reforça o "infinito" do nome e é barato de fazer em shader ou tile.
3. **Torre sem fim / ascensão:** a pilha vira uma torre que sobe por camadas de mundo (subsolo, cidade, nuvens, órbita) conforme o nível. Dá narrativa visual à Maratona.
4. **Oceano abissal:** desce a cada nível, da superfície ao abismo com bioluminescência. A paleta escurece e as Peças "brilham". O perigo aparece como pressão: vinheta e som abafado.
5. **Laço do tempo / relógio:** engrenagens, ampulhetas e o símbolo ∞ como motivo. Combina com Sprint e Ultra (tempo) e com o Infinito (loop).
6. **Jardim zen modular:** para o modo Infinito, um fundo vivo que "cresce" com as linhas limpas (plantas e pedras em pixel art), com música lo-fi. Pode ser o tema exclusivo do modo.

Recomendação para avaliar: combinar **1 ou 2 como identidade principal** (o símbolo ∞ e o espaço aparecem no título e no menu) com **troca de "região" por nível**, no estilo Lumines e Tetris Effect, mas com arte, paleta e música próprias.
