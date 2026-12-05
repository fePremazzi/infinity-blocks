# Montagem do GDD e da especificação técnica

Type: task
Status: resolved
Blocked by: 01–20 (todos resolvidos)

## Question

Consolidar todas as decisões do mapa no artefato de destino: um **GDD com a especificação técnica** do Infinity Blocks, pronto para a implementação começar sem decisão pendente.

O trabalho:
- montar um documento em `docs/` (por exemplo `docs/gdd.md`) que **aponta** para os tickets em vez de copiar tudo, mas reúne num lugar só: visão e pilares, regras e modos, controles, telas e fluxo, direção de arte, juice, áudio, tipografia, arquitetura, dados salvos, assets, build e publicação;
- conferir contradições entre tickets (por exemplo, as notas do mapa e decisões posteriores) e registrar a correção onde a decisão vive;
- listar o que ficou provisório (a seleção de faixas por slot, o tamanho nativo da monogram, os pontos não verificados da exportação) como checagens da implementação, não como decisões abertas;
- propor a ordem de implementação em fatias verticais (por exemplo: Simulação + testes → tela de jogo mínima → modos → menus → arte e áudio → build), sem detalhar tarefas;
- revisão final com o humano antes de fechar o mapa.

## Answer

Feito e aprovado pelo humano em 2026-12-05. O artefato de destino é [`docs/gdd.md`](../../../docs/gdd.md): 17 seções que resumem cada área e apontam para o ticket que guarda a decisão.

- **Pilares** (aprovados): legibilidade acima de tudo; justo e determinístico; calma que vira intensidade.
- **Inconsistências resolvidas**, registradas nos tickets de origem:
  - Lixo no Replay: `.ibr` v1 sem Lixo; o versus cria o v2 ([Formato dos dados salvos](17-formato-dos-dados-salvos.md)).
  - Perigo calculado pela Apresentação, fora da Simulação ([Arquitetura do jogo](09-arquitetura-do-jogo.md)).
  - "NÍVEL N"/"LEVEL N" traduzido ([Juice e feedback visual](15-juice-e-feedback-visual.md)).
- **Checagens da implementação** (provisórios com regra de resolução): seção 14 do GDD.
- **Ordem de implementação** (aprovada): fundação e CI → Simulação núcleo → tela mínima com Maratona → modos e Replay → menus e dados → arte → áudio e juice → localização → publicação.
