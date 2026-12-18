# Testes manuais

O que os testes automáticos (gdUnit4) não cobrem: sensação de jogo, telas, foco, salvamento real em disco.
Cada fatia acrescenta a sua seção. Marque `[x]` ao passar; anote o que falhar em **Problemas encontrados**.

## Preparação

- Rodar: `Godot_v4.4.1-stable_win64.exe --path C:\src\Godot\infinity-blocks` (ou F5 no editor).
- Dados salvos: `%APPDATA%\Infinity Blocks\` (`records.json`, `records.json.bak`, `replays\*.ibr`).
  Para começar do zero, feche o jogo e apague `records.json`, `records.json.bak` e a pasta `replays`.
- Build de debug imprime `Replay OK: N ticks, M bytes` no console ao fim de cada Partida que terminou.
  `Replay divergiu` é bug grave (não-determinismo): anote seed e ticks.

### Controles padrão

| Comando | Teclado | Controle |
|---|---|---|
| Mover | ← → | Direcional ← → / analógico |
| Soft drop | ↓ | Direcional ↓ / analógico ↓ |
| Hard drop | Espaço | Direcional ↑ (o analógico nunca) |
| Girar horário | X, ↑ | A, X |
| Girar anti-horário | Z, Ctrl | B, Y |
| Hold | C, Shift | LB, RB |
| Pausa | Esc, F1 | Menu/Start |
| Reiniciar (segurar 0,5 s) | R | View/Back |
| Aba anterior/próxima | Q / E | LB / RB |
| Voltar (menus) | Esc, Backspace | B |

---

## Fatias 2–3: jogabilidade básica

- [ ] **Movimento e DAS**: segure ← → — a Peça anda uma casa, pausa curta, depois desliza rápido até a parede.
- [ ] **Rotação e wall kick**: gire a Peça encostada na parede e no chão — ela se desloca em vez de travar.
- [ ] **Hard drop**: Espaço trava a Peça no fundo na hora; a Ghost mostra onde ela cai.
- [ ] **Soft drop**: ↓ acelera a queda sem travar na hora.
- [ ] **Hold**: C guarda a Peça; usar de novo antes de travar não faz nada; após travar, troca.
- [ ] **Lock delay**: deslize a Peça no chão girando/movendo — ela demora a travar, mas não para sempre (15 resets).
- [ ] **Limpeza de linhas**: complete 1, 2, 3, 4 linhas — o texto SIMPLES/DUPLA/TRIPLA/QUADRA aparece embaixo à esquerda.
- [ ] **T-spin**: faça um T-spin (T girado num buraco em T) — aparece T-SPIN SIMPLES/DUPLA.
- [ ] **B2B e combo**: duas Quadras seguidas mostram B2B; linhas em sequência mostram COMBO xN.
- [ ] **Próximas e 7-bag**: 5 próximas Peças à direita; em cada grupo de 7 Peças saem as 7 formas, sem repetir.
- [ ] **Game over**: empilhe até o topo — FIM DE JOGO aparece.

## Fatia 4: modos, contagem e Replay

- [ ] **Contagem**: Maratona, Sprint e Ultra começam com 3-2-1-GO (~1,5 s). Segurar → durante a contagem faz a 1ª Peça já sair deslizando (DAS carregado).
- [ ] **Infinito sem contagem**: começa direto.
- [ ] **Maratona — nível**: a cada 10 linhas o NÍVEL sobe e a queda acelera. Começar no nível 5 (Seleção de modo) → começa no 5.
- [ ] **Sprint**: RESTAM conta de 40 para 0; ao chegar em 0 aparece COMPLETO! com o tempo.
- [ ] **Ultra**: o TEMPO conta de 2:00.00 para 0; ao zerar aparece TEMPO! com os pontos.
- [ ] **Infinito — dissolver**: empilhe até o topo — o Tabuleiro se dissolve (animação ~1 s), esvazia e o jogo continua; LINHAS não zera.
- [ ] **Infinito — velocidade fixa**: com VELOCIDADE 10, a queda não muda ao fazer linhas.
- [ ] **Replay OK**: ao fim de uma Partida (qualquer modo menos Infinito), o console mostra `Replay OK`.

## Fatia 5a: telas, Pausa, Recordes e Estatísticas

### Splash e Menu
- [ ] Splash mostra `∞ INFINITY BLOCKS` por ~2 s e vai ao Menu com fade.
- [ ] Qualquer tecla, botão do controle ou clique pula a Splash.
- [ ] Menu: JOGAR em foco; ↑ ↓ navegam; OPÇÕES e CRÉDITOS desabilitados (até a 5b); SAIR fecha o jogo.
- [ ] Mouse funciona nos botões do Menu.

### Seleção de modo
- [ ] 4 cartões: MARATONA, SPRINT, ULTRA, INFINITO, cada um com sua regra.
- [ ] Na Maratona, ← → muda NÍVEL entre 1 e 15 (não passa dos limites). No Infinito, muda VELOCIDADE.
- [ ] O nível escolhido se mantém ao sair e voltar à tela (até fechar o jogo).
- [ ] Com recorde salvo, o cartão mostra `RECORDE: ...` (Sprint em tempo, os outros em pontos).
- [ ] Esc / Backspace / B volta ao Menu.

### Pausa (dentro da Partida)
- [ ] Esc pausa: aparece PAUSADO e o menu CONTINUAR · REINICIAR · SAIR PARA O MENU; o mouse aparece.
- [ ] Na Maratona/Sprint/Ultra a Pausa **esconde** Tabuleiro, hold e próximas. No Infinito, não esconde e não tem REINICIAR.
- [ ] CONTINUAR (ou Esc de novo) faz contagem 3-2-1 antes de voltar; no Infinito volta na hora.
- [ ] O TEMPO não anda durante a Pausa nem durante a contagem de volta.
- [ ] SAIR PARA O MENU pergunta SAIR DA PARTIDA? → NÃO volta à Pausa, SIM vai ao Menu.
- [ ] No Infinito, SAIR vai direto para os Resultados (linhas, Peças, tempo), sem recorde.
- [ ] **Perder o foco** (Alt+Tab): Maratona/Sprint/Ultra pausam com o menu; o Infinito congela sem menu e volta sozinho ao focar a janela.

### Reiniciar
- [ ] Segurar R por 0,5 s reinicia (barra fina embaixo do Tabuleiro enche). Soltar antes cancela.
- [ ] Na Maratona com mais de 2 min de jogo, segurar R mostra REINICIAR? — R confirma, Esc volta.
- [ ] No Infinito, R não faz nada.

### Resultados
- [ ] Ao fim da Partida, o fim fica ~1,5 s no Tabuleiro e depois vai aos Resultados.
- [ ] Mostra o título (FIM DE JOGO / VITÓRIA / COMPLETO! / TEMPO!), o número principal e extras do modo:
  Maratona = pontos, nível, linhas, tempo · Sprint = tempo, Peças, PPS · Ultra = pontos, linhas, PPS.
- [ ] Linha de QUADRAS · T-SPINS · MAIOR COMBO bate com o que você fez.
- [ ] Na 1ª Partida de um modo aparece `NOVO RECORDE #1`.
- [ ] JOGAR DE NOVO repete o modo e nível; TROCAR MODO volta à Seleção com o mesmo modo em foco; MENU vai ao Menu.

