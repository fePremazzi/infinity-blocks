# Juice e feedback visual

Type: grilling
Status: resolved
Blocked by: 07, 10, 11

## Question

Que feedback visual acompanha cada evento do jogo, e com que intensidade? Partindo da lista de eventos com SFX de [Direção sonora e seleção de músicas e SFX](11-direcao-sonora-e-selecao-de-audio.md), do layout de [Layout da tela de jogo](10-layout-da-tela-de-jogo.md) e da direção de [Ambientação e direção de arte](07-ambientacao-e-direcao-de-arte.md), é preciso decidir:
- a animação de limpar linha (dentro dos 20 ticks de atraso de limpeza) e da dissolução do Infinito;
- partículas: onde aparecem e quanto, sem competir com o Tabuleiro;
- tremor de tela: em quais eventos (hard drop, 4 linhas, perfect clear) e a amplitude em pixels a 640×360;
- o texto de ação efêmero (T-SPIN DOUBLE, B2B, combo): duração, entrada e saída;
- a celebração de 4 linhas, T-spin e perfect clear;
- o aviso visual de Perigo, combinando com o batimento e o filtro da música;
- o que muda quando o jogador desliga tremor e flashes.

## Answer

Decidido com o humano em 2026-12-04. Tudo é Apresentação, disparado pelos eventos da Simulação.

- **Sem hit-stop.** Nenhum efeito atrasa a Simulação: as animações cabem no atraso de limpeza (20 ticks) e no ARE (6 ticks); textos e partículas seguem por cima do jogo.
- **Limpar linha (20 ticks):**
  - ticks 0–4: as linhas acendem no tom claro de cada bloco;
  - ticks 4–16: cada bloco se parte em 2–3 estilhaços de cristal, do centro para as bordas;
  - ticks 16–20: as linhas de cima descem de uma vez e assentam com quique de 1 px.
- **Dissolução do Infinito:** as linhas se desfazem em pixels em ~60 ticks; os pixels sobem como estrelas em direção à constelação ∞ da Deriva.
- **Partículas:** pixel-perfect (1 px ou estilhaço 2×2, sem rotação nem borrão), na cor da Peça (Endesga 32), só sobre o Tabuleiro e a moldura, teto de ~256 vivas. Hard drop: rastro vertical de 6 frames e poeira de cristal no impacto.
- **Tremor de tela:** só o Tabuleiro e a moldura, em pixels inteiros, com queda linear.

| Evento | Tremor |
|---|---|
| Hard drop | 1 px para baixo, 2 frames |
| Quadra; T-spin double ou triple | 2 px, 10 frames |
| Perfect clear; top-out | 3 px, 15 frames |
| Lixo recebido (versus futuro) | 1 px para cima |

- **Quadra (Quad):** nome da limpeza de 4 linhas, no texto da tela e no glossário.
- **Texto de ação efêmero** (esquerda, y ≈ 270–310):
  - mostra DOUBLE, TRIPLE, QUADRA (sem SINGLE), T-SPIN [MINI] SINGLE/DOUBLE/TRIPLE, B2B ×N em dourado e COMBO N em linha própria;
  - 90 ticks; entra deslizando da esquerda em 6 frames com 1 frame de brilho; sai dissolvendo em 10 frames; um evento novo substitui o anterior;
  - **PERFECT CLEAR** aparece grande e centralizado sobre o Tabuleiro por 2 s.
- **Celebrações:**
  - Quadra: estilhaços maiores, cristais da moldura acendem em onda de baixo para cima, fundo pulsa.
  - T-spin: contorno roxo brilhante no T por 6 frames ao detectar o giro; estilhaços roxos na limpeza.
  - Perfect clear: moldura acende inteira, explosão de partículas pelo Tabuleiro, estouro de estrelas no fundo.
  - Subida de nível: "LEVEL N" sobre o Tabuleiro por 1 s, mais o brilho do fundo.
  - Troca de Região: o "salto" de [Ambientação e direção de arte](07-ambientacao-e-direcao-de-arte.md).
- **Peça:** escurece até 1 tom enquanto o lock delay corre; ao travar, acende no tom claro por 4 frames; mover e girar sem efeito. Hold: brilho no painel; hold indisponível faz o painel tremer 1 px.
- **Perigo:** cristais da moldura pulsam em vermelho a ~1 Hz, em sincronia com o batimento de [Direção sonora e seleção de músicas e SFX](11-direcao-sonora-e-selecao-de-audio.md); gradiente vermelho sutil nas 4 linhas de cima; tudo some aos poucos quando o Perigo passa.
- **Acessibilidade:**
  - Tremor desligado: nenhum tremor.
  - Flashes desligados: nada acende em branco nem cobre a tela; acendimentos viram mudanças de no máximo 1 tom; o "salto" vira fade; o Perigo fica com moldura vermelha fixa; o perfect clear mantém as partículas sem flash.
  - Sem opção extra de "efeitos reduzidos": o "Fundo simples" cobre o resto.

**Atualização (2026-12-05, montagem do GDD):** o texto de subida de nível é traduzido: "NÍVEL N" em PT-BR e "LEVEL N" em inglês, como o resto do HUD em [Fonte pixel e tipografia](18-fonte-pixel-e-tipografia.md).
