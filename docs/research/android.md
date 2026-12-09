# Exportar para Android: ferramentas, assinatura e Google Play

Pesquisa do ticket #19. Data da pesquisa: 2026-12-08. Godot **4.4.1-stable**, renderer `gl_compatibility` (também no mobile), máquina Windows 11 sem Java no PATH e sem Android SDK. Nada foi instalado; os comandos abaixo são o roteiro.

Fontes primárias: docs.godotengine.org (4.4), código-fonte do Godot na tag `4.4.1-stable`, developer.android.com, support.google.com/googleplay, docs.gradle.org, itch.io/docs.

## Resumo (TL;DR)

1. **JDK 17**, não o 21. A doc do 4.4 pede OpenJDK 17, o template Gradle do 4.4.1 compila com `JavaVersion.VERSION_17` e usa **Gradle 8.2**, que **não roda em Java 21** (Gradle só roda em 21 a partir do 8.5). O JBR 21 do IntelliJ talvez sirva para o export pré-compilado (só usa `keytool`/`apksigner`), mas quebra o Gradle build — que é obrigatório para AAB/Google Play. Instale o Temurin 17.
2. **SDK** (versões que o 4.4.1 pede): `platform-tools`, `build-tools;34.0.0`, `platforms;android-34`, `cmdline-tools;latest`, `cmake;3.10.2.4988404`, `ndk;23.2.8568313`.
3. **Export pré-compilado (APK)** basta para testar no celular e para itch.io. **AAB exige Gradle build** (o editor recusa "Export AAB" sem "Use Gradle Build").
4. **Google Play exige target API 36** para apps novos desde 31/08/2026. O padrão do 4.4.1 é **34** → para a Play é preciso Gradle build com `gradle_build/target_sdk = 36` (sem garantia de que funcione liso no 4.4.1; ver riscos) ou atualizar o Godot.
5. **Arquitetura**: o 4.4.1 marca só `arm64-v8a` por padrão. Bom para APK. Para AAB, a doc recomenda deixar tudo marcado (a Play divide por aparelho).
6. **Keystore**: o debug o Godot cria sozinho; o release é seu, **fora do repositório**, com backup. Senhas não vão para `export_presets.cfg` (ficam em `.godot/export_credentials.cfg`, já ignorado) ou vêm de variáveis de ambiente.
7. **Conta pessoal nova na Play**: US$ 25 (uma vez), verificação de identidade + aparelho Android, e **teste fechado com ≥ 12 testadores por 14 dias seguidos** antes de pedir produção.
8. **Verificação de desenvolvedor Android** (sideload): vale **no Brasil desde 30/09/2026**, mas só para instalações vindas de lojas participantes (Play, Galaxy Store etc.). APK baixado do itch e `adb install` **não** são afetados agora; expansão global em 2027.
9. **itch.io** aceita APK; `butler push` com canal contendo `android` marca a plataforma. Há relatos de APK virando `.zip` — conferir após o push.
10. **CI (GitHub Actions)**: viável — o runner Ubuntu já tem JDK 17, build-tools 34 e android-34; keystore em base64 num secret + `GODOT_ANDROID_KEYSTORE_RELEASE_*`.

---

## 1. Java (JDK): 17 ou o JBR 21?

