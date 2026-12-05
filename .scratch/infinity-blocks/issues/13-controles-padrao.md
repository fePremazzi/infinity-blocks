# Controles padrão de teclado, mouse e controle de Xbox

Type: grilling
Status: resolved
Blocked by: 08

## Question

Quais são os binds padrão de cada Comando? Os Comandos definidos em [Regras finais e parâmetros dos modos](08-regras-finais-e-modos.md) são estes:
- mover esquerda/direita
- soft drop
- hard drop
- girar no sentido horário
- girar no sentido anti-horário
- hold
- pausar
- reiniciar partida
- o Comando de 180° reservado

É preciso decidir:
- os binds primários e secundários de teclado (por exemplo setas, WASD, Z/X/C, espaço)
- os binds do controle de Xbox: direcional versus analógico, A/B/X/Y, LB/RB, gatilhos, a zona morta do analógico, e se há vibração e em quais eventos
- o que o mouse faz durante a partida (por exemplo clicar em pausa)
- a navegação de menus por cada dispositivo
- as regras de remapeamento: conflitos, restaurar padrão, e um bind por Comando por dispositivo ou mais de um

## Answer

Decidido com o humano em 2026-12-04.

- **Comandos x ações de interface:** pausar e reiniciar **não** são Comandos. São **ações de interface**, tratadas fora da Simulação e fora do Replay. Os Comandos da Simulação são: mover para a esquerda e para a direita, soft drop, hard drop, girar no sentido horário, girar no sentido anti-horário, hold e o de 180° (reservado, sem bind na v1).
- **Teclado padrão:**

| Comando / ação | Primário | Secundário |
|---|---|---|
| Mover esquerda / direita | ← / → | — |
| Soft drop | ↓ | — |
| Hard drop | Espaço | — |
| Girar horário | X | ↑ |
| Girar anti-horário | Z | Ctrl |
| Hold | C | Shift |
| Girar 180° (reservado) | sem bind | — |
| Pausar | Esc | F1 |
| Reiniciar | R (segurar) | — |

- **Controle de Xbox padrão:**

| Comando / ação | Botão |
|---|---|
| Mover esquerda / direita | Direcional ← / → ou analógico esquerdo |
| Soft drop | Direcional ↓ ou analógico para baixo |
| Hard drop | Direcional ↑ (só o direcional) |
| Girar horário | A, X |
| Girar anti-horário | B, Y |
| Hold | LB, RB |
| Gatilhos | sem bind |
| Pausar | Menu (☰) |
| Reiniciar | View (⧉) (segurar) |

  Analógico: zona morta radial de 0,5; vale o eixo dominante (sem diagonal); nunca faz hard drop. DAS/ARR iguais aos do teclado.
- **Vibração** (Apresentação, reage a eventos da Simulação): ligada por padrão, intensidade 0–100% nas opções.

| Evento | Vibração |
|---|---|
| Hard drop | fraca, 60 ms |
| 4 linhas, T-spin, perfect clear | média, 150 ms |
| Top-out / game over | forte, 300 ms |
| Entrar em Perigo | 2 pulsos fracos |
| Mover, girar | nenhuma |

- **Mouse na partida:** não faz nada; o cursor some enquanto o jogo roda e volta na pausa e nos menus. Perder o foco da janela pausa o jogo em todos os modos (no Infinito, sem mostrar a tela de pausa).
- **Reiniciar:** segurar 0,5 s, com anel de progresso; vale na partida e na pausa. Na Maratona com mais de 2 min de partida, pede confirmação. Desativado no Infinito.
- **Menus:**
  - Teclado: setas; Enter/Espaço confirma; Esc/Backspace volta.
  - Controle: direcional ou analógico; A confirma; B volta; LB/RB trocam de aba.
  - Mouse: hover seleciona; clique esquerdo confirma; clique direito volta.
  - O foco e os ícones seguem o último dispositivo usado (`InputDevices`).
- **Remapeamento:** até 2 binds por Comando por dispositivo. Bind já usado **troca de lugar** com aviso. Esc (teclado) e Menu (controle) ficam fixos em pausar/voltar. "Restaurar padrão" por dispositivo. Salvo em `Settings`.
- **Dispositivos simultâneos:** teclado e controle ativos ao mesmo tempo; o InputMapper soma (OU) os bitmasks.
