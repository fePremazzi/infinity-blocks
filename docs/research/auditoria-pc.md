# Auditoria: o que no código assume PC (entrada, janela, saída, gravação)

Ticket #22. Pesquisa feita sobre o `main` em `602e58f` (fatia 9b). Nenhum código foi alterado.

**Pergunta.** O que no repositório assume um PC Windows com teclado ou controle e uma janela, e
quanto custa portar para macOS, Linux, Android, iOS e Web?

**Fontes.** A fonte primária é o próprio repositório. Os trechos de comportamento do motor vêm da
documentação oficial do Godot 4.4, citada em cada item:

- [D1] SceneTree: `auto_accept_quit`, `quit_on_go_back`, `quit()`. https://docs.godotengine.org/en/4.4/classes/class_scenetree.html
- [D2] Node: `NOTIFICATION_WM_CLOSE_REQUEST` ("Implemented on desktop platforms") e `NOTIFICATION_WM_GO_BACK_REQUEST` ("Implemented only on Android"). https://docs.godotengine.org/en/4.4/classes/class_node.html
- [D3] Handling quit requests. https://docs.godotengine.org/en/4.4/tutorials/inputs/handling_quit_requests.html
- [D4] MainLoop: `NOTIFICATION_APPLICATION_PAUSED/RESUMED` (só Android e iOS) e `FOCUS_IN/OUT` (desktop e mobile). https://docs.godotengine.org/en/4.4/classes/class_mainloop.html
- [D5] Data paths (`user://` por plataforma). https://docs.godotengine.org/en/4.4/tutorials/io/data_paths.html
- [D6] Multiple resolutions (stretch, `integer`, mobile). https://docs.godotengine.org/en/4.4/tutorials/rendering/multiple_resolutions.html
- [D7] Exporting for the Web. https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html
- [D8] Input: `start_joy_vibration`, `vibrate_handheld`. https://docs.godotengine.org/en/4.4/classes/class_input.html

As afirmações marcadas **(inferência)** não vêm de uma citação direta. Elas vêm do conhecimento do
motor e precisam de um teste no dispositivo antes de virar decisão.

**Tamanho da mudança.** **P** é pequena: poucas linhas ou uma configuração. **M** é média: uma
tela, um módulo novo ou alguns arquivos. **G** é grande: um sistema novo, um redesenho ou uma mudança
no formato de dados.

Plataformas: **Win** · **mac** · **Lin** · **And** · **iOS** · **Web**.

---

## 1. Resumo

1. **Desktop (macOS e Linux).** O código já é quase portável. Falta um preset de exportação e um
   ícone por plataforma, e os textos e o `.itch` falam só de Windows e `%APPDATA%`. Há duas
   armadilhas de teclado no macOS: Ctrl+setas é atalho do sistema, e a tecla "delete" do Mac é
   Backspace, que está reservado. Somando tudo, a mudança é **P a M**.
2. **Web.** É viável, mas o filtro passa-baixa da música não funciona no modo de áudio padrão da
   Web [D7]. Também não há "sair" nem janela, a tela cheia precisa de um gesto do usuário [D7] e o
   `user://` depende do IndexedDB [D5][D7]. A mudança é **M**.
3. **Android e iOS.** O jogo não tem entrada por toque: nenhum `InputEventScreenTouch` nem botões
   na tela. A tela de jogo é 640×360 em paisagem com escala inteira, os menus dependem de ←/→ e
   Esc, e não há tratamento do botão Voltar nem de PAUSED. É o maior bloco de trabalho: **G**.
4. **O núcleo é portável sem mudança.** A Simulação determinística (`sim/`), o Replay, o
   SaveFiles, a localização e o Driver a 60 ticks já funcionam em qualquer plataforma. O toque
   pode entrar pelo mesmo bitmask de Comandos, sem tocar na Simulação, desde que seja por botões
   virtuais e não por gestos de "arrastar até a coluna".

---

## 2. Saída do jogo e ciclo de vida

