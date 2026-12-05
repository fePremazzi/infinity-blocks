# Pipeline de build e publicação

Type: grilling
Status: resolved
Blocked by: 06, 12, 17

## Question

Como o Infinity Blocks vira um build publicado no itch.io? A partir de [Exportação Windows e publicação no itch.io com Godot 4.4.1](06-distribuicao-itch-io.md), é preciso decidir:
- o preset de exportação Windows (PCK separado, ícone via rcedit, nome e metadados do .exe);
- o fluxo no GitHub Actions: quando roda (tag, push na main), testes gdUnit4 antes do build, upload com butler e canais;
- o versionamento (SemVer, `game_version` gravado nos recordes, `rules_version`), changelog e tags;
- a página do itch.io: preço ou "pague quanto quiser", textos em PT-BR e inglês, screenshots e GIFs, aviso do SmartScreen e créditos;
- builds de teste (canal beta) e onde ficam as chaves do butler.

## Answer

Decidido com o humano em 2026-12-05, a partir de [Exportação Windows e publicação no itch.io com Godot 4.4.1](06-distribuicao-itch-io.md).

- **Preset Windows:** x86_64; `InfinityBlocks.exe` + `InfinityBlocks.pck` separados; template release sem console. Ícone `.ico` do ∞ de blocos (16, 32, 48, 256 px) via rcedit. Metadados: produto "Infinity Blocks", empresa "fePremazzi", versão da tag do git.
- **Godot no CI:** script baixa o Godot 4.4.1 padrão e os templates do release oficial no GitHub, conferidos por **SHA-256 fixado** e em cache por versão. Sem action de terceiros para isso.
- **GitHub Actions:**
  - `ci.yml` (push e PR), em **ubuntu e windows**: checkout sem LFS → `godot --headless --import` → todos os testes gdUnit4 (Simulação, golden, manifesto de arte, `CREDITS.md`, fontes). As duas plataformas garantem o determinismo cruzado.
  - `release.yml` (tag `v*`, runner windows): testes → exportação → rcedit → zip → `butler push` → GitHub Release com o zip.
- **Versões:** SemVer `vX.Y.Z` (0.x no desenvolvimento, 1.0.0 no lançamento). `game_version` vem da tag e é injetado em `application/config/version` na exportação. `rules_version` é um inteiro independente, que sobe só quando a Simulação muda de comportamento (teste golden quebrando). `CHANGELOG.md` no formato Keep a Changelog, escrito à mão, reaproveitado como devlog.
- **Canais:** `windows` só com tags estáveis; `windows-beta` com `vX.Y.Z-beta.N`. Antes do lançamento a página fica em rascunho/restrita, com chaves de download para quem testa; depois, as betas vão para um projeto restrito `infinity-blocks-beta`. A `BUTLER_API_KEY` fica num *environment* `release` do GitHub com aprovação manual.
- **Preço:** "$0 ou doe", revenue share padrão de 10%.
- **Página do itch.io:** inglês primeiro com seção PT-BR; 5 screenshots 1280×720, 1 GIF de gameplay, capa 630×500; aviso do SmartScreen com passo a passo; créditos espelhando o `CREDITS.md`; gênero Puzzle, "suporta controle", "Made with Godot"; tags `puzzle`, `falling-blocks`, `pixel-art`, `arcade`, `singleplayer`, `space`. **A palavra "Tetris" não aparece** em texto, tags ou metadados.
- **Licença do repositório:** código **MIT**; arte, logo, fonte Micro e sons próprios com **todos os direitos reservados** (`ASSETS-LICENSE.md`); terceiros com a própria licença, conforme o `CREDITS.md`.
