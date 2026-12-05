# Mapa: Infinity Blocks

Labels: wayfinder:map
Status: concluído (2026-12-05)

## Destination

Um **documento de design e uma especificação técnica completos** do Infinity Blocks. Ficam definidos: regras, modos, controles, arquitetura pronta para online, direção de arte (com paleta e um sprite-protótipo no Aseprite), layout das telas e a fonte licenciada e a seleção de música e SFX. Com isso, a implementação começa sem nenhuma decisão pendente.

## Notes

- **Domínio:** jogo original do gênero *falling-block puzzle*, para PC Desktop. Nunca usar a marca, a música (Korobeiniki) ou o visual do Tetris. As mecânicas do gênero podem ser usadas livremente. Vocabulário em [GLOSSARY.md](../../GLOSSARY.md).
- **Stack:** Godot 4.4.1 **padrão, sem mono**, conforme decidido na Arquitetura do jogo (o mono em `C:/src/Godot/Godot_v4.4.1-stable_mono_win64` é provisório), com **GDScript**. O MCP `godot` está configurado em `C:\src\Godot\.mcp.json`.
- **Ferramentas:** a arte é feita no **Aseprite** (MCP `aseprite`; skills `pixel-plugin:*`). O áudio do build vem, por enquanto, só de fontes gratuitas (CC0/CC-BY), Kenney CC0 e jsfxr/ChipTone, conforme [Fonte e licença do áudio dentro do jogo](issues/12-fonte-do-audio-do-jogo.md). O **Epidemic Sound** (MCP `epidemic-sound`) fica só para trailers e devlogs e como busca de referência de estilo.
- **Skills por tipo de ticket:** grilling usa `mattpocock-skills:grilling` e `mattpocock-skills:domain-modeling`. Prototype usa `mattpocock-skills:prototype` e, para arte, `pixel-plugin:pixel-art-professional`. Research usa `mattpocock-skills:research`.
- **Tracker:** markdown local em `.scratch/infinity-blocks/`, com commit no repositório https://github.com/fePremazzi/infinity-blocks. Os branches de pesquisa `research/<nome>` são descartáveis e não são mergeados.
- **Premissas fixadas no charting (2026-11-29):**
  - Regras no **padrão moderno**: hold, ghost, preview, 7-bag, rotação com kicks, lock delay, hard/soft drop, T-spin, combos.
  - Modos da v1: **Maratona, Sprint (40 linhas), Ultra (2 min) e Infinito**.
  - O mouse navega os menus e os botões de UI. O gameplay é no teclado ou no controle de Xbox.
  - Remapeamento completo de teclado e controle. Os ícones de botão trocam conforme o último dispositivo usado. DAS/ARR são configuráveis.
  - Resolução interna de **640×360**, com escala inteira.
  - Meta de **60 fps** (mínimo de 30). A Simulação roda num passo fixo de **60 ticks/s**.
  - **Arquitetura pronta para online:** Simulação determinística e separada da Apresentação. A entrada chega como Comandos e a sequência de peças vem de uma Seed. A Simulação já nasce com uma fila de Lixo, pensando no versus 1v1.
  - Persistência local: recordes por modo (top 10), configurações e estatísticas.
  - Idiomas: PT-BR e inglês, com a estrutura de tradução do Godot.
  - Distribuição: executável **Windows** e página no **itch.io**.
  - Acessibilidade: modo daltônico (padrões nas Peças), tremor de tela e flashes desligáveis, volumes separados.

## Decisions so far

<!-- uma linha por ticket fechado -->