### Recordes e Estatísticas
- [ ] RECORDES mostra abas MARATONA · SPRINT · ULTRA · ESTATÍSTICAS; Q/E, LB/RB ou ← → trocam; Esc volta.
- [ ] Cada aba tem 10 linhas; vazias aparecem com `—`.
- [ ] **Ordem**: jogue 3 Sprints curtos (ou desista não conta — precisa completar). O menor tempo fica em #1.
  Na Maratona/Ultra, maior pontuação em #1. Um resultado pior entra na posição certa (#2, #3…).
- [ ] ESTATÍSTICAS soma partidas por modo, linhas, Peças, tempo jogado, Quadras, T-spins, perfect clears, maior combo, maior B2B.
- [ ] **Partida abandonada** (Pausa → SAIR, ou Reiniciar no meio) soma nas Estatísticas mas **não** entra nos Recordes.
- [ ] Sair na contagem inicial (antes do GO) não soma nada.

### Persistência
- [ ] Feche e abra o jogo: Recordes e Estatísticas continuam lá.
- [ ] Em `%APPDATA%\Infinity Blocks\replays` há um `.ibr` para cada recorde no top 10 (e só para eles).
- [ ] `records.json.bak` aparece depois da 2ª gravação.
- [ ] **Arquivo corrompido com .bak**: com o jogo fechado, escreva lixo em `records.json` e abra o jogo —
  ele não trava e os dados voltam do `.bak` (a gravação anterior).
