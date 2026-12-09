# Atualizar o Godot 4.4.1 para a última estável: o que ganha e o que quebra

Pesquisa do ticket #28, feita em 2026-12-08. As fontes são primárias: godotengine.org, docs.godotengine.org, o código-fonte do Godot nas tags `-stable`, os releases do gdUnit4, e as páginas de requisitos do Google Play e da Apple. Além da leitura, rodei a versão nova numa **cópia** do projeto (seção 4).

## 1. Qual é a última estável

**Godot 4.7.2-stable, de 18/08/2026.** É a que aparece em godotengine.org/download e está marcada como "Latest" no GitHub. Não há 4.8 estável. A 4.8 só existe como dev: o CI do gdUnit4 roda na 4.8.dev7.

| Versão | Data | Tipo |
|---|---|---|
| 4.5 | 15/09/2025 | feature |
| 4.5.1 / 4.5.2 | 15/10/2025 / 19/03/2026 | manutenção |
| 4.6 | 26/01/2026 | feature |
| 4.6.1 / 4.6.2 / 4.6.3 | 16/02, 01/04, 20/05/2026 | manutenção |
| 4.7 | 18/06/2026 | feature |
| 4.7.1 / **4.7.2** | 14/07 / **18/08/2026** | manutenção |

Segundo as notas da 4.7.2, não há incompatibilidade conhecida com a 4.7.1.

Fontes: <https://godotengine.org/download/windows/>, <https://github.com/godotengine/godot/releases>, <https://godotengine.org/blog/release/>, <https://godotengine.org/article/maintenance-release-godot-4-7-2/>.

## 2. O que ganha para os portes

### Android: é o ganho decisivo

O Google Play passou a exigir, desde **31/08/2026**, que apps novos e atualizações tenham **target API 36**. A extensão vai até 01/11/2026, e essa data já passou. Desde 01/11/2025 também exige **páginas de memória de 16 KB** para apps com target Android 15 ou superior.

| | 4.4.1-stable | 4.7.2-stable |
|---|---|---|
| `targetSdk` padrão | **34** | **36** |
| `compileSdk` | 34 | 36 |
| `minSdk` | 21 | 24 |
| build-tools | 34.0.0 | 36.1.0 |
| Android Gradle Plugin | 8.2.0 | 8.6.1 |
| Gradle (wrapper) | — | 8.11.1 |
| Kotlin | 1.9.20 | 2.1.21 |
| JDK | 17 | 17 (a doc aceita mais novo) |
| NDK (`config.gradle`) | 23.2.8568313 | 29.0.14206865 |
| Páginas de 16 KB | não | sim, "out of the box" desde a 4.5 |

A página de export Android da doc 4.7 lista outros números: Platform 35, Build-Tools 35.0.1 e NDK r28b. Ela está atrás do `config.gradle` da tag 4.7.2. Na hora de instalar o SDK, vale o que está no código.

Conclusão: **com a 4.4.1 não dá para publicar no Google Play hoje.** O target padrão é 34 e o build não tem 16 KB. Subir o target à mão num build Gradle da 4.4.1 compilaria contra o SDK 34, e eu não testei isso. A 4.7.2 resolve os dois pontos de fábrica.

Fontes:
- <https://raw.githubusercontent.com/godotengine/godot/4.4.1-stable/platform/android/java/app/config.gradle>
- <https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/platform/android/java/app/config.gradle>
- <https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/platform/android/java/gradle/wrapper/gradle-wrapper.properties>
- <https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html>
- <https://godotengine.org/releases/4.5/> (16 KB)
- <https://developer.android.com/google/play/requirements/target-sdk>

Outros ganhos para Android:
- 4.5: opção de edge-to-edge.
- 4.6: o layout do projeto Gradle virou o padrão do Android Studio (`src/main/...`).
- 4.7: splash editável sem build Gradle.

Fontes: <https://godotengine.org/releases/4.5/>, <https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.6.html>, <https://godotengine.org/releases/4.7/>.

