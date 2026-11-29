# Regras e mecânicas do gênero no padrão moderno

Type: research
Status: resolved
Blocked by: —
Research branch: `research/regras-do-genero` (arquivo `research/regras-do-genero.md`)

## Question

Como funcionam, com precisão, as regras do padrão moderno de *falling-block*, num nível de detalhe suficiente para implementar uma Simulação determinística? Os pontos a cobrir são:
- tamanho do Tabuleiro, incluindo a zona oculta acima do topo
- posição e orientação de spawn de cada Peça
- sistema de rotação e as tabelas de *wall kick* completas (para I e para J/L/S/T/Z)
- gerador 7-bag
- regras do hold
- quantas peças aparecem no preview
- lock delay e *move reset* (com limite de resets)
- curva de gravidade por nível
- soft drop e hard drop
- DAS/ARR padrão
- condições de *top-out*
- tabela de pontuação: simples, dupla, tripla, quádrupla, T-spin (mini e completo), Back-to-Back, combos, *perfect clear* e pontos por drop
- condição de subida de nível
- definição usual de cada modo: Maratona, Sprint 40L, Ultra 2 min e Zen/Infinito
- **para o versus futuro:** tabela de linhas de Lixo enviadas, cancelamento e formato da linha de Lixo (com buraco)

Use fontes primárias ou de alta confiança, como a documentação comunitária da Guideline do gênero (TetrisWiki/Hard Drop). Só as mecânicas importam: nada de nomes de marca ou arte.

## Answer

Os achados estão em [`research/regras-do-genero.md`](https://github.com/fePremazzi/infinity-blocks/blob/research/regras-do-genero/research/regras-do-genero.md), no branch `research/regras-do-genero`. As fontes são 12 páginas do TetrisWiki e do Hard Drop, que são comunitárias: a Guideline nunca foi publicada oficialmente. O resumo:
- **Tabuleiro:** 10×40, com 20 linhas visíveis. O spawn é nas linhas 21–22.
- **Rotação:** tabelas de kick completas para J/L/S/T/Z e para I.
- **Peças:** 7-bag. O hold tem 1 slot e só pode ser usado uma vez por Peça. Preview de 5 recomendado.
- **Lock delay:** 0,5 s, com limite de 15 resets.
- **Gravidade:** (0,8 − (n−1)·0,007)^(n−1) segundos por linha, com teto de 20G.
- **Movimento:** DAS de 10 frames, ARR de 2 frames, entry delay de 6 frames.
- **Pontuação:** linhas valem 100/300/500/800 × nível. Back-to-Back multiplica por 1,5. Combo vale 50 × contador × nível. O arquivo traz a regra de T-spin de 3 cantos e o bônus de perfect clear.
- **Modos:** um nível a cada 10 linhas. Maratona de 15 níveis, Sprint de 40 linhas, Ultra de 2 min.
- **Lixo:** 0/1/2/4 linhas por limpeza e 2/4/6 por T-spin. Back-to-Back soma de 1 a 3 e perfect clear manda 10. O lixo fica numa fila com cancelamento e cada linha tem 1 buraco.

Três pontos estão marcados **[não confirmado]**: a recarga dos 15 resets ao atingir uma nova linha mais baixa, o top-out no modo Zen/Infinito, e o delay e limite do lixo que chega. Eles vão para [Regras finais e parâmetros dos modos](08-regras-finais-e-modos.md).
