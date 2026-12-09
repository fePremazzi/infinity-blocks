# Exportar para macOS e Linux a partir do Windows

Pesquisa do ticket #18. Pergunta: o Godot 4.4.1 no Windows exporta para macOS e Linux só com os
templates? O que falta (assinatura, notarização, bit de execução, butler, CI) e quanto custa?

Data da pesquisa: 2026-12-08. Fontes primárias: documentação do Godot 4.4, código-fonte do Godot
na tag `4.4.1-stable`, documentação e release notes da Apple, documentação e código do butler,
documentação do rcodesign, Microsoft Learn (WSL) e GitHub Docs. Onde só havia relato de fórum,
está marcado como tal.

## Resposta curta

- **Sim, dá para exportar os dois a partir do Windows só com os templates oficiais.** O `.tpz`
  4.4.1 que o `tools/ci/install_templates.sh` já baixa (e confere pelo SHA-512) contém
  `templates/macos.zip` (com `godot_macos_release.universal` e `godot_macos_debug.universal`) e
  `templates/linux_{release,debug}.{x86_64,arm64,x86_32,arm32}` (verificado com `unzip -l` no
  `.tpz` local). Falta só extrair esses arquivos também, criar os presets e ajustar uma opção de
  projeto (ETC2/ASTC, ver abaixo).
- **macOS sem gastar nada:** o Godot assina **ad-hoc** sozinho (é o padrão fora do Mac) e gera
  binário **universal** (Intel + Apple Silicon). O jogo roda, mas o Gatekeeper bloqueia na primeira
  abertura e o jogador precisa liberar em *Ajustes do Sistema > Privacidade e Segurança > Abrir
  Mesmo Assim* (no macOS 15 Sequoia o atalho Control-clique > Abrir deixou de funcionar).
- **macOS sem aviso:** precisa assinar com certificado *Developer ID* e notarizar, o que exige o
  **Apple Developer Program, US$ 99/ano** (preço local mostrado na inscrição). Dá para fazer tudo
  sem Mac com o **rcodesign** (o Godot integra) usando uma chave da App Store Connect API.
- **Linux:** export direto, x86_64 e arm64. O x86_64 dá para testar no WSL2 (WSLg) desta máquina;
  arm64 não (precisa de hardware arm64 ou de um runner `ubuntu-24.04-arm`).
- **Bit de execução:** é o único ponto traiçoeiro do Windows. Exportar para **`.zip`** pelo próprio
  Godot resolve (ele grava `0755` no zip para Mach-O/ELF), e o **butler** também marca Mach-O/ELF
  como executáveis por padrão (`--fix-permissions`, ligado por padrão).
- **CI:** não precisa de runner macOS para gerar nem para assinar/notarizar. Um runner macOS (de
  graça, o repositório é público) só serve para um teste de fumaça do `.app`.

## 1. O que vem nos templates e o que o export exige

### macOS

- Formatos de saída: `.app`, `.zip` ou `.dmg`; `.dmg` "só é suportado exportando a partir do
  macOS". — <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_macos.html>
- Arquitetura: os templates oficiais trazem só binário universal; a opção
  `binary_format/architecture` aceita `universal`, `x86_64` ou `arm64`, padrão `universal`.
  "Universal binaries for macOS support both Intel x86_64 and ARM64 (Apple Silicon)". —
  <https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformmacos.html>,
  `platform/macos/export/export_plugin.cpp` linha 452 em
  <https://github.com/godotengine/godot/blob/4.4.1-stable/platform/macos/export/export_plugin.cpp>
- Versão mínima padrão: `min_macos_version_x86_64 = 10.12`, `min_macos_version_arm64 = 11.00`
  (mesmo arquivo, linhas 466-467).
