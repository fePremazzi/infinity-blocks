# Licença do Epidemic Sound para jogo distribuído e capacidades do MCP

Ticket: `.scratch/infinity-blocks/issues/03-licenca-epidemic-sound.md`
Pesquisado em: 2026-11-29 (textos legais lidos diretamente em epidemicsound.com nesta data)

> Aviso: isto é leitura técnica dos termos publicados, não aconselhamento jurídico. Em caso de dúvida, confirme por escrito com a Epidemic Sound (hello@epidemicsound.com ou o time de vendas).

## Veredito

**Nas assinaturas de autoatendimento que um dev indie consegue assinar sozinho (Creator, Pro, Pro Plus, Business), não é permitido embutir música ou SFX do Epidemic Sound num jogo distribuído.** Esses contratos licenciam a sincronização só em *"video and podcast productions"*. Além disso, todos proíbem explicitamente disponibilizar as faixas "on a standalone basis" e em "other applications". Um `.exe` do Godot com `.ogg`/`.wav` dentro de um `.pck` facilmente extraível se encaixa nas duas proibições.

O uso em jogo só aparece como coberto em planos **negociados**:

- **Business Plus** (a partir de US$ 100/mês, cobrança anual; empresas com faturamento de até US$ 25M). O marketing diz que ele cobre "apps, games, and OTT", com limite de "up to 3 mobile apps and 3 games". **O contrato do Business Plus não está publicado** na página de termos legais, então o escopo real (inclusive o que acontece depois do cancelamento) só fica claro no contrato assinado.
- **Enterprise**: contrato sob medida, prazo mínimo de 12 meses.
- **Partner API, planos Scale ou Enterprise**: a página de game development diz que a música entregue pela API está liberada para lançamento comercial de jogos só nesses planos pagos. O tier Free é só para protótipo, com limite de 50 downloads e sem licença comercial.

**Recomendação para o Infinity Blocks** (indie, itch.io, gratuito ou pago): **não usar Epidemic Sound no build do jogo** com uma assinatura comum. Uma assinatura Creator/Pro continua útil para **trailers, devlogs e vídeos de divulgação** (isso são "video productions"). Para o áudio do jogo, use uma das alternativas da seção final, ou negocie Business Plus/Enterprise e peça por escrito cláusulas sobre jogo distribuído, arquivos extraíveis e cobertura perpétua.

## 1. O que os contratos publicados dizem

Índice oficial dos documentos: https://www.epidemicsound.com/policy/v2/legal/. A página lista: General Terms of Use; Creator, Pro, Pro Plus e Business Plan Subscription Music License; Acceptable Use Policy; Labs Feature Terms; MCP Terms of Service. **Não há contrato público de Business Plus, Enterprise ou API.**

### 1.1 Escopo: só vídeo e podcast

Creator Subscription Music License (última atualização: 29 abr. 2025), https://www.epidemicsound.com/policy/creator-subscription/:

> "Epidemic Sound hereby grants to you during the Subscription Period (as defined below) the right to access the Site and to make copies of the Licensed Works in order to synchronize them, in whole or in part, in video and podcast productions produced by yourself (your “Productions”)."

Pro Plus Subscription Music License (última atualização: 18 ago. 2026), https://www.epidemicsound.com/policy/pro-plus-subscription/, e Business Subscription Music License (última atualização: 13 abr. 2026), https://www.epidemicsound.com/policy/business-subscription/. As duas usam a mesma redação:

> "…in order to synchronize them, in whole or in part, in video and podcast productions produced by or on behalf of yourself (your “Productions”)."

Quando os contratos falam em "apps" ("publish your Productions … in apps, and anywhere else online"), estão se referindo a **publicar o vídeo/podcast** dentro de um app. Isso não licencia a faixa como asset de software.