| # | Onde | O que assume PC | Plataformas | Tam. |
|---|------|-----------------|-------------|------|
| 2.1 | `ui/main_menu.gd:13` | O botão **SAIR** chama `AudioDirector.quit_game()`. No iOS, `quit()` "doesn't work" e a HIG manda o usuário sair pelo sistema [D1]. Na Web, sair deixa a página parada com o canvas congelado **(inferência)**. No Android, sair pelo menu é aceitável. | iOS, Web (And opcional) | P: esconder o botão por `OS.has_feature("ios")`/`"web"` |
| 2.2 | `autoload/audio_director.gd:39` | `get_tree().auto_accept_quit = false`. Isso só afeta o pedido de fechar do gerenciador de janelas, e no mobile vale `quit_on_go_back` [D1]. | Win, mac, Lin | — (pode ficar) |
| 2.3 | `autoload/audio_director.gd:60-69` | `quit_game()` para o áudio e espera; `_notification` só trata `NOTIFICATION_WM_CLOSE_REQUEST`, que é "Implemented on desktop platforms" [D2]. No macOS, o Cmd+Q também gera esse pedido **(inferência)**. | And, iOS, Web não recebem | P |
| 2.4 | `project.godot` (falta `application/config/quit_on_go_back`) | O padrão é `true` [D1][D3]: no Android, o botão **Voltar fecha o app na hora**, em qualquer tela e no meio da Partida, sem passar por `quit_game()`. O jogo não trata `NOTIFICATION_WM_GO_BACK_REQUEST` [D2] em lugar nenhum. | And | M: `quit_on_go_back=false` + Voltar → `ui_cancel`/pausa em cada tela (via `UiKit.is_back`) |
| 2.5 | `game/match_screen.gd:344-355` | A pausa ao perder o foco usa `NOTIFICATION_APPLICATION_FOCUS_OUT/IN`, que existe em desktop e mobile [D4], mas não trata `NOTIFICATION_APPLICATION_PAUSED/RESUMED`, que são só de Android e iOS [D4]. No iOS, há ~5 s após PAUSED antes de o app ser morto [D3][D4]. | And, iOS | P: tratar PAUSED como FOCUS_OUT |
| 2.6 | `game/match_screen.gd:94-98`, `autoload/save_store.gd` | Só se grava ao **fim** da Partida, ao abandonar ou sair, e nas Opções. Se o sistema matar o app em segundo plano, a Partida em curso e as Estatísticas dela se perdem. No PC isso não acontece porque o fechamento passa por `quit_game()`. | And, iOS (Web: fechar aba) | M: gravar as Estatísticas no PAUSED/FOCUS_OUT; o Infinito talvez precise de um "salvar e continuar" |
| 2.7 | `game/match_screen.gd:353-355` | Na Web, trocar de aba dispara FOCUS_OUT **(inferência)**. Enquanto isso, o navegador reduz o `_process` da aba, e a pausa já cobre o caso. | Web | — |

## 3. Janela, resolução e escala