| Fato | Fonte |
|---|---|
| A doc do 4.4 pede **OpenJDK 17** (sugere Temurin/Adoptium). | [Exporting for Android (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html) |
| O template Gradle do 4.4.1 declara `javaVersion: JavaVersion.VERSION_17` e `androidGradlePlugin: '8.2.0'`. | [`platform/android/java/app/config.gradle` @ 4.4.1-stable](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/java/app/config.gradle) |
| O wrapper é **Gradle 8.2** (`gradle-8.2-bin.zip`). | [`gradle-wrapper.properties` @ 4.4.1-stable](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/java/gradle/wrapper/gradle-wrapper.properties) |
| Gradle **roda** em Java 17 desde 7.3 e em Java 21 **só desde 8.5**. | [Gradle compatibility matrix](https://docs.gradle.org/current/userguide/compatibility.html) |
| O editor usa `export/android/java_sdk_path` (padrão: `JAVA_HOME`) para achar `bin/java` e `bin/keytool`. | [`platform/android/export/export.cpp`](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/export/export.cpp), [`export_plugin.cpp`](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/export/export_plugin.cpp) |

**Conclusão**: o JBR 21 (`C:\Program Files\JetBrains\IntelliJ IDEA Community Edition 2024.3.2.2\jbr`, verificado: `openjdk 21.0.5`, tem `keytool.exe`) **não serve para o Gradle build** (Gradle 8.2 + Java 21 = erro de versão). Para o export pré-compilado provavelmente funcionaria (o Godot só chama `keytool` e o `apksigner` das build-tools), mas isso é inferência, não está documentado. Também não convém apontar para uma JDK que muda quando o IntelliJ atualiza. **Instalar Temurin 17.**

## 2. Android SDK: pacotes e versões exatas

A doc do 4.4 lista ([fonte](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)):

- Platform-Tools **34.0.0 ou mais nova**
- Build-Tools **34.0.0**
- Android SDK Platform **34**
- Command-line Tools **latest**
- CMake **3.10.2.4988404**
- NDK **r23c (23.2.8568313)**

Batem com o código: `compileSdk: 34`, `targetSdk: 34`, `buildTools: '34.0.0'`, `ndkVersion: '23.2.8568313'` em `config.gradle`; `DEFAULT_TARGET_SDK_VERSION = 34` em `export_plugin.cpp`. O `app/build.gradle` do template declara `ndkVersion`, então o Gradle build pode reclamar sem esse NDK. Para o **export pré-compilado** bastam `platform-tools` (adb) e `build-tools` (o `apksigner`); o Godot escolhe a pasta de build-tools igual ao target SDK, ou outra entre 28 e 34 ([`get_apksigner_path`](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/export/export_plugin.cpp)).

Caminho padrão do SDK que o Godot assume no Windows: `%LOCALAPPDATA%\Android\Sdk` (ou `ANDROID_HOME`, se definido) — `get_default_android_sdk_path()` em `export.cpp`.

Min SDK: o template pré-compilado do 4.4.1 tem `minSdk: 21` (OpenGL/Compatibility); o padrão mostrado no preset é 24 (`VULKAN_MIN_SDK_VERSION`), e só dá para mudar com Gradle build.

## 3. Como obter cada ferramenta nesta máquina (sem instalar agora)

IDs do winget conferidos com `winget search` em 2026-12-08:

```powershell
# 1) JDK 17 (Temurin) — define JAVA_HOME pelo instalador MSI
winget install --id EclipseAdoptium.Temurin.17.JDK -e

# 2a) Caminho leve: só command-line tools (sem Android Studio)
#     Baixar commandlinetools-win_latest.zip em https://developer.android.com/studio#command-line-tools-only
#     e extrair de modo que fique: %LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat
$sdk = "$env:LOCALAPPDATA\Android\Sdk"
& "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root=$sdk --licenses
& "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" --sdk_root=$sdk "platform-tools" "build-tools;34.0.0" "platforms;android-34" "cmdline-tools;latest" "cmake;3.10.2.4988404" "ndk;23.2.8568313"

# 2b) Alternativa: Android Studio (GUI do SDK Manager, traz JBR próprio — também 21, não usar no Godot)
winget install --id Google.AndroidStudio -e

# (opcional) adb avulso — mas o Godot procura o adb em <sdk>\platform-tools, então prefira o do sdkmanager
winget install --id Google.PlatformTools -e
```

Depois, no Godot: **Editor > Editor Settings > Export > Android**:
- `Java SDK Path` = pasta do Temurin 17 (ex.: `C:\Program Files\Eclipse Adoptium\jdk-17.x.y-hotspot`)
- `Android SDK Path` = `%LOCALAPPDATA%\Android\Sdk` (caminho expandido)

Templates: os do Android já vêm no `.tpz` completo do 4.4.1 (`android_debug.apk`, `android_release.apk`, `android_source.zip`). O `tools/ci/install_templates.sh` hoje só extrai os do Windows; para Android ele precisaria extrair também esses três arquivos. Na máquina já existe `%APPDATA%\Godot\export_templates\4.4.1.stable` (instalado pelo script, só Windows).

## 4. Export pré-compilado vs Gradle build

| | Pré-compilado (padrão) | Gradle build |
|---|---|---|
| Saída | só **APK** | APK ou **AAB** |
| Precisa | JDK + build-tools + platform-tools | tudo + Gradle (baixado pelo wrapper) + NDK/CMake/platform |
| Muda min/target SDK | não | sim (`gradle_build/min_sdk`, `gradle_build/target_sdk`) |
| Arquivos no projeto | nenhum | **Project > Install Android Build Template** cria `res://android/` (projeto Gradle em `res://android/build`) |
| Uso | testar no celular, itch.io | Google Play, plugins Android |

- "Export AAB" só é válido com "Use Gradle Build" — erro literal no código: `"Export AAB" is only valid when "Use Gradle Build" is enabled.` ([`export_plugin.cpp`](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/export/export_plugin.cpp)).
- Doc do Gradle build: [Gradle builds for Android (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/android_gradle_build.html). Pastas de assets que começam com `_` não entram no APK gerado.
- A pasta `android/` é gerada a partir dos templates e pode ser reinstalada; o `.gitignore` padrão que o Godot 4 cria ignora `/android/`. Este repo ainda não ignora — decidir quando adotar Gradle (versionar só se houver customização).

## 5. Keystores (debug e release)

**Debug**: o Godot gera sozinho, na primeira vez, `debug.keystore` na pasta de dados do editor (`%APPDATA%\Godot\keystores\`), com `keytool -genkey ... -storepass android -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000` e grava em `export/android/debug_keystore*` nas Editor Settings ([`_create_editor_debug_keystore_if_needed`](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/android/export/export_plugin.cpp)). Não precisa fazer nada. Ainda não existe nesta máquina.

**Release** (comando da doc):

```powershell
keytool -v -genkey -keystore infinity-blocks.keystore -alias infinityblocks -keyalg RSA -validity 10000
```

Regras da doc ([fonte](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)):
- Senha só com letras e números (caracteres especiais podem quebrar).
- **Senha do keystore e da chave precisam ser iguais** (limitação atual do Godot).
- No preset: `keystore/release` (caminho), `keystore/release_user` (alias), `keystore/release_password`; desmarcar **Export With Debug**.
- Variáveis de ambiente que sobrescrevem o preset: `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER`, `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` (e `..._DEBUG_...`).

**Onde guardar**: fora do repositório (ex.: `%USERPROFILE%\.android-keys\infinity-blocks.keystore`) + backup offline (gerenciador de senhas/cofre com o arquivo e a senha). Perder a chave = não conseguir atualizar o app fora da Play e não conseguir registrar o pacote na verificação de desenvolvedor ("If you lose your signing key you won't be able to register your packages" — [FAQ](https://developer.android.com/developer-verification/guides/faq)). Na Play, com **Play App Signing**, essa chave vira a *upload key* (recuperável via suporte), e a chave de assinatura final fica com o Google. No Godot 4 as opções sensíveis do preset (senhas) vão para `.godot/export_credentials.cfg`, que já está no `.gitignore` deste repo (`.godot/` e `export_credentials.cfg`). Nunca commitar `*.keystore`/`*.jks` — vale adicionar ao `.gitignore` quando a feature for implementada.

## 6. APK vs AAB e arquiteturas

- Apps enviados à Google Play desde agosto/2021 precisam ser **AAB**; enviar qualquer formato exige keystore não-debug ([doc Godot](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)).
- APK: para itch, site próprio, `adb install`.
- ABIs no 4.4.1: `armeabi-v7a`, `arm64-v8a`, `x86`, `x86_64`; **só `arm64-v8a` vem marcado por padrão** (`is_default = abi == "arm64-v8a"` em `export_plugin.cpp`). A doc: v7 roda em aparelho v8, não o contrário; para AAB não desmarcar (a Play divide por aparelho). Recomendação: APK de teste/itch = `arm64-v8a` (cobre praticamente todos os celulares atuais; inferência); AAB = `arm64-v8a` + `armeabi-v7a` (+ x86_64 se quiser emulador/Chromebook).

## 7. Instalar no aparelho para testar

1. No celular: **Configurações > Sobre o telefone > tocar 7× em "Número da versão"** → Opções do desenvolvedor → ativar **Depuração USB** (ou **Depuração sem fio**, Android 11+). Ver [Run apps on a hardware device](https://developer.android.com/studio/run/device) e [adb](https://developer.android.com/tools/adb).
2. Pelo editor: com o aparelho conectado, aparece o ícone Android no **Remote Deploy / One-click deploy** (usa o preset com "Runnable" marcado e o keystore debug).
3. Pela linha de comando:
   ```powershell
   $adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
   & $adb devices
   & $adb install -r build\android\infinity-blocks.apk   # -r reinstala mantendo dados
   # sem fio (Android 11+): Depuração sem fio > Parear com código
   & $adb pair <ip>:<porta-de-pareamento>
   & $adb connect <ip>:<porta>
   ```
4. Arquivo direto: copiar o `.apk` para o celular (USB, Drive, link do itch) e abrir; o Android pede para permitir "instalar apps desconhecidos" para o app que abriu o arquivo.
- Erro "Could not install to device": desinstalar a versão com mesmo package name assinada com outra chave (debug ↔ release) ([doc Godot](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)).
- `adb install` continua isento da verificação de desenvolvedor ([FAQ](https://developer.android.com/developer-verification/guides/faq)).

## 8. Distribuição

### itch.io
- `butler push <dir|arquivo> fepremazzi/infinity-blocks:android` — canal contendo `android` é marcado como app Android ([Pushing builds](https://itch.io/docs/butler/pushing.html)).
- butler aceita **arquivo único**; quem baixa pelo site recebe o arquivo direto, sem zip ([Single files](https://itch.io/docs/butler/single-files.html)). Porém há relatos de APK enviado via butler aparecendo como `.zip` ([fórum itch](https://itch.io/t/2481135/uploading-apk)) → **conferir baixando no celular**; se zipar, subir o APK pela página web.
- Sem taxa. O jogador instala por sideload; até a expansão global de 2027, a verificação de desenvolvedor não afeta downloads diretos (ver 8.3).

### Google Play
- **Taxa**: US$ 25, uma vez. Conta pessoal: pode exigir documento oficial e cartão no nome legal; o dono precisa **verificar acesso a um aparelho Android** pelo app Play Console ([Play Console Help 6112435](https://support.google.com/googleplay/android-developer/answer/6112435)).
- **Teste fechado (contas pessoais criadas após 13/11/2023)**: pelo menos **12 testadores** opt-in **continuamente nos últimos 14 dias** antes de pedir acesso à produção ([Play Console Help 14151465](https://support.google.com/googleplay/android-developer/answer/14151465)).
- **Target API**: a partir de **31/08/2026**, apps novos e updates precisam mirar **Android 16 (API 36)**; extensão possível até 01/11/2026 (que já passou em 2026-12-08). Apps existentes precisam de ≥ API 35 para continuar visíveis a novos usuários em Android mais novo ([Target API requirements](https://developer.android.com/google/play/requirements/target-sdk)).
  - **Impacto**: o 4.4.1 usa target 34 por padrão → para a Play: Gradle build + `gradle_build/target_sdk=36` + `sdkmanager "platforms;android-36"` (provável) ou atualizar o Godot para uma versão que já mire 35/36. **Risco não testado**: o template do 4.4.1 compila com `compileSdk 34`/AGP 8.2; targetSdk 36 implica mudanças de comportamento do Android 15/16 (edge-to-edge obrigatório etc.). Precisa de um spike antes de prometer Play.
- AAB assinado com a *upload key*; Play App Signing também registra o app automaticamente na verificação de desenvolvedor ([FAQ](https://developer.android.com/developer-verification/guides/faq)).

### 8.3 Verificação de desenvolvedor Android (sideload)
- Fonte: [developer.android.com/developer-verification](https://developer.android.com/developer-verification), [guia](https://developer.android.com/developer-verification/guides), [FAQ](https://developer.android.com/developer-verification/guides/faq).
- **30/09/2026**: proteções ativas em **Brasil**, Indonésia, Singapura e Tailândia, em aparelhos certificados Android 8+, **só para instalações a partir de lojas participantes**: Google Play, HONOR App Market, OPPO App Market, Galaxy Store, Palm Store, V-Appstore, Xiaomi GetApps.
- Sideload direto (site, itch) e lojas fora da lista: **ainda não afetados**; expansão global em **2027**.
- `adb install` **nunca** exige verificação (nem a espera de 24 h do "advanced flow").
- Opções: **Full distribution** (Android Developer Console, US$ 25, documento), **Limited distribution** (grátis, sem documento, até **50 aparelhos**), ou sem registro (usuário ativa o *advanced flow*: modo dev, reinício, espera de 1 dia, biometria).
- Quem tem conta Play usa a Play Console para registrar também apps distribuídos fora da Play.
- Implicação: para itch em 2027+, ou registrar o pacote (precisa da chave release → guardar bem) ou os jogadores precisarão do advanced flow.

## 9. GitHub Actions (o que daria para fazer)

- Runner `ubuntu-24.04` já tem: JDK 17 (padrão, `JAVA_HOME_17_X64`), Android SDK em `ANDROID_HOME=/usr/local/lib/android/sdk`, **build-tools 34.0.0**, **android-34**, platform-tools, cmdline-tools; **não** tem NDK 23 (tem 27/29/30) ([runner image Ubuntu 24.04](https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md)). Para o export pré-compilado isso basta; para Gradle, `sdkmanager "ndk;23.2.8568313"`.
- `actions/setup-java@v4` com `distribution: temurin`, `java-version: 17` deixa explícito.
- O Godot headless lê `JAVA_HOME`/`ANDROID_HOME` como padrão das Editor Settings quando cria o arquivo de settings (`export.cpp`), então no CI basta exportar as variáveis.
- Templates: estender `tools/ci/install_templates.sh` para extrair `android_debug.apk`, `android_release.apk` e `android_source.zip` do `.tpz` (mesmo SHA-512).
- Keystore como secret (esboço, não testado):
  ```yaml
  - uses: actions/setup-java@v4
    with: { distribution: temurin, java-version: '17' }
  - name: Keystore
    run: echo "$ANDROID_KEYSTORE_B64" | base64 -d > "$RUNNER_TEMP/release.keystore"
    env: { ANDROID_KEYSTORE_B64: '${{ secrets.ANDROID_KEYSTORE_B64 }}' }
  - name: Export APK
    env:
      GODOT_ANDROID_KEYSTORE_RELEASE_PATH: ${{ runner.temp }}/release.keystore
      GODOT_ANDROID_KEYSTORE_RELEASE_USER: ${{ secrets.ANDROID_KEY_ALIAS }}
      GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD: ${{ secrets.ANDROID_KEY_PASSWORD }}
    run: godot --headless --export-release "Android" build/android/infinity-blocks.apk
  ```
  Depois: `butler push` (canal `android`) com `BUTLER_API_KEY` em secret, como no fluxo Windows; ou upload do AAB para a Play via API (fora do escopo).
- Gerar o base64 localmente: `[Convert]::ToBase64String([IO.File]::ReadAllBytes("...keystore")) | Set-Clipboard`.

## 10. Recomendação de sequência

1. Instalar Temurin 17 + cmdline-tools + pacotes do SDK (seção 3); configurar Editor Settings.
2. Criar preset Android (pré-compilado, APK, `arm64-v8a`, debug keystore automático) → testar via one-click deploy / `adb install -r`. Checar toque, aspect ratio retrato, áudio, desempenho com `gl_compatibility`.
3. Criar keystore release fora do repo; APK release no itch (canal `android`); conferir que não vira zip.
4. Só então decidir Play: spike de Gradle build com target 36 no 4.4.1 vs atualizar Godot; conta (US$ 25) e recrutar 12 testadores por 14 dias.

## Pontos em aberto / não verificados

- Se o 4.4.1 com `target_sdk=36` e `compileSdk 34` passa na Play e roda bem no Android 16 (precisa de spike).
- Se o export pré-compilado funciona com o JBR 21 (provável, não documentado — não recomendado).
- Comportamento atual do butler com `.apk` (docs dizem arquivo direto; fórum relata zip).
- Necessidade real do NDK/CMake no Gradle build usando o `godot-lib` pré-compilado (a doc lista; o `build.gradle` declara `ndkVersion`).