- [Regras e mecânicas do gênero no padrão moderno](issues/01-regras-do-genero.md): Tabuleiro 10×40, kicks completos, 7-bag, lock delay de 0,5 s com 15 resets, curva de gravidade, pontuação e tabela de Lixo; 3 pontos não confirmados
- [Referências de ambientação, telas e sonorização](issues/02-referencias-de-ambientacao.md): tema muda por marcos de progresso; Tabuleiro centralizado de 160×320 com células de 16 px; 17 eventos de SFX; temas candidatos cosmos ou fractal
- [Exportação Windows e publicação no itch.io com Godot 4.4.1](issues/06-distribuicao-itch-io.md): trocar para o editor e templates padrão; PCK separado; rcedit para o ícone; lançar sem assinatura; butler + GitHub Actions
- [Arquitetura determinística no Godot 4.4 pronta para versus online](issues/04-arquitetura-deterministica-godot.md): Simulação `RefCounted` com `step(comandos)` por tick; estado só em int; PRNG próprio; replay por Seed + Comandos; versus com Tabuleiros independentes trocando Lixo
- [Licença do Epidemic Sound para jogo distribuído e capacidades do MCP](issues/03-licenca-epidemic-sound.md): planos padrão **não** cobrem áudio em jogos; só Business Plus ou Enterprise negociados. O MCP busca, edita loops e baixa MP3 ou WAV
- [Verificar Aseprite e o MCP de pixel art](issues/05-verificar-aseprite-mcp.md): Aseprite 1.3.18.6 (Steam) funciona pelo MCP `aseprite`; usar caminhos com `/` no `save_as`
- [Ambientação e direção de arte](issues/07-ambientacao-e-direcao-de-arte.md): cosmos com toques fractais; 5 Regiões + Deriva; Endesga 32; bloco gema de 16 px com cores fixas por Peça; interface em vitral/cristal; logo com ∞ de blocos
- [Regras finais e parâmetros dos modos](issues/08-regras-finais-e-modos.md): padrão do gênero sem variações; lock delay 30 ticks/15 resets; sem 180° na v1; ARE 6 e atraso de limpeza 20 ticks; Maratona 15 níveis, Sprint 40L, Ultra 2:00, Infinito sem game over; Lixo padrão + combo PPT2
- [Arquitetura do jogo: Simulação, Apresentação e Comandos](issues/09-arquitetura-do-jogo.md): Simulação `RefCounted` com `step(held_mask)` e eventos via Driver; DAS/ARR na Simulação; xoshiro128** com fluxos separados; 5 autoloads; gdUnit4; Godot padrão sem mono; ADR 0001
- [Layout da tela de jogo em pixel art](issues/10-layout-da-tela-de-jogo.md): variante A (Tabuleiro centrado, hold e números à esquerda, próximas à direita com a 1ª em 16 px); T mais roxo, J mais claro; moldura de 16 px no Tabuleiro
- [Fonte e licença do áudio dentro do jogo](issues/12-fonte-do-audio-do-jogo.md): **por enquanto só fontes gratuitas** (CC0/CC-BY), com packs pagos como upgrade futuro; SFX Kenney CC0 + jsfxr; Epidemic só para vídeos e referência; sem IA; `CREDITS.md` obrigatório
- [Catálogo de packs de música royalty-free licenciados para jogos](issues/14-catalogo-de-musica-royalty-free.md): Joel Steudler (licença perpétua, sem crédito) e Rodrigo Flores (CC BY, stems e versões sem bateria) no topo; rota gratuita com alkakrab e OpenGameArt CC0; SFX Kenney
- [Direção sonora e seleção de músicas e SFX](issues/11-direcao-sonora-e-selecao-de-audio.md): synth espacial; 7 loops + 4 jingles; crossfade por Região, filtro + batimento no Perigo; pentatônica fixa; oragus (CC BY) como autor principal + CC0, seleção provisória por slot; Kenney + jsfxr; buses Master/Música/SFX
- [Controles padrão de teclado, mouse e controle de Xbox](issues/13-controles-padrao.md): pausar/reiniciar viram ações de interface, não Comandos; teclado ←→↓, Espaço, X/↑, Z/Ctrl, C/Shift; Xbox direcional + A/X horário, B/Y anti-horário, LB/RB hold; vibração em eventos fortes; 2 binds por Comando com troca em conflito
- [Juice e feedback visual](issues/15-juice-e-feedback-visual.md): sem hit-stop; limpeza em estilhaços de cristal em 20 ticks; partículas pixel-perfect só no Tabuleiro; tremor em px inteiros por evento; "Quadra" para 4 linhas; texto de ação de 1,5 s; Perigo com moldura pulsando em vermelho; flashes desligados viram mudanças de 1 tom
- [Fluxo de telas e menus](issues/16-fluxo-de-telas-e-menus.md): splash → título/menu → modo → Partida → pausa/resultados; contagem 3-2-1-GO; pausa oculta o Tabuleiro; Opções em 5 abas; recordes top 10 sem nome + Estatísticas; primeiro boot com idioma e aviso de fotossensibilidade
- [Formato dos dados salvos](issues/17-formato-dos-dados-salvos.md): `%APPDATA%\Infinity Blocks`; `settings.cfg` + `records.json` + `replays/*.ibr` binário com delta de Comandos e `state_hash`; desempates por modo; `schema_version` com migração; regras antigas congeladas; escrita atômica com `.bak`; sem antifraude
- [Fonte pixel e tipografia](issues/18-fonte-pixel-e-tipografia.md): fonte própria Micro (3×7, maiúsculas com acento) para o HUD + monogram (CC0) para menus, reserva Pixel Operator; só escalas inteiras; ∞ e ícones de botão como sprites; teste de acentos na importação; HUD traduzido (DUPLA/TRIPLA/QUADRA), jargão T-SPIN/B2B/COMBO/PERFECT CLEAR igual nos dois idiomas
- [Pipeline de assets](issues/19-pipeline-de-assets.md): `.gdignore` em `/art`, `/audio-src`, `/tools`; export Lua do Aseprite commitado com manifesto SHA-256 checado no CI; JSON → SpriteFrames por script headless; Nearest + escala inteira; ffmpeg para OGG −16 LUFS e WAV; testes de `CREDITS.md` (pastas `thirdparty/`) e de acentos; LFS só para áudio-fonte
- [Pipeline de build e publicação](issues/20-pipeline-de-build-e-publicacao.md): preset x86_64 com PCK separado e rcedit; Godot do CI com SHA-256 fixado; `ci.yml` em ubuntu + windows, `release.yml` por tag com butler; SemVer + `rules_version` inteiro; canais `windows` e `windows-beta`; "$0 ou doe"; página sem a palavra "Tetris"; código MIT, assets próprios com direitos reservados
- [Montagem do GDD e da especificação técnica](issues/21-montagem-do-gdd-e-especificacao.md): destino alcançado em [`docs/gdd.md`](../../docs/gdd.md); pilares aprovados; 3 inconsistências resolvidas nos tickets; ordem de implementação em 9 fatias

## Not yet specified

_Nada. Mapa concluído em 2026-12-05: o destino é [`docs/gdd.md`](../../docs/gdd.md) e a próxima etapa é a implementação._

## Out of scope

- Implementação completa do jogo. Começa depois de este mapa chegar ao destino.
- Camada de rede, servidor, lobby, matchmaking e ranking online. A arquitetura só fica preparada para isso.
- Formatos multiplayer além do versus 1v1 (battle royale, cooperativo).
- Tela de visualização de Replay. Os Replays de recorde são gravados, mas assistir a eles fica para depois da v1 (decidido em [Arquitetura do jogo](issues/09-arquitetura-do-jogo.md)).
- Steam e Steamworks (conquistas, nuvem), além de outras plataformas que não sejam Windows desktop.