- [ ] **Arquivo e .bak corrompidos**: escreva lixo nos dois e abra o jogo — não trava, `records.json`
  vira `records.json.corrupt-<data>` (nunca é apagado) e Recordes/Estatísticas começam vazios.
- [ ] Ao fim do teste, apague o que foi gerado se quiser começar limpo.

## Fatia 5b: Opções, primeiro boot e Créditos

Para ver o primeiro boot de novo: feche o jogo e apague `%APPDATA%\Infinity Blocks\settings.cfg` (e o `.bak`).

### Primeiro boot
- [ ] Sem `settings.cfg`, o jogo abre na tela de idioma + aviso de fotossensibilidade (antes da Splash).
- [ ] O idioma vem do sistema (Windows em português → PORTUGUÊS; outro → ENGLISH).
- [ ] ← → no botão de idioma troca; o texto do aviso e dos botões muda de idioma na hora.
- [ ] FLASHES alterna LIGADOS/DESLIGADOS.
- [ ] CONTINUAR vai para a Splash e depois o Menu; `settings.cfg` aparece na pasta.
- [ ] Abrir o jogo de novo vai direto para a Splash (não mostra o aviso outra vez).

### Opções pelo Menu
- [ ] OPÇÕES e CRÉDITOS estão habilitados no Menu.
- [ ] 5 abas: GERAL · CONTROLES · VÍDEO · ÁUDIO · ACESSIBILIDADE. Q/E, LB/RB ou clique na aba trocam.
- [ ] ↑ ↓ escolhem a linha, ← → mudam o valor; Enter/A/clique avança o valor. Os valores param nos limites.
- [ ] Esc / B / clique direito volta ao Menu com o foco em OPÇÕES, e salva (`settings.cfg` muda a data).
- [ ] **DAS/ARR/soft drop**: mude DAS para 67 ms (o mínimo), ARR para INSTANTÂNEO e soft drop para INSTANTÂNEO.
  Numa Partida nova, segurar ← leva a Peça à parede quase na hora e ↓ derruba sem travar. Volte aos padrões
  (167 ms, 33 ms, ×20) e compare.
- [ ] **Próximas Peças**: 1 mostra só a grande; 6 mostra seis, todas dentro do painel.
- [ ] **Peça fantasma** DESLIGADO some com o contorno de onde a Peça cai.
- [ ] **Tela**: JANELA, TELA CHEIA SEM BORDA e TELA CHEIA EXCLUSIVA funcionam e dá para voltar para JANELA.
- [ ] **Escala da janela** (em JANELA): 1×, 2×, 3×… muda o tamanho da janela e centraliza; não passa do que cabe no monitor. AUTO = a maior que cabe.
- [ ] **VSync** desligado não quebra nada (o jogo segue a 60 ticks por segundo).
- [ ] **Mostrar FPS**: contador pequeno no canto superior esquerdo, em todas as telas.
- [ ] **Áudio**: ainda não há som (fatia 7); só confira que os valores mudam de 10 em 10 e ficam salvos.
- [ ] **Acessibilidade** e **vibração**: só salvam por enquanto (usadas nas fatias 6 e 7).
- [ ] **Persistência**: feche e abra o jogo — todas as Opções continuam como você deixou, e a janela abre no modo/escala salvos.

### Opções na Pausa
- [ ] Na Pausa aparece OPÇÕES (Maratona/Sprint/Ultra: CONTINUAR · REINICIAR · OPÇÕES · SAIR; Infinito sem REINICIAR).
- [ ] As Opções da Pausa só têm VÍDEO · ÁUDIO · ACESSIBILIDADE.
- [ ] Esc fecha as Opções e volta para a Pausa (**não** começa a contagem 3-2-1). Esc de novo continua a Partida.
- [ ] O TEMPO não anda com as Opções abertas.

### Créditos
- [ ] A lista sobe sozinha devagar: ∞ INFINITY BLOCKS, UM JOGO DE FEPREMAZZI, LICENÇAS.
- [ ] Segurar qualquer tecla/botão acelera.
- [ ] Esc / B volta ao Menu com o foco em CRÉDITOS.
- [ ] Quando houver assets no `CREDITS.md` (fatias 6–7), cada linha aparece como "Asset — Autor" e "Uso · Licença · URL".

## Fatia 5c: remapeamento

