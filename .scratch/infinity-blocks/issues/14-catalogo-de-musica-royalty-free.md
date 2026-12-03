# Catálogo de packs de música royalty-free licenciados para jogos

Type: research
Status: resolved
Blocked by: 12
Research branch: `research/catalogo-de-musica-royalty-free` (arquivo `research/catalogo-de-musica-royalty-free.md`)

## Question

Quais packs de música (e de SFX complementares) de **compra única ou gratuitos** têm licença que cobre explicitamente o uso em **jogos comerciais distribuídos** (executável Windows vendido ou gratuito no itch.io), e combinam com a direção do Infinity Blocks?

A direção, definida em [Ambientação e direção de arte](07-ambientacao-e-direcao-de-arte.md), é cosmos com toques fractais, tom contemplativo que vai ficando intenso, e synth ambiente, chiptune ou synthwave sem vocal em loop longo.

São necessárias, no mínimo, faixas para:
- o menu;
- as 5 Regiões da Maratona, do calmo ao intenso;
- a Região Deriva, do modo Infinito.

Para cada candidato, levantar:
- nome, autor e URL;
- preço;
- trecho da licença sobre jogos, crédito e redistribuição;
- se as faixas já vêm em loop ou com stems;
- formatos e número de faixas;
- quão bem combina com cada Região.

A fonte decidida está em [Fonte e licença do áudio dentro do jogo](12-fonte-do-audio-do-jogo.md). Excluir áudio gerado por IA.

## Answer

Os achados estão em [`research/catalogo-de-musica-royalty-free.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/catalogo-de-musica-royalty-free/research/catalogo-de-musica-royalty-free.md), no branch `research/catalogo-de-musica-royalty-free`. São 19 candidatos com cláusulas de licença citadas, nenhum feito por IA, e uma lista curta de 2–3 candidatos para cada um dos 7 slots.

- **Joel Steudler (itch.io)**
  - Futuristic Atmospheres Vol. 1/2 (US$12,99 cada) serve para as Regiões calmas e para a Deriva. Retro Future (US$14,99, synthwave) serve para o menu, o Campo Fractal e a Supernova.
  - É a licença mais limpa encontrada: "non-exclusive, perpetual license … commercial media productions", "No attribution is required". A única restrição é não revender o áudio avulso.
  - Contras: só vem em .ogg/.m4a, e não está claro se todas as faixas fazem loop perfeito.
- **Rodrigo Flores, "Sci-Fi Space: Synth Exploration OST"**
  - US$59, licença CC BY 4.0, com garantia "100% No-AI".
  - 15 faixas, cada uma em versão completa e versão sem bateria, com loops sincronizados entre as duas e 6 stems em WAV. Isso permite passar do calmo ao intenso dentro de uma Região.
  - Exige crédito.
- **Rota gratuita**
  - alkakrab Free 30 Sci-fi Space Vol. 3, com versões em loop.
  - alkakrab Sci-Fi Space 30 (6,99 €) para o Horizonte de Eventos.
  - OpenGameArt CC0: "Another space background track" de yd (vem com o projeto LMMS) para a Deriva, além de wipics e TinyWorlds.
  - HydroGene e Abstraction Music Loop Bundle (CC0) para uma Supernova chiptune.
- **SFX:** Kenney CC0 confirmado, com os packs Sci-fi Sounds, Digital Audio, Interface Sounds e Music Jingles.
- **Ressalvas:**
  - Nos packs de alkakrab, kōmuri e Abstraction, a licença existe só como texto de página. É preciso salvar um PDF da página e o license.txt e, se possível, pedir confirmação por e-mail.
  - O Ovani Sound não diz "perpétua", e a página do produto não pôde ser lida.
  - Os packs CC BY 4.0 (Rodrigo Flores, oragus, Kevin MacLeod) exigem crédito no jogo e na página do itch.io.
  - O Eric Matyas (Soundimage) exige crédito dentro do jogo, ou US$30 por faixa para dispensá-lo.
  - Nenhuma licença exige criptografar o `.pck`.
- **Excluídos:**
  - Loop Box Island: proíbe monetizar.
  - David KBD: o próprio autor diz não ter certeza de que CC BY serve para ele.
  - "Drifting away": os loops têm só 5–16 s.
  - starshipinfinity: não tem licença formal.
