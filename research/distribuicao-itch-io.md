# Exportação Windows e publicação no itch.io com Godot 4.4.1

Pesquisa do ticket `.scratch/infinity-blocks/issues/06-distribuicao-itch-io.md`. Data: 2026-11-29.
As fontes são primárias: documentação oficial do Godot 4.4, código-fonte do Godot na tag `4.4.1-stable`, documentação do itch.io (butler e criadores) e Microsoft Learn. Exemplos de CI de terceiros aparecem como referência e vêm marcados como tal.

## Resposta curta

1. **Editor mono num projeto só GDScript funciona, mas não é necessário.** O jogo exportado só liga o runtime .NET quando o projeto tem uma solution C# (`.sln`). Sem ela, o executável não depende de .NET. O editor mono, porém, sempre inicializa o .NET e exige o .NET SDK 8+ instalado, e só usa os templates `4.4.1.stable.mono`. **Recomendação:** usar o editor padrão (não mono) com os templates padrão, tanto localmente quanto no CI. É mais simples e mais leve, e não exige o .NET SDK.
2. **PCK:** não embutir. Distribuir o `.exe` com o `.pck` ao lado. Embutir impede a assinatura e causa falsos positivos em antivírus.
3. **Ícone e metadados:** no 4.4.1 ainda dependem do **rcedit**, configurado em *Editor Settings > Export > Windows > rcedit*.
4. **Assinatura e SmartScreen:** sem assinatura, o usuário vê "O Windows protegeu o computador" e precisa clicar em "Executar assim mesmo". Nem certificados EV evitam mais o aviso no primeiro download. Para um jogo gratuito ou barato no itch.io, a recomendação é **não assinar no lançamento** e avisar na página. Se o jogo ganhar tração, o caminho é o Azure Artifact Signing (a partir de US$ 9,99/mês).
5. **butler:** `butler push build/windows <usuario>/infinity-blocks:windows --userversion X.Y.Z`. No GitHub Actions, usar o segredo `BUTLER_API_KEY` e baixar o butler pela URL permanente do broth.
6. **Página:** "$0 or Donate" (equivale a "pague quanto quiser" com mínimo zero), "Paid" (preço mínimo, e o comprador sempre pode pagar mais) ou "No payments". A divisão de receita padrão com o itch.io é de 10% e ajustável.
7. **Conteúdo e áudio:** os termos exigem que o publicador tenha os direitos e licenças de todo o conteúdo, áudio incluído. Uso de IA generativa precisa ser declarado. Ver o ticket 03 (licença Epidemic Sound).

---

## 1. Templates de exportação e editor mono vs. padrão

### O que existe instalado (verificado nesta máquina, só leitura)