- **Obrigatório:** `application/bundle_identifier` (DNS reverso, ex. `io.itch.fepremazzi.infinityblocks`).
- **Pegadinha de textura (afeta este projeto):** para `universal` ou `arm64`, o export recusa se
  *Project Settings > Rendering > Textures > VRAM Compression > Import ETC2 ASTC* estiver desligado
  ("Cannot export for universal or arm64 if ETC2 ASTC texture format is disabled"), e para
  `universal`/`x86_64` exige S3TC/BPTC (`export_plugin.cpp` linhas 2363-2375). O `project.godot`
  hoje não liga ETC2/ASTC (padrão é desligado). Os `.import` do projeto não usam compressão VRAM em
  textura (os 28 `compress/mode=2` são todos de `.wav`), então ligar a opção só destrava a
  validação; o custo é reimportar e o `.pck` não deve mudar de forma relevante.
- Renderer: com `gl_compatibility`, o export inclui as libs do ANGLE só se o driver do macOS for
  `opengl3_angle` (`application/export_angle` = Auto; linhas 1781-1787). O padrão continua sendo
  OpenGL nativo, então não há nada a fazer.

### Linux

- Plataforma "Linux" no preset (`platform/linuxbsd/export/export.cpp` na tag 4.4.1).
- `binary_format/architecture`: os templates oficiais cobrem `x86_32`, `x86_64`, `arm32` e `arm64`.
  — <https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformlinuxbsd.html>
- Se o caminho de saída termina em `.zip`, o Godot monta o zip ele mesmo
  (`platform/linuxbsd/export/export_plugin.cpp`, `export_as_zip`). Sem `.zip`, sai
  `InfinityBlocks.x86_64` + `InfinityBlocks.pck` (ou um só arquivo com `binary_format/embed_pck`).
- Texturas: o preset Linux tem `texture_format/s3tc_bptc` (padrão true) e `etc2_astc` (padrão false)
  (`editor/export/editor_export_platform_pc.cpp`). Como o projeto não usa textura com compressão
  VRAM, o arm64 não precisa de ETC2.

## 2. macOS: assinatura, notarização e Gatekeeper

### Opções que o Godot oferece fora do Mac

No Windows/Linux o enum é `codesign/codesign = Disabled | Built-in (ad-hoc only) | rcodesign`, com
**padrão `Built-in (ad-hoc only)`**; e `notarization/notarization = Disabled | rcodesign`, padrão
`Disabled` (`export_plugin.cpp` linhas 482-526, ramo `#else` do `MACOS_ENABLED`). A doc do export:

- ad-hoc embutido "will make running an exported app easier for the end users";
- rcodesign assina com um certificado PKCS #12 (`.p12`) + senha e notariza com a App Store Connect
  API (UUID do emissor, ID da chave e arquivo da chave); o status sai com `rcodesign notary-log` e
  depois `rcodesign staple`;
- com ad-hoc, ligar `codesign/entitlements/disable_library_validation` (a doc recomenda para
  GDExtension, ad-hoc ou add-ons do usuário; este projeto não tem GDExtension, mas não custa);
- para notarizar, desligar o entitlement de *Debugging*.
— <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_macos.html>

As credenciais podem vir de variáveis de ambiente, bom para CI: `GODOT_MACOS_CODESIGN_CERTIFICATE_FILE`,
`GODOT_MACOS_NOTARIZATION_API_UUID`, `GODOT_MACOS_NOTARIZATION_API_KEY`,
`GODOT_MACOS_NOTARIZATION_API_KEY_ID` e `GODOT_MACOS_CODESIGN_CERTIFICATE_PASSWORD` (lista em
`platform/macos/doc_classes/EditorExportPlatformMacOS.xml` na tag 4.4.1). —
<https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformmacos.html>

### Por que o ad-hoc importa (Apple Silicon)

Release notes da Apple: "New in macOS 11 on Macs with Apple silicon … the operating system
enforces that any executable must be signed before it's allowed to run. There isn't a specific
identity requirement for this signature: a simple ad-hoc signature is sufficient. … This new
policy doesn't apply to translated x86 binaries running under Rosetta 2, nor does it apply to
macOS 11 running on Intel-based platforms." E: "given that these signatures do not bear any valid
identity, binaries signed this way cannot pass through Gatekeeper." —
<https://developer.apple.com/documentation/macos-release-notes/macos-big-sur-11_0_1-universal-apps-release-notes>