| # | Onde | O que assume PC | Plataformas | Tam. |
|---|------|-----------------|-------------|------|
| 3.1 | `project.godot:33-34` | A base é 640×360 (16:9) **em paisagem**, e todo o layout é em pixels absolutos (`presentation/hud_view.gd:9-14`, Tabuleiro em x=240). O [D6] recomenda uma base em retrato (720×1280) e `handheld/orientation` para celular. Não existe `display/window/handheld/orientation`, então o padrão é paisagem [D6]. | And, iOS (retrato) | G se quiser retrato (layout novo); P para travar em paisagem |
| 3.2 | `project.godot:38-39` | Com `aspect="keep"` e `scale_mode="integer"`, a escala é arredondada para baixo e o resto fica em barras pretas [D6]. Num celular 19,5:9 de 2400×1080 em paisagem, a escala é 3 (1920×1080), com barras de 240 px em cada lado. Em retrato (1080 de largura), a escala inteira dá 1: o jogo fica com 640 px de largura numa tela de 1080, ou seja, pequeno. O [D6] não diz o que acontece quando a janela é menor que a base; pelo código do motor, a escala mínima é 1 **(inferência)**. O [D6] recomenda `aspect="expand"` no mobile. | And, iOS; Web (janela do navegador de tamanho qualquer) | M: `expand` + ancorar o HUD; as barras laterais da paisagem servem para os botões de toque |
| 3.3 | `project.godot:35-36` | `window_width_override=1280`/`720` só define o tamanho inicial da janela no desktop [D6]. No mobile e na Web, o tamanho vem da tela ou do canvas **(inferência)**. | — (inofensivo) | — |
| 3.4 | `autoload/settings.gd:53-69` | `apply()` chama `DisplayServer.window_set_vsync_mode` e `_apply_window()` (modo, `window.size`, `move_to_center`). Na Web, entrar em tela cheia exige um gesto do usuário [D7], então a opção BORDERLESS/EXCLUSIVE aplicada ao abrir não funciona. No mobile e na Web, tamanho e centralização da janela não fazem sentido **(inferência)**. O único guarda é `DisplayServer.get_name() == "headless"` (linha 53). | Web, And, iOS (mac: `MODE_EXCLUSIVE_FULLSCREEN` funciona diferente **(inferência)**) | P: guarda por `OS.has_feature("pc")` |
| 3.5 | `autoload/settings.gd:73-82` | `max_scale()` usa `DisplayServer.screen_get_usable_rect(...)` e reserva 40 px para a barra de título, uma suposição do Windows. | mac, Lin (dock e painel), Web, mobile | P |
| 3.6 | `ui/options_panel.gd:16`, `:26`, `:255`; `game/game_settings.gd:20-24` | A aba **Vídeo** (modo de janela, escala, VSync) não tem sentido em mobile nem na Web. | And, iOS, Web | P: esconder a aba e as linhas por plataforma |
| 3.7 | `project.godot:56-58` | O render é `gl_compatibility` também em `.mobile`, e o filtro de textura é nearest. É exatamente o que a Web exige (WebGL 2) [D7], e funciona no mobile. | — | — (já portável) |

## 4. Entrada: teclado, controle, mouse e toque

