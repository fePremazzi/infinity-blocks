# Pesquisa: exportar o Infinity Blocks para iOS (ticket #20)

Pesquisado em 2026-12-08. Fontes primárias: documentação do Godot 4.4, código-fonte do Godot `4.4.1-stable`, developer.apple.com, docs.github.com, docs.fastlane.tools e itch.io. Quando algo não veio de fonte primária, o texto avisa.

## TL;DR

1. **O export do Godot 4.4.1 gera um projeto Xcode.** Para compilar, assinar e gerar o `.ipa` é preciso um **Mac com Xcode**. No Windows o Godot até escreve o projeto Xcode, mas avisa que o `.ipa` "can only be built on macOS".
2. **Versões mínimas hoje:** desde **28/04/2026**, todo envio ao App Store Connect precisa ser feito com **Xcode 26+ e SDK do iOS 26**. O Xcode 26 exige **macOS Sequoia 15.6+**, e o Xcode 26.4+ exige **macOS Tahoe 26.2+**. A partir de **09/09/2026**, o deployment target mínimo é **iOS 13**. O padrão do Godot 4.4.1 é 14.0, então já atende.
3. **Sem pagar nada** dá para rodar o jogo no próprio iPhone/iPad com o "Personal Team" do Xcode (Apple Account gratuita). Limites: perfis e App IDs **expiram em 7 dias**, no máximo **3 dispositivos**, **10 App IDs** e **3 apps por dispositivo**. Não dá TestFlight, ad hoc nem App Store.
4. **Apple Developer Program:** **US$ 99/ano**. A Apple cobra em moeda local na inscrição, mas **não publica o valor em BRL** em página estática. O valor só aparece durante a inscrição, e impostos podem ser somados.
5. **TestFlight:** até **100 testadores internos** (usuários do App Store Connect) e **10.000 externos** (por e-mail ou link público). Cada build vale **90 dias**. O **primeiro build** enviado a um grupo externo passa pela **Beta App Review**.
6. **App Store:** o Godot já gera `PrivacyInfo.xcprivacy`, `ITSAppUsesNonExemptEncryption = false`, ícones e launch storyboard. Ainda faltam, no App Store Connect, a **URL de política de privacidade** (obrigatória para todo app), o **questionário de idade**, os "nutrition labels" de privacidade e as **screenshots** (iPhone 6.1" Dynamic Island e, se rodar em iPad, iPad 13").
7. **Bloqueio de design:** o jogo hoje é **só teclado/controle**. No iPhone isso exige **controles de toque**, ou ao menos declarar nos metadados que é preciso um controle físico (a diretriz 2.4.3 trata disso). Na prática, sem toque o risco de rejeição pela diretriz 4.2 ("minimum functionality") é alto. A ADR de controles precisa decidir isso antes.
8. **CI:** sim, dá para usar os runners macOS do GitHub Actions (`macos-15`, `macos-26`/`macos-latest`). A GitHub documenta o fluxo com `.p12` + `.mobileprovision` em secrets. O fastlane faz o upload ao TestFlight com uma chave da App Store Connect API. **Como o repositório é público, os minutos de runner padrão (inclusive macOS) são gratuitos.**
9. **itch.io não distribui iOS.** O butler só marca uploads como Windows, Mac, Linux ou Android, e um `.ipa` não instala fora dos canais de assinatura da Apple. Alternativas de beta: TestFlight (pago), ad hoc (pago, 100 iPhones/ano), Personal Team (grátis, só aparelhos do dono) e **build Web no Safari** (grátis, com ressalvas).

---

## 1. O que o Godot 4.4.1 faz no export iOS

**Requisito declarado:** "You must export for iOS from a computer running macOS with Xcode installed." Também é preciso baixar os export templates (Editor > Manage Export Templates).
Fonte: <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_ios.html>