- `%APPDATA%\Godot\export_templates\4.4.1.stable.mono\` existe, com `version.txt` = `4.4.1.stable.mono` e todos os binários Windows (`windows_release_x86_64.exe` de cerca de 98 MB, `windows_debug_x86_64.exe`, variantes `_console`, `x86_32` e `arm64`), além de Linux, macOS, Android e iOS.
- **Não existe** `4.4.1.stable\` (templates padrão). O editor mono procura apenas a pasta `.mono`, e o editor padrão procura apenas `4.4.1.stable`. Por isso, trocar de editor exige instalar o `.tpz` correspondente.
- Assets oficiais do release `4.4.1-stable` (repositório `godotengine/godot-builds`, consultado via API do GitHub): `Godot_v4.4.1-stable_export_templates.tpz` (padrão), `Godot_v4.4.1-stable_mono_export_templates.tpz`, `Godot_v4.4.1-stable_win64.exe.zip`, `Godot_v4.4.1-stable_linux.x86_64.zip`, além das variantes mono.

### Instalação dos templates

Os templates vêm num arquivo TPZ, que é um ZIP renomeado, e são instalados pelo menu *Editor > Manage Export Templates > Install from file*. — [Exporting projects (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_projects.html)

### O editor mono obriga a usar .NET no jogo exportado? Não, se não houver C#

Comportamento confirmado no código-fonte 4.4.1:

- **Na exportação**, o plugin .NET (`modules/mono/editor/GodotTools/GodotTools/Export/ExportPlugin.cs`) faz `if (!ProjectContainsDotNet()) return;`, e `ProjectContainsDotNet()` é `File.Exists(GodotSharpDirs.ProjectSlnPath)`. Sem `.sln`, o plugin não publica assemblies e **não adiciona a feature `dotnet`** ao export. — [ExportPlugin.cs@4.4.1-stable](https://github.com/godotengine/godot/blob/4.4.1-stable/modules/mono/editor/GodotTools/GodotTools/Export/ExportPlugin.cs)
- **No jogo exportado**, `CSharpLanguage::init()` só chama `gdmono->initialize()` se `should_initialize()` retornar verdadeiro. Em builds sem editor, essa função é `OS::has_feature("dotnet")`. Logo, um export GDScript feito com o template mono **não carrega o hostfxr nem exige o runtime .NET**. — [csharp_script.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/modules/mono/csharp_script.cpp), [gd_mono.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/modules/mono/mono_gd/gd_mono.cpp) (`GDMono::should_initialize`)
- **No editor mono**, `should_initialize()` retorna sempre `true` ("The editor always needs to initialize the .NET module for now"). Se o hostfxr não for encontrado, o editor mostra o alerta "Unable to load .NET runtime... Please install the .NET SDK 8.0 or later". — [gd_mono.cpp](https://github.com/godotengine/godot/blob/4.4.1-stable/modules/mono/mono_gd/gd_mono.cpp)
- A documentação de C# confirma que o editor .NET exige o .NET SDK ("you must have installed the .NET SDK and the .NET-enabled version of Godot"). — [C# basics (4.4)](https://docs.godotengine.org/en/4.4/tutorials/scripting/c_sharp/c_sharp_basics.html)

**Conclusão:** o editor mono atual serve, e o jogo resultante não depende de .NET. Mesmo assim, o editor padrão é preferível:

- não exige o .NET SDK na máquina nem no CI;
- os templates padrão são os mesmos usados pelos exemplos de CI da comunidade;
- evita que alguém crie um `.cs` sem querer e transforme o projeto em .NET, o que passaria a exigir o SDK e mudaria o pipeline;
- o template mono traz o código de hosting .NET embutido no executável, sem uso para este projeto. A comparação de tamanho com o template padrão não foi medida, porque o padrão não está instalado.

Ação sugerida: baixar `Godot_v4.4.1-stable_win64.exe.zip` e `Godot_v4.4.1-stable_export_templates.tpz` e abrir o projeto no editor padrão. O `project.godot` é o mesmo nos dois editores. Antes de trocar, vale conferir se `config/features` lista `"C#"`; nesse caso, remover a entrada.

## 2. Exportação Windows e o PCK

- O exportador gera o executável (template otimizado, sem editor nem debugger) e um `data.pck` com os recursos do projeto. — [Exporting for Windows (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_windows.html)
- **PCK embutido** (`binary_format/embed_pck`, padrão `false`): a documentação avisa que "If you export for Windows with embedded PCK files, you will not be able to sign the program as it will break" e que "PCK embedding is also known to cause false positives in antivirus programs". O embedding só é recomendado para quem distribui pela Steam. — mesma página. Em exports de 32 bits, o PCK embutido não pode passar de 4 GiB (`editor/export/editor_export_platform_pc.cpp`).
- **Recomendação:** `embed_pck = false`. Publicar a pasta com `InfinityBlocks.exe` e `InfinityBlocks.pck`. O butler e o app do itch lidam bem com pastas, e o jogador que baixa pelo navegador recebe um ZIP.
- **Wrapper de console:** a opção `debug/export_console_wrapper` (No / Debug Only / Debug and Release) tem padrão "Debug Only". O export release, portanto, não gera `.console.exe`. — `editor_export_platform_pc.cpp@4.4.1`
- **Linha de comando:** `godot --headless --path . --export-release "Windows Desktop" build/windows/InfinityBlocks.exe`. O nome do preset vai entre aspas, e um caminho relativo resolve a partir do projeto, não do diretório atual. — [Exporting projects (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_projects.html)
- **Arquivos:** `export_presets.cfg` "can be safely committed to version control". Já `.godot/export_credentials.cfg` (senhas e chaves) "should generally not be committed". — mesma página
- Opções relevantes do preset (`EditorExportPlatformWindows`): `binary_format/architecture` (`x86_64`), `application/export_d3d12` e `application/export_angle` (só exportam DLLs extras se o renderizador as usar), `codesign/*` e `application/*`. — [EditorExportPlatformWindows (4.4)](https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformwindows.html)

## 3. Ícone e metadados do .exe (rcedit)

- No 4.4.1, a modificação de recursos do `.exe` ainda usa o rcedit. Com `application/modify_resources = true` (padrão), o exportador chama `_rcedit_add_data`, que lê `EDITOR_GET("export/windows/rcedit")` ou, se vazio, tenta `rcedit` no PATH. Sem rcedit, o export gera o aviso "The rcedit tool must be configured in the Editor Settings (Export > Windows > rcedit) to change the icon or app information data." — [platform/windows/export/export_plugin.cpp@4.4.1-stable](https://github.com/godotengine/godot/blob/4.4.1-stable/platform/windows/export/export_plugin.cpp)
- Fora do Windows (CI Linux), o rcedit roda via WINE (mesmo arquivo; ver também a doc de ícone).
- **Ícone:** o Windows usa ICO. Desde o 4.1, o Godot gera o ICO a partir de PNG, WebP ou SVG configurado em `application/icon`, com fallback para o ícone nativo Windows do projeto e depois para `application/config/icon`. Um ICO feito à mão precisa conter 16, 32, 48, 64, 128 e 256 px. O ícone da barra de tarefas vem de *Project Settings > Application > Config > Windows Native Icon* e não precisa de rcedit. — [Changing application icon for Windows (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/changing_application_icon_for_windows.html)
- **Metadados:** `application/file_version` e `product_version` (formato `major.minor.patch.revision`, ex.: `1.0.0.0`; vazios usam a versão do projeto), `company_name`, `product_name` e `file_description` (obrigatórios), `copyright` e `trademarks` (opcionais). "If you provide invalid metadata in the export preset, the application icon won't change." — mesmas páginas
- Se o ícone não atualizar no Explorer, limpar o cache com `ie4uinit.exe -ClearIconCache`. — doc de ícone
- O rcedit é publicado em [github.com/electron/rcedit/releases](https://github.com/electron/rcedit/releases) (`rcedit-x64.exe`).

## 4. Assinatura de código e SmartScreen

**Como o Godot assina:** *Editor Settings > Export > Windows > Sign Tool* aponta para o `signtool.exe` (Windows SDK) ou, fora do Windows, para o `osslsigncode`. No preset, *Codesign > Enable* e *Identity* (arquivo PKCS#12 ou hash SHA-1 do certificado no repositório). Variáveis de ambiente para CI: `GODOT_WINDOWS_CODESIGN_IDENTITY_TYPE`, `GODOT_WINDOWS_CODESIGN_IDENTITY` e `GODOT_WINDOWS_CODESIGN_PASSWORD`. — [Exporting for Windows (4.4)](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_windows.html), [EditorExportPlatformWindows](https://docs.godotengine.org/en/4.4/classes/class_editorexportplatformwindows.html)

**O que a Microsoft diz sobre SmartScreen** ([SmartScreen reputation for Windows app developers](https://learn.microsoft.com/en-us/windows/apps/package-and-deploy/smartscreen-reputation), atualizado em 2026):

- Sem assinatura: aviso "Windows protected your PC", e o usuário precisa escolher "Run anyway". Certificado autoassinado tem o mesmo efeito.
- Com certificado OV ou EV válido: ainda há aviso de app não reconhecido até a reputação acumular, mas o nome do publicador verificado aparece.
- "EV certificates no longer bypass SmartScreen... Paying a premium for EV solely to avoid SmartScreen warnings is no longer justified."
- A reputação cresce de forma orgânica, sem limite exato ("can take several weeks and hundreds of clean installs"). Arquivos sem assinatura recomeçam do zero a cada versão. Arquivos assinados com a mesma identidade herdam a reputação do certificado.
- A Microsoft recomenda o **Artifact Signing** (antigo Trusted Signing): a partir de US$ 9,99/mês, sem token de hardware, integra com o GitHub Actions e exige validação de identidade.
- No Windows 11, o **Smart App Control** (quando ativo) bloqueia executáveis sem assinatura e sem reputação positiva.
- Não modificar o arquivo depois de assinado. No pipeline, o rcedit precisa rodar antes da assinatura, e o Godot já faz nessa ordem: `modify_template`, depois o export, depois `_code_sign`.

**Recomendação para o Infinity Blocks:** lançar sem assinatura (custo zero) e incluir na página uma nota: "O Windows pode mostrar o aviso do SmartScreen; clique em *Mais informações* > *Executar assim mesmo*." Quem instala pelo app do itch costuma ter menos atrito, mas isso é observação da comunidade, não doc oficial. Reavaliar o Artifact Signing se o jogo for pago ou crescer. Como os requisitos de elegibilidade de identidade (país, pessoa física ou empresa) mudam, é preciso conferir na doc do Azure antes de contratar; esse ponto não foi verificado aqui.

## 5. butler (itch.io)

- **Instalação:** pela página [itchio.itch.io/butler](https://itchio.itch.io/butler), ou, em automação, pela URL permanente `https://broth.itch.zone/butler/<canal>/LATEST/archive/default`, com `<canal>` = `linux-amd64` ou `windows-amd64`. Os links da página do itch expiram. O app do itch também traz o butler em `%APPDATA%\itch\broth\butler\versions\<versão>\butler.exe`. Para verificar, rodar `butler version`. — [Installing butler](https://itch.io/docs/butler/installing.html)
- **Login:** `butler login` abre o navegador e salva as credenciais localmente. No CI, definir a variável de ambiente `BUTLER_API_KEY`. A chave fica na página de API keys do itch (source `wharf`). Se ela vazar num log público, "consider it burned and revoke it immediately". — [Logging in](https://itch.io/docs/butler/login.html)
- **Push:** `butler push <diretório|zip> usuario/jogo:canal`. — [Pushing builds](https://itch.io/docs/butler/pushing.html)
  - **Canais:** nomes com `win` ou `windows` recebem a tag Windows automaticamente (`linux`, `mac` e `osx` funcionam igual). Usar minúsculas separadas por hífen. Sugestão: `windows` para o estável e `windows-beta` para testes.
  - **Versionamento:** `--userversion 1.2.0` ou `--userversion-file VERSION` (arquivo UTF-8 sem BOM, uma linha). Sem isso, o itch numera sozinho.
  - `--if-changed` pula o push quando nada mudou. `--dry-run` lista o que seria enviado. `--ignore <padrão>` exclui arquivos.
  - O butler envia só o diff (economia típica de 80 a 95%), e o app do itch aplica patches nos jogadores.

## 6. CI com GitHub Actions (pipeline recomendado)

Exemplos da comunidade consultados: [firebelley/godot-export](https://github.com/firebelley/godot-export) (v8.0.0; recebe as URLs do editor Linux e do `.tpz`; o input `wine_path` permite rodar o rcedit no Ubuntu), [abarichello/godot-ci](https://github.com/abarichello/godot-ci) (imagem Docker `barichello/godot-ci:<versão>`, segredos `BUTLER_API_KEY`, `ITCHIO_USERNAME`, `ITCHIO_GAME`) e [yeslayla/butler-publish-itchio-action](https://github.com/manleydev/butler-publish-itchio-action) (inputs `BUTLER_CREDENTIALS`, `CHANNEL`, `ITCH_GAME`, `ITCH_USER`, `PACKAGE`, `VERSION`). São de terceiros e não fazem parte da documentação oficial.

**Recomendação:** rodar num runner `windows-latest`, com Godot padrão + templates oficiais + rcedit nativo (sem WINE) + butler pelo broth. Assim não há dependência de actions de terceiros. Esboço, não testado:

```yaml
name: release
on:
  push:
    tags: ["v*"]
jobs:
  windows:
    runs-on: windows-latest
    env:
      GODOT_VERSION: 4.4.1
    steps:
      - uses: actions/checkout@v4
      - name: Baixar Godot, templates, rcedit e butler
        shell: pwsh
        run: |
          $base = "https://github.com/godotengine/godot-builds/releases/download/$env:GODOT_VERSION-stable"
          Invoke-WebRequest "$base/Godot_v$env:GODOT_VERSION-stable_win64.exe.zip" -OutFile godot.zip
          Expand-Archive godot.zip -DestinationPath tools
          Invoke-WebRequest "$base/Godot_v$env:GODOT_VERSION-stable_export_templates.tpz" -OutFile tpl.zip
          Expand-Archive tpl.zip -DestinationPath tpl
          $dest = "$env:APPDATA\Godot\export_templates\$env:GODOT_VERSION.stable"
          New-Item -ItemType Directory -Force $dest | Out-Null
          Move-Item tpl\templates\* $dest
          Invoke-WebRequest "https://github.com/electron/rcedit/releases/download/v2.0.0/rcedit-x64.exe" -OutFile tools\rcedit.exe
          Invoke-WebRequest "https://broth.itch.zone/butler/windows-amd64/LATEST/archive/default" -OutFile butler.zip
          Expand-Archive butler.zip -DestinationPath tools\butler
      - name: Configurar rcedit nas Editor Settings
        shell: pwsh
        run: |
          # Abrir o editor uma vez gera editor_settings-4.4.tres; depois definir export/windows/rcedit.
          # Alternativa: criar o arquivo com a linha:  export/windows/rcedit = "<caminho>\tools\rcedit.exe"
          # Caminho: %APPDATA%\Godot\editor_settings-4.4.tres  (validar no primeiro run)
      - name: Exportar
        shell: pwsh
        run: |
          New-Item -ItemType Directory -Force build\windows | Out-Null
          $godot = (Get-ChildItem tools -Filter "Godot_v*_win64_console.exe" -Recurse).FullName
          & $godot --headless --path . --import
          & $godot --headless --path . --export-release "Windows Desktop" build/windows/InfinityBlocks.exe
      - name: Publicar no itch.io
        shell: pwsh
        env:
          BUTLER_API_KEY: ${{ secrets.BUTLER_API_KEY }}
        run: |
          $v = "${{ github.ref_name }}".TrimStart("v")
          tools\butler\butler.exe push build\windows <usuario-itch>/infinity-blocks:windows --userversion $v --if-changed
```

Pontos a validar na implementação (não verificados nesta pesquisa):

- o nome do arquivo de Editor Settings no 4.4 e se dá para escrevê-lo antes da primeira execução;
- a versão atual do rcedit no GitHub;
- se `--import` é necessário antes do primeiro export headless num checkout limpo (a pasta `.godot/` não é versionada).

Uma alternativa mais barata em minutos de CI é um runner Ubuntu com `firebelley/godot-export` e WINE para o rcedit.

## 7. Página do jogo no itch.io

Fontes: [Getting started](https://itch.io/docs/creators/getting-started), [Pricing](https://itch.io/docs/creators/pricing), [Payments](https://itch.io/docs/creators/payments), [Quality guidelines](https://itch.io/docs/creators/quality-guidelines).

- **Criação:** *Dashboard > Create new game*. Preencher título, descrição curta, imagem de capa (proporção 315:250; mínimo 315x250, recomendado 630x500) e de 3 a 5 screenshots. Classificação: "Game". Tipo: "Downloadable". Até 10 tags, e a aba Metadata para mais detalhes. A página nasce privada ("Draft"). "Public restricted" publica sem permitir compras.
- **Preço:**
  - **No payments:** tudo grátis, sem pedido de doação.
  - **$0 or Donate:** pede uma doação sugerida, que pode ser pulada. É o "pague quanto quiser" com mínimo zero. Quem paga ganha *ownership* e chave de download; quem pula só baixa.
  - **Paid:** preço mínimo, e o comprador sempre pode pagar mais ("30% of all money spent on itch.io is 'extra' money"). Definir o preço pelo mínimo do projeto, não por arquivo.
- **Taxas e receita:** a divisão aberta (*open revenue sharing*) tem padrão de 10% para o itch e vai de 0 a 100%, à escolha do vendedor. O processador cobra US$ 0,30 + 2,9%, e por isso a doc sugere preços de pelo menos US$ 2. No modo de pagamento *Payouts* (o itch recebe e repassa), é obrigatório fazer a entrevista fiscal. Sem TIN, há retenção padrão de 30% para não residentes nos EUA, que pode cair via tratado com um TIN válido. No modo *direct to you*, a sua conta PayPal ou Stripe é o merchant of record e responde por chargebacks.
- **Qualidade e indexação:** enviar os arquivos diretamente ao itch (não apenas links), marcar só as plataformas suportadas (Windows), usar tags relevantes e não exagerar nas classificações, porque isso pode ser tratado como spam e levar à remoção da busca.

## 8. Exigências de conteúdo e licença de áudio

- **Termos de serviço** ([itch.io Terms](https://itch.io/docs/legal/terms)): o publicador declara que "own[s] or ha[s] the rights, licenses, permissions and consents" necessários para publicar e distribuir o conteúdo. É proibido violar direitos autorais ou marcas e enviar "viruses or malicious code". O itch remove conteúdo infrator após notificação DMCA.
- **Uso de obras de terceiros** ([Quality guidelines](https://itch.io/docs/creators/quality-guidelines)): "always seek permission from the original creator and give proper credit, otherwise do not upload it". Imitar o visual ou a identidade de outro criador ou empresa é proibido. Isso reforça a regra do GLOSSARY: nada de marca, música ou visual de jogos existentes.
- **IA generativa:** a divulgação é obrigatória para páginas de assets e trilhas sonoras e incentivada para jogos. Não declarar pode levar a *delisting*. IA "tradicional" de jogo (pathfinding, geração procedural) não conta. — Quality guidelines
- **Áudio (Epidemic Sound):** o itch não tem regra específica para música. Vale a garantia geral de direitos acima. Se a trilha ou os efeitos vierem da Epidemic Sound, a licença precisa cobrir a distribuição em jogo comercial ou gratuito no itch.io; essa é a questão do ticket 03 (`03-licenca-epidemic-sound.md`). Recomenda-se colocar uma seção de **Créditos** na descrição da página e um arquivo de créditos ou licenças no build.
- **Conteúdo adulto:** se não for marcado, todas as páginas do criador podem sair da indexação. Não se aplica ao Infinity Blocks.

## Pipeline recomendado (resumo)

1. Instalar o editor **padrão** 4.4.1 e os templates `Godot_v4.4.1-stable_export_templates.tpz`. Manter o editor mono só se houver plano de usar C#.
2. Criar o preset "Windows Desktop": `x86_64`, `embed_pck = false`, `modify_resources = true` com metadados (`company_name`, `product_name = Infinity Blocks`, `file_description`, `file_version = X.Y.Z.0`), `application/icon` com PNG ou SVG 256 px e `export_console_wrapper` em "Debug Only". Versionar o `export_presets.cfg` e manter `.godot/export_credentials.cfg` fora do git.
3. Baixar o `rcedit-x64.exe` e configurar em *Editor Settings > Export > Windows > rcedit*. Definir também o *Windows Native Icon* em Project Settings.
4. Lançar sem assinatura de código e com a nota sobre o SmartScreen na página. Reavaliar o Artifact Signing depois.
5. Criar a página no itch (Downloadable, Windows, "$0 or Donate" ou "Paid", capa 630x500, screenshots, créditos de áudio). Deixar em Draft até o primeiro push.
6. Fazer o primeiro push manual: `butler login` e depois `butler push build/windows <usuario>/infinity-blocks:windows --userversion 0.1.0`.
7. Automatizar com GitHub Actions disparado por tag `v*` (esboço na seção 6) e o segredo `BUTLER_API_KEY`.
