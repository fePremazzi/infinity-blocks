# Regras finais e parâmetros dos modos

Type: grilling
Status: resolved
Blocked by: 01

## Question

Quais são os valores exatos que o Infinity Blocks vai usar? Partindo do padrão levantado em [Regras e mecânicas do gênero no padrão moderno](01-regras-do-genero.md), é preciso decidir:
- tamanho do Tabuleiro
- número de Peças no preview
- lock delay e limite de *move resets*
- curva de gravidade e último nível da Maratona
- tabela de pontuação, incluindo T-spin, Back-to-Back, combos e *perfect clear*
- DAS/ARR padrão e as faixas configuráveis
- regras específicas de cada modo: fim da Maratona, contagem e cronômetro do Sprint, duração do Ultra e o que o Infinito faz quando o Tabuleiro enche
- se vamos criar alguma variação nossa nas regras

## Answer

Decidido com o humano em 2026-12-03. Todos os valores do padrão vêm de [`research/regras-do-genero.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/regras-do-genero/research/regras-do-genero.md), que tem as tabelas completas. A v1 **não** tem variações próprias nas regras.

- **Tabuleiro:** 10×40, com 20 linhas visíveis e uma faixa de 2–3 px da 21ª aparecendo.
- **Spawn:** linhas 21–22, na horizontal, centralizado e arredondando para a esquerda. A Peça desce 1 linha imediatamente.
- **Hold:** 1 slot, bloqueado até a Peça travar. A Peça que sai do hold volta ao spawn.
- **Preview:** 5 Peças por padrão, ajustável de 1 a 6. É só Apresentação.
- **Rotação:** SRS com as tabelas de kick padrão, só horário e anti-horário. **A rotação de 180° fica fora da v1**, mas o Comando fica previsto.
- **Lock delay:** 30 ticks (0,5 s), com 15 move resets. O contador volta a 15 quando a Peça alcança uma linha mais baixa que a anterior. Com os resets esgotados, a Peça trava ao encostar.
- **Entrada e tempos:**
  - DAS: 10 ticks por padrão, ajustável de 4 a 20.
  - ARR: 2 ticks por padrão, ajustável de 0 a 5 (0 é instantâneo).
  - Soft drop: 20× a gravidade por padrão, ajustável até instantâneo.
  - **ARE:** 6 ticks.
  - **Atraso de limpeza de linha:** 20 ticks.
  - ARE e atraso de limpeza são fixos nas regras.
- **Gravidade:** `(0,8 − (n−1)·0,007)^(n−1)` s por linha, com teto em 20G e calculada em inteiros ou ponto fixo. O nível sobe a cada **10 linhas**, com meta fixa.
- **Pontuação:** a tabela padrão.
  - Linhas: 100/300/500/800 × nível.
  - T-spin: 400/800/1200/1600, e mini 100/200/400. Detecção pelos 3 cantos, com a exceção do kick 1×2.
  - Back-to-Back: 1,5×.
  - Combo: 50 × contador × nível.
  - Perfect clear: 800/1200/1800/2000, e 3200 para quádrupla B2B.
  - Soft drop vale 1 por célula e hard drop vale 2.
- **Top-out:** block out, lock out e garbage out.
- **Modos:**

| Modo | Regras | Fim | Recorde | Região |
|---|---|---|---|---|
| Maratona | O jogador escolhe o nível inicial (1–15). | Vitória ao completar o nível 15; ou top-out. | Pontos | Troca a cada 3 níveis (5 Regiões). |
| Sprint | 40 linhas, gravidade fixa do nível 1, sem subir de nível. O cronômetro vai do "GO" até a 40ª linha. | 40 linhas; ou top-out. | Menor tempo, em ms | Troca a cada 8 linhas. |
| Ultra | 2:00 a partir do "GO", gravidade e multiplicador do nível 1. | Fim do tempo; ou top-out, e a pontuação vale mesmo assim. | Pontos | Troca a cada 24 s. |
| Infinito | Velocidade fixa escolhida (nível 1–15). Quando o Tabuleiro enche, as linhas se dissolvem com uma animação suave e o jogo continua. | Quando o jogador sai. | Sem ranking. Mostra linhas, Peças e tempo. | Sempre Deriva. |

- **Lixo (o versus fica para o futuro; a Simulação já nasce com estes valores):**
  - Linhas enviadas, pela tabela padrão: 0/1/2/4 por limpeza; 2/4/6 por T-spin (mini: 0/1); B2B soma de +1 a +3; perfect clear manda 10.
  - Bônus de combo: tabela do Puyo Puyo Tetris 2.
  - Cancelamento pela fila. O Lixo pendente entra quando uma Peça trava sem limpar linha.
  - 1 buraco por linha, com a mesma coluna dentro de cada ataque, sorteada pelo PRNG da Seed.
  - O atraso e o limite por Peça ficam fora de escopo (esforço futuro de versus).