**O que o export produz.** O resultado é um projeto Xcode (`.xcodeproj`). Num Mac, o próprio Godot também roda `xcodebuild archive` para criar o `.xcarchive` e depois `xcodebuild -exportArchive` para criar o `.ipa`. Os dois comandos usam `-allowProvisioningUpdates`. A opção `application/export_project_only = true` para no projeto Xcode, o que é útil com o fastlane.
Fonte: `platform/ios/export/export_plugin.cpp` (tag `4.4.1-stable`), linhas ~2400–2480: <https://github.com/godotengine/godot/blob/4.4.1-stable/platform/ios/export/export_plugin.cpp>

**No Windows.** Fora do macOS, o código emite o aviso ".ipa can only be built on macOS. Leaving Xcode project without building the package." (mesmo arquivo, ~linha 2482). Na prática dá para gerar o projeto no Windows e copiar para o Mac. Mas a assinatura de dylibs e a compilação só acontecem no Mac, então o caminho mais simples é rodar o editor Godot no próprio Mac.

**Campos obrigatórios no preset:**

- `application/app_store_team_id`: o Team ID de 10 caracteres (ex.: `ABCDE12XYZ`). Não é o nome que aparece no Xcode.
- `application/bundle_identifier`: só letras, dígitos, `-` e `.`. Exemplo: `io.github.fepremazzi.infinityblocks`.

Fontes: página de export acima e a referência de classe <https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformios.html>

**Padrões relevantes no código do 4.4.1:**

| Opção | Padrão | Observação |
|---|---|---|
| `application/min_ios_version` | `14.0` | Atende ao mínimo de iOS 13 que a Apple exige a partir de 09/09/2026. |
| `application/targeted_device_family` | `iPhone & iPad` | Se ficar assim, a Apple exige screenshot de iPad 13". |
| `application/export_method_release` | `App Store` | Também aceita Development, Ad-Hoc e Enterprise. |
| `ITSAppUsesNonExemptEncryption` (Info.plist do template) | `false` | O jogo não usa criptografia própria, então não precisa responder ao questionário a cada envio. |
| `UIRequiresFullScreen` (Info.plist do template) | `true` | Desliga o multitarefa (Split View) no iPad, o que é aceitável para jogo. |
| Orientação | vem de `display/window/handheld/orientation` | O padrão é Landscape, que gera apenas `LandscapeLeft`. Para aceitar os dois lados, use "Sensor Landscape". |
| Ícones | `icons/icon_1024x1024` gera os demais | O ícone 1024 da App Store precisa ser **opaco** (o Godot avisa). |
| Privacy manifest | gera `PrivacyInfo.xcprivacy` | Seções `privacy/*_access_reasons`, `privacy/tracking_*` e `privacy/collected_data/*`. Os padrões já marcam razões para file timestamp (C617.1 + DDA9.1), system boot time (35F9.1) e disk space (E174.1 + 85F4.1). |

Fontes: o mesmo `export_plugin.cpp` (linhas ~112–145, 300–415, 587–662) e o template do Info.plist <https://github.com/godotengine/godot/blob/4.4.1-stable/misc/dist/ios_xcode/godot_ios/godot_ios-Info.plist>

**Renderer.** O projeto usa `gl_compatibility` (OpenGL ES 3.0). No iOS isso funciona, e a única checagem extra do Godot é sobre Metal/Forward+, que não se aplica aqui. O export exige texturas **ETC2/ASTC** importadas: `has_valid_project_configuration` chama `should_import_etc2_astc()`. Se não estiverem, o diálogo de export mostra um botão para corrigir (ele liga `rendering/textures/vram_compression/import_etc2_astc`).

**Implantação com um clique.** No Mac, o editor 4.4.1 lista os aparelhos conectados via `xcrun devicectl` e instala por `devicectl` ou `ios-deploy` (linhas ~2739–3006 do mesmo arquivo). Há relatos no fórum de que o `ios-deploy` e o depurador remoto falham no iOS 26. O contorno é exportar o projeto e rodar pelo próprio Xcode. Estes relatos são de usuários, não de fonte primária:
<https://forum.godotengine.org/t/remote-debugger-not-connecting-on-ios-26-4-macos-26-4/136152>, <https://forum.godotengine.org/t/godot-4-6-2-xcode-26-4-physical-ios-device-launch-fails/138380>

