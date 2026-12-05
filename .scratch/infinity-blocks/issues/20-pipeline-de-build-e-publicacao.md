# Pipeline de build e publicação

Type: grilling
Status: claimed
Blocked by: 06, 12, 17

## Question

Como o Infinity Blocks vira um build publicado no itch.io? A partir de [Exportação Windows e publicação no itch.io com Godot 4.4.1](06-distribuicao-itch-io.md), é preciso decidir:
- o preset de exportação Windows (PCK separado, ícone via rcedit, nome e metadados do .exe);
- o fluxo no GitHub Actions: quando roda (tag, push na main), testes gdUnit4 antes do build, upload com butler e canais;
- o versionamento (SemVer, `game_version` gravado nos recordes, `rules_version`), changelog e tags;
- a página do itch.io: preço ou "pague quanto quiser", textos em PT-BR e inglês, screenshots e GIFs, aviso do SmartScreen e créditos;
- builds de teste (canal beta) e onde ficam as chaves do butler.