| # | Onde | O que assume PC | Plataformas | Tam. |
|---|------|-----------------|-------------|------|
| 4.1 | Repositório inteiro | **Não existe entrada por toque.** Não há `InputEventScreenTouch/Drag`, `TouchScreenButton` nem controles na tela. O mouse só funciona porque `emulate_mouse_from_touch` vem `true` por padrão (os toques viram cliques), e isso basta para os botões dos menus. | And, iOS (Web em celular) | **G**: camada de controles na tela |
| 4.2 | `game/input_mapper.gd:1-32`, `game/driver.gd:20-27` | O jogo lê `Input.is_action_pressed` → bitmask → `Simulation.step(mask)`. É o ponto certo para o toque: botões virtuais podem disparar as mesmas ações (`Input.action_press`) ou entrar como uma segunda fonte de máscara, **sem mudar `sim/` nem o Replay**. | And, iOS | M |
| 4.3 | `sim/match_config.gd:7-10`, `game/game_settings.gd:14-16` | DAS, ARR e soft drop são contados em ticks dentro da Simulação, a partir de "botão segurado". Funcionam igual com botões virtuais segurados. Gestos ("arrastar até a coluna", "deslizar para hard drop") **não cabem** no modelo de máscara por tick com DAS: precisariam de Comandos novos (ex.: "mover para coluna N") e de uma versão nova das regras e do Replay. | And, iOS | P (botões) · **G** (gestos) |
| 4.4 | `ui/mode_select.gd:63-77` | O nível inicial (Maratona) e a velocidade (Infinito) **só mudam com `ui_left/ui_right`**. Tocar ou clicar no cartão já inicia a Partida, e não há setas clicáveis. Isso também afeta quem joga só com mouse no PC. | And, iOS, Web-touch | M |
| 4.5 | `ui/options_panel.gd:104-105`, `game/game_settings.gd:70-79` | Cada linha de valor chama `_change(key, 1)` no clique. Os booleanos alternam, mas faixas e listas **só sobem e param no máximo** (há `clamp`, sem volta ao início). Pelo toque não dá para baixar o DAS ou o volume. Só ←/→ diminuem (`:295-301`). | And, iOS, Web-touch (e mouse no PC) | M: botões ◀/▶ clicáveis |
| 4.6 | `ui/ui_kit.gd:113-117` | "Voltar" é `ui_cancel` (Esc, Backspace, B) ou o **clique direito**. O toque não tem nenhum dos dois, e as telas de Recordes, Opções, Créditos, Resultados e Seleção não têm botão VOLTAR na tela. No Android, o caminho natural é o Voltar do sistema (item 2.4). | And, iOS, Web-touch | M: botão VOLTAR visível nas telas |
| 4.7 | `game/match_screen.gd:272-279`; `game/default_bindings.gd:17` | A pausa só vem da ação `pause` (Esc, F1, Start). No toque, é preciso um botão de pausa na tela. | And, iOS | P (dentro de 4.1) |
| 4.8 | `game/match_screen.gd:295-308`; `game/bindings.gd:12` | Reiniciar exige **segurar** a ação `restart` (R ou View) por 0,5 s. No toque, isso precisa de um botão próprio ou de uma opção no menu da pausa, que já existe para os modos não-Infinito (`:205`). | And, iOS | P |
| 4.9 | `game/bindings.gd:8-37`, `:107-116`, `:190-209`; `ui/options_panel.gd:15`, `:171-176`, `:304-307` | O remapeamento só conhece `Device.KEYBOARD` e `JOYPAD`. Os nomes dos botões são do Xbox (VIEW, MENU, XBOX, LB e RB), e a captura cancela com `KEY_ESCAPE` ou `JOY_BUTTON_START`. A aba Controles não faz sentido para toque, mas continua útil com teclado ou controle Bluetooth no celular ou na Web. | And, iOS (aba), todas (nomes Xbox para controles PS/Switch) | P (esconder) · M (layout de toque configurável) |
| 4.10 | `game/bindings.gd:28` | O padrão `rotate_ccw = [KEY_Z, KEY_CTRL]` usa Ctrl. **No macOS, Ctrl+←/→ troca de área de trabalho** (Mission Control) e o sistema engole a combinação **(inferência, atalho padrão do macOS)**. Quem gira com Ctrl e move ao mesmo tempo perde o input. | mac | P: outro padrão no mac |
| 4.11 | `ui/options_panel.gd:303-307`; `game/bindings.gd:21-24` | Limpar um slot usa `KEY_DELETE`. Nos teclados de Mac, a tecla "delete" é o Backspace físico, que é **reservado** (volta nos menus); o Delete de verdade é Fn+delete **(inferência)**. Na prática, não dá para limpar um slot no Mac. | mac | P |
| 4.12 | `game/default_bindings.gd:17`, `game/bindings.gd:21-24` | Na Web, **Esc** também sai da tela cheia do navegador, e **F1** abre a ajuda em alguns navegadores **(inferência)**. Esc é a pausa e o voltar fixos. | Web | P (documentar; F1 alternativo) |
| 4.13 | `game/match_screen.gd:79`, `:290`, `:326`, `:338`; `ui/*.gd` (`Input.mouse_mode`) | Esconder e mostrar o cursor não faz nada no mobile e é inofensivo. Na Web, funciona sem pointer lock. | — | — |
| 4.14 | `ui/ui_kit.gd:83` | `mouse_entered → grab_focus`: com toque emulado, o "hover" e o clique chegam juntos, então funciona. O foco visível depois do toque é só estético. | And, iOS | — |
| 4.15 | `ui/splash.gd:26-28`, `ui/records_screen.gd:39-41`, `ui/credits_screen.gd:58` | Essas telas aceitam clique (o toque vira clique), então já funcionam no toque. | — | — (já portável) |
| 4.16 | `game/input_mapper.gd:24-32`; `game/default_bindings.gd:26-29` | O analógico e a zona morta são genéricos. Na Web, o controle só aparece depois do primeiro botão apertado e o mapeamento pode variar por navegador [D7]. | Web | P (documentar) |

## 5. Textos e locale que citam teclas

O arquivo é `locale/strings.csv`. Todas as chaves abaixo citam teclas de PC ou botões de Xbox e
precisam de uma variante por dispositivo (toque, Mac) ou de uma dica escolhida em tempo de execução.