Não li o contrato do Pro (https://www.epidemicsound.com/policy/pro-subscription/) por inteiro. A página de marketing dele não menciona jogos nem apps e o descreve como plano para "commercial productions (excluding cinema, TV shows, and TV ads)" (https://www.epidemicsound.com/our-plans/commercial-subscription). Pelo padrão dos outros três contratos, é muito provável que o escopo seja o mesmo.

### 1.2 Proibição de uso standalone, inclusive em "applications"

Esta cláusula aparece nos contratos Creator, Pro Plus e Business:

> "You may not make available, use or in any other way exploit the Licensed Works for the purpose of making the Licensed Works (in whole or in part) available on a standalone basis, hence without being synchronized with a Production…"

Os exemplos proibidos incluem:

> "in any way that is intended to allow third parties to download, reproduce, stream, and/or otherwise access or use the Licensed Works, in whole or in part, on a standalone basis, including without limitation in any digital templates or other applications enabling end users to synchronize or otherwise combine the Licensed Works with other content…"

> "in any way to repackage the Licensed Works or upload or use them, in whole or in part, in any third party AI tool, as audio samples, music or sound libraries, sound effects, music beds…"

O Terms of Use geral (última atualização: 4 nov. 2026, https://www.epidemicsound.com/policy/general-terms-and-conditions/) repete a proibição de reempacotar as faixas "as for example audio samples, sound libraries, sound effects, music beds". Também diz que qualquer uso das gravações depende de uma licença separada:

> "Please note that any use of the Sound Recordings is subject to a separate License. This means that you will be permitted to use the Sound Recordings only if and once you have agreed to a separate License with us."

Como isso se aplica a um jogo: o build distribuído entrega os arquivos de áudio ao usuário final, e esses arquivos podem ser extraídos do `.pck` com ferramentas públicas. Na prática, isso é disponibilizar a faixa a terceiros fora de uma "Production" de vídeo. Isso conflita com a cláusula mesmo que o jogo tenha cenas e interação.

### 1.3 Edição: corte, loop e fade são permitidos

Mesma cláusula nos três contratos:

> "No edits. You may cut, loop and fade in/out the Licensed Works, and you may use individual stems if and as made available to you, but you may not otherwise edit, alter, or change the Licensed Works…"

Loops e stems são permitidos dentro do escopo da licença. O problema é o escopo, não a edição.

### 1.4 Vigência depois de cancelar

Business, e Pro Plus com o mesmo texto:

> "You can use the Licensed Works to create new Productions during the Subscription Period (as defined below), and whatever Production you have completed during your subscription will remain licensed for you to use forever."

> "…after expiration or termination of the Subscription Period you may not use the Licensed Work(s) to create any new Productions, including without limitation that you may not use the Licensed Work(s) to create any new versions of Productions, even if you have downloaded such Licensed Work(s) during the Subscription Period."

No Creator, a perpetuidade só vale para Productions **publicadas** nos canais pessoais durante a assinatura:

> "…provided that you have completed, uploaded, and published such Production(s) on at least one of your Online Personal Channels during the Subscription Period"

Consequência para um jogo, mesmo num plano que cubra jogos: **cada patch ou novo build lançado depois do fim da assinatura seria uma "new version"** de uma Production, o que é vedado. Ou seja, manter o jogo atualizado com o áudio exigiria manter a assinatura ativa. Isso precisa ser esclarecido no contrato do Business Plus ou Enterprise.

O Terms of Use acrescenta duas coisas. Faixas removidas do catálogo não podem ser usadas em novas produções, "even if you have downloaded them previously". E, na rescisão por violação, "you shall destroy or remove from any storage, any and all copies of the Content".

### 1.5 Créditos

Mesma redação nos três contratos (o Creator usa "You shall ensure that credit is appropriately accorded…"):

> "Credit shall - to the extent reasonably possible, in relation to uses where it is standard practice to do so or if credits are provided for other music or content providers - be accorded in a form substantially similar in form and substance to the following: “Artist’s Name / Title of Licensed Work / courtesy of Epidemic Sound”. The above credit will, if possible, be displayed as a hyperlink to www.epidemicsound.com."

Num jogo com tela de créditos, isso seria esperado.

### 1.6 Elegibilidade (Business)

O Business exclui empresas com faturamento acima de US$ 10M e freelancers, agências e publishers acima de US$ 5M, e cobre até 2 usuários (https://www.epidemicsound.com/policy/business-subscription/). O Infinity Blocks fica bem abaixo desses limites, mas o Business não cobre jogos de qualquer forma.

## 2. Páginas de marketing e FAQ sobre jogos

- FAQ da página de SFX (https://www.epidemicsound.com/sound-effects/): *"Yes, on the Business Plus and Enterprise plans, which cover up to 3 mobile apps and 3 games."* e *"The Creator, Pro, and Pro Plus plans do not cover use inside a game or app."*
- Comparativo de planos (https://www.epidemicsound.com/blog/which-plan-is-right-for-you/): a linha "Apps & games" aparece como ✗ para Creator, Pro e Business e ✓ para Business Plus e Enterprise. O Business Plus é descrito como plano "with a business revenue up to $25 million". O Enterprise é para faturamento acima de US$ 25M.
- Página do Business Plan (https://www.epidemicsound.com/our-plans/business-plan/): o Business Plus traz *"Clearance for apps, games, and OTT"* e custa *"From $100 per month, billed annually."*
- Game development (https://www.epidemicsound.com/game-development/): *"Is music delivered through the API cleared for commercial game releases?"* A resposta é *"Yes, on a paid Scale or Enterprise plan."* e *"The Free tier is for prototyping only, capped at 50 downloads with no commercial license."*
- Pricing (https://www.epidemicsound.com/pricing/): *"Enterprise agreements have a minimum term of 12 months."*

Há uma divergência: a página antiga `business-subscription` ainda mostra o perk "Publish soundtracked content across games and apps" para o plano Business. O contrato atual do Business (13 abr. 2026) e o comparativo novo **não** cobrem jogos. Prevalece o contrato.

## 3. MCP `epidemic-sound`: o que ele oferece

Termos do MCP (https://www.epidemicsound.com/policy/epidemic-sound-mcp-server-software-license-agreement/, última atualização: 30 set. 2025):

> "THIS AGREEMENT DOES NOT GRANT, CONVEY, OR IMPLY ANY LICENSE, RIGHT, TITLE, OR INTEREST IN OR TO THE CONTENT."

Também proíbe contornar rate limits ("If you want higher rate limits or a license to use any Content, please contact us at mcp@epidemicsound.com"). Ou seja, **baixar pelo MCP não muda a licença**: vale a da sua assinatura.

Ferramentas expostas (schemas lidos via ToolSearch):

| Ferramenta | O que faz | Parâmetros relevantes |
|---|---|---|
| `SearchRecordings` | Busca músicas | `query.term` / `query.topic` / `query.externalID` (Spotify); filtros `bpm {min,max}`, `duration {min,max}` (ms), `moodSlugs`, `taxonomySlugs` (gênero, década, país), `featuredInstrumentSlugs`, `musicalKeys` (ex.: `c-minor`), `tagSlugs`, `artistSlugs`, `vocals` (bool), cada um com `matchType` ALL/ANY/NOT_ANY; ordenação por RELEVANCE/POPULARITY/DATE/DURATION/TITLE/BPM; paginação `first`/`after` |
| `SearchSoundEffects` | Busca SFX | `query.term`; filtros `duration`, `tagSlugs`, `soundEffectIDs`; mesma ordenação (sem BPM) |
| `SearchSimilarToRecording` / `SearchSimilarToSoundEffect` | "Mais parecidos com" | `id` |
| `SearchExternalReferences` | Acha IDs do Spotify para usar como referência | `term` |
| `DownloadRecording` | URL assinada da faixa | `fileType` MP3 ou WAV; `stemType` FULL, BASS, DRUMS ou INSTRUMENTS; `bundle` |
| `DownloadSoundEffect` | URL assinada do SFX | `fileType` MP3 ou WAV |
| `EditRecording` + `PollEditRecordingJob` + `DownloadRecordingEdit` | Gera versões editadas da faixa de forma assíncrona | `targetDurationMs` (máx. 300000 ms = 5 min), `forceDuration`, **`loopable`** ("seamless when repeated"), `preferenceRegions` (PREFER/AVOID), `requiredRegionsAtOffsets`, `skipStems`, `maxResults`, `downloadAudioFormat` MP3/WAV |
| `GenerateVoiceover`, `ListVoices`, `ListUserGeneratedVoices`, `GetVoiceover`, `PollVoiceoverGenerationStatus`, `DownloadVoiceover` | Text-to-speech | `voiceId`, `text`, `languageCode`, `speed` (-1 a 1) |

Observações dos testes (só buscas, nada foi baixado):

- `SearchRecordings` com o termo "chiptune puzzle" retornou `meta.total: 500` resultados. Exemplo: "Caribbean Arcade", 148 BPM, tags "bit music", "1980s", "no vocals". Cada resultado traz `bpm`, duração, `lqmp3Url` (preview de baixa qualidade), `waveformUrl`, `credits` (compositor/artista) e a lista de `stems` disponíveis (DRUMS, BASS, MELODY, INSTRUMENTS). A busca mostra MELODY, mas o download só aceita FULL, BASS, DRUMS ou INSTRUMENTS.
- `SearchSoundEffects` com o termo "block drop" retornou 5847 resultados, quase todos de impacto realista (tijolo, concreto). Para SFX "gamey" de puzzle, buscas como "arcade", "ui click" ou "8-bit" devem render mais.
- Formatos: só **MP3 ou WAV** (não há OGG; o Godot importa os dois). A qualidade exata (bitrate, sample rate) não é informada no schema.
- **Loops perfeitos**: dá para gerar com `EditRecording` usando `loopable: true` e uma duração-alvo. A licença também permite "cut, loop and fade".
- **Limites de download**: o schema não informa uma cota. Os downloads podem falhar com `RETRY_LATER`/`retryAfterSeconds` (rate limit). O Terms of Use exige "active Paid License" para baixar e permite bloquear "unusual download behaviors". Na Partner API, o tier Free tem limite de 50 downloads.

## 4. Alternativas licenciáveis para áudio dentro do jogo

| Fonte | Licença | Uso comercial em jogo | Atribuição | Fonte |
|---|---|---|---|---|
| Kenney (inclui packs de áudio/UI) | CC0 | Sim: "You're free to use them, even in commercial projects." | Não exigida | https://kenney.nl/support |
| Sonniss GDC Game Audio Bundle (SFX) | Licença própria royalty-free | Sim: "Everything is royalty-free and commercially usable", para "games, film, TV, interactive projects" | "No attribution is required." | https://gdc.sonniss.com/ (licença completa: sonniss.com/gdc-bundle-license/; proíbe treino de IA) |
| Epidemic Sound Business Plus / Enterprise / API Scale | Contrato negociado | Sim, segundo o marketing (até 3 jogos no Business Plus) | Provável | Ver a seção 2; exige contrato |
| Música encomendada ou composta pelo próprio time (ex.: chiptune em FamiTracker/Furnace, ou sfxr/jsfxr para SFX) | Própria | Sim | Não | Sem dependência de terceiros |

Outras opções comuns, que não verifiquei nesta pesquisa: packs de áudio pagos no itch.io e na Unity/Godot Asset Store (licença por pack), OpenGameArt (licença por arquivo: CC0, CC-BY ou GPL) e Incompetech, de Kevin MacLeod (CC BY, exige crédito). Confira a licença de cada asset antes de usar.

## Fontes

- Índice legal: https://www.epidemicsound.com/policy/v2/legal/
- Terms of Use (4 nov. 2026): https://www.epidemicsound.com/policy/general-terms-and-conditions/
- Creator License (29 abr. 2025): https://www.epidemicsound.com/policy/creator-subscription/
- Pro Plus License (18 ago. 2026): https://www.epidemicsound.com/policy/pro-plus-subscription/
- Business License (13 abr. 2026): https://www.epidemicsound.com/policy/business-subscription/
- MCP Terms (30 set. 2025): https://www.epidemicsound.com/policy/epidemic-sound-mcp-server-software-license-agreement/
- FAQ de SFX: https://www.epidemicsound.com/sound-effects/
- Comparativo de planos: https://www.epidemicsound.com/blog/which-plan-is-right-for-you/
- Business Plan / Business Plus: https://www.epidemicsound.com/our-plans/business-plan/
- Game development / API: https://www.epidemicsound.com/game-development/
- Pricing: https://www.epidemicsound.com/pricing/
- Kenney: https://kenney.nl/support
- Sonniss GDC: https://gdc.sonniss.com/
