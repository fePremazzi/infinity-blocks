# Regras e mecânicas do gênero no padrão moderno

Pesquisa para o ticket `01-regras-do-genero`. O objetivo é especificar as regras do padrão moderno ("Guideline") do gênero *falling-block* com detalhe suficiente para implementar a **Simulação** determinística do Infinity Blocks. O que interessa são só as mecânicas: nenhum nome de marca, música ou arte vai para o jogo. Os nomes de jogos que aparecem abaixo servem apenas para identificar de onde vem cada valor.

**Sobre as fontes:** a Guideline do gênero nunca foi publicada oficialmente. A melhor referência disponível é a documentação comunitária (TetrisWiki em tetris.wiki e Hard Drop wiki), montada por engenharia reversa e a partir de um documento interno de 2009 que vazou. Toda afirmação traz a sua fonte. Quando um valor não foi confirmado em nenhuma das páginas lidas, ele aparece marcado como **[não confirmado]** e vem com uma recomendação de projeto.

Fontes:
- [S1] TetrisWiki, *Tetris Guideline*: https://tetris.wiki/Tetris_Guideline
- [S2] TetrisWiki, *Super Rotation System*: https://tetris.wiki/Super_Rotation_System
- [S3] TetrisWiki, *Scoring*: https://tetris.wiki/Scoring
- [S4] TetrisWiki, *Marathon*: https://tetris.wiki/Marathon
- [S5] TetrisWiki, *T-Spin*: https://tetris.wiki/T-Spin
- [S6] TetrisWiki, *Garbage*: https://tetris.wiki/Garbage
- [S7] TetrisWiki, *Combo*: https://tetris.wiki/Combo
- [S8] TetrisWiki, *Lock delay*: https://tetris.wiki/Lock_delay
- [S9] TetrisWiki, *Infinity*: https://tetris.wiki/Infinity
- [S10] TetrisWiki, *Top out*: https://tetris.wiki/Top_out
- [S11] TetrisWiki, *Ultra*: https://tetris.wiki/Ultra
- [S12] Hard Drop wiki, *Tetris Guideline*: https://harddrop.com/wiki/Tetris_Guideline

---

## 1. Tabuleiro