| Linha | Chave | Usada em |
|-------|-------|----------|
| 50 | `OPT_PRESS` ("… (Esc cancela)") | `ui/options_panel.gd:147` |
| 51, 56, 57 | `OPT_A_KEY`, `OPT_ERR_RESERVED`, `OPT_ERR_LAST_BIND` ("tecla") | Opções › Controles |
| 58 | `OPT_HINT_CONTROLS` ("Enter/A muda · Delete/X limpa · Esc volta") | Opções › Controles |
| 59 | `OPT_FOOTER` ("Q / LB · E / RB · ←/→ · Esc") | `ui/options_panel.gd:70` |
| 109 | `REC_FOOTER` ("Q / LB · E / RB · Esc volta") | `ui/records_screen.gd:20` |
| 139 | `HUD_RESTART_HINT` ("R CONFIRMA - ESC VOLTA") | `presentation/hud_view.gd:245` |
| 72 | `DEVICE_KEYBOARD` / `DEVICE_JOYPAD` | Opções › Controles |

Os comentários de cabeçalho em `game/match_screen.gd:3-5` e `ui/options_panel.gd:3-7` também
descrevem as teclas, mas são só documentação. A mudança é **M**: um helper "dica por dispositivo"
(último dispositivo usado, ou `OS.has_feature("mobile")`) e as chaves novas nos dois idiomas.

`ui/first_boot.gd:14` usa `OS.get_locale_language()`, que funciona em todas as plataformas
(**inferência**: na Web, vem do idioma do navegador). Já é portável.

## 6. Gravação (`user://`) e caminhos citados

| # | Onde | O que assume PC | Plataformas | Tam. |
|---|------|-----------------|-------------|------|
| 6.1 | `project.godot:16-17` | Com `use_custom_user_dir=true` e o nome "Infinity Blocks", o desktop grava em `%APPDATA%\Infinity Blocks`, `~/Library/Application Support/Infinity Blocks` ou `~/.local/share/Infinity Blocks` [D5]. No mobile, a pasta é privada do app [D5]. Na Web, o `user://` é um sistema de arquivos virtual no IndexedDB [D5], que **não persiste** se o jogador bloquear cookies/IndexedDB ou usar janela anônima [D7]. | Web | P (aviso na página) |
| 6.2 | `game/save_files.gd:46-108` | A gravação é atômica: escreve um `.tmp`, faz `rename` e guarda um `.bak`, tudo com `FileAccess`/`DirAccess` sobre `user://`. É a mesma API em todas as plataformas. Na Web, falta confirmar que o `rename` e a sincronização com o IndexedDB acontecem antes de fechar a aba **(inferência; testar)**. | Web (verificar) | P |
| 6.3 | `autoload/save_store.gd:2`; `docs/gdd.md:196` | Os comentários e o GDD citam `%APPDATA%\Infinity Blocks`, um caminho só do Windows. | mac, Lin, mobile, Web | P (texto) |
| 6.4 | `docs/itch/page.md:67`; `docs/itch/description.html:31` | A página do itch diz `%APPDATA%\Godot\app_userdata\Infinity Blocks`, o que **está errado mesmo no Windows**: com `use_custom_user_dir=true`, o caminho real é `%APPDATA%\Infinity Blocks` [D5], como o GDD já diz. | Win (bug de doc) + todas | P |

## 7. Áudio, vibração e "juice"

| # | Onde | O que assume PC | Plataformas | Tam. |
|---|------|-----------------|-------------|------|
| 7.1 | `game/match_screen.gd:145-147`; `presentation/juice_map.gd:11`, `:50-69` | A vibração é só `Input.start_joy_vibration` nos controles conectados. No macOS, a vibração do controle exige o macOS 11 ou mais novo [D8]. O celular vibraria com `Input.vibrate_handheld`, que existe em Android, iOS e Web [D8]: no Android, precisa da permissão `VIBRATE` no preset; na Web, a amplitude é fixa e Safari e Firefox Android não suportam [D8]. A opção `vibration` (`game/game_settings.gd:19`) já escala a força. | And, iOS, Web | P |
| 7.2 | `autoload/audio_director.gd:51-55` (passa-baixa no bus Music, abafado na pausa e no perigo) | Na Web, o padrão é a reprodução **Sample**, e nela "AudioEffects are not supported" [D7]. O filtro some em silêncio. A alternativa é `audio/general/default_playback_type.web = Stream`, com mais latência, sobretudo sem threads [D7]. | Web | P (decisão) a M (reproduzir o efeito de outro jeito) |
| 7.3 | Primeira música em `ui/ui_kit.gd` (`audio.music("menu")`) e splash | O navegador pode bloquear o áudio até a primeira interação. O [D7] sugere uma tela de "clique para começar". A splash sai sozinha em 2 s (`ui/splash.gd:4`). | Web | P |
| 7.4 | `.ogg`/`.wav` em `assets/audio/` | Os formatos já funcionam em todas as plataformas **(inferência)**. | — | — |

