# Layout da tela de jogo em pixel art

Type: prototype
Status: resolved
Blocked by: 05, 07, 08
Prototype branch: `prototype/layout-tela-de-jogo` (pasta `art/prototypes/layout-tela-de-jogo`)

## Question

Como é a tela de jogo a 640×360? É preciso definir:
- posição e tamanho do Tabuleiro
- onde ficam o hold, o preview, o placar, o nível, as linhas e o tempo
- como o ghost aparece

Produzir no Aseprite um mockup estático da tela de jogo e um sprite-protótipo das 7 Peças com a paleta escolhida (incluindo a variante daltônica), para o humano reagir. Os assets são linkados no ticket.

## Answer

Decidido com o humano em 2026-12-03 a partir do protótipo [`prototype/layout-tela-de-jogo`](https://github.com/fePremazzi/infinity-blocks/tree/prototype/layout-tela-de-jogo/art/prototypes/layout-tela-de-jogo).

**Assets do protótipo** (gerados por `gerar_mockups.lua` com Aseprite em batch):
- 3 variantes: `variante-a-classico-centrado`, `variante-b-coluna-lateral` e `variante-c-destaque`, cada uma em `.aseprite` com camadas, `.png` e `@2x.png`.
- `pecas@4x.png`: a folha de Peças (normal, daltônico, 8 px e ghost).

**Decisão:** a **variante A (Clássico centrado)**, com a próxima Peça grande emprestada da C.

**Posições a 640×360:**
- **Tabuleiro:** centralizado em x 240–400 e y 24–344 (blocos de 16 px). A faixa de 3 px da 21ª linha aparece em y 21–24.
- **Hold:** painel no alto à esquerda (área interna de cerca de 56×48 em x 160), com a Peça em blocos de 8 px.
- **Estatísticas:** abaixo do hold, alinhadas à direita em x ≈ 216, nesta ordem:
  - SCORE
  - LEVEL
  - LINES
  - TIME

  Cada rótulo é em fonte 3×5 e cada valor é em escala 2. O conteúdo varia por modo.
- **Texto de ação efêmero:** à esquerda, na parte de baixo (≈ y 270–310). Exemplos: "T-SPIN DOUBLE" e "B2B x2".
- **Próximas Peças:** à direita (x ≈ 424), com a **1ª em blocos de 16 px** e as outras 4 em blocos de 8 px, empilhadas.
- **Nome do modo:** sob as próximas Peças.

**Ajustes definidos sobre o protótipo:**
- **Cor do T:** roxo mais frio. Troca-se 1–2 cores da Endesga 32, como já previa a direção de arte.
- **Cor do J:** base em azul médio mais claro, com o azul escuro só na sombra, para ganhar contraste com o fundo.
- **Moldura de cristal:** blocos de **16 px na borda do Tabuleiro** ("parede de cristal") e de **8 px nos painéis** pequenos.
- **Ghost e faixa da 21ª linha:** aprovados como estão.

**Observação para a produção:** no modo daltônico, os símbolos do S, do Z e do L ficaram miúdos e precisam de refinamento.