### iOS: ganho moderado, não verificado

Desde 28/04/2026, a App Store exige build com **Xcode 26 ou superior e SDK do iOS 26**. Desde 09/09/2026, também exige deployment target iOS 13 ou superior.

O Godot exporta um projeto Xcode, e quem compila é o Xcode do Mac. Então o requisito de SDK é atendido pelo Xcode usado, em qualquer versão do Godot. O `min_ios_version` padrão na 4.4.1 é 14.0, que já cumpre o iOS 13.

Nenhuma nota de release da 4.5, 4.6 ou 4.7 cita Xcode 26, iOS 26 ou Liquid Glass/Icon Composer. A doc de export iOS 4.7 também não fixa versão de Xcode. Há relatos no fórum de problemas com Xcode 26.4 até na 4.6.2. **Não verificado: não tenho Mac.** A versão mais nova traz mais correções de toolchain Apple, mas nenhuma fonte oficial garante "Xcode 26 só funciona a partir da versão X".

Fontes:
- <https://developer.apple.com/news/upcoming-requirements/>
- <https://raw.githubusercontent.com/godotengine/godot/4.4.1-stable/platform/ios/export/export_plugin.cpp>
- <https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html>
- <https://forum.godotengine.org/t/godot-4-6-2-xcode-26-4-physical-ios-device-launch-fails/138380>

### Web: ganho pequeno

- Comparei o `web_nothreads_release.zip` dos templates oficiais:

  | | 4.4.1 | 4.7.2 | Variação |
  |---|---|---|---|
  | `godot.wasm` descomprimido | 43,7 MB | 39,5 MB | −9,6% |
  | zip | 9,59 MB | 10,25 MB | +7% |

  Na prática, o tamanho baixado com gzip fica parecido. O zip da 4.4.1 é o template oficial que estava em cache local; o da 4.7.2 veio do `.tpz` conferido por SHA-512.
- WebAssembly SIMD vem ligado desde a 4.5.
- Single-thread e áudio por **samples** (Web Audio) continuam o padrão desde a 4.3, sem mudança até a 4.7.
- Atenção, isto vale nas duas versões: no modo samples **efeitos de bus não se aplicam**. O lowpass que o `AudioDirector` põe no bus Music (`autoload/audio_director.gd:51-55`) não soaria na Web, a menos que se use `Default Playback Type.web = Stream`.

Fontes: <https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html>, <https://godotengine.org/releases/4.5/>.

### macOS

- Builds universais (arm64 + x86_64) já existiam e continuam.
- 4.5: embedding do jogo no editor.
- 4.7: saída HDR.
- Nada nas notas muda assinatura ou notarização.

Fontes: <https://godotengine.org/releases/4.5/>, <https://godotengine.org/releases/4.7/>.

### Toque e entrada

- 4.7: nó **VirtualJoystick** nativo (Fixed, Dynamic, Following). Útil para um porte mobile.
- 4.5: controles migrados para **SDL3** no desktop. Na 4.7, também no iOS. Isso traz mais mapeamentos corretos de controle, mas pode mudar a numeração de botões em controles exóticos.
- 4.7: teclado e mouse ganham IDs de dispositivo próprios (seção 3).

Fontes: <https://godotengine.org/releases/4.5/>, <https://godotengine.org/releases/4.7/>.

### Windows (o porte atual)

- Os testes rodaram muito mais rápido, mas a comparação mistura duas mudanças. Com Godot 4.4.1 e gdUnit4 5.1.1, a suíte levou **56 s**; com Godot 4.7.2 e gdUnit4 6.2.3, **4,8 s**.
- Ponto contra: o `.exe` exportado cresceu de **97,5 MB para 109,3 MB** (+12%). O `.pck` ficou igual: 16,49 MB contra 16,44 MB.

## 3. O que quebra ou muda neste código

