# Infinity Blocks: GDD e especificação técnica

> **Status:** aprovado (2026-12-05). Mudanças futuras entram nos tickets de origem e são refletidas aqui.
>
> **Como ler:** este documento é a porta de entrada. Cada seção resume a decisão e aponta para o ticket que a guarda. **O ticket é a fonte da verdade.** Os valores completos (tabelas de kick, pontuação, gravidade e Lixo) estão nos tickets e nas pesquisas linkadas.
>
> **Vocabulário:** [GLOSSARY.md](../GLOSSARY.md). **Mapa de decisões:** [.scratch/infinity-blocks/map.md](../.scratch/infinity-blocks/map.md).

## 1. Visão

O **Infinity Blocks** é um jogo original de quebra-cabeça do gênero *falling-block*, em pixel art, para PC Windows. Ele tem quatro modos solo offline e uma arquitetura pronta para um versus 1v1 online no futuro.

O tema é o cosmos com toques fractais. O tom é contemplativo e fica intenso conforme a velocidade sobe.

O jogo não usa marca, música (Korobeiniki) nem visual do Tetris. As mecânicas do gênero são usadas livremente.

**Pilares:**
1. **Legibilidade acima de tudo.** As Peças têm cores fixas e contraste alto, e o fundo nunca compete com o Tabuleiro.
2. **Justo e determinístico.** As regras seguem o padrão do gênero, sem variações. A mesma Seed com os mesmos Comandos produz a mesma Partida.
3. **Calma que vira intensidade.** As Regiões, a música e o juice acompanham a velocidade. O Infinito é o refúgio calmo.

**Plataforma e metas:**
- Windows x86_64.
- Resolução interna de 640×360 com escala inteira.
- 60 fps, com mínimo de 30.
- Simulação a 60 ticks/s.
- Teclado e mouse, e controle de Xbox.
- PT-BR e inglês.

## 2. Regras e modos

Fonte: [Regras finais e parâmetros dos modos](../.scratch/infinity-blocks/issues/08-regras-finais-e-modos.md). Os dados de base estão em [Regras e mecânicas do gênero](../.scratch/infinity-blocks/issues/01-regras-do-genero.md).

- **Tabuleiro e Peças:** Tabuleiro 10×40 com 20 linhas visíveis. Spawn nas linhas 21–22. 7-bag. Hold de 1 slot. 5 Peças no preview (ajustável de 1 a 6).
- **Rotação:** SRS, só no sentido horário e anti-horário. O Comando de 180° fica reservado, sem uso na v1.
- **Lock delay:** 30 ticks, com 15 resets. Os resets recarregam quando a Peça atinge uma linha nova mais baixa.
- **Tempos:** ARE 6, atraso de limpeza 20. DAS 10 (ajustável de 4 a 20) e ARR 2 (ajustável de 0 a 5).
- **Gravidade:** gravidade padrão por nível, com teto de 20G e calculada só com inteiros. Um nível a cada 10 linhas.
- **Pontuação:** padrão do gênero, incluindo T-spin pela regra dos 3 cantos, B2B 1,5×, combo e perfect clear.
- **Top-out:** block out, lock out e garbage out.

**Modos:**

| Modo | Regra | Fim | Recorde | Região |
|---|---|---|---|---|
| Maratona | nível inicial de 1 a 15 | vitória ao completar o nível 15, ou top-out | pontos | troca a cada 3 níveis |
| Sprint | 40 linhas na gravidade do nível 1 | 40 linhas, ou top-out | tempo em ms | troca a cada 8 linhas |
| Ultra | 2:00 no nível 1 | fim do tempo, ou top-out | pontos | troca a cada 24 s |
| Infinito | velocidade fixa de 1 a 15; quando o Tabuleiro enche, as linhas se dissolvem | quando o jogador sai | sem recorde | sempre Deriva |

**Lixo:** a tabela padrão mais o combo do PPT2. Há cancelamento, 1 buraco por linha e um fluxo de PRNG separado. Já existe na Simulação, mas só será usado pelo versus futuro.

## 3. Controles

Fonte: [Controles padrão de teclado, mouse e controle de Xbox](../.scratch/infinity-blocks/issues/13-controles-padrao.md).

