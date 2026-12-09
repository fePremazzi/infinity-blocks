# Pesquisa: exportar para Web (HTML5) jogável no itch.io

Ticket #21. Godot 4.4.1, renderer `gl_compatibility`. Pesquisa feita em 2026-12-08.

Fontes primárias: documentação do Godot 4.4, código-fonte do Godot na tag `4.4.1-stable`
(`platform/web/`), documentação do itch.io e do butler. O que vem de fórum (itch.io) está marcado
como tal. Além da leitura, fiz **uma exportação Web de teste** numa cópia do projeto fora do repo
(preset Web adicionado só na cópia, template `web_nothreads_release.zip` tirado do `.tpz` que já
está em `.ci/`). Não consegui rodar o build num navegador: o servidor local foi bloqueado pelas
permissões desta sessão. Então tudo o que diz "no navegador" abaixo é leitura de fonte, não teste.

## Resumo

- **Build sem threads.** É o padrão do 4.4 (`variant/thread_support=false`), não precisa de
  SharedArrayBuffer nem de cabeçalhos COOP/COEP, e é o que a doc recomenda para o itch. Deixe a
  caixa **"SharedArrayBuffer support" do itch desmarcada**.
- **Download: ~25 MB comprimido (~60 MB sem compressão).** `index.wasm` 43,7 MB (9,4 MB gzip,
  6,3 MB brotli) + `index.pck` 16,5 MB (15,5 MB gzip; é quase tudo música OGG, que não comprime).
- **O áudio é o ponto que mais exige código.** No Web o padrão é tocar como *sample*: não há
  efeitos de barramento, então o **passa-baixa da Pausa/Perigo não funciona**, e cada música é
  decodificada inteira para PCM na memória (estimo ~110 MB só para `mus_horizon`, ~320 MB se o
  jogador passar por todas as Regiões). Recomendação: músicas em modo *Stream* no Web, SFX em
  *Sample*.
- **Primeiro clique:** o navegador só libera o som depois de uma interação; o Godot retoma o
  áudio sozinho no primeiro evento de tecla/mouse/toque. O nosso fluxo (splash que pula com
  qualquer tecla, tela de primeiro boot) já cobre isso.
- **Recordes e opções persistem** (`user://` vira IndexedDB), desde que o jogador não esteja em
  aba anônima nem bloqueie cookies de terceiros. Trocar a caixa SharedArrayBuffer depois de
  publicado **apaga os saves** (muda o domínio).
- **Teclado:** o Godot já chama `preventDefault` nas teclas, então setas e espaço não rolam a
  página quando o jogo tem foco. Ctrl+W/T/N não dá para bloquear no Chrome; Esc sempre sai da
  tela cheia (e também pausa).
- **Tela cheia** só a partir de um evento de entrada. A opção salva "Tela cheia" aplicada no
  boot vai falhar (com erro no console); o botão do itch resolve.
- **Celular:** sem toque, o jogo não é jogável. Não marcar "Mobile friendly".
- **Dá para fazer no CI** (Ubuntu, sem cabeçalhos especiais) com o mesmo `.tpz` já em cache; o
  envio é `butler push <pasta> usuario/infinity-blocks:html5`, e marcar "playable in browser"
  é manual na primeira vez.

## 1. Threads, SharedArrayBuffer e isolamento de origem