**Risco não verificado.** Não encontrei confirmação oficial de que os templates iOS do 4.4.1 (lançado em março de 2025) compilam sem ajustes no Xcode 26 ou 27. Isso precisa de teste real no Mac do dono. Se falhar, a saída é atualizar o Godot para um 4.5+/4.6+, que já tem correções para o Xcode 26, e isso pede uma ADR própria.

## 2. Versões mínimas de macOS e Xcode para enviar à App Store

| Desde | Exigência | Fonte |
|---|---|---|
| 28/04/2026 | Build com **Xcode 26+** e SDK **iOS/iPadOS 26** | <https://developer.apple.com/news/upcoming-requirements/> |
| 09/09/2026 | Apps iOS/iPadOS com deployment target **iOS 13+** | mesma página |
| 01/05/2024 | Declarar "approved reasons" das required-reason APIs (privacy manifest) | mesma página |

Requisito de macOS de cada Xcode, segundo <https://developer.apple.com/support/xcode/>:

- **Xcode 26 a 26.3:** macOS **Sequoia 15.6+**.
- **Xcode 26.4 a 26.6:** macOS **Tahoe 26.2+**.
- **Xcode 27.x** (atual): macOS **Tahoe 26.6+**.

**Ação para o dono:** confirmar em  > Sobre Este Mac que o Mac roda pelo menos o macOS 15.6. Se o Mac não aceita macOS 15.6, ele não consegue enviar builds à App Store.

## 3. Grátis: instalar no próprio iPhone/iPad (Personal Team)

Fonte: <https://developer.apple.com/support/compare-memberships/>

- Com uma Apple Account comum, o Xcode cria um **Personal Team** e assina o app para os seus próprios aparelhos.
- **Limites:** até **10 App IDs**, que expiram em 7 dias. Até **3 dispositivos**, que também expiram em 7 dias. Até **3 apps por dispositivo**. Os **provisioning profiles expiram 7 dias** depois de emitidos, então é preciso recompilar e reinstalar pelo Xcode toda semana.
- **Não inclui:** App Store Connect, TestFlight, distribuição ad hoc e App Store. Tudo isso exige o programa pago.
- **No aparelho:** desde o iOS 16 é preciso ligar o **Modo de Desenvolvedor** (Ajustes > Privacidade e Segurança > Modo de Desenvolvedor, depois reiniciar). Fonte: <https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device>. Para apps assinados por Personal Team, o iOS também pede para confiar no desenvolvedor em Ajustes > Geral > VPN e Gerenciamento de Dispositivos. Este passo vem de conhecimento prático, não de página da Apple consultada.

**Serve para:** testar toque, desempenho, escala integer e safe area no iPhone e no iPad do dono, sem gastar nada.

## 4. Apple Developer Program (pago)

**Preço:** **99 USD/ano** (o Enterprise custa 299 USD). A Apple diz que os preços "variam de acordo com a região e são indicados em moeda local durante o processo de inscrição". Não há valor em BRL publicado em página estática, e impostos locais podem ser somados. Se a inscrição for feita pelo app Apple Developer, a assinatura renova sozinha.
Fontes: <https://developer.apple.com/support/purchase-activation/>, <https://developer.apple.com/br/support/enrollment/>

**Pessoa física vs. organização:**

- **Pessoa física:** o nome legal do dono aparece como vendedor na App Store.
- **Organização:** exige entidade legal, **D-U-N-S**, e-mail no domínio da empresa e site público.

Para um projeto solo, a inscrição como pessoa física é a mais rápida. A página de inscrição também cita o MEI.

**Inclui:** Certificates, Identifiers & Profiles; App Store Connect; TestFlight; distribuição ad hoc (até **100 dispositivos por família por ano de assinatura**, e desativar um aparelho não libera a vaga). Fonte: <https://developer.apple.com/help/account/devices/devices-overview>

### TestFlight

Fonte: <https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview>

- **Internos:** até 100 usuários do App Store Connect da conta. Não passam por revisão.
- **Externos:** até 10.000, convidados por e-mail ou **link público**. O **primeiro build** adicionado a um grupo externo passa pela **Beta App Review**. Os builds seguintes podem não precisar de revisão completa.
- **Validade:** cada build vale **90 dias**.
- **Regras:** o build do TestFlight precisa seguir as App Review Guidelines, e testes não podem ser trocados por recompensa (diretriz 2.2): <https://developer.apple.com/app-store/review/guidelines/>