- **Comandos da Simulação:** mover para a esquerda e para a direita, soft drop, hard drop, girar no sentido horário e anti-horário, hold, e o de 180° (reservado).
- **Ações de interface:** pausar, reiniciar e navegar nos menus. Elas não chegam à Simulação nem entram no Replay.
- **Teclado:** ←/→, ↓, Espaço, X ou ↑, Z ou Ctrl, C ou Shift. Esc ou F1 pausa. Segurar R reinicia.
- **Controle de Xbox:**
  - O direcional move e faz soft drop. O direcional ↑ faz hard drop, e só ele: o analógico nunca faz hard drop.
  - A ou X giram no sentido horário; B ou Y giram no sentido anti-horário. LB ou RB fazem hold.
  - Menu pausa. Segurar View reinicia.
  - O analógico tem zona morta de 0,5 e não tem diagonais.
- **Vibração:** só em eventos fortes. A intensidade vai de 0 a 100%.
- **Remapeamento:** até 2 binds por Comando em cada dispositivo. Um bind que já está em uso troca de lugar. Esc e Menu são fixos. Teclado e controle funcionam ao mesmo tempo.
- **Mouse:** só nos menus. Perder o foco da janela pausa o jogo.

## 4. Telas e fluxo

Fonte: [Fluxo de telas e menus](../.scratch/infinity-blocks/issues/16-fluxo-de-telas-e-menus.md).

```
Primeiro boot (idioma + aviso de fotossensibilidade) → Splash → Título/Menu
Menu → Seleção de modo → Partida (3-2-1-GO) ⇄ Pausa → Resultados → Jogar de novo · Trocar modo · Menu
Menu → Recordes (top 10 por modo + Estatísticas) · Opções (Geral, Controles, Vídeo, Áudio, Acessibilidade) · Créditos · Sair
```

- **Pausa:** esconde o Tabuleiro, exceto no Infinito. Ao voltar, há uma contagem de 3-2-1.
- **Opções na Partida:** Jogabilidade e Controles só podem ser mudados fora da Partida.
- **Resultados:** a tela mostra estatísticas por modo. Um recorde novo ganha o selo "NOVO RECORDE #N". Não há entrada de nome.
- **Transições:** fade de 0,25 s. O fundo estrelado e a música do menu continuam entre as telas.

## 5. Direção de arte

Fonte: [Ambientação e direção de arte](../.scratch/infinity-blocks/issues/07-ambientacao-e-direcao-de-arte.md).

