# Exportação Windows e publicação no itch.io com Godot 4.4.1

Type: research
Status: resolved
Blocked by: —
Research branch: `research/distribuicao-itch-io` (arquivo `research/distribuicao-itch-io.md`)

## Question

O que é preciso para exportar o Infinity Blocks como executável Windows e publicar no itch.io? Os pontos a cobrir são:
- templates de exportação do Godot 4.4.1, e se usar o **editor mono** num projeto só GDScript obriga a usar os templates .NET ou o runtime .NET (ou se vale usar o editor padrão)
- embutir o PCK
- ícone e metadados do .exe (rcedit)
- assinatura de código e o alerta do Windows SmartScreen
- o **butler** do itch.io (canais, versionamento, upload via CLI ou CI com GitHub Actions)
- configuração da página do jogo (gratuito ou pago, "pague quanto quiser")
- exigências de conteúdo e licença de áudio na página

## Answer

Os achados estão em [`research/distribuicao-itch-io.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/distribuicao-itch-io/research/distribuicao-itch-io.md), no branch `research/distribuicao-itch-io`. O resumo:
- **Editor mono:** funciona com um projeto só GDScript. O jogo exportado não precisa de .NET, mas o editor mono exige o .NET SDK 8+ instalado. A recomendação é trocar para o editor e os templates **padrão**. Só os templates `4.4.1.stable.mono` estão instalados, então falta baixar os `.tpz` padrão.
- **PCK:** não embutir no .exe, porque atrapalha a assinatura e gera falsos positivos de antivírus.
- **Ícone e metadados do .exe:** exigem o rcedit.
- **SmartScreen:** um certificado EV já não evita o alerta. A recomendação é lançar sem assinatura, com aviso na página, e avaliar o Azure Artifact Signing depois.
- **Upload:** butler com `butler push build/windows <user>/infinity-blocks:windows --userversion X.Y.Z`. O arquivo traz um rascunho de GitHub Actions não testado, usando o secret `BUTLER_API_KEY`.
- **Página no itch.io:** preço "No payments", "$0 or Donate" ou "Paid", com revenue share padrão de 10%. É preciso ter direitos sobre todo o conteúdo, incluindo o áudio (ver ticket 03).

Pontos não verificados: o rcedit em CI headless, a necessidade de `--import` num checkout limpo e a elegibilidade para o Artifact Signing.