Em Opções › CONTROLES. Ao terminar, use RESTAURAR PADRÃO em cada dispositivo para voltar ao normal.

- [ ] DISPOSITIVO ◄ TECLADO ► / CONTROLE troca a tabela; cada Comando mostra 2 slots (vazio = `—`).
- [ ] **Capturar**: Enter/A num slot mostra `…` e "PRESSIONE UMA TECLA…"; a próxima tecla vira o bind.
  Enquanto captura, as setas não movem o foco (viram o bind, se for o que você apertou).
- [ ] **Cancelar**: Esc (ou Menu no controle) cancela; sem apertar nada por 5 s aparece TEMPO ESGOTADO.
- [ ] **Troca**: ponha Z em GIRAR HORÁRIO — aparece "TROCADO COM GIRAR ANTI-HORÁRIO" e o X vai para lá.
- [ ] **Recusa**: Enter, Backspace ou Esc em qualquer slot → TECLA RESERVADA; Menu no controle também.
- [ ] **Sem tecla nenhuma**: Espaço no 2º slot (vazio) do SOFT DROP → "O COMANDO FICARIA SEM TECLA" (o HARD DROP só tem Espaço).
- [ ] **Limpar**: Delete (ou X no controle) num slot limpa; no último bind de um Comando, recusa.
- [ ] **Controle**: com um controle de Xbox, capture LT/RT (gatilhos), L3, botões e direcional; os nomes aparecem (LT, RT, L3, ↑…).
  Botões do controle não contam quando o dispositivo é TECLADO, e vice-versa.
- [ ] **Vale na Partida**: depois de remapear, numa Partida nova as teclas novas funcionam e as antigas não.
- [ ] **Teclado e controle juntos** continuam funcionando na mesma Partida.
- [ ] **Esc ainda pausa** e **Menu ainda pausa**, mesmo depois de remapear tudo.
- [ ] **Persistência**: feche e abra o jogo — os binds continuam. No `settings.cfg` aparecem `[bindings_keyboard]` e `[bindings_joypad]`.
- [ ] **Arquivo quebrado**: com o jogo fechado, ponha `hold=[4194305, -1]` (Esc) em `[bindings_keyboard]` — o teclado volta ao padrão inteiro; o controle fica como estava.
- [ ] RESTAURAR PADRÃO DO TECLADO só mexe no teclado (e na vibração).

## Fatia 6a: arte do jogo e fontes

Rode o jogo numa janela 2× ou maior para ver os pixels.