Cruzei os guias oficiais de migração com o código do repositório:
- 4.4 → 4.5: <https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.5.html>
- 4.5 → 4.6: <https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.6.html>
- 4.6 → 4.7: <https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.7.html>

### Quebra de verdade: só o gdUnit4

- Temos **gdUnit4 5.1.1** (`addons/gdUnit4/plugin.cfg:5`). Pela tabela do README do gdUnit4, a linha 5.x só suporta Godot 4.3, 4.4 e 4.4.1.
- Na 4.6, `FileAccess.get_as_text(skip_cr)` perdeu o parâmetro. O gdUnit4 5.1.1 chama `file.get_as_text(true)` em `addons/gdUnit4/src/core/GdUnitFileAccess.gd:197`. O resultado é um parse error que derruba o plugin inteiro e os 27 arquivos de teste (seção 4).
- A correção é trocar para **gdUnit4 v6.2.3** (01/11/2025). A linha 6.2.x suporta Godot 4.5 a 4.7.1, e passou limpa na 4.7.2.
- A linha 6.x **não roda em 4.4**. A troca do addon e a troca do Godot têm de ir no mesmo PR.
- O master (v7.0.0) já mira 4.7 e 4.8.

Fontes: <https://github.com/MikeSchulze/gdUnit4/blob/master/README.md>, <https://github.com/MikeSchulze/gdUnit4/releases>.

### Mudanças de comportamento: conferidas, sem efeito aqui

- **IDs de dispositivo de teclado e mouse (4.7).** Eventos reais de teclado agora vêm com `device = 16` (`DEVICE_ID_KEYBOARD`), e os de mouse com 32. Os binds de teclado são criados em código com `InputEventKey.new()`:
  - `game/default_bindings.gd:23` e `:43`
  - `game/bindings.gd:167`

  Rodei uma sonda na 4.7.2. `InputEventKey.new()` já nasce com `device = 16`, e um evento de teclado com device 16 casa com a ação. Na 4.4.1, os dois lados eram 0. **Os binds continuam funcionando.** Já um bind de teclado **salvo** num `.tres`/`.tscn` com `device = 0` deixaria de casar. O projeto não tem nenhum: não há seção `[input]` no `project.godot` nem `InputEventKey` em recursos. Os binds de controle usam `device = -1` (todos), em `game/bindings.gd:180`, `:184` e `game/default_bindings.gd:49`, `:58`. A captura de bind distingue o dispositivo pelo **tipo** do evento, em `game/bindings.gd:199-208`, e não pelo número. Fica uma regra: não comparar `event.device == 0` em código novo.
- **`Resource.duplicate(true)` (4.5)** agora só duplica sub-recursos internos. Todos os `duplicate(true)` do projeto são em `Dictionary`/`Array`, que não mudaram:
  - `game/bindings.gd:59`, `:104`
  - `game/records.gd:71`, `:78`
  - `game/save_files.gd:26`
  - `game/stats.gd:36`

  Nenhum é em `Resource`.
- **Setter de packed array (4.7).** Mudar um elemento não chama mais o setter da propriedade inteira. Não há propriedade com setter de tipo packed: `sim/board.gd:10` e `sim/rules/rules.gd` não têm setter.
- **Override com retorno tipado exige `return` explícito (4.7).** O `--check-only` passou em todos os `.gd` de `sim/`, `game/`, `presentation/`, `ui/` e `autoload/`.
- **Linhas sem feather de antialiasing (4.7).** `draw_line` em `presentation/board_view.gd:162` e `:164` usa largura -1 e não usa `antialiased`, então nada muda. Vale olhar a grade do tabuleiro num teste manual.
- **Foco (4.6).** O clique de mouse não força mais o contorno de foco. As telas usam `grab_focus()`:
  - `ui/main_menu.gd:24`
  - `ui/first_boot.gd:26`
  - `ui/mode_select.gd:31`
  - `ui/options_panel.gd:100`

  É uma mudança cosmética; conferir no teste manual de menus.
