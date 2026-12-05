# Fluxo de telas e menus

Type: grilling
Status: resolved
Blocked by: 07, 08, 13

## Question

Quais telas o Infinity Blocks tem e como se navega entre elas? Partindo de [Ambientação e direção de arte](07-ambientacao-e-direcao-de-arte.md), [Regras finais e parâmetros dos modos](08-regras-finais-e-modos.md) e [Controles padrão de teclado, mouse e controle de Xbox](13-controles-padrao.md), é preciso decidir:
- a lista de telas: splash, título, seleção de modo (com o recorde de cada modo e o nível inicial da Maratona/Infinito), opções, recordes, créditos, pausa, game over e resultados;
- o grafo de navegação entre elas, incluindo "jogar de novo" e "voltar ao menu";
- os itens e abas da tela de opções (vídeo, áudio, controles, jogabilidade com DAS/ARR e preview, acessibilidade, idioma);
- o conteúdo da pausa e das telas de resultado por modo;
- o que acontece no primeiro boot (idioma, aviso de flashes).

## Answer

Decidido com o humano em 2026-12-04.

- **Telas e navegação:**

```
Primeiro boot ─► Idioma + aviso de fotossensibilidade (uma vez só)
      │
Splash (logo ∞, ~2 s, qualquer tecla pula)
      │
Título = Menu principal: JOGAR · RECORDES · OPÇÕES · CRÉDITOS · SAIR
      │
JOGAR ─► Seleção de modo (4 cartões com o melhor recorde)
      │      └─ Maratona: nível inicial · Infinito: velocidade
      ▼
Partida ─(Esc/Menu)─► Pausa ─► Continuar · Reiniciar · Opções · Sair para o menu
      │
fim ─► Resultados ─► Jogar de novo · Trocar modo · Menu
```

  Sem tela de "pressione start".
- **Partida** entra no glossário: do GO até o fim. Reiniciar cria uma Partida nova com Seed nova.
- **Contagem:** 3-2-1-GO, 0,5 s por passo (2 s), com Tabuleiro, próximas e hold visíveis. Cronômetro de Sprint e Ultra começa no GO. O Infinito não tem contagem: a tela clareia e o jogo começa.
- **Pausa:**
  - Tabuleiro e próximas ficam ocultos na Maratona, no Sprint e no Ultra; visíveis no Infinito.
  - Continuar volta com contagem 3-2-1. Reiniciar não aparece no Infinito. Opções da pausa: só Áudio, Vídeo e Acessibilidade. Sair para o menu pede confirmação, exceto no Infinito.
  - Jogabilidade e Controles só mudam pelo menu principal (alteram a Partida e o Replay).
- **Resultados** (uma tela; título GAME OVER, VITÓRIA, TEMPO! ou FIM):

| Modo | Principal | Extras |
|---|---|---|
| Maratona | pontos | nível, linhas, tempo |
| Sprint | tempo em ms | Peças, PPS |
| Ultra | pontos | linhas, PPS |
| Infinito | linhas, Peças, tempo | sem recorde |

  Todos mostram Quadras, T-spins e maior combo. Recorde novo ganha selo "NOVO RECORDE #N". Sem entrada de nome; o recorde guarda a data.
- **Opções** (abas trocadas com LB/RB; valem na hora, salvas ao sair):
  - Geral: idioma, DAS, ARR, soft drop, número de próximas (1–6), ghost.
  - Controles: remapeamento de teclado e controle, vibração, restaurar padrão.
  - Vídeo: janela / tela cheia sem borda / exclusiva; escala inteira (auto ou 1×–N×); VSync; mostrar FPS.
  - Áudio: Geral, Música, SFX, som de mover.
  - Acessibilidade: modo daltônico, tremor, flashes, fundo simples.
- **Recordes:** abas Maratona (pontos, nível, linhas, data), Sprint (tempo, PPS, data) e Ultra (pontos, linhas, data), top 10 cada, e uma aba **Estatísticas** com totais (Partidas, linhas, Peças, tempo jogado, Quadras, T-spins, maior combo). O Infinito conta nas estatísticas.
- **Primeiro boot:** detecta o idioma do sistema; uma tela única confirma o idioma e mostra o aviso de fotossensibilidade com botão para desligar flashes. Depois, ambos ficam nas Opções.
- **Créditos:** lista rolando gerada do `CREDITS.md`, com os créditos CC-BY e o link do itch.io; qualquer botão acelera, "voltar" sai.
- **Transições:** fade de 0,25 s pelo `SceneRouter`. Os menus compartilham um fundo estrelado contínuo e a música do menu não reinicia entre telas. Entrar e sair da Partida usa o "salto".
- **Sair:** SAIR no menu fecha sem confirmação; sair de uma Partida pede confirmação; Alt+F4 e o X da janela fecham direto (configurações já salvas, a Partida em curso se perde).