- [ ] **Peças**: cada tipo tem a cor do gênero (I ciano, O amarelo, T roxo, S verde, Z vermelho, J azul, L laranja), com contorno, luz em cima à esquerda, sombra embaixo à direita e brilho branco.
- [ ] **Hold e próximas**: as Peças pequenas (8 px) aparecem nítidas, sem borrão.
- [ ] **Ghost**: só o contorno de 1 px na cor da Peça.
- [ ] **Lixo** (só aparece no versus/testes): cinza, sem brilho de cor.
- [ ] **Moldura do Tabuleiro**: cristal de 16 px nas laterais e embaixo, sem borda em cima; as facetas diagonais se repetem sem emenda visível.
- [ ] **Painéis** do hold e das próximas com moldura de 8 px.
- [ ] **HUD na Micro**: rótulos pequenos (PONTOS, NÍVEL…), números grandes, NÍVEL com acento, tempo com `:` e `.`; texto de ação (QUADRA, T-SPIN…) em ×2; contagem 3-2-1-GO! em ×3.
- [ ] **Modo daltônico** (Opções › Acessibilidade): I barra, O quadrado vazado, T triângulo, S `/`, Z `\`, J ponto, L `+`; no hold e nas próximas não aparece (são 8 px); desligar tira na hora.
- [ ] **Menus na monogram**: textos nítidos (sem antialiasing), acentos certos (OPÇÕES, CRÉDITOS, ESTATÍSTICAS, á é í ó ú ã õ ç no aviso do primeiro boot), setas ◀ ▶ nas Opções e na Seleção de modo.
- [ ] **Botões de vitral**: normal, em foco (borda branca), pressionado (azul) e desabilitado (apagado).
- [ ] **Escala**: em 1×, 2× e 3× nada fica borrado nem com pixels de tamanhos diferentes.
- [ ] **Créditos** mostram a linha da monogram (Vinícius Menézio, CC0).

## Fatia 6b: Regiões, logo e ícone

- [ ] **Splash e Menu**: logo com o ∞ de gemas coloridas e "INFINITY BLOCKS" em degradê de cristal; estrelinhas piscam sobre o ∞.
- [ ] **Fundo contínuo**: a nebulosa azul e lilás (Berçário) rola devagar em 3 camadas e **não recomeça** ao trocar de tela nos menus.
- [ ] **Salto**: ao entrar numa Partida, as estrelas esticam em riscos e o fundo troca por um fade (~1 s); o jogo não pausa. Ao sair para os Resultados/Menu, salta de volta para o Berçário.
- [ ] **Maratona**: começando nos níveis 1, 4, 7, 10 e 13 aparecem Berçário, Anéis (gigante gasoso), Fractal (verde-água), Supernova (explosão laranja) e Horizonte (buraco negro). Jogando, a Região troca sozinha a cada 3 níveis.
- [ ] **Sprint**: troca a cada 8 linhas. **Ultra**: troca a cada 24 s.
- [ ] **Infinito**: sempre a Deriva; a constelação ∞ acende uma estrela a cada 5 linhas (os laços aparecem dos dois lados do Tabuleiro).
- [ ] **Reações**: ao limpar linha, a nebulosa acende rapidinho; ao subir de nível, o fundo brilha.
- [ ] **Leitura do HUD**: mesmo com algo claro passando atrás (núcleo da Supernova, anel do buraco negro), os números do HUD e o nome do modo continuam legíveis.
- [ ] **Fundo simples** (Opções › Acessibilidade): o fundo para de rolar e não reage.
- [ ] **Flashes desligados**: o salto vira só um fade (sem riscos) e o brilho do nível fica bem fraco.
- [ ] **Ícone**: a janela e a barra de tarefas mostram o ∞ de blocos.
- [ ] **Desempenho**: com FPS ligado, o jogo fica em 60 durante o salto.

## Fatia 7a: áudio

Use fone ou caixa de som. As escolhas de som e música são provisórias: anote em "Problemas encontrados" o que quiser trocar (o evento e, se quiser, outro arquivo da Kenney).

- [ ] **Música do menu**: toca desde a Splash e **não recomeça** ao trocar de tela nos menus.
- [ ] **Música por Região**: ao entrar na Partida e a cada troca de Região, a faixa troca com crossfade (~1 s), sem silêncio nem estalo; junto com o salto toca o som de "salto". Volta para a música do menu nos Resultados.
- [ ] **Loop**: deixe uma faixa tocar até o fim (a da Supernova tem ~28 s); ela recomeça sem buraco.
- [ ] **Peça**: mover, girar, hold, travar e queda instantânea têm som; na queda instantânea não toca o "travar" junto.
- [ ] **Som de mover** (Opções › Áudio): desligado, mover fica mudo; segurar para os lados não vira uma metralhadora (no máximo 2 vozes).
- [ ] **Limpezas**: 1, 2, 3 linhas e Quadra soam diferentes e cada vez maiores; T-Spin, T-Spin mini, B2B e Perfect Clear têm som próprio.
- [ ] **Combo**: cada combo seguido sobe uma nota da escala (soa musical, não desafinado).
- [ ] **Contagem**: 3-2-1 com bipes e GO! diferente.
- [ ] **Subir de nível**: toca o som de nível.
- [ ] **Perigo**: com blocos chegando perto do topo, a música fica abafada aos poucos e o batimento grave toca a cada 1 s; ao limpar e sair do Perigo, a música volta ao normal e o batimento para.
- [ ] **Pausa**: a música abafa; ao retomar, volta. Na Pausa o batimento não toca.
- [ ] **Jingles**: fim de jogo (topo), vitória (fim do Sprint/Ultra) e novo recorde nos Resultados.
- [ ] **Infinito**: a dissolução do Tabuleiro tem som.
- [ ] **Menus**: navegar, confirmar, voltar (Esc/B); ao abrir uma tela, o foco inicial não dispara o som de navegar.
- [ ] **Volumes** (Opções › Áudio): Geral, Música e Efeitos mudam na hora e são salvos.
- [ ] **Sair**: pelo SAIR do menu e pelo X da janela o jogo fecha sem erro no terminal ("resources still in use").
- [ ] **Créditos**: aparecem as músicas (oragus com CC BY 4.0, yd, TinyWorlds, Abstraction) e os sons da Kenney.

## Fatia 7b: juice no Tabuleiro

Nenhum efeito pode atrasar o jogo: a próxima Peça nasce no mesmo tempo de antes.

- [ ] **Limpeza de linha** (~1/3 s): as linhas acendem no tom claro de cada bloco; os blocos se partem em estilhaços (pixels de 1 px e 2×2) que voam do centro para as bordas e caem; as linhas de cima descem de uma vez e quicam 1 px.
- [ ] **Quadra e perfect clear**: estilhaços maiores e mais rápidos. **T-spin com linhas**: estilhaços com roxo.
- [ ] **Hard drop**: um rastro vertical na cor da Peça (some em 6 frames), poeira de cristal saindo de baixo dela e o Tabuleiro desce 1 px por 2 frames.
- [ ] **Travar**: a Peça acende no tom claro por 4 frames. **Lock delay**: parada no chão, a Peça escurece aos poucos até travar; mexer reinicia o lock delay e ela clareia de novo.
- [ ] **Tremor**: Quadra e T-spin double/triple tremem 2 px; perfect clear e top-out 3 px. Só o Tabuleiro, a moldura e as partículas tremem; o HUD e o fundo ficam parados. Linhas simples, duplas e triplas não tremem.
- [ ] **Tremor desligado** (Opções › Acessibilidade): nenhum tremor, nem no hard drop.
- [ ] **Flashes desligados**: as linhas, a Peça travada e a poeira acendem só um pouco (1 tom), sem branco.
- [ ] **Partículas**: nunca saem do Tabuleiro e da moldura; nítidas, sem borrão nem rotação; com várias Quadras seguidas o jogo continua a 60 FPS.
- [ ] **Vibração** (controle): vibra em Quadra, T-spin double/triple (médio), perfect clear e top-out (forte); hard drop e limpezas simples não vibram. Opções › Controles › Vibração em 50% vibra mais fraco; em 0%, nada.
- [ ] **Pausa no meio de uma limpeza**: ao voltar, o Tabuleiro está certo (sem linha fantasma).

## Fatia 7c: textos, celebrações, Perigo e dissolução

- [ ] **Texto de ação** (à esquerda, embaixo): entra deslizando da esquerda, brilha um instante, fica ~1,5 s e some dissolvendo. Simples não mostra nada; DUPLA, TRIPLA e QUADRA (ciano) sim; T-SPIN / T-SPIN MINI em roxo com o nome das linhas embaixo; B2B em dourado, e na sequência B2B X2, X3…; COMBO N em linha própria. Uma limpeza nova troca o texto na hora.
- [ ] **NÍVEL N**: ao subir de nível, aparece grande sobre o Tabuleiro por ~1 s.
- [ ] **Quadra**: uma faixa de luz ciano sobe pela moldura, de baixo para cima.
- [ ] **Perfect clear**: PERFECT CLEAR grande sobre o Tabuleiro por ~2 s, moldura inteira acesa, explosão de partículas do centro do Tabuleiro e um estouro de estrelas com riscos no fundo.
- [ ] **T-spin**: ao girar o T para dentro de um encaixe de T-spin, ele ganha um contorno roxo brilhante por um instante (antes de travar).
- [ ] **Hold**: o painel do hold brilha ao guardar; apertar hold de novo na mesma Peça faz o painel tremer 1 px (e não guarda).
- [ ] **Perigo**: com a pilha perto do topo, a moldura fica vermelha e pulsa junto com o batimento (1 por segundo); as 4 linhas de cima ganham um vermelho bem sutil. Saindo do Perigo, tudo some aos poucos.
- [ ] **Infinito**: quando o Tabuleiro enche, as linhas se desfazem de cima para baixo e cada bloco vira um pixel que voa até uma estrela da constelação ∞.
- [ ] **Flashes desligados**: sem brilho branco no texto e no banner; moldura da Quadra/PC acende só 1 tom; o Perigo fica com moldura vermelha fixa (sem pulsar); sem estouro de estrelas no fundo (a explosão de partículas continua).
- [ ] **Fundo simples**: sem estouro de estrelas.

## Fatia 8: localização

- [ ] **Primeiro boot** (apague `%APPDATA%\Infinity Blocks\settings.cfg` antes): o idioma vem do sistema (português → PORTUGUÊS, qualquer outro → ENGLISH); ←/→ no botão de idioma troca na hora o aviso e os botões.
- [ ] **Troca nas Opções** (Geral › Idioma): a tela de Opções muda de idioma na hora, sem sair; voltar ao Menu mostra o Menu no idioma novo; a escolha fica salva ao reabrir o jogo.
- [ ] **Em inglês, passe por todas as telas**: Menu, Seleção de modo (regras, LEVEL/SPEED, BEST), Opções (todas as abas, valores ON/OFF/INSTANT/AUTO, Controles com KEYBOARD/CONTROLLER e as mensagens de captura), Recordes e Estatísticas, Créditos, Pausa (CONTINUE, RESTART, OPTIONS, QUIT TO MENU, confirmação), HUD (SCORE, LEVEL, LINES, TIME; LEFT e PIECES no Sprint), texto de ação (DOUBLE, TRIPLE, QUAD, T-SPIN … SINGLE), LEVEL N, overlays (PAUSED, GAME OVER, COMPLETE!, TIME!, VICTORY!, RESTART?) e Resultados.
- [ ] **Nada cortado nem com caractere faltando** (quadrado no lugar de letra) nos dois idiomas, inclusive acentos no PT-BR.
- [ ] **Jargão igual nos dois idiomas**: T-SPIN, B2B, COMBO, PERFECT CLEAR, SOFT DROP, HARD DROP, HOLD, DAS, ARR.
- [ ] **Recordes e Estatísticas não mudam** ao trocar o idioma.
- [ ] Sabido: a coluna "uso" dos Créditos vem do CREDITS.md e fica em português.

## Fatia 9a: build Windows

Gere o build com `GODOT_BIN=<seu Godot console> bash tools/build_windows.sh 0.1.0-beta.1` (no Git Bash) e teste **fora do editor**, de preferência copiando o zip para outra pasta.

- [ ] `build/InfinityBlocks-v0.1.0-beta.1-windows.zip` tem só `InfinityBlocks.exe` e `InfinityBlocks.pck`; descompactado em outra pasta, o jogo abre com dois cliques.
- [ ] **Ícone**: o ∞ de blocos aparece no .exe no Explorer (ícones pequenos, médios e grandes), na barra de tarefas e na janela.
- [ ] **Propriedades › Detalhes** do .exe: produto "Infinity Blocks", empresa "fePremazzi", versão do arquivo 0.1.0.0, versão do produto 0.1.0-beta.1.
- [ ] **Menu**: "v0.1.0-beta.1" pequeno no canto de baixo à direita.
- [ ] **SmartScreen**: o Windows avisa ("O Windows protegeu o computador") por ser um .exe sem assinatura; "Mais informações › Executar assim mesmo" abre o jogo.
- [ ] **Tudo do jogo funciona no build**: Créditos (lidos do CREDITS.md dentro do .pck), as duas línguas, músicas e efeitos, Regiões, recordes salvos em `%APPDATA%\Infinity Blocks`.
- [ ] Sair pelo SAIR e pelo X fecha sem travar.

---

## Pendente: Godot 4.7.2 em outros aparelhos

Testes que ficaram para depois no ticket [Testar a 4.7.2 nos seus aparelhos](https://github.com/fePremazzi/infinity-blocks/issues/26). Os builds vêm do workflow descartável `Teste Godot 4.7.2` (branch `test/godot-472`, artifacts `ios-xcode-project` e `windows`); se os artifacts tiverem expirado, rode o workflow de novo.

### iOS (Mac com Xcode 26 e iPhone no cabo)

- [ ] O projeto do artifact `ios-xcode-project` abre no Xcode 26 e compila com o Personal Team em **Signing & Capabilities** (troque o Bundle Identifier se o Xcode reclamar).
- [ ] Com o Modo de Desenvolvedor ligado e o desenvolvedor confiado em Ajustes › Geral › VPN e Gerenciamento de Dispositivo, o jogo abre no iPhone deitado, com som, e os menus respondem ao toque.

### Controle no Windows (SDL3 da 4.7.2)

- [ ] Com o build do artifact `windows`, o controle navega nos menus e joga uma partida inteira (mover, girar nos dois sentidos, hold, hard drop, pausa).
- [ ] A vibração funciona.
- [ ] Em Opções › Controles, os nomes dos botões do controle aparecem certos.

---

## Problemas encontrados

| Data | Fatia | O que aconteceu | Como reproduzir |
|---|---|---|---|
| | | | |