- **Defaults de projeto novo (4.6 e 4.7):** D3D12 no Windows, Jolt, `stretch canvas_items/expand`. Valem **só para projetos novos**. O `project.godot` fixa `gl_compatibility` e `viewport/keep/integer`.
- **`AudioStreamPlayer.area_mask` 1 → 0 (4.7).** Só afeta `audio_bus_override` em Area2D/3D, que não usamos. Os players são criados em `autoload/audio_director.gd:41` e `:47`.
- **Glow, AStar, RichTextLabel.add_image, TileMapLayer, Navigation, Jolt:** nada disso é usado.

### Arquivos que mudam sozinhos (diff de ruído, não quebra)

- **`.import` (27 arquivos do jogo, mais os do addon).** A reimportação acrescenta parâmetros novos com valor padrão:
  - PNG: `compress/uastc_level`, `compress/rdo_quality_loss`, `process/channel_remap/*`.
  - TTF: `modulate_color_glyphs=false`.
  - `locale/strings.csv.import`: `unescape_keys=false`, `unescape_translations=true`.

  O CSV não tem nenhuma `\`, então o escape não muda nada. O `hinting=0` explícito da fonte protege do novo padrão de hinting (1 → 3) da 4.7.
- **`.tscn` (9 cenas).** A partir da 4.6, cenas salvas perdem `load_steps` e ganham IDs únicos de nó. Os arquivos continuam compatíveis nos dois sentidos, mas o diff no git fica grande. Use *Project > Tools > Upgrade Project Files* uma vez, num commit só.
- **`project.godot:15`.** `config/features` passa de `"4.4"` para `"4.7"` quando o editor salvar. Abrir o editor em headless não reescreveu nada.
- **`.uid`:** nenhuma mudança de formato entre 4.4 e 4.7. Os 303 `.uid` foram reaproveitados sem erro.
- **`export_presets.cfg`:** a exportação headless na 4.7.2 não reescreveu o arquivo, e o preset "Windows" exportou como está. Abrir o diálogo de export no editor deve acrescentar chaves novas com padrão.

### Infraestrutura: o que editar no upgrade

| Arquivo | Mudança |
|---|---|
| `tools/ci/install_godot.sh:6` | `VERSION="4.7.2-stable"` |
| `tools/ci/install_godot.sh:13` | SHA-512 do Linux: `9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65` |
| `tools/ci/install_godot.sh:18` | SHA-512 do Windows: `83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993` |
| `tools/ci/install_godot.sh:25-28` | **Risco:** se `GODOT_BIN` já aponta para um executável, ele é usado **sem conferir a versão**. Numa máquina com o 4.4.1 apontado, o CI local rodaria na versão velha em silêncio. Vale checar `--version`. |
| `tools/ci/install_templates.sh:7` | `VERSION="4.7.2-stable"` |
| `tools/ci/install_templates.sh:9` | SHA-512 do `.tpz`: `ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079` |
| `tools/ci/install_templates.sh:13-14` | Pasta `export_templates/4.7.2.stable` |
| `.github/workflows/ci.yml:28,30` | Chave de cache `godot-4.7.2-stable-…` e nome do passo |
| `.github/workflows/release.yml:55,57,59` | Nome do `.tpz` em cache, chave de cache e nome do passo |
| `tools/build_windows.sh` | Nada muda: só chama os instaladores. O rcedit continua igual, e a fumaça passou na 4.7.2. |
| `tools/run_tests.sh:6` | Só a mensagem "Godot 4.4.1". Os argumentos do `runtest.sh` (`--ignoreHeadlessMode -a`) funcionaram no gdUnit4 6.2.3. |
| `addons/gdUnit4/` | Substituir pelo v6.2.3 |
| `README.md:3,16`, `docs/gdd.md:172`, `docs/manual-tests.md:8` | Texto "4.4.1" |

Os SHA-512 vêm do `SHA512-SUMS.txt` oficial em <https://github.com/godotengine/godot/releases/download/4.7.2-stable/SHA512-SUMS.txt>. Conferi o do zip Windows e o do `.tpz` com `sha512sum -c`: os dois deram OK.

## 4. Teste de verdade, numa cópia

Ambiente:
- Godot 4.7.2 console para Windows, numa pasta nova da área temporária, em modo self-contained (`._sc_`): não toca o `%APPDATA%`.
- O projeto foi copiado via `git archive HEAD` para outra pasta temporária.
- O repositório e a instalação 4.4.1 não foram alterados.

| Passo | 4.4.1 (base) | 4.7.2 + gdUnit4 5.1.1 | 4.7.2 + gdUnit4 6.2.3 |
|---|---|---|---|
| `--import` | ok | ok (*) | ok |
| `--check-only` em `sim/ game/ presentation/ ui/ autoload/` | ok | **ok** | ok |
| `--check-only` em `test/` | ok | **27 arquivos falham**: parse error do addon em `GdUnitFileAccess.gd:197` | ok |
| Suíte gdUnit4 | 238/238 em 56 s | não roda | **238/238, 0 erros, 0 falhas, 0 órfãos, em 4,8 s** |
| Rodar o jogo headless (`--quit-after 600`) | "Infinity Blocks v0.0.0" e aviso de leak no fim | — | idêntico (o mesmo aviso de leak existe na 4.4.1) |
| Export do preset "Windows" | 97,5 MB `.exe`, 16,49 MB `.pck` | — | **ok**: 109,3 MB `.exe`, 16,44 MB `.pck` |
| Fumaça do `.exe` exportado (`--quit-after 300`) | — | — | **ok**: zero `SCRIPT ERROR`/`Failed to load` |

(*) No primeiro import, a 4.7.2 reclama que `strings.*.translation` ainda não existe. A causa é a ordem do primeiro import, porque o `.translation` é ignorado pelo git; o arquivo é gerado em seguida.

Os testes golden e de hash de estado da Simulação passaram iguais, como `test/sim/state_hash_test.gd` e `test/sim/simulation_test.gd`. Ou seja, **o determinismo e os replays não mudam**, e `rules_version` não precisa subir. Isso foi verificado só no Windows; o CI no Ubuntu confirmaria o lado Linux.

Não testado:
- jogar de verdade com teclado e controle (SDL3, foco, grade);
- export Android, iOS, Web e macOS;
- abrir o editor gráfico.

## 5. Recomendação

**Atualizar, para a 4.7.2-stable, com esforço P.**

- **Por quê:** no Windows o ganho é modesto. Testes mais rápidos, correções acumuladas de três versões feature, e a linha 4.4 está sem manutenção (a última 4.4.x é a 4.4.1, de 03/2025). Para qualquer porte mobile, a atualização é **pré-requisito**. Com a 4.4.1, o Google Play recusa o app (target 34, sem 16 KB). A 4.7.2 sai com target 36 e 16 KB de fábrica.
- **Custo:** nenhuma linha de GDScript do jogo precisa mudar. O trabalho é este:
  1. trocar o addon gdUnit4 por 6.2.3;
  2. atualizar versão e SHAs nos 2 scripts de CI e as chaves e nomes nos 2 workflows;
  3. fazer um commit de reimportação (`.import`) e, opcionalmente, um de *Upgrade Project Files* (`.tscn`), separados para o diff ficar legível;
  4. atualizar os textos de README e docs.
- **Riscos:**
  - Gamepad via SDL3: o mapeamento de algum controle pode mudar. É preciso um teste manual com o controle do usuário.
  - `.exe` 12% maior.
  - Diffs grandes de `.tscn`/`.import`.
  - `install_godot.sh` aceitando um `GODOT_BIN` velho sem avisar.
  - Ninguém verificou iOS com Xcode 26.
- **Por que não a 4.8:** não há 4.8 estável. A 4.7.x tem suporte de gdUnit4 estável (6.2.x).