## 8. Fonte e legibilidade em tela pequena

| # | Onde | Situação | Plataformas | Tam. |
|---|------|----------|-------------|------|
| 8.1 | `presentation/hud_view.gd:33-37` | A Micro é bitmap com célula de 8 px, em ×1 nos rótulos, ×2 nos números e ×3 na contagem. Numa base de 640×360 com escala 3 num celular de ~6,5" (2400×1080, ~400 ppi), 8 px de jogo dão 24 px físicos, cerca de **1,5 mm** de célula, e o glifo é menor que isso **(cálculo próprio)**. Os rótulos ×1 ficam no limite. | And, iOS | M (rótulos ×2 no mobile, ou outro layout) |
| 8.2 | `ui/ui_kit.gd:11-12`, `:64-65` | A monogram usa 16 px nativos (rodapés e dicas pedem 8, mas `pixel_size` sobe para 16) e 32 nos títulos. Ela continua legível, mas com escala inteira 1 em retrato (item 3.2) fica pequena. | And, iOS (retrato) | (depende de 3.1/3.2) |
| 8.3 | Botões de 150-160 px de largura (`ui/ui_kit.gd:77`, `game/match_screen.gd:195`) e as linhas de Opções com 360 px | Em escala 3, a altura de um botão de menu (~16-20 px de jogo) dá ~50-60 px físicos, perto do mínimo recomendado para toque **(inferência)**. Os slots de bind têm 96 px. | And, iOS | P/M |

## 9. Exportação, ícones e build

| # | Onde | O que assume PC | Plataformas | Tam. |
|---|------|-----------------|-------------|------|
| 9.1 | `export_presets.cfg` | Só existe o `preset.0` "Windows Desktop", x86_64 (`:4`, `:29`). Faltam presets de macOS (universal, assinatura e notarização), Linux x86_64 (e arm64?), Android (keystore, permissão `VIBRATE`), iOS (conta Apple, Xcode no mac) e Web. | todas menos Win | M por plataforma (iOS: G pela assinatura e pelo mac obrigatório) |
| 9.2 | `export_presets.cfg:27-28` (`s3tc_bptc=true`, `etc2_astc=false`) | Os 25 PNGs importados usam `compress/mode=0` (sem perdas), então nenhuma textura depende de compressão VRAM. Mesmo assim, os presets de Android e iOS cobram o ETC2/ASTC importado no projeto **(inferência: validação do exportador)**. Para a Web, o [D7] recomenda ligar desktop **e** mobile para servir navegadores de celular. | And, iOS, Web | P (ligar `import_etc2_astc` no projeto; sem custo visual) |
| 9.3 | `project.godot:19-20`; `export_presets.cfg:32`; `assets/icons/` | Há o `icon.png` de 256×256 e o `.ico` (16/32/48/256, gerado com rcedit). Faltam o `.icns` do macOS **(inferência: o exportador pode converter de PNG)**, o ícone adaptativo do Android (primeiro plano e fundo), o ícone de iOS em 1024×1024 e o favicon da Web, que sai do `config/icon`. O 256 px é pequeno para iOS e lojas. | mac, And, iOS, Web | M (arte nova no Aseprite + `tools/make_ico.py` só faz `.ico`) |
| 9.4 | `tools/build_windows.sh`; `.github/workflows/release.yml:30`, `:66`, `:126-127`; `test/build/export_test.gd:12-33` | O build, o teste de fumaça (`.exe --headless`), o rcedit, o zip, os canais do butler (`windows`/`windows-beta`) e o teste do preset são todos só do Windows. O CI de testes já roda em `ubuntu-latest` e `windows-latest` (`.github/workflows/ci.yml:14`), o que mostra que os testes não dependem de Windows. | todas menos Win | M (um script de build por plataforma, matriz no release, canais `linux`/`mac`/`web` no butler) |
| 9.5 | `README.md:3`, `:21`; `docs/gdd.md:11`, `:23`, `:27`; `docs/itch/page.md:26`, `:65-67`, `:99`, `:132` | Os documentos e a página falam "para Windows" e "Teclado e mouse, e controle de Xbox", e trazem o aviso do SmartScreen. | todas | P (texto) |