| Item | Valor | Fonte |
|---|---|---|
| Largura | 10 colunas | [S1] |
| Altura visível | 20 linhas | [S1] |
| Zona oculta (*buffer*/*vanish zone*) | mais 20 linhas acima da área visível (40 no total) | [S1] |
| Exibição parcial | pode mostrar uma faixa da 21ª linha, se o hardware permitir | [S1] |

**Recomendação de implementação:** modelar o Tabuleiro como `10 × 40`, com a linha 0 embaixo e `y` crescendo para cima, que é a convenção das tabelas de kick do SRS [S2]. As linhas 0 a 19 são as visíveis e as linhas 20 a 39 formam a zona oculta.

## 2. Spawn (surgimento)

Fontes: [S1], [S2], [S12].

- Toda Peça surge **na horizontal**, na orientação `0` [S2].
- J, L e T surgem **com o lado chato para baixo**. I, S e Z surgem na sua orientação horizontal "de cima" [S2].
- I e O surgem centralizadas, nas colunas do meio. As peças de largura 3 (J, L, S, T, Z) surgem centralizadas, **arredondando para a esquerda** [S2], [S12].
- Linhas de spawn: a Guideline indica as **linhas 21 e 22**, contando a partir de 1, ou seja, logo acima da área visível [S1]. Alguns jogos (Tetris Effect, por exemplo) fazem a Peça surgir nas linhas 20 e 21, que já são visíveis [S2].
- Logo após surgir, a Peça **desce uma linha imediatamente**, se houver espaço [S1].

Posições concretas no Tabuleiro `10 × 40`, com colunas de 0 a 9 e `y = 0` embaixo. As linhas 21 e 22 contadas a partir de 1 correspondem a `y = 20` e `y = 21`. As posições foram derivadas das regras acima e do formato do estado `0` do SRS [S2]:

| Peça | Células na orientação 0 (coluna, y) |
|---|---|
| I | (3,20) (4,20) (5,20) (6,20) |
| O | (4,20) (5,20) (4,21) (5,21) |
| T | (3,20) (4,20) (5,20) + (4,21) |
| J | (3,20) (4,20) (5,20) + (3,21) |
| L | (3,20) (4,20) (5,20) + (5,21) |
| S | (3,20) (4,20) + (4,21) (5,21) |
| Z | (4,20) (5,20) + (3,21) (4,21) |

Com a descida imediata, a Peça já aparece encostando na linha `y = 19`, que é a linha visível do topo.

## 3. Sistema de rotação (SRS) e *wall kicks*

Fonte: [S2].

- Estados: `0` (spawn), `R` (um giro no sentido horário), `2` (dois giros) e `L` (um giro no sentido anti-horário).
- Rotação básica: é uma rotação pura em torno de um ponto, sem translação. Em J, L, S, T e Z, o centro de rotação é o centro de um dos blocos, dentro de uma caixa 3×3. Em I e O, o centro fica num cruzamento das linhas da grade, numa caixa 4×4 para a I e 2×2 para a O.
- J, L, S, T e Z têm spawn "flutuante": a Peça não encosta no fundo da própria caixa, por isso pode precisar de um *floor kick*.
- **Algoritmo:** aplicar a rotação básica e testar em ordem os 5 deslocamentos da tabela. Usar o primeiro que não causa colisão. Se os 5 falharem, a rotação falha e a Peça não gira.
- **Convenção:** `(x, y)` com **x positivo para a direita e y positivo para cima**. Por exemplo, `(-1,+2)` significa 1 casa para a esquerda e 2 para cima. Se o `y` do código crescer para baixo, é preciso inverter o sinal de `y`.
- A O **não tem kick**.

### Kicks de J, L, S, T, Z

| Transição | Teste 1 | Teste 2 | Teste 3 | Teste 4 | Teste 5 |
|---|---|---|---|---|---|
| 0→R | (0, 0) | (-1, 0) | (-1,+1) | (0,-2) | (-1,-2) |
| R→0 | (0, 0) | (+1, 0) | (+1,-1) | (0,+2) | (+1,+2) |
| R→2 | (0, 0) | (+1, 0) | (+1,-1) | (0,+2) | (+1,+2) |
| 2→R | (0, 0) | (-1, 0) | (-1,+1) | (0,-2) | (-1,-2) |
| 2→L | (0, 0) | (+1, 0) | (+1,+1) | (0,-2) | (+1,-2) |
| L→2 | (0, 0) | (-1, 0) | (-1,-1) | (0,+2) | (-1,+2) |
| L→0 | (0, 0) | (-1, 0) | (-1,-1) | (0,+2) | (-1,+2) |
| 0→L | (0, 0) | (+1, 0) | (+1,+1) | (0,-2) | (+1,-2) |

### Kicks da I

| Transição | Teste 1 | Teste 2 | Teste 3 | Teste 4 | Teste 5 |
|---|---|---|---|---|---|
| 0→R | (0, 0) | (-2, 0) | (+1, 0) | (-2,-1) | (+1,+2) |
| R→0 | (0, 0) | (+2, 0) | (-1, 0) | (+2,+1) | (-1,-2) |
| R→2 | (0, 0) | (-1, 0) | (+2, 0) | (-1,+2) | (+2,-1) |
| 2→R | (0, 0) | (+1, 0) | (-2, 0) | (+1,-2) | (-2,+1) |
| 2→L | (0, 0) | (+2, 0) | (-1, 0) | (+2,+1) | (-1,-2) |
| L→2 | (0, 0) | (-2, 0) | (+1, 0) | (-2,-1) | (+1,+2) |
| L→0 | (0, 0) | (+1, 0) | (-2, 0) | (+1,-2) | (-2,+1) |
| 0→L | (0, 0) | (-1, 0) | (+2, 0) | (-1,+2) | (+2,-1) |

A rotação de 180° não faz parte do SRS da Guideline [S2]. Se for adicionada, será uma extensão própria do jogo.

## 4. Gerador 7-bag

Fonte: [S1].

- Uma "sacola" contém uma unidade de cada uma das 7 Peças. A sacola é embaralhada e as Peças são entregues nessa ordem. Quando ela esvazia, uma nova sacola é embaralhada.
- Consequências desse gerador: há no máximo 12 Peças entre duas I, e no máximo 4 S/Z seguidas.
- **Recomendação de implementação (determinismo):** usar um PRNG próprio inicializado pela **Seed**, como `RandomNumberGenerator` com `seed` fixa ou um PCG/xorshift escrito em GDScript, e embaralhar com Fisher–Yates. Nunca usar o RNG global do Godot.

## 5. Hold

Fontes: [S1], [S12].

- O hold guarda **uma** Peça. Se estiver vazio, a Peça atual vai para o hold e a próxima da fila entra em jogo. Se já houver uma Peça guardada, as duas trocam de lugar.
- A Peça que sai do hold volta à posição de **spawn**, na orientação 0 [S1].
- **O hold não pode ser usado de novo até a Peça atual travar** [S1], [S12].

## 6. Preview (fila de próximas Peças)

- A Guideline **não fixa** quantas Peças aparecem [S1]. O Hard Drop diz que "a maioria mostra pelo menos três" [S12], e jogos recentes mostram até **6** [S1].
- As Peças do preview aparecem na orientação de spawn [S1].
- **Recomendação:** mostrar 5 Peças, com ajuste entre 1 e 6. Na Simulação, manter sempre pelo menos 7 Peças já geradas à frente.

## 7. Lock delay e *move reset*

Fontes: [S1], [S8], [S9].

| Regra | Valor | Fonte |
|---|---|---|
| Lock delay | **0,5 s** (30 frames a 60 Hz) depois que a Peça encosta, enquanto a gravidade estiver abaixo de 20G | [S1] |
| Reset | qualquer **movimento ou rotação bem-sucedido** reinicia o timer (*move reset*) | [S8] |
| Limite de resets | **15** (padrão desde 2007 e especificado em 2009) | [S1], [S9] |
| Ao esgotar o limite | a Peça trava automaticamente | [S9] |
| Variantes antigas | *infinity* (resets sem limite) e *step reset* (o timer só reinicia quando a Peça desce uma linha) | [S1], [S8] |

**[não confirmado nas páginas lidas]** No *Extended Placement* da Guideline de 2009, o contador de 15 **volta ao máximo quando a Peça chega a uma linha mais baixa** do que a mais baixa que já tinha alcançado. Com o contador esgotado, a Peça trava **assim que encosta** em alguma superfície. É o comportamento que a comunidade usa como referência, e é o recomendado aqui.

**Recomendação de implementação:**
```
lock_timer = 0.5 s; resets_left = 15; lowest_y = y_spawn
ao mover/girar com sucesso:
    se resets_left > 0 e a Peça está (ou fica) encostada: lock_timer = 0.5; resets_left -= 1
ao descer para y < lowest_y: lowest_y = y; resets_left = 15
se encostada: lock_timer -= dt; trava quando lock_timer <= 0 ou (resets_left == 0 e encostada)
hard drop: trava imediatamente
```

## 8. Curva de gravidade por nível

Fonte: [S4]. A curva da Maratona tem origem em Tetris Worlds.

Fórmula, em segundos por linha:

```
tempo(nível) = (0.8 - (nível - 1) * 0.007) ^ (nível - 1)
```

`G` é a quantidade de linhas por frame a 60 Hz, ou seja, `G = 1 / (tempo × 60)`.

| Nível | s/linha (calculado) | G [S4] |
|---|---|---|
| 1 | 1,00000 | 0,01667 |
| 2 | 0,79300 | 0,021017 |
| 3 | 0,61780 | 0,026977 |
| 4 | 0,47273 | 0,035256 |
| 5 | 0,35520 | 0,04693 |
| 6 | 0,26200 | 0,06361 |
| 7 | 0,18968 | 0,0879 |
| 8 | 0,13473 | 0,1236 |
| 9 | 0,09388 | 0,1775 |
| 10 | 0,06415 | 0,2598 |
| 11 | 0,04298 | 0,388 |
| 12 | 0,02822 | 0,59 |
| 13 | 0,01815 | 0,92 |
| 14 | 0,01144 | 1,46 |
| 15 | 0,00706 | 2,36 |
| 16 | 0,00426 | 3,91 |
| 17 | 0,00252 | 6,61 |
| 18 | 0,00146 | 11,43 |
| 19 | 0,00082 | 20,23 |
| 20 | 0,00046 | 36,6 |

- Não existe regra definida para depois do nível 19 [S4]. **Recomendação:** limitar a gravidade a 20G, valor em que a Peça cai até o fundo no mesmo frame.
- **Recomendação para o determinismo:** fazer a Simulação avançar em *ticks* fixos de 60 Hz e acumular a gravidade em ponto fixo (com `G` representado como fração inteira), em vez de usar `float` com `delta` variável.

## 9. Soft drop e hard drop

- **Soft drop:** a velocidade é definida por cada jogo. A referência, vinda de Tetris Zone, é **20× a velocidade de queda do nível atual** [S1]. O soft drop não trava a Peça: o lock delay continua valendo.
- **Hard drop:** leva a Peça direto ao fundo e **trava imediatamente** [S1].
- Pontos: o soft drop vale **1 ponto por célula** e o hard drop vale **2 pontos por célula** [S3]. Esses pontos não são multiplicados pelo nível nem pelo Back-to-Back [S3].

## 10. DAS / ARR / ARE

Valores recomendados pela Guideline [S1]:

| Parâmetro | Frames (60 Hz) | ms |
|---|---|---|
| DAS (atraso até começar a repetição automática) | 10 | ≈167 |
| ARR (intervalo da repetição automática) | 2 | ≈33 |
| ARE (atraso até a próxima Peça entrar) | 6 | ≈100 |

Observação de arquitetura: DAS e ARR são **tratamento de entrada** e podem ficar na camada que gera os **Comandos**, deixando a Simulação mais limpa. Se a Simulação for aplicar DAS/ARR ela mesma, esses valores precisam fazer parte do estado ou da configuração dela, para que o replay continue determinístico.

## 11. Condições de *top-out* (fim de jogo)

Fontes: [S1], [S10].

1. **Block out:** a Peça nova surge sobrepondo pelo menos um bloco.
2. **Lock out:** uma Peça trava **inteiramente** acima da área visível, ou seja, dentro da zona oculta.
3. **Garbage out / top out:** depois das limpezas e da entrada de Lixo, algum bloco é empurrado para acima do topo da zona de buffer (a linha 40).

## 12. Pontuação

Fonte: [S3]. Nos cálculos, "nível" é o nível **antes** da limpeza.

| Ação | Pontos | "Difícil" (conta para B2B) |
|---|---|---|
| Single | 100 × nível | não |
| Double | 300 × nível | não |
| Triple | 500 × nível | não |
| Quádrupla (4 linhas) | 800 × nível | sim |
| T-spin mini sem linha | 100 × nível | — (não quebra o B2B) |
| T-spin mini single | 200 × nível | sim |
| T-spin mini double (se existir no jogo) | 400 × nível | sim |
| T-spin sem linha | 400 × nível | — (não quebra o B2B) |
| T-spin single | 800 × nível | sim |
| T-spin double | 1200 × nível | sim |
| T-spin triple | 1600 × nível | sim |
| Combo | 50 × contador de combo × nível | — |
| Soft drop | 1 por célula | — |
| Hard drop | 2 por célula | — |

**Back-to-Back (B2B)** [S3]: quando uma limpeza "difícil" vem logo depois de outra, ela vale **1,5×** os pontos da ação. Os pontos de drop ficam de fora do multiplicador. A corrente **só** é quebrada por Single, Double ou Triple comuns. Um T-spin sem linha e uma Peça que não limpa nada não quebram a corrente.

**Combo** [S7]: o contador começa em **-1**. Cada Peça que limpa pelo menos 1 linha soma 1 ao contador, e uma Peça que não limpa nada o devolve a -1. Assim, a primeira limpeza deixa o contador em 0, e duas limpezas seguidas equivalem a combo 1.

**Perfect clear** (o Tabuleiro fica vazio depois da limpeza): é um bônus **somado** à pontuação normal da limpeza. Os valores vêm de jogos recentes (Tetris Effect e o Tetris para celular de 2020) [S3]:

| Perfect clear | Bônus |
|---|---|
| Single | 800 × nível |
| Double | 1200 × nível |
| Triple | 1800 × nível |
| Quádrupla | 2000 × nível |
| Quádrupla B2B | 3200 × nível |

Exemplo: um Triple com perfect clear vale 500 + 1800 = 2300 × nível [S3].

### Detecção de T-spin (regra dos 3 cantos)

Fonte: [S5]. A verificação acontece no momento em que a T trava:

1. A **última ação** da T precisa ter sido uma **rotação** bem-sucedida.
2. **Pelo menos 3 dos 4** quadrados na diagonal do centro da T precisam estar ocupados. Paredes e chão contam como ocupados.
3. **T-spin completo:** os **2 cantos da frente** (do lado para onde aponta a ponta da T) estão ocupados, além de pelo menos 1 canto de trás.
4. **T-spin mini:** apenas **1** canto da frente está ocupado, e os **2** de trás também estão.
5. **Exceção:** se a última rotação usou o kick que desloca o centro em **1 por 2** (na tabela de J/L/S/T/Z, são os testes 4 e 5 com deslocamento `(±1, ±2)`), o que seria um mini passa a valer como **T-spin completo**.

Recomendação: a Peça ativa guarda na Simulação os campos `last_action_was_rotation` e `last_kick_index`.

## 13. Subida de nível

Fonte: [S4]. O nível só sobe com a limpeza de linhas [S1].

- **Meta fixa (recomendada):** **10 linhas por nível**. Começar num nível mais alto não altera esse valor.
- **Meta variável (alternativa):** o nível N exige uma meta de `5 × N`. Cada limpeza contribui com `floor(pontos base / 100)`: Single 1, Double 3, Triple 5, Quádrupla 8, TSS 8, TSD 12, TST 16, e assim por diante. O que passar da meta não é levado para o nível seguinte.
- Limite: normalmente o **nível 15**, o que dá **150 linhas** [S4].

## 14. Modos

| Modo do jogo | Definição usual | Fonte |
|---|---|---|
| **Maratona** | Níveis 1 a 15, com 10 linhas por nível (150 linhas no total) e a gravidade da seção 8. A partida termina ao completar as 150 linhas ou num top-out. O jogador pode escolher o nível inicial. | [S1], [S4] |
| **Sprint** | Limpar **40 linhas** no menor tempo possível. Recomendação: gravidade fixa do nível 1, sem subida de nível. | [S1], [S11] |
| **Ultra** | Fazer a maior pontuação possível dentro do tempo limite, que costuma ser **2 ou 3 min**. O jogo usa 2 min. Um top-out antes do fim encerra a partida. | [S11] |
| **Infinito** (zen) | Sem game over e sem limite. **[não confirmado]** Recomendação: num top-out, limpar o Tabuleiro sem encerrar a partida, com velocidade fixa ou escolhida pelo jogador. | — |

## 15. Versus (futuro): Lixo

### Linhas de Lixo enviadas

Fonte: [S6].

| Limpeza | Linhas enviadas |
|---|---|
| Single | 0 |
| Double | 1 |
| Triple | 2 |
| Quádrupla | 4 |
| T-spin mini single | 0 |
| T-spin mini double | 1 |
| T-spin single | 2 |
| T-spin double | 4 |
| T-spin triple | 6 |
| Bônus B2B | +1 (TSMS, TSMD, TSS); +2 (TSD, Quádrupla); +3 (TST) |
| Perfect clear | 10 (mais o valor da limpeza em si, quando houver) |

### Bônus de combo

Fonte: [S7]. São as linhas extras enviadas conforme o contador de combo (ver a definição na seção 12). Não existe um padrão único:

| Combo | Tetris Friends | Tetris 99 | Puyo Puyo Tetris 2 | Tetris Effect: Connected |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 1 | 0 | 1 | 0 | 0 |
| 2 | 1 | 1 | 1 | 1 |
| 3 | 1 | 2 | 1 | 1 |
| 4 | 1 | 2 | 2 | 2 |
| 5 | 3 | 3 | 2 | 2 |
| 6 | 3 | 3 | 3 | 2 |
| 7 | 4 | 4 | 3 | 3 |
| 8 | 4 | 4 | 4 | 3 |
| 9 | 4 | 4 | 4 | 3 |
| 10 | 4 | 5 | 4 | 3 |
| 11 | 4 | 5 | 4 | 3 |
| 12 | 5 | 5 | 4 | 3 |
| 13+ | 5 | 5 | 5 | 4 |

Recomendação: usar como base a coluna de Puyo Puyo Tetris 2 (mais moderada) ou a de Tetris 99 (mais agressiva).

### Cancelamento

Fonte: [S6].

- O Lixo recebido entra numa **fila de espera**. As linhas que o jogador envia **cancelam** primeiro o Lixo pendente na fila dele, e só o que sobrar vai para o oponente (contra-ataque).
- O Lixo pendente entra no Tabuleiro por baixo, empurrando tudo para cima, quando o jogador **trava uma Peça sem limpar nenhuma linha**.
- **[não confirmado]** Jogos recentes também usam um pequeno atraso antes de o Lixo poder entrar, além de um limite de linhas que entram por Peça. Isso fica como decisão de projeto do versus.

### Formato da linha de Lixo

Fonte: [S6].

- A linha de Lixo é uma linha cheia com **um buraco**, desenhada em cinza na maioria dos jogos. Existem jogos com mais de um buraco por linha, mas são exceção.
- A posição do buraco muda de jogo para jogo. No modo puramente aleatório (Tetris Worlds), cada linha sorteia a sua própria coluna. Também existem variantes semi-aleatórias e variantes em que a coluna troca a cada ~9 linhas.
- **Recomendação:** um buraco por linha, com todas as linhas de um mesmo ataque compartilhando a mesma coluna e cada ataque novo sorteando uma coluna. O sorteio deve sair de um PRNG derivado da **Seed** da partida, para manter o determinismo.

---

## Resumo para a implementação

- Tabuleiro 10×40, com 20 linhas visíveis. Spawn nas linhas 21–22 (contadas a partir de 1), na horizontal, centralizado e arredondando para a esquerda.
- SRS com as 2 tabelas de kick de 5 testes acima, O sem kick e `y` para cima.
- 7-bag com PRNG próprio inicializado pela Seed. Hold único, bloqueado até a Peça travar. Preview de 5 Peças (no máximo 6).
- Lock delay de 0,5 s, move reset limitado a 15 e contador reiniciado ao alcançar uma linha mais baixa.
- Gravidade de `(0.8 - (n-1)·0.007)^(n-1)` segundos por linha, limitada a 20G. Soft drop 20×. Hard drop trava na hora.
- DAS de 10 frames, ARR de 2 frames e ARE de 6 frames.
- Pontuação conforme a seção 12: B2B 1,5×, combo de 50 × contador × nível e perfect clear somado.
- O nível sobe a cada 10 linhas, e a Maratona tem 15 níveis.
- Lixo conforme a seção 15.
