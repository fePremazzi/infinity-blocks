# Montagem do GDD e da especificação técnica

Type: task
Status: claimed
Blocked by: 01–20 (todos resolvidos)

## Question

Consolidar todas as decisões do mapa no artefato de destino: um **GDD com a especificação técnica** do Infinity Blocks, pronto para a implementação começar sem decisão pendente.

O trabalho:
- montar um documento em `docs/` (por exemplo `docs/gdd.md`) que **aponta** para os tickets em vez de copiar tudo, mas reúne num lugar só: visão e pilares, regras e modos, controles, telas e fluxo, direção de arte, juice, áudio, tipografia, arquitetura, dados salvos, assets, build e publicação;
- conferir contradições entre tickets (por exemplo, as notas do mapa e decisões posteriores) e registrar a correção onde a decisão vive;
- listar o que ficou provisório (a seleção de faixas por slot, o tamanho nativo da monogram, os pontos não verificados da exportação) como checagens da implementação, não como decisões abertas;
- propor a ordem de implementação em fatias verticais (por exemplo: Simulação + testes → tela de jogo mínima → modos → menus → arte e áudio → build), sem detalhar tarefas;
- revisão final com o humano antes de fechar o mapa.
