# Direção sonora e seleção de músicas e SFX

Type: grilling
Status: resolved
Blocked by: 02, 07, 12, 14

## Question

Qual é a direção sonora do Infinity Blocks e quais faixas e SFX entram? É preciso decidir:
- o estilo musical, coerente com a ambientação
- quantas faixas: menu, uma por modo, ou faixas que mudam por nível
- se a música reage ao perigo ou à velocidade
- a lista de eventos com SFX (a partir de [Referências de ambientação, telas e sonorização](02-referencias-de-ambientacao.md))

Para cada item, montar uma lista curta de 2 a 3 candidatos para o humano ouvir e escolher, usando a fonte definida em [Fonte e licença do áudio dentro do jogo](12-fonte-do-audio-do-jogo.md). **Só candidatos gratuitos** (CC0 e CC-BY), conforme o adendo do humano; os pagos entram, no máximo, como sugestão de upgrade futuro. Os candidatos estão em [Catálogo de packs de música royalty-free](14-catalogo-de-musica-royalty-free.md).

## Answer

Decidido com o humano em 2026-12-04. Só fontes gratuitas (CC0 e CC-BY), conforme o adendo de [Fonte e licença do áudio dentro do jogo](12-fonte-do-audio-do-jogo.md).

- **Estilo:** **synth espacial** sem vocal. As Regiões calmas são quase ambientes; a partir do Campo Fractal entram pulso e batida, que fica forte na Supernova e no Horizonte de Eventos. Sem chiptune puro.
- **Faixas:** **7 loops** (menu, as 5 Regiões e a Deriva). Sprint e Ultra usam as faixas das Regiões, que trocam por linhas ou tempo. A tela de resultados usa a faixa do menu.
- **Jingles** (2–5 s, sem loop): subida de nível, vitória ou fim de modo, game over e novo recorde.
- **Música reativa:**
  - **Troca de Região:** crossfade de ~1 s junto com o "salto".
  - **Perigo** (pilha a 4 linhas ou menos do topo visível): filtro passa-baixa entra aos poucos na música e toca um batimento grave em loop; ambos saem quando o Perigo acaba.
  - **Pausa:** a música continua, abafada pelo mesmo filtro.
  - Sem acelerar a faixa e sem notas disparadas por Comando.
- **Afinação:** os sons-assinatura usam uma **escala pentatônica fixa** (dó), sem afinar faixa por faixa. O combo sobe uma nota por passo; depois do 8º passo para de subir e só ganha brilho. Isso substitui o "afinados no tom da música" de [Fonte e licença do áudio dentro do jogo](12-fonte-do-audio-do-jogo.md).
- **Autor principal:** **oragus**, [Sci-fi Electronic Video Game Music](https://oragus.itch.io/sci-fi-electronic-video-game-music) (CC BY 4.0, INTRO + LOOP, WAV 48/24). Reserva: alkakrab Free Vol. 3 (só depois de salvar o PDF da licença e confirmar por e-mail). Lacunas completadas com CC0 do OpenGameArt e da Abstraction.
- **Seleção por slot.** A 1ª coluna é a **escolha provisória**; a decisão final é de ouvido, ao importar os assets, trocando só dentro desta lista:

| Slot | Escolha provisória | Alternativas |
|---|---|---|
| Menu | oragus *Infinite Space* | alkakrab Vol. 3 (semi-ambiente); Goose Ninja *Menu* |
| Berçário Estelar | oragus (faixa calma) | yd *Spacelife #14* (CC0); alkakrab Vol. 3 (ambiente) |
| Cinturão de Anéis | oragus *Deep Space Travel* | alkakrab Vol. 3; Tozan *Deep Space Array* (CC0) |
| Campo Fractal | yd *Galactic Temple* (CC0, LMMS) | oragus (arpejada); Abstraction Music Loop Bundle (CC0) |
| Supernova | Abstraction (synthwave, CC0) | oragus (intensa); HydroGene *8-bit Epic Space Shooter* (CC0) |
| Horizonte de Eventos | TinyWorlds *Space Graveyard* (CC0) | oragus (sombria); alkakrab Vol. 3 (sombria) |
| Deriva | yd *Another space background track* (CC0, LMMS) | wipics *Outer Space Loop*; Umplix *Floating in Space* (CC0) |

  Links e licenças em [`research/catalogo-de-musica-royalty-free.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/catalogo-de-musica-royalty-free/research/catalogo-de-musica-royalty-free.md), §4.

- **Eventos com SFX e fonte de cada um:**

| Grupo | Eventos | Fonte |
|---|---|---|
| Peça | mover, girar, travar, hard drop (sem som de soft drop na v1) | Kenney (*Interface Sounds*, *Digital Audio*, *Impact Sounds*) |
| Hold | usar o hold; erro quando indisponível | Kenney |
| Limpezas | 1/2/3/4 linhas (peso crescente); T-spin detectado; limpeza com T-spin; T-spin mini; combo (tom sobe); B2B (camada de brilho); perfect clear | jsfxr/ChipTone |
| Progresso | contagem 3-2-1-GO; subida de nível; "salto" de Região; dissolução de linhas do Infinito | jsfxr/ChipTone |
| Estado | batimento de Perigo | jsfxr/ChipTone |
| Jingles | vitória/fim de modo; game over; novo recorde; subida de nível | Kenney *Music Jingles* |
| Menu | mover, confirmar, voltar, erro | Kenney |
| Versus (futuro) | Lixo recebido: definido, sem som produzido na v1 | — |

- **Mixagem:** buses **Master**, **Música** e **SFX** (menu entra no SFX). O filtro passa-baixa fica no bus Música. Opções: volumes Geral, Música e SFX, e liga/desliga o som de mover. No máximo 2 vozes simultâneas do som de mover.