### Checklist da App Store para este jogo

- **Privacy manifest:** o Godot gera o arquivo. Mantenha `privacy/tracking_enabled = false` e não marque nenhum dado coletado, porque o jogo não tem rede, analytics nem anúncios. No App Store Connect, responda "Data Not Collected" no questionário de privacidade (exigido desde 2020).
- **URL de política de privacidade:** obrigatória para **todo** app (diretriz 5.1.1(i)), no App Store Connect **e** dentro do app. Pode ser uma página simples no GitHub Pages ou no itch.io.
- **Export compliance:** o Info.plist do Godot já traz `ITSAppUsesNonExemptEncryption = false`. O jogo não usa criptografia, então isso dispensa a pergunta a cada envio. Fonte: <https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance>
- **Classificação etária:** o questionário é obrigatório no App Store Connect. Sem rating ("Unrated"), o app não pode ser publicado. O iOS 26 usa as faixas 4+/9+/13+/16+/18+, e há valores regionais para o Brasil. Um puzzle sem violência deve sair como 4+. Fonte: <https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating>
- **Ícones:** um PNG **1024×1024 opaco**, sem transparência. O Godot redimensiona para os demais tamanhos.
- **Screenshots:** de 1 a 10 por tamanho, em JPG ou PNG, sem canal alfa. Fonte: <https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications>
  - **Obrigatório:** iPhone "Dynamic Island (medium)", em paisagem 2556×1179 ou 2622×1206.
  - **Obrigatório se rodar em iPad:** iPad 13", em paisagem 2752×2064 ou 2732×2048.
  - **Previsto:** a partir de abril de 2027, apps compilados com o SDK do iOS 27.1+ também vão precisar de screenshots de "iPhone Duo".
- **iPad:** a diretriz 2.4.1 diz que apps de iPhone devem rodar em iPad "whenever possible". Manter "iPhone & iPad" é o recomendado, mas exige as screenshots de iPad.
- **Controles:** a diretriz 2.4.3 pede que, se o jogo **exige** controle, isso fique claro nos metadados. Mesmo assim, um jogo de iPhone sem toque fica frágil diante da diretriz 4.2. **Recomendação:** antes de qualquer envio, criar controles de toque (botões virtuais ou gestos) com uma ADR, já que hoje o jogo só aceita teclado e controle.
- **Tela:** 640×360 com escala integer e aspect "keep" vai gerar barras pretas. Exemplo: num iPhone 2556×1179, a escala ×3 dá 1920×1080. Também é preciso respeitar a safe area do notch e da Dynamic Island. Isso é design, não bloqueio.

## 5. CI no GitHub Actions (runner macOS)

**Runners.** Imagens disponíveis: `macos-15` (arm64), `macos-26`/`macos-latest` (arm64), versões Intel `-intel`/`-large`, e rótulos `xcode-27`. Fonte: <https://github.com/actions/runner-images>

**Custo.** Em repositório **público**, os runners padrão hospedados pela GitHub são **gratuitos**. Em repositório privado (plano Free), o macOS custa US$ 0,062/min, e a franquia de US$ 12/mês cobre cerca de 190 minutos. Fonte: <https://docs.github.com/en/billing/concepts/product-billing/github-actions>. Na data desta pesquisa, o repositório `fePremazzi/infinity-blocks` é público.

**Assinatura, segundo a documentação oficial** (<https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications>):

- **Secrets:** `BUILD_CERTIFICATE_BASE64` (o `.p12` do certificado "Apple Distribution"), `P12_PASSWORD`, `BUILD_PROVISION_PROFILE_BASE64` (o `.mobileprovision` App Store) e `KEYCHAIN_PASSWORD` (uma string aleatória).
- **Passos do job:** decodificar os secrets em `$RUNNER_TEMP`, criar um keychain temporário com `security create-keychain`, importar o `.p12` e copiar o perfil para `~/Library/MobileDevice/Provisioning Profiles`.
- **Limpeza:** em runner hospedado não é preciso limpar nada, porque a VM é descartada.

