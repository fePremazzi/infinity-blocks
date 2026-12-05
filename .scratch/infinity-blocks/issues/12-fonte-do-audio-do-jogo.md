# Fonte e licença do áudio dentro do jogo

Type: grilling
Status: resolved
Blocked by: 03

## Question

De onde vêm a música e os SFX **embutidos no build** do Infinity Blocks, já que os planos padrão do Epidemic Sound não cobrem jogos ([Licença do Epidemic Sound para jogo distribuído](03-licenca-epidemic-sound.md))? As opções são:
- **(a)** negociar o Epidemic Sound Business Plus ou Enterprise, obtendo por escrito as respostas sobre arquivos extraíveis e sobre patches depois do cancelamento;
- **(b)** usar bibliotecas liberadas para jogos (Kenney CC0, Sonniss GDC) e deixar o Epidemic Sound só para trailers e devlogs;
- **(c)** compor ou gerar o próprio áudio (chiptune, sfxr);
- **(d)** uma combinação, por exemplo música de uma fonte e SFX de outra.

Inclui decidir o que o MCP `epidemic-sound` ainda faz no projeto: buscar referências de estilo, áudio para trailer, ou nada.

## Answer

Decidido com o humano em 2026-12-03.

- **Música no build:** **packs royalty-free de compra única** com licença perpétua que cite explicitamente **"jogos comerciais distribuídos"**. A reserva são bibliotecas livres (CC0, ou CC-BY com crédito, como OpenGameArt e Incompetech). Ficam descartados o Epidemic Sound Business Plus/Enterprise, a encomenda a um compositor e a composição própria.
- **SFX:**
  - A base é a **Kenney (CC0)**: interface, impacto e sons digitais.
  - Os sons-assinatura são **gerados no jsfxr ou ChipTone** e são 100% nossos: limpar linha, T-spin, combo com tom subindo e perfect clear. Eles são afinados no tom da música.
  - O **Sonniss GDC** fica de reserva para impactos e ambiência.
- **Epidemic Sound:** usado só em **trailer, devlogs e vídeos** (cobertos pelo plano padrão) e como **busca de referência de estilo** pelo MCP. **Nenhum arquivo do Epidemic Sound entra no build.**
- **Licenças:** o `CREDITS.md` no repositório tem uma linha por asset de terceiros (nome, autor, URL, licença e onde é usado). Nenhum asset entra no projeto sem a sua linha. Os créditos exigidos aparecem numa tela de créditos no jogo e na página do itch.io.
- **IA generativa:** **não** é usada para áudio. Geradores procedurais clássicos (jsfxr, ChipTone) são permitidos.
- **Formatos:** música em **OGG Vorbis**, com pontos de loop, e SFX em **WAV**. Os originais em alta qualidade ficam em `/audio-src`, fora de `res://`.

**Adendo do humano (2026-12-03):** por enquanto, **prioridade para as fontes gratuitas**: CC0 e CC-BY (OpenGameArt, alkakrab Free, HydroGene/Abstraction CC0, Kenney) e jsfxr. **Sem gastar dinheiro neste momento.** Packs pagos (Joel Steudler, Rodrigo Flores) ficam como upgrade futuro opcional. As regras de licença continuam valendo: cláusula para jogos comerciais, `CREDITS.md` e sem IA.

**Atualização (2026-12-04):** a afinação dos sons-assinatura passou a ser numa escala pentatônica fixa, sem acompanhar o tom de cada faixa. Ver [Direção sonora e seleção de músicas e SFX](11-direcao-sonora-e-selecao-de-audio.md).