## 10. Outros usos de `OS.*`, `DisplayServer.*` e `Engine.*`

| Onde | Uso | Portável? |
|------|-----|-----------|
| `autoload/settings.gd:53`, `:55`, `:81` | `DisplayServer.get_name`, `window_set_vsync_mode`, `screen_get_usable_rect` | Só desktop (itens 3.4 e 3.5) |
| `game/bindings.gd:193` | `OS.get_keycode_string` | Sim |
| `game/match_screen.gd:164` | `OS.is_debug_build` | Sim |
| `ui/first_boot.gd:14` | `OS.get_locale_language` | Sim |
| `autoload/settings.gd:33` | `Engine.get_frames_per_second` | Sim |
| `ui/ui_kit.gd:121` | `Engine.get_main_loop` | Sim |
| `autoload/scene_router.gd:23` | `print` da versão, usado pelo teste de fumaça | Sim |

Não há `Thread`, `WorkerThreadPool`, `Mutex`, shaders nem `OS.execute` no código do jogo. Por isso
o export Web pode ser o de thread única, que é o padrão desde o 4.3 e não exige cabeçalhos de
isolamento [D7].

## 11. O que já é portável sem mudança

- **Simulação determinística** (`sim/`): inteiros, PRNG próprio (`sim/prng.gd`), FNV, sem
  `float` nas regras, sem relógio nem `Input`. O `test/sim/*` roda igual em Linux e Windows no CI.
- **Replay** (`sim/replay.gd`, `sim/codec.gd`): binário próprio, com endianness definido pelo
  `StreamPeerBuffer`, então dá para trocar Replays entre plataformas **(inferência)**.
- **Driver** (`game/driver.gd`): 1 tick por `_physics_process` a 60/s (`project.godot:51`), sem
  depender da taxa de quadros da tela.
- **InputMapper → bitmask**: a fronteira certa para acrescentar o toque sem tocar na Simulação.
- **SaveFiles**: só `FileAccess`/`DirAccess` sobre `user://` (ressalva Web no item 6.2).
- **Records, Stats, MatchTally, GameSettings, Bindings** (lógica e formato): puros, com testes.
- **Localização** (`locale/strings.csv` + `TranslationServer`) e a detecção do idioma.
- **Renderização**: `gl_compatibility` com filtro nearest e snap de pixel, que é o que a Web e o
  mobile pedem [D7].
- **Apresentação** (`presentation/*`): `_draw` em Node2D/Control, sem APIs de plataforma; só o
  layout (item 3.1) e o tamanho de texto (item 8.1) pesam no mobile.
- **Áudio no desktop**: barramentos, crossfade e efeitos funcionam igual em macOS e Linux.

## 12. Estimativa por plataforma

| Plataforma | Itens obrigatórios | Tamanho total |
|------------|--------------------|---------------|
| **Linux** | 9.1, 9.3 (só o PNG), 9.4, 3.5, 6.3, 9.5 | **P/M** |
| **macOS** | o mesmo que Linux + 4.10, 4.11, `.icns`, assinatura e notarização (fora do código) | **M** |
| **Web** | 2.1, 3.2, 3.4, 3.6, 6.1, 6.2 (testar), 7.2, 7.3, 9.1, 9.2, 4.12 | **M** |
| **Android** | 4.1-4.9 (toque), 2.4, 2.5, 2.6, 3.1/3.2, 3.6, 5, 7.1, 8.1, 9.1-9.3 | **G** |
| **iOS** | o mesmo que Android, menos 2.4, mais 2.1 e o build obrigatório num mac com Xcode | **G** |

**Ordem sugerida.** Comece por Linux e macOS, que validam a matriz de build. Depois vem a Web,
que testa a ausência de "sair" e de janela e o áudio sem efeitos. Mobile fica por último, depois
de uma decisão de design sobre os controles de toque: só botões virtuais (**M**) ou gestos com
Comandos novos e uma versão nova das regras (**G**).