- **Paleta:** Endesga 32, com ajustes no T (roxo mais frio) e no J (azul mais claro). Os ajustes vêm do [Layout da tela de jogo](../.scratch/infinity-blocks/issues/10-layout-da-tela-de-jogo.md).
- **Bloco:** gema de 16 px com contorno, 3 tons e brilho. No hold e no preview, o bloco tem 8 px.
- **Cores das Peças:** seguem a convenção do gênero e são fixas em todas as Regiões.
- **Modo daltônico:** um símbolo de 6 px no centro de cada bloco, na cor do contorno da Peça: I barra vertical, O quadrado vazado, T triângulo, S diagonal `/`, Z diagonal `\`, J ponto, L `+`. O Lixo não tem símbolo. Aprovado na fatia 6a (2026-12-06).
- **Ghost:** contorno de 1 px na cor da Peça.
- **Regiões:**
  - Berçário Estelar, Cinturão de Anéis, Campo Fractal, Supernova e Horizonte de Eventos, mais a Deriva, exclusiva do Infinito.
  - Cada uma tem 3 camadas de parallax e muda com um "salto" de cerca de 1 s.
  - Quando muda (fatia 6b): Maratona a cada 3 níveis; Sprint a cada 8 linhas; Ultra a cada 24 s; Infinito sempre na Deriva, com a constelação ∞ acendendo uma estrela a cada 5 linhas (40 no total).
  - Os menus usam o Berçário, contínuo entre as telas; entrar e sair da Partida usa o salto.
- **Interface:** estilo vitral/cristal. O estilo "HUD de nave espacial" foi rejeitado.
- **Logo:** "INFINITY BLOCKS" com letras desenhadas à mão e o ∞ formado por blocos. O ∞ sozinho é o ícone.

## 6. Tela de jogo

Fonte: [Layout da tela de jogo em pixel art](../.scratch/infinity-blocks/issues/10-layout-da-tela-de-jogo.md). O protótipo está em `prototype/layout-tela-de-jogo`.

Variante A, com o Tabuleiro centralizado em x 240–400 e y 24–344.

| Lado | Elementos |
|---|---|
| Esquerda | hold, números do HUD, texto de ação |
| Direita | próximas Peças (a 1ª em 16 px, as outras 4 em 8 px), nome do modo |

A moldura de cristal tem 16 px no Tabuleiro e 8 px nos painéis.

## 7. Juice e feedback visual

Fonte: [Juice e feedback visual](../.scratch/infinity-blocks/issues/15-juice-e-feedback-visual.md).

- **Sem hit-stop.** Nenhum efeito atrasa a Simulação.
- **Limpeza de linha:** estilhaços de cristal em 20 ticks. As partículas são pixel-perfect, com teto de cerca de 256.
- **Tremor de tela:** em pixels inteiros, só no Tabuleiro.
- **Texto de ação:** dura 1,5 s. Cores: T-spin em roxo, B2B em dourado e Quadra em ciano.
- **Celebrações:** Quadra, T-spin e perfect clear têm celebração própria.
- **Perigo:** a moldura pulsa em vermelho.
- **Acessibilidade:** tremor e flashes podem ser desligados. Com flashes desligados, os efeitos de brilho mudam no máximo 1 tom.

## 8. Áudio

Fontes:
- [Fonte e licença do áudio dentro do jogo](../.scratch/infinity-blocks/issues/12-fonte-do-audio-do-jogo.md)
- [Catálogo de packs de música royalty-free](../.scratch/infinity-blocks/issues/14-catalogo-de-musica-royalty-free.md)
- [Direção sonora e seleção de músicas e SFX](../.scratch/infinity-blocks/issues/11-direcao-sonora-e-selecao-de-audio.md)

- **Fontes do áudio:** só gratuitas por enquanto (CC0 e CC-BY). Nada de áudio do Epidemic Sound no build e nada gerado por IA.
- **Música:**
  - Synth espacial, com 7 loops (menu, as 5 Regiões e a Deriva) e 4 jingles.
  - O autor principal é o oragus (CC BY), completado com faixas CC0.
- **Música reativa:**
  - Crossfade na troca de Região.
  - No Perigo, a música fica abafada e entra um batimento.
  - Na pausa, a música fica abafada.
- **SFX:**
  - Kenney (CC0) cobre Peça, menu e jingles.
  - O jsfxr cobre os sons-assinatura, numa escala pentatônica fixa.
- **Mixagem:** buses Master, Música e SFX.

## 9. Tipografia e localização

Fonte: [Fonte pixel e tipografia](../.scratch/infinity-blocks/issues/18-fonte-pixel-e-tipografia.md).

- **Fontes:** (conferido na fatia 6a: a monogram-extended tem todos os acentos do PT-BR e ×, tamanho nativo 16; não tem ◄ ►, então os menus usam ◀ ▶)
  - **Micro:** fonte nossa, só maiúsculas em célula 3×7 com acentos. Usada no HUD e no texto de ação.
  - **monogram (CC0):** usada nos menus.
  - **Pixel Operator (CC0):** reserva.
- **Ícones:** o ∞ e os ícones de botão são sprites, não caracteres da fonte.
- **Localização:** o HUD é traduzido (PONTOS/NÍVEL/LINHAS/TEMPO; DUPLA/TRIPLA/QUADRA). O jargão do gênero é igual nos dois idiomas: T-SPIN, B2B, COMBO, PERFECT CLEAR.

## 10. Arquitetura

Fontes:
- [Arquitetura do jogo](../.scratch/infinity-blocks/issues/09-arquitetura-do-jogo.md)
- [ADR 0001](adr/0001-simulacao-deterministica-com-tabuleiros-independentes.md)
- [Pesquisa de arquitetura determinística](../.scratch/infinity-blocks/issues/04-arquitetura-deterministica-godot.md)

```
InputMapper ──bitmask/tick──► Driver (_physics_process, 60/s) ──step()──► Simulation (RefCounted, só int)
                                   │                                         │
                                   └──── sinal sim_events(tick, events) ◄────┘
                                              │
                                   Apresentação (gráficos, juice, AudioDirector, vibração)