**Pipeline possível:**

1. Baixar o Godot 4.4.1 (macOS) e os export templates. Esta etapa pode usar cache.
2. Rodar `godot --headless --export-release "iOS" build/ios/InfinityBlocks.ipa` com o preset de export method "App Store". O Godot roda `xcodebuild archive` e `-exportArchive` sozinho.
   - **Alternativa:** usar `application/export_project_only=true` e depois o fastlane `gym`/`build_app`.
   - **Perfil:** as variáveis `GODOT_IOS_PROVISIONING_PROFILE_UUID_RELEASE` / `GODOT_IOS_PROFILE_SPECIFIER_RELEASE` permitem injetar o perfil sem gravar o UUID no repositório.
3. Enviar ao TestFlight com o fastlane `pilot`/`upload_to_testflight`, autenticando com uma **chave da App Store Connect API**: Key ID, Issuer ID e o arquivo `.p8` em secrets. Crie uma **Team Key** em Users and Access > Integrations. Fonte: <https://docs.fastlane.tools/app-store-connect-api/>
   - O `fastlane match` é opcional e guarda certificados e perfis num repositório privado criptografado.
4. Garantir que a imagem do runner tenha o Xcode exigido pela Apple (26+). Use `sudo xcode-select -s /Applications/Xcode_26.x.app` para fixar a versão.

**Riscos:**

- Ainda é preciso **um Mac uma vez** para gerar o CSR e exportar o `.p12`. Também dá para gerar o certificado pelo portal com `openssl`, mas o Mac é mais simples.
- A compatibilidade do Godot 4.4.1 com o Xcode 26/27 ainda não foi testada (seção 1).

## 6. itch.io e alternativas de beta

**O itch.io não distribui iOS.**

