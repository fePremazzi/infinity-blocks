# Exportação Windows e publicação no itch.io com Godot 4.4.1

Type: research
Status: open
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