Ou seja: ad-hoc é o mínimo para o arm64 rodar, mas não evita o aviso do Gatekeeper. No Intel a
assinatura não é obrigatória para executar, mas o Gatekeeper avisa do mesmo jeito em app baixado.

### O que o jogador vê (app baixado do itch pelo navegador)

Tabela montada a partir de <https://docs.godotengine.org/en/4.4/tutorials/export/running_on_macos.html>
e do aviso da Apple sobre o Sequoia
(<https://developer.apple.com/news/?id=saqachfa>, 2024-08-06: "users will no longer be able to
Control-click to override when opening software that isn't signed correctly or notarized. They'll
need to visit System Settings > Privacy & Security").

| Como foi exportado | Custo | Apple Silicon | Intel |
|---|---|---|---|
| Developer ID + notarizado (rcodesign) | US$ 99/ano | abre com um "Abrir" de confirmação | igual |
| Ad-hoc (padrão do Godot no Windows) | zero | bloqueado; liberar em *Privacidade e Segurança > Abrir Mesmo Assim* (Sequoia+; antes, Control-clique > Abrir) | igual |
| Codesign desligado (só a assinatura de linker do template) | zero | precisa `xattr -dr com.apple.quarantine "Infinity Blocks.app"` no Terminal | idem (a doc não diferencia) |
| Sem assinatura nenhuma (template customizado/OSXCross) | — | não roda até remover quarentena **e** assinar com `codesign -s -` | — |

Ressalvas:

- Relatos no fórum do itch (não fonte primária) de apps Godot ad-hoc enviados com butler que dão
  "está danificado e não pode ser aberto" e só abrem com `xattr`
  (<https://itch.io/t/4592484/butler-not-setting-executable-flags-correctly-on-macos>,
  <https://itch.io/t/4943844/butler-is-not-fixing-macos-app-permissions>; no segundo a causa era um
  add-on específico). Também dizem que pelo app do itch abre normalmente. **Precisa ser validado no
  Mac do dono** com um download real pelo navegador de uma página itch restrita.
- A doc do Godot recomenda tirar o app de `Downloads` (mover para `/Applications`), porque app em
  quarentena roda de um caminho aleatório (App Translocation) e quebra caminhos relativos. O jogo
  usa `user://`, então isso não deve afetar.
- Para testar o slice Intel num Mac Apple Silicon: *Obter Informações > Abrir usando o Rosetta*.

### Apple Developer Program: custo e o que muda

- "The Apple Developer Program is 99 USD per membership year. Prices may vary by region and are
  listed in local currency during the enrollment process." Pessoa física pode se inscrever (Apple
  Account com 2FA, maioridade); organização precisa de D-U-N-S. —
  <https://developer.apple.com/programs/enroll/>
- Notarização, App Store Connect e TestFlight são da conta paga; a conta gratuita só dá teste local
  pelo Xcode. — <https://developer.apple.com/support/compare-memberships/>
- O que muda com a conta: certificado *Developer ID Application* (assinatura com identidade) +
  notarização + staple → o Gatekeeper aceita na primeira abertura, sem ida a *Privacidade e
  Segurança*. Apple: "If you distribute software outside of the Mac App Store, we recommend that
  you submit your software to be notarized." — <https://developer.apple.com/news/?id=saqachfa>
- A mesma assinatura do programa também cobre iOS (o dono tem iPhone), o que pode pesar na decisão.

### rcodesign (sem Mac)

- "sign, notarize, and release Apple software from non-Apple operating systems" (Linux, Windows,
  BSDs); suporta CSR para trocar uma chave privada própria por certificado emitido pela Apple (então
  dá para obter o Developer ID sem Keychain de Mac). —
  <https://gregoryszorc.com/docs/apple-codesign/main/apple_codesign.html>
- Binários prontos nas GitHub Releases (`*-unknown-linux-musl` roda em qualquer distro) ou
  `cargo install apple-codesign`. Notarização exige chave da App Store Connect API (Issuer ID, Key
  ID, chave `.p8`), papel `Developer` basta; `rcodesign encode-app-store-connect-api-key` junta tudo
  num JSON. — <https://gregoryszorc.com/docs/apple-codesign/main/apple_codesign_getting_started.html>
