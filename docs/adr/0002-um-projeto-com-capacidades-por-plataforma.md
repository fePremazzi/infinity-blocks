# Um projeto só, com Capacidades por Plataforma

O Infinity Blocks vai sair em seis Plataformas: Windows, macOS, Linux, Web, Android e iOS. Decidimos manter **um projeto só e um código só**, sem pasta nem cópia de projeto por Plataforma. Tudo o que muda entre Plataformas fica isolado em poucos pontos conhecidos, e o resto do jogo não sabe em que Plataforma está.

O ponto central é o **Perfil de plataforma**: um objeto puro (`PlatformProfile`) montado por uma função pura a partir dos feature tags da Godot (`PlatformProfile.from_features(...)`), que responde quais Capacidades a Plataforma tem. Um autoload fino, `Platform`, só guarda o Perfil atual. Menus e telas perguntam pela Capacidade ("posso mostrar SAIR?"), nunca pela Plataforma ("estou no iOS?").

Descartamos projetos separados por Plataforma, porque cada correção de regra ou efeito teria de ser feita várias vezes e os Replays e recordes deixariam de ser compatíveis, o que anula a Simulação determinística da [ADR 0001](0001-simulacao-deterministica-com-tabuleiros-independentes.md). Descartamos também uma classe por Plataforma com herança (`DesktopPlatform`, `MobilePlatform`…), porque as diferenças são poucos booleanos e um Perfil de dados é mais fácil de testar.

## Consequences

- Fora do `Platform`, nenhum código consulta `OS.has_feature` ou `OS.get_name`, e um teste varre o código para garantir isso. `OS.is_debug_build()` e o idioma do sistema não são Capacidades e ficam onde estão. As chamadas de janela e VSync do `Settings` continuam no `Settings`, mas só rodam quando o Perfil tem janela.
- Capacidades iniciais, vindas da [auditoria](https://github.com/fePremazzi/infinity-blocks/issues/22): `can_quit`, `has_window_options`, `has_touch` (na Web, só pelos tags `web_android`/`web_ios`), `has_back_button`, `pauses_in_background` e `music_streams`. No desktop, a pausa por perda de foco que já existe continua. Novas Capacidades só entram quando um Porte precisar delas.
- O toque aperta as mesmas ações do InputMap (`TouchScreenButton.action`). O `InputMapper` não muda, o DAS e o ARR seguem dentro da Simulação, e um Replay gravado no celular roda no PC. Se o jogo um dia aceitar gestos que não cabem nas ações, essa porta é reaberta.
- Se uma Plataforma precisar de outro arranjo de tela, ele vira uma cena de layout própria, escolhida pelo Perfil. Tabuleiro, efeitos e lógica de HUD continuam únicos, sem `if mobile` dentro deles.
- `export_presets.cfg` tem um preset por Plataforma, versionado e sem segredos. As senhas ficam em `.godot/export_credentials.cfg`, que é ignorado pelo git.
- O `build_windows.sh` vira `tools/build.sh <plataforma> <versão>`, com a injeção de versão, a fumaça e o empacotamento compartilhados. O `release.yml` ganha um job e um canal do butler por Plataforma.
- `android/build/` só entra no repositório se o Gradle build for usado. A keystore do Android e os certificados da Apple nunca entram: ficam como secrets do ambiente `release`.