- **Plataformas de upload:** o butler, ferramenta oficial de upload, só marca uploads como Windows, Linux, Mac ou **Android** ("If it contains `android`, it'll be tagged as an Android application"). iOS não aparece. Fonte: <https://itch.io/docs/butler/pushing>
- **Docs para criadores:** também não mencionam iOS em lugar nenhum (<https://itch.io/docs/creators/getting-started>, <https://itch.io/docs/creators/faq>).
- **Por que um `.ipa` não serviria:** o iOS só instala apps assinados pela App Store, TestFlight, ad hoc ou Personal Team (seções 3 e 4). Um `.ipa` baixado do itch não instalaria num iPhone comum.
- **Fórum:** usuários repetem que "iOS can only be distributed through the app store" (<https://itch.io/post/3826213>). Não achei uma declaração formal da equipe do itch.io.

**Alternativas de beta:**

| Via | Custo | Alcance | Observações |
|---|---|---|---|
| Personal Team (Xcode) | Grátis | Só aparelhos do dono (até 3) | Reinstalar a cada 7 dias. |
| Build Web (HTML5) no itch.io, aberto no Safari do iPhone | Grátis | Qualquer pessoa | A documentação do Godot 4.4 diz que Safari tem "several issues with WebGL 2.0" e que o export single-thread (padrão) funciona bem em iOS. Áudio exige um toque inicial. Também precisa de controles de toque. Fonte: <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html> |
| TestFlight interno | US$ 99/ano | Até 100 usuários do App Store Connect | Sem revisão. |
| TestFlight externo / link público | US$ 99/ano | Até 10.000 | O 1º build passa pela Beta App Review. |
| Ad hoc | US$ 99/ano | 100 iPhones + 100 iPads por ano | Exige cadastrar o UDID de cada aparelho. |

## 7. Passo a passo para o dono obter cada ferramenta (sem instalar nada agora)

Ele já tem Mac, iPhone e iPad.

1. **Conferir o Mac.** Em  > Sobre Este Mac, a versão precisa ser **macOS 15.6 ou superior**. Para o Xcode 27, precisa ser Tahoe 26.6. Se o Mac não aceita atualização, ele não serve para enviar builds à App Store.
2. **Apple Account com 2FA.** Use a mesma conta do iPhone ou crie uma em <https://account.apple.com>. O programa de desenvolvedor exige autenticação de dois fatores.
3. **Xcode.** Baixar pela **Mac App Store** (buscar "Xcode") ou em <https://developer.apple.com/xcode/>. O download é grande (vários GB). Depois, abrir uma vez para instalar os componentes e o runtime do iOS. Em Xcode > Settings > Accounts, adicionar a Apple Account. Isso cria o Personal Team.
4. **Godot 4.4.1 para macOS e export templates.** O editor está em <https://godotengine.org/download/archive/4.4.1-stable/>. Os templates são baixados pelo próprio editor (Editor > Manage Export Templates).
5. **Modo de Desenvolvedor no iPhone/iPad.** Conectar o aparelho ao Mac por cabo, abrir o Xcode e ligar Ajustes > Privacidade e Segurança > Modo de Desenvolvedor.
6. **Quando for publicar, inscrever-se no Apple Developer Program.** Usar o app **Apple Developer** no iPhone ou <https://developer.apple.com/programs/enroll/>, como pessoa física. O valor em R$ aparece na tela de pagamento.
7. **Depois da inscrição:**
   - Anotar o **Team ID** em developer.apple.com > Account > Membership details. Ele vai no preset do Godot.
   - Criar o **App ID** com o bundle id.
   - Criar o app no **App Store Connect** (<https://appstoreconnect.apple.com>).
   - Instalar o app **TestFlight** no iPhone e no iPad, pela App Store.
8. **Para CI (opcional):**
   - No App Store Connect, em Users and Access > Integrations > App Store Connect API, gerar uma **Team Key**. Guardar o `.p8`, o Key ID e o Issuer ID.
   - No Xcode > Settings > Accounts > Manage Certificates, criar um "Apple Distribution" e exportar como `.p12`.
   - Baixar o perfil App Store em Certificates, Identifiers & Profiles.
   - Cadastrar tudo nos secrets do repositório GitHub.

## Fontes

- Godot 4.4, Exporting for iOS: <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_ios.html>
- Godot 4.4, EditorExportPlatformIOS: <https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformios.html>
- Godot 4.4, Exporting for the Web: <https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_web.html>
- Código do Godot 4.4.1: <https://github.com/godotengine/godot/blob/4.4.1-stable/platform/ios/export/export_plugin.cpp>, <https://github.com/godotengine/godot/blob/4.4.1-stable/misc/dist/ios_xcode/godot_ios/godot_ios-Info.plist>, <https://github.com/godotengine/godot/blob/4.4.1-stable/misc/dist/ios_xcode/PrivacyInfo.xcprivacy>
- Apple, Upcoming requirements: <https://developer.apple.com/news/upcoming-requirements/>
- Apple, Xcode support (macOS mínimo): <https://developer.apple.com/support/xcode/>
- Apple, Compare memberships: <https://developer.apple.com/support/compare-memberships/>
- Apple, Purchase and activation: <https://developer.apple.com/support/purchase-activation/> e <https://developer.apple.com/br/support/enrollment/>
- Apple, Devices overview: <https://developer.apple.com/help/account/devices/devices-overview>
- Apple, TestFlight overview: <https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview>
- Apple, App Review Guidelines: <https://developer.apple.com/app-store/review/guidelines/>
- Apple, Export compliance: <https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance>
- Apple, Age rating: <https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating>
- Apple, Screenshot specifications: <https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications>
- Apple, Developer Mode: <https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device>
- GitHub, Sign Xcode applications: <https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications>
- GitHub, runner images: <https://github.com/actions/runner-images>
- GitHub, Actions billing: <https://docs.github.com/en/billing/concepts/product-billing/github-actions>
- fastlane, App Store Connect API: <https://docs.fastlane.tools/app-store-connect-api/>
- itch.io: <https://itch.io/docs/butler/pushing>, <https://itch.io/docs/creators/getting-started>, <https://itch.io/docs/creators/faq>. Fórum, não oficial: <https://itch.io/post/3826213>