```

- **Stack:** Godot 4.4.1 padrão (sem mono) e GDScript.
- **Simulação:**
  - Fica em `res://sim/` e não referencia nada fora dessa pasta.
  - É criada com `Simulation.new(seed, rules, match_config)`.
  - Expõe `step`, `receive_garbage`, `snapshot`/`restore` e `state_hash`.
- **PRNG:** xoshiro128\*\* com dois fluxos, um para as Peças e outro para o Lixo.
- **Regras:** num `.tres` imutável com `rules_version`. Cada versão publicada fica congelada no repositório.
- **Autoloads:** `Settings`, `SaveStore`, `AudioDirector`, `InputDevices` e `SceneRouter`.
- **Pastas:** `sim/`, `game/`, `presentation/`, `ui/`, `autoload/`, `assets/`, `locale/` e `test/`.
- **Testes:** gdUnit4, cobrindo:
  - golden do PRNG e do bag;
  - hash de Replay;
  - snapshot;
  - Lixo não altera a fila de Peças;
  - kicks e pontuação;
  - T-spin;
  - manifesto de arte;
  - `CREDITS.md`;
  - fontes.

## 11. Dados salvos

Fonte: [Formato dos dados salvos](../.scratch/infinity-blocks/issues/17-formato-dos-dados-salvos.md).

- **Pasta:** `%APPDATA%\Infinity Blocks`.
- **Arquivos:**
  - `settings.cfg` (ConfigFile);
  - `records.json` (top 10 por modo e Estatísticas);
  - `replays/<id>.ibr` (binário).
- **Replay (`.ibr`):** cabeçalho, Seed, `match_config`, Comandos gravados só nas mudanças, `state_hash` final e CRC32.
- **Robustez:** campo `schema_version` com migração, escrita atômica com `.bak`, e arquivos corrompidos preservados em vez de apagados.

## 12. Pipeline de assets

Fonte: [Pipeline de assets](../.scratch/infinity-blocks/issues/19-pipeline-de-assets.md).

- **Pastas fora do Godot:** `/art`, `/audio-src` e `/tools` têm `.gdignore`.
- **Arte:**
  - Um script Lua exporta do Aseprite em batch, e o resultado é commitado.
  - Um manifesto SHA-256 é checado no CI.
  - O JSON do Aseprite vira `SpriteFrames` por um script headless.
- **Projeto Godot:** filtro Nearest, sem mipmaps, escala inteira e snap ao pixel.
- **Áudio:** conversão com ffmpeg. Música em OGG normalizada a −16 LUFS, com loop configurado no `.import`. SFX em WAV mono.
- **Créditos e fontes:** assets de terceiros ficam em pastas `thirdparty/`, e um teste confere o `CREDITS.md`. Outro teste confere os acentos das fontes.
- **Git LFS:** só para o áudio-fonte.

## 13. Build e publicação

Fontes:
- [Pipeline de build e publicação](../.scratch/infinity-blocks/issues/20-pipeline-de-build-e-publicacao.md)
- [Exportação Windows e itch.io](../.scratch/infinity-blocks/issues/06-distribuicao-itch-io.md)

- **Exportação:** x86_64, com o `.pck` separado do `.exe`. O rcedit aplica ícone e metadados. O build sai sem assinatura, com o aviso do SmartScreen na página.
  - Feito na fatia 9a: `tools/build_windows.sh [versão]` instala os templates padrão (SHA-512) e o rcedit 2.0.0 (SHA-256), injeta a versão em `config/version`, exporta o preset `Windows`, aplica o `.ico` (16, 32, 48 e 256 px, gerado do Aseprite) e os metadados, roda o build em headless como teste de fumaça e monta o zip. O Menu mostra a versão.
- **CI:**
  - `ci.yml` roda em ubuntu e windows.
  - `release.yml` roda a cada tag e publica com o butler nos canais `windows` e `windows-beta`.
  - O Godot do CI é conferido por SHA-256.
