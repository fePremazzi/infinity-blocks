# Ambientação e direção de arte

Type: grilling
Status: resolved
Blocked by: 02, 05

## Question

Qual é o tema e a direção de arte do Infinity Blocks? Isso inclui:
- o universo (espacial, cósmico, neon, outro)
- o tom (calmo, intenso, nostálgico)
- a paleta: quantas cores e se vamos partir de uma paleta existente, como as do Lospec
- o estilo dos blocos: tamanho do bloco em pixels a 640×360, com ou sem contorno, e o tipo de sombreado
- o comportamento do fundo: estático, animado, ou mudando com o nível
- como o modo daltônico aparece nos blocos (os padrões)
- a identidade do logo

A decisão parte das referências do ticket [Referências de ambientação, telas e sonorização](02-referencias-de-ambientacao.md).

## Answer

Decidido com o humano em 2026-12-03.

- **Universo:** **cosmos com toques fractais**. Espaço profundo, nebulosas e padrões geométricos que se repetem em escalas menores, com o símbolo ∞ como motivo.
- **Tom:** **contemplativo que vai ficando intenso**, acompanhando a velocidade. O Infinito fica sempre na faixa calma.
- **Regiões:** o cenário muda em marcos de progresso, com transição. Na Maratona são 5, uma a cada 3 níveis, do calmo ao intenso:
  1. **Berçário Estelar**: nebulosa azul e lilás.
  2. **Cinturão de Anéis**: gigante gasoso com anéis, âmbar.
  3. **Campo Fractal**: padrões recursivos, verde-água.
  4. **Supernova**: laranja e vermelho, pulsante.
  5. **Horizonte de Eventos**: buraco negro, preto e violeta.

  O modo Infinito tem uma Região exclusiva, **Deriva**: espaço calmo onde uma constelação ∞ se forma aos poucos. Sprint e Ultra trocam de Região por tempo ou por linhas. Os nomes ganham tradução em inglês, e nomes e cores ainda podem mudar depois do protótipo.
- **Transição entre Regiões:** um "salto" de cerca de 1 s, com as estrelas esticando em riscos e um fade em seguida. O jogo **não pausa**. Com flashes desligados, vira só um fade.
- **Paleta:** **Endesga 32** como paleta mestra, com cada Região usando um subconjunto no fundo. Dá para ajustar 2 ou 3 cores.
- **Bloco:** **16×16 px**, o que dá um Tabuleiro de 160×320. No hold e no preview o bloco é de 8 px.
  - Contorno escuro de 1 px.
  - 3 tons por cor: luz no canto superior esquerdo, sombra no inferior direito.
  - Brilho de 2–3 px, com aspecto de gema cósmica.
- **Cores das Peças:** fixas em todas as Regiões, seguindo a convenção do gênero com tons da Endesga 32: I ciano, O amarelo, T roxo, S verde, Z vermelho, J azul, L laranja.
- **Modo daltônico:** um **símbolo pixelado fixo** de 4–6 px no centro de cada bloco, um por Peça.
- **Ghost:** **contorno de 1 px na cor da Peça**, com o interior quase transparente.
- **Fundo:** **3 camadas de parallax** lento: estrelas, nebulosa ou fractal, e um elemento próximo.
  - Reage a eventos: pulso ao limpar linha, brilho ao subir de nível.
  - Fica escurecido atrás do Tabuleiro, que tem um painel semitransparente.
  - A opção "Fundo simples" desliga a animação.
- **Interface:** estilo **vitral/cristal**. As molduras de hold, preview e placar são feitas de blocos de cristal no mesmo estilo das Peças, em tom neutro escuro, sobre painéis escuros e lisos. O humano rejeitou explicitamente o estilo "HUD de nave espacial".
- **Logo:** "INFINITY BLOCKS" em pixel art, com o **∞ formado por blocos**, cerca de 200 px de largura e brilho estelar animado no título. O ∞ de blocos sozinho vira o ícone do .exe e do itch.io.