- Desde o 4.3, a exportação **sem threads** é "the preferred and now default way to export your
  games on the Web", e é "more compatible overall with stores like itch.io"
  ([Exporting for the Web, 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
- No código, a opção é `variant/thread_support`, padrão `false`, comentada como "Thread support
  (i.e. run with or without COEP/COOP headers)"
  ([export_plugin.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/export/export_plugin.cpp)).
  O template usado é `web_nothreads_release.zip`/`web_nothreads_debug.zip`
  (`_get_template_name` em [export_plugin.h](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/export/export_plugin.h));
  os dois estão no `.tpz` oficial que o `tools/ci/install_templates.sh` já baixa (conferi:
  `templates/web_nothreads_release.zip`, 9,6 MB).
- Com threads, o servidor precisa mandar `Cross-Origin-Opener-Policy: same-origin` e
  `Cross-Origin-Embedder-Policy: require-corp`; sem eles "the project will not run" (mesma página
  da doc). O PWA pode simular os cabeçalhos com um service worker
  (`progressive_web_app/ensure_cross_origin_isolation_headers`).
- O jogo não precisa de threads: a Simulação roda no tick de física e não usamos `Thread`. O
  único ganho seria o mixer de áudio numa thread própria
  ([progress report Web 4.3](https://godotengine.org/article/progress-report-web-export-in-4-3/)),
  que resolvemos de outro jeito (seção 3).
- **itch:** a caixa "SharedArrayBuffer support" (Edit game → Embed options → Frame options) é
  opcional, serve o jogo por outro CDN (`html.itch.zone`) com COOP/COEP, usa
  `credentialless` na página do jogo, quebra iframes de terceiros na página e, como muda o
  domínio, faz os saves em armazenamento local deixarem de ser acessíveis
  ([anúncio do admin do itch, 2022](https://itch.io/t/2025776/sharedarraybuffer-enabled)).
  O blog do Godot diz que esse modo depende de `coep:credentialless`, "not supported by Safari or
  Firefox for Android" ([progress report](https://godotengine.org/article/progress-report-web-export-in-4-3/)).
  **Conclusão: build sem threads, caixa desmarcada, e nunca trocar isso depois de publicar.**

## 2. Tamanho do download

Medido na exportação de teste (preset igual ao do Windows: mesmos filtros de exclusão):

| Arquivo | Tamanho | gzip -9 | brotli -q11 |
|---|---|---|---|
| `index.wasm` | 43,7 MB | 9,4 MB | 6,3 MB |
| `index.pck` | 16,5 MB | 15,5 MB | — |
| `index.js` | 317 KB | 80 KB | — |
| demais (`index.html`, ícones, `index.png`, 2 audio worklets) | ~45 KB | — | — |
| **zip para o itch** | **25,1 MB** | | |

- O `.pck` é quase todo `assets/audio` (15 MB de música OGG em 7 faixas, 1,2 MB de SFX). OGG já é
  comprimido, então o gzip quase não ajuda. Para reduzir, a alavanca é a música (bitrate menor,
  ou baixar as Regiões sob demanda), não o código.
- Compressão no itch: a doc do Godot lista o itch entre os "Hosts that don't provide on-the-fly
  compression" ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)),
  mas a doc do próprio itch diz que o CDN comprime com gzip arquivos sem compressão de extensões
  como `wasm` e `pck`, e serve `.br` pré-comprimido com `content-encoding: br`
  ([itch: Uploading HTML5 games](https://itch.io/docs/creators/html5)). A fonte dona do servidor é
  o itch; ainda assim, **conferir no DevTools (aba Rede, coluna/cabeçalho `content-encoding`) na
  primeira publicação**. Na pior hipótese são ~60 MB na primeira carga.
- Limites do zip no itch: `index.html` na raiz, até 1.000 arquivos, 500 MB extraído, 200 MB por
  arquivo, nomes sensíveis a maiúsculas ([itch](https://itch.io/docs/creators/html5)). Estamos
  muito abaixo.
- A doc sugere compilar um template otimizado (desligando módulos) para encolher o `.wasm`
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)); não
  vale o custo agora.

## 3. Áudio: atraso, primeiro clique e o que muda no AudioDirector

### Como o Godot toca áudio no Web

- Desde o 4.3, o Web usa **samples** por padrão: cada som vira um buffer da Web Audio API e toca
  fora do mixer do Godot, para não engasgar quando o quadro atrasa. A configuração é
  `audio/general/default_playback_type.web` (padrão Sample) ou a propriedade Playback Type de cada
  AudioStreamPlayer ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html),
  [progress report](https://godotengine.org/article/progress-report-web-export-in-4-3/),
  [ProjectSettings](https://docs.godotengine.org/en/4.4/classes/class_projectsettings.html)).
- Limites do modo Sample, segundo a doc: "audio effects aren't yet implemented for samples"; sem
  reverb/doppler, sem áudio procedural. O modo **Stream** tem tudo, mas "adds latency, especially
  without threads". `audio/driver/output_latency.web` é 50 ms por padrão (15 ms no desktop)
  ([ProjectSettings](https://docs.godotengine.org/en/4.4/classes/class_projectsettings.html)).
- O que o modo Sample suporta (lido em
  [library_godot_audio.js](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/js/libs/library_godot_audio.js)):
  start/stop/pausa, `pitch_scale` (`godot_audio_sample_update_pitch_scale`), volume por player
  (`godot_audio_sample_set_volumes_linear`) e volume/mute de barramento. Ou seja: o crossfade
  por `volume_db`, o `pitch_scale` do combo pentatônico, o limite de vozes e os volumes das
  Opções funcionam.

### Impacto no nosso código (`autoload/audio_director.gd`)

1. **Passa-baixa da Pausa e do Perigo não funciona em Sample.** O `AudioEffectLowPassFilter` é
   adicionado ao barramento Music; efeitos não existem para samples (doc acima). No Web, a música
   simplesmente não abafa.
2. **Memória e travada com música longa em Sample.** Ao registrar um sample, o Godot passa o áudio
   inteiro decodificado em float32 estéreo e o JS cria um `AudioBuffer` com ele
   (`godot_audio_sample_register_stream` no mesmo arquivo). As faixas somam ~15 min
   (`mus_horizon` 312,8 s, `mus_fractal` 173 s… medido com ffprobe, todas 44,1 kHz estéreo). Pela
   conta 44.100 × 2 canais × 4 bytes ≈ 353 KB/s, `mus_horizon` sozinha dá ~110 MB, e todas juntas
   ~320 MB, porque o `_streams` mantém os recursos carregados. A decodificação acontece na thread
   principal no primeiro `play()` da faixa (travada na troca de Região). *Isto é inferência do
   código-fonte, não medição; o blog recomenda registrar samples durante o carregamento com
   `AudioServer.register_stream_as_sample()` justamente por causa dessas travadas.*
3. **Recomendação:** no Web, pôr os dois players de música em
   `playback_type = AudioServer.PLAYBACK_TYPE_STREAM` (latência não importa para música, e o
   passa-baixa volta a funcionar porque o barramento é mixado pelo Godot) e deixar os 12 players de
   SFX em Sample (baixa latência, sem efeitos, que é o que eles já usam). Risco a testar: no build
   sem threads o mixer de Stream depende do quadro; o blog relata "garbles" em máquinas fracas e em
   taxas de quadro altas. Se engasgar, a alternativa é manter Sample, aceitar a música sem filtro no
   Web e encurtar/baixar o bitrate das faixas.
4. **`quit_game()`**: no navegador não há janela para fechar; o botão SAIR do menu deveria sumir
   quando `OS.has_feature("web")`.

### Primeiro clique

- "Some browsers restrict autoplay for audio on websites. The easiest way around this limitation
  is to request the player to click, tap or press a key/button to enable audio"
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
- O Godot cria um `AudioContext` e chama `resume_audio()` em eventos de tecla, mouse e toque
  ([display_server_web.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/display_server_web.cpp),
  [os_web.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/os_web.cpp)).
  Ou seja, não precisamos de código: o som "acorda" na primeira tecla.
- No itch, o padrão "Click to Play" já exige um clique antes de carregar; se desligar o início
  automático a doc avisa que o áudio pode ficar mudo em alguns navegadores
  ([itch](https://itch.io/docs/creators/html5)). Manter **Click to Play ligado**.
- Na prática: a música do menu que começar antes da primeira tecla fica em silêncio até ela. A
  splash (que pula com qualquer tecla) e a tela de primeiro boot já forçam essa interação.

## 4. `user://`, recordes e configurações

- `user://` no Web é `/userfs/<nome>` (com `custom_user_dir_name`, fica `/userfs/Infinity Blocks`),
  montado em IndexedDB via IDBFS do Emscripten (`persistentPaths: ['/userfs']` em
  [config.js](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/js/engine/config.js),
  `get_user_data_dir` em [os_web.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/os_web.cpp)).
- Gravação: ao fechar um arquivo aberto para escrita em `/userfs`, o Godot marca
  `idb_needs_sync`, e no próximo quadro dispara a sincronização assíncrona com o IndexedDB
  (`file_access_close_callback` e `main_loop_iterate` em os_web.cpp). O `SaveFiles` (grava `.tmp`
  e renomeia) funciona igual; o único risco é fechar a aba no mesmo instante do salvamento.
- A doc: "Users must **allow cookies** (specifically IndexedDB)", e num iframe (é o caso do itch)
  cookies de terceiros também; "Incognito/private browsing mode also prevents persistence";
  `OS.is_userfs_persistent()` diz se está persistindo, com possíveis falsos positivos
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
- IndexedDB é por origem. O itch serve o jogo num domínio de CDN compartilhado por todos os jogos
  HTML5 (o padrão hoje é `html-classic.itch.zone`, segundo fóruns do itch; o modo
  SharedArrayBuffer usa `html.itch.zone` segundo o [anúncio](https://itch.io/t/2025776/sharedarraybuffer-enabled)).
  Como o banco do Godot se chama `/userfs` e os caminhos internos levam o nome da pasta, outro jogo
  Godot no itch com a mesma `custom_user_dir_name` veria os nossos arquivos; com "Infinity Blocks"
  isso é improvável.
- Fóruns do itch relatam perda de dados locais quando o domínio de hospedagem muda e em algumas
  combinações de navegador (Safari/iOS particiona armazenamento de iframe) — *fonte secundária*,
  ex.: [save perdido a cada update](https://itch.io/t/2346400/html5-local-storage-is-lost-at-every-update),
  [storage compartilhado entre jogos](https://itch.io/t/1158456/html5-local-storage-seems-to-be-shared-between-multiple-games).
  No nosso caso os caminhos não mudam entre versões, então um update via butler não deve apagar.
- **Conclusão:** recordes, estatísticas, replays e `settings.cfg` persistem entre sessões no
  mesmo navegador, fora do modo anônimo. Vale um aviso discreto se `OS.is_userfs_persistent()` for
  falso.

## 5. Controle (gamepad)

- "Gamepads will not be detected until one of their button is pressed"; o mapeamento pode vir
  errado conforme navegador/SO/controle, e a Gamepad API exige contexto seguro (HTTPS, que o itch
  tem) ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
- O Godot escuta `gamepadconnected`/`gamepaddisconnected` e lê o mapeamento `standard`
  ([library_godot_input.js](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/js/libs/library_godot_input.js)).
- Impacto: o `InputDevices`/glifos podem mostrar teclado até o primeiro botão; os binds por
  `JOY_BUTTON_*` funcionam com controles de mapeamento padrão (Xbox/PlayStation recentes no
  Chrome). Testar Xbox e DualSense no Chrome e no Firefox.

## 6. Tela cheia

- "Browsers do not allow arbitrarily **entering full screen**"; precisa acontecer dentro de um
  callback de evento de entrada (`_input`, `_unhandled_input`)
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
- No código, `window_set_mode(FULLSCREEN ou EXCLUSIVE_FULLSCREEN)` chama `requestFullscreen` e,
  se recusado, loga "The request was denied. Remember that enabling fullscreen is only possible
  from an input callback for the Web platform." MAXIMIZED/MINIMIZED não fazem nada;
  `window_set_position` "Not supported"
  ([display_server_web.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/display_server_web.cpp)).
  Os eventos de teclado são entregues ao jogo de dentro do handler JS (há
  `flush_buffered_events` nos callbacks), por isso trocar a opção no menu de Opções funciona.
- Impacto no `Settings._apply_window()`: aplicado no `_ready()`, um `window_mode` salvo como
  tela cheia vai falhar no boot (erro no console). Escala da janela, VSync e "exclusiva" não fazem
  sentido no navegador. Recomendação: no Web, esconder a aba Vídeo (ou só modo/escala) e deixar a
  tela cheia com o botão do itch.
- Sair da tela cheia com Esc é do navegador e não dá para impedir; o jogo também recebe o Esc e
  pausa (Esc está em `pause`). Aceitável. A troca é notificada ao Godot
  (`fullscreen_change_callback`).
- `stretch/scale_mode="integer"` com viewport 640×360: num embed de 960×540 a escala fica 1×
  com bordas. **Usar embed 1280×720** (2×) ou "Click to launch in fullscreen".

## 7. Foco e teclas capturadas pelo navegador

- O Godot registra `keydown`/`keyup` **no canvas** e chama `evt.preventDefault()` em todos
  ([library_godot_input.js](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/js/libs/library_godot_input.js)).
  Com o canvas focado, setas e espaço não rolam a página do itch. A opção
  `html/focus_canvas_on_start` (padrão `true`) foca o canvas ao iniciar, e o clique no canvas
  devolve o foco (opções em [export_plugin.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/export/export_plugin.cpp)).
  Se o jogador clicar fora do iframe, as teclas voltam para a página (e rolam); a doc do itch
  oferece "Enable scrollbars" desligado por padrão ([itch](https://itch.io/docs/creators/html5)).
- Atalhos que a página **não consegue** bloquear no Chrome: Ctrl+W, Ctrl+T, Ctrl+N, Ctrl+Tab,
  Ctrl+PageUp/PageDown (fontes secundárias: [bug do Firefox citando o Chrome](https://bugzilla.mozilla.org/show_bug.cgi?id=1490665),
  [lista no public-webapps](https://lists.w3.org/Archives/Public/public-webapps-github/2016Jan/0255.html)).
  Os nossos binds padrão usam Ctrl sozinho (girar anti-horário) e Shift (hold); nenhum combina com
  W/T/N, então o padrão é seguro. Risco só se o jogador remapear algo para W/T/N e segurar Ctrl.
- Ctrl+R (reload) e F5 são bloqueáveis e o Godot já faz `preventDefault`; o nosso `restart` é R.
- Aba em segundo plano: o navegador pausa o jogo e o `_process` para
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)). Janela sem
  foco mas visível continua rodando; vale pausar a Partida em `NOTIFICATION_APPLICATION_FOCUS_OUT`
  se ainda não pausamos.

## 8. Navegador de celular

- Roda, mas mais lento que nativo; a doc sugere feature tags para reduzir configurações
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
- Sem controles de toque, o jogo não é jogável no celular (só com teclado/controle Bluetooth). No
  itch, **não marcar "Mobile friendly"**: assim o visitante móvel vê um aviso de que pode não
  funcionar ([itch](https://itch.io/docs/creators/html5)).
- Dá para detectar e mostrar uma tela "use um computador": o Godot expõe as feature tags
  `web_android` e `web_ios` (lidas do `userAgent` em
  [library_godot_os.js](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/js/libs/library_godot_os.js)).
- Com música em Sample (seção 3), a memória pode derrubar a aba no iOS; mais um motivo para
  Stream na música.

## 9. Publicar no itch

1. **Preset Web** (`export_presets.cfg`): template sem threads, `export_path="build/web/index.html"`
   (a doc pede o nome `index.html`), mesmos `exclude_filter` do Windows,
   `vram_texture_compression/for_desktop=true` (padrão), PWA desligado.
2. **Zip** com o conteúdo da pasta (sem subpasta): `index.html`, `index.js`, `index.wasm`,
   `index.pck`, `index.png`, `index.icon.png`, `index.apple-touch-icon.png`,
   `index.audio.worklet.js`, `index.audio.position.worklet.js` (lista real da exportação de
   teste). Não renomear arquivos ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html)).
3. **butler:** `butler push build/web usuario/infinity-blocks:html5 --userversion X.Y.Z` (aceita
   pasta ou zip). O nome do canal só infere tags de win/linux/mac/android; para HTML5, depois do
   primeiro push é preciso, no Edit game, marcar o upload como jogável no navegador (a doc chama de
   "HTML5 / Playable in browser") e trocar o Kind of project para **HTML**
   ([butler: pushing](https://itch.io/docs/butler/pushing.html)). Isso conflita com a página atual
   (Downloadable, upload Windows): no itch a página fica tipo HTML e o upload Windows continua
   disponível para download. Canal beta: `html5-beta`, como no `release.yml`.
4. **Embed options** ([itch](https://itch.io/docs/creators/html5)): "Embed in page", viewport
   **1280×720**; **Fullscreen button** ligado; **Click to Play** ligado (padrão); **Mobile
   friendly** desligado; **Enable scrollbars** desligado; **SharedArrayBuffer support**
   desligado.
5. Primeira publicação: abrir com o DevTools (F12) e conferir console (erros de WebGL/JS), aba
   Rede (`content-encoding` do `.wasm`/`.pck`), Application → IndexedDB (`/userfs`).

## 10. Testar localmente

- Não abre por `file://`. A doc manda usar o `serve.py` do repositório do Godot
  ([doc 4.4](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html),
  [serve.py](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/web/serve.py)):
  `python serve.py -n -p 8060 --root build/web`. Ele já manda COOP `same-origin`, COEP
  `require-corp` e CORS, então serve para os dois builds. Para o build sem threads qualquer
  servidor estático serve (`python -m http.server` também), desde que `.wasm` saia como
  `application/wasm`.
- O editor também tem "Remote Debug → Run in Browser" quando há template Web instalado no
  `%APPDATA%\Godot\export_templates\4.4.1.stable` (hoje só há o do Windows; o
  `install_templates.sh` extrairia também os dois `web_nothreads_*.zip`).
- **O que eu não consegui fazer:** subir o servidor local para abrir o build num navegador; a
  permissão foi negada nesta sessão. A exportação em si funcionou (Godot 4.4.1 headless, saída 0).
- Roteiro manual (para o `manual-tests.md` na fatia de implementação): carregar no Chrome, Firefox
  e Edge; som só depois da 1ª tecla; música troca com crossfade entre Regiões sem travar; Pausa e
  Perigo abafam (só se música em Stream); setas/espaço não rolam a página; recorde → F5 → recorde
  continua; aba anônima → aviso/sem persistência; controle detectado após 1º botão; botão de tela
  cheia do itch + Esc; aba em segundo plano pausa.

## 11. CI

- **Viável no CI atual.** Um job `build-web` em `ubuntu-latest` reaproveita
  `tools/ci/install_godot.sh` e o `.tpz` em cache; precisa só que `install_templates.sh` também
  extraia `templates/web_nothreads_release.zip` (e o debug), e de um preset "Web". Exportar Web
  não exige cabeçalhos nem navegador.
- Envio: o job `itch` do `release.yml` ganha um segundo `butler push` para `:html5` (ou
  `:html5-beta`), com o mesmo `BUTLER_API_KEY`.
- Fumaça: o `build_windows.sh` roda o `.exe` em headless; no Web não há equivalente direto. Uma
  opção é Playwright com Chromium headless (WebGL2 via software) servindo a pasta e esperando a
  linha `Infinity Blocks vX.Y.Z` no console. Funciona em teoria, mas é frágil; sugiro começar sem
  fumaça Web e checar só que os 9 arquivos existem e que o `.pck` tem o tamanho esperado.

## Recomendações para a fatia de implementação

1. Preset Web sem threads, `install_templates.sh` extraindo os `web_nothreads_*`, script
   `tools/build_web.sh`, canal `html5`/`html5-beta` no `release.yml`.
2. `AudioDirector`: música em `PLAYBACK_TYPE_STREAM` quando `OS.has_feature("web")`; SFX em
   Sample. Testar engasgo; plano B: música sem filtro no Web.
3. `Settings`/Opções: no Web, não aplicar modo de janela no boot e esconder Vídeo → modo/escala/
   VSync; esconder SAIR no menu.
4. Aviso se `OS.is_userfs_persistent()` for falso; tela "jogue no computador" com
   `web_android`/`web_ios`.
5. itch: embed 1280×720, Fullscreen button, Click to Play, sem Mobile friendly, sem
   SharedArrayBuffer.

## Fontes

- Godot 4.4 — Exporting for the Web: https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html
- Godot 4.4 — ProjectSettings: https://docs.godotengine.org/en/4.4/classes/class_projectsettings.html
- Godot blog — Web export in 4.3: https://godotengine.org/article/progress-report-web-export-in-4-3/
- Código Godot 4.4.1 (`platform/web/`): https://github.com/godotengine/godot/tree/4.4.1-stable/platform/web
  (`export/export_plugin.cpp`, `export/export_plugin.h`, `os_web.cpp`, `display_server_web.cpp`,
  `js/libs/library_godot_audio.js`, `js/libs/library_godot_input.js`, `js/libs/library_godot_os.js`,
  `js/libs/library_godot_display.js`, `js/engine/config.js`, `serve.py`)
- itch.io — Uploading HTML5 games: https://itch.io/docs/creators/html5
- itch.io — SharedArrayBuffer support (anúncio do admin, 2022): https://itch.io/t/2025776/sharedarraybuffer-enabled
- butler — Pushing builds: https://itch.io/docs/butler/pushing.html
- Secundárias (fórum/bugs): https://itch.io/t/2346400/html5-local-storage-is-lost-at-every-update,
  https://itch.io/t/1158456/html5-local-storage-seems-to-be-shared-between-multiple-games,
  https://bugzilla.mozilla.org/show_bug.cgi?id=1490665,
  https://lists.w3.org/Archives/Public/public-webapps-github/2016Jan/0255.html