- **Versões:** SemVer para o jogo e um `rules_version` inteiro e independente.
- **itch.io:** preço "$0 ou doe". A página é bilíngue e não usa a palavra "Tetris".
- **Licenças:**
  - código MIT;
  - assets próprios com todos os direitos reservados;
  - assets de terceiros conforme o `CREDITS.md`.

## 14. Checagens da implementação

Itens provisórios ou ainda não verificados. Não são decisões abertas: cada um tem uma regra para resolver durante a implementação.

| Item | Regra | Origem |
|---|---|---|
| Faixa final de cada slot de música | trocar só dentro da lista curta, de ouvido | [Direção sonora](../.scratch/infinity-blocks/issues/11-direcao-sonora-e-selecao-de-audio.md) |
| Licença do alkakrab (reserva) | salvar PDF da página e confirmar por e-mail antes de usar | [Catálogo](../.scratch/infinity-blocks/issues/14-catalogo-de-musica-royalty-free.md) |
| rcedit em CI headless; `--import` num checkout limpo | validar no primeiro `release.yml` | [Exportação](../.scratch/infinity-blocks/issues/06-distribuicao-itch-io.md) |
| Nomes e cores das Regiões | podem mudar depois da arte final | [Direção de arte](../.scratch/infinity-blocks/issues/07-ambientacao-e-direcao-de-arte.md) |
| Editor e templates Godot padrão | instalar antes do primeiro commit de código | [Arquitetura](../.scratch/infinity-blocks/issues/09-arquitetura-do-jogo.md) |
| `CREDITS.md` dentro do `.pck` | o preset de exportação inclui `CREDITS.md` no `include_filter` (a tela de Créditos lê `res://CREDITS.md`) | feito na fatia 9a (`test/build/export_test.gd` confere) |

## 15. Ajustes feitos na montagem

Pontos encontrados ao cruzar os tickets, decididos com o humano e registrados nos tickets de origem:
1. **Lixo no Replay.** A pesquisa de arquitetura incluía o Lixo recebido (com o tick em que chegou) no Replay, mas o formato `.ibr` não tem esse campo. No solo não há Lixo. **Decisão:** o `.ibr` v1 fica como está, e o versus cria o formato v2 com uma seção de Lixo recebido.
2. **Quem detecta o Perigo.** A lista de eventos da Simulação não inclui o Perigo. **Decisão:** a Apresentação calcula o Perigo lendo o Tabuleiro (pilha a 4 linhas ou menos do topo visível). Ele não afeta as regras, então fica fora da Simulação e do Replay.
3. **Textos de "LEVEL N" e do HUD.** O protótipo e o juice usam rótulos em inglês, mas a decisão de tipografia traduz o HUD. **Decisão:** usar "NÍVEL N" em PT-BR e "LEVEL N" em inglês, e os rótulos do HUD conforme a decisão de tipografia.

## 16. Ordem de implementação

A implementação vai em fatias verticais. Cada fatia termina jogável ou testável.

1. **Fundação:** Godot padrão, estrutura de pastas, CI com gdUnit4 em ubuntu e windows, PRNG e bag com testes golden.
2. **Simulação núcleo:** Tabuleiro, Peças, SRS, gravidade, lock delay, DAS/ARR, hold, limpeza e pontuação, com os testes de kick, pontuação e T-spin.
3. **Tela de jogo mínima:** Driver, InputMapper, Tabuleiro e Peças com arte placeholder, e a Maratona jogável.
4. **Modos e Replay:** Sprint, Ultra, Infinito com dissolução, Replay e `state_hash`.
5. **Menus e dados:** fluxo de telas, Opções, remapeamento, `SaveStore`, recordes e Estatísticas.
6. **Arte:** pipeline Aseprite, Peças, molduras, Regiões e logo, mais a fonte Micro.
7. **Áudio e juice:** `AudioDirector`, música reativa, SFX, partículas, tremor e acessibilidade.
8. **Localização e polimento:** PT-BR e inglês, e o teste de fontes.
9. **Publicação:** `release.yml`, página do itch.io e beta fechado.

## 17. Fora de escopo da v1

Fonte: [mapa](../.scratch/infinity-blocks/map.md#out-of-scope).

- Rede: servidor, lobby e ranking online.
- Formatos além do versus 1v1.
- Tela de visualização de Replay.
- Steam e outras plataformas.
- Rotação de 180°.