- No Godot: apontar *Editor Settings > Export > macOS > rcodesign* para o binário e escolher
  `rcodesign` nas opções do preset. Só vale a pena **depois** de pagar o programa; para ad-hoc o
  Godot não precisa dele.

## 3. Bit de execução no Windows

- Godot, sobre `.app` exportado direto no Windows: "lack the `executable` flag and won't run on
  macOS"; `.zip` não é afetado. — <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_macos.html>
- No código, o `zip_folder_recursive` grava `external_fa` com modo `0100755` para arquivos que o
  exportador reconhece como executáveis (Mach-O/lipo/shebang no macOS; ELF/shebang no Linux) e
  `0100644` para o resto (`editor/export/editor_export_platform.cpp`, linhas ~1718-1734 na tag
  4.4.1). Ou seja, **exportar para `.zip` pelo Godot preserva o bit mesmo no Windows.**
- O zip que o `tools/build_windows.sh` monta com `python -m zipfile` **não** serviria para Linux/macOS
  (no Windows não há bit para copiar). Para os novos builds, exportar direto para `.zip`.
- Cuidado ao testar no WSL: arquivos em `/mnt/c` aparecem todos como `-rwxrwxrwx` (verificado aqui),
  então o teste do bit tem que descompactar em `/tmp` ou `~` (ext4).

## 4. itch.io e butler

- **Canais:** o nome define a plataforma: `win`/`windows`, `linux`, `mac`/`osx`, `android`; dá para
  ajustar depois na página. — <https://itch.io/docs/butler/pushing.html>
  Sugestão, seguindo o `release.yml`: `mac` / `mac-beta`, `linux` / `linux-beta`. A doc não fala de
  arquitetura no nome; um canal `linux-arm64` também seria marcado "Linux" e o jogador x86_64 veria
  dois downloads Linux. Sugestão: começar só com x86_64 no itch e deixar arm64 no GitHub Release
  (ou num canal com nome bem explícito).
- **.app / .zip:** "app bundles are the only macOS builds you should ever push"; se o diretório tem
  um único `.zip` e nada mais, o butler descompacta e envia o conteúdo (`--auto-unzip`, padrão
  true); `.zip` também pode ser passado direto. — <https://itch.io/docs/butler/pushing.html>,
  <https://github.com/itchio/butler/blob/master/cmd/push/push.go>
- **Bit de execução: o butler conserta.** `--fix-permissions` ("Detect Mac & Linux executables and
  adjust their permissions automatically") tem padrão `true`
  (<https://github.com/itchio/butler/blob/master/cmd/push/push.go>); a implementação lê os 4
  primeiros bytes de cada arquivo e faz `Mode |= 0o111` para Mach-O (`CEFAEDFE`/`CFFAEDFE`),
  universal (`CAFEBABE`), ELF (`7F454C46`) e shebang (`#!`)
  (<https://github.com/itchio/lake/blob/master/tlc/permissions.go>). Então o binário universal do
  Godot e o `.x86_64` saem executáveis mesmo enviados de um Windows. (O `.pck` não precisa.)
- **`--userversion`** funciona igual por canal (já usado no workflow).

## 5. Testes possíveis com o que o dono tem

- **Linux x86_64 no WSL2:** esta máquina tem Ubuntu 22.04 (glibc 2.35) no WSL2 com WSLg
  (`DISPLAY=:0`, `WAYLAND_DISPLAY=wayland-0`). O template `linux_release.x86_64` do `.tpz` rodou
  `--version` → `4.4.1.stable.official.49a5bc7b6`. WSLg exige WSL 2 e driver de vGPU para OpenGL
  acelerado. — <https://learn.microsoft.com/en-us/windows/wsl/tutorials/gui-apps>
  Roteiro: descompactar o zip em `~/`, conferir `ls -l` (bit), rodar `--headless --quit-after 300`
  (mesma fumaça do Windows) e depois abrir com janela para ver vídeo, áudio e teclado/gamepad.
  WSLg não é um desktop Linux "de verdade" (sem Steam Deck, sem PipeWire nativo), então serve como
  fumaça, não como certificação.
- **Linux arm64:** não dá no WSL x86_64. Opções: runner `ubuntu-24.04-arm` do GitHub (grátis em
  repositório público, GA desde 2025-08,
  <https://github.blog/changelog/2025-08-07-arm64-hosted-runners-for-public-repositories-are-now-generally-available/>)
  para a fumaça headless, ou um Raspberry Pi/aparelho arm64.
- **macOS:** no Mac do dono, testar os dois slices (nativo e Rosetta), e o fluxo de primeira
  abertura com download real do itch pelo navegador. iPhone e Android não ajudam aqui.

## 6. O que o `.github/workflows/release.yml` precisaria

Não precisa de runner macOS para gerar, assinar (ad-hoc ou rcodesign) nem notarizar. Esboço:

1. `tools/ci/install_templates.sh`: extrair também `templates/macos.zip` e
   `templates/linux_{release,debug}.x86_64` (e `.arm64` se for publicar), e trocar a condição de
   "já instalado" para checar todos.
2. `export_presets.cfg`: presets "macOS" (`binary_format/architecture="universal"`,
   `application/bundle_identifier`, `codesign/codesign=1` ad-hoc,
   `codesign/entitlements/disable_library_validation=true`, `notarization/notarization=0`,
   ícone `.icns` ou PNG via `application/icon`) e "Linux" (`binary_format/architecture="x86_64"`),
   mesmos filtros de exclusão do Windows.
3. `project.godot`: `rendering/textures/vram_compression/import_etc2_astc=true`.
4. Novo `tools/build_desktop.sh` (ou um por plataforma): `--export-release "macOS"
   build/InfinityBlocks-vX-macos.zip` e `--export-release "Linux" build/InfinityBlocks-vX-linux.zip`.
   Pode rodar no mesmo job Windows (o export é igual) ou num job `ubuntu-latest` (o instalador já
   suporta Linux) — no Linux dá para fazer a fumaça do `.x86_64` headless ali mesmo.
5. Fumaça macOS (opcional): job `macos-latest` que baixa o artefato, descompacta, roda
   `Contents/MacOS/... --headless --quit-after 300` e `codesign -dv` para conferir a assinatura
   ad-hoc. Runners padrão são grátis em repositório público
   (<https://docs.github.com/en/billing/concepts/product-billing/github-actions>; em privado o macOS
   custa US$ 0,062/min contra US$ 0,006/min do Linux 2-core).
6. Job `itch`: um `butler push` por canal (`mac`/`mac-beta`, `linux`/`linux-beta`), passando a
   pasta descompactada (ou o `.zip`), com `--userversion`. O butler já liga o bit.
7. Job `github-release`: anexar os novos zips.
8. Quando houver Developer ID: trocar para `codesign/codesign=2` e `notarization/notarization=1`,
   baixar o rcodesign no job, e passar certificado `.p12`/senha/chave da API como secrets do
   environment `release` pelas variáveis `GODOT_MACOS_*`. O export só **envia** para notarização
   (o Godot chama `rcodesign notary-submit`, `export_plugin.cpp` linha 944) e imprime o comando de
   staple como opcional (`rcodesign staple <app>`, linha 991): o CI precisa de um passo próprio que
   espere a aprovação (`rcodesign notary-log`/`notary-wait`) e faça o staple antes de zipar e enviar.

## Pontos em aberto

- Confirmar no Mac do dono o comportamento do app ad-hoc baixado do itch (Sequoia/Tahoe): "Abrir
  Mesmo Assim" aparece ou cai no "danificado"? Isso decide se o ad-hoc é aceitável para a página.
- Decidir se o arm64 do Linux vai para o itch (nome de canal) ou só para o GitHub Release.
- Se pagar o programa, validar o fluxo rcodesign de ponta a ponta (CSR → Developer ID → notarização
  → staple) antes de automatizar.
