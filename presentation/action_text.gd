class_name ActionText
## Texto de ação efêmero à esquerda (ticket 15): o que mostrar depois de uma limpeza e como anima.
## DUPLA, TRIPLA, QUADRA (sem SIMPLES); T-SPIN [MINI] com o nome das linhas embaixo; B2B (×N na
## sequência, com X: a Micro só tem maiúsculas) em dourado; COMBO N em linha própria. O PERFECT CLEAR é um banner sobre o Tabuleiro.
## Anima em 90 ticks: entra deslizando da esquerda em 6 frames, brilha 1 frame e some dissolvendo
## nos últimos 10. Um evento novo substitui o anterior.

const LINE_NAMES := ["", "ACTION_SINGLE", "ACTION_DOUBLE", "ACTION_TRIPLE", "ACTION_QUAD"]
const FRAMES := 90
const SLIDE_FRAMES := 6
const SLIDE_PX := 24
const DISSOLVE_FRAMES := 10


## Linhas de texto [texto, cor] para uma limpeza (dados do LINES_CLEARED) e a sequência de B2B.
static func lines(d: Dictionary, b2b_chain: int) -> Array:
	var out: Array = []
	var name := Loc.t(LINE_NAMES[d.lines]) if d.lines > 0 else ""
	if d.tspin != TSpin.NONE:
		out.append(["T-SPIN MINI" if d.tspin == TSpin.MINI else "T-SPIN", Palette.TSPIN_TEXT])
		if d.lines > 0:
			out.append([name, Palette.TSPIN_TEXT])
	elif d.lines >= 2:
		out.append([name, Palette.QUAD_TEXT if d.lines == 4 else Palette.VALUE])
	if d.b2b:
		out.append(["B2B" if b2b_chain <= 1 else "B2B X%d" % b2b_chain, Palette.B2B_TEXT])
	if d.combo >= 1:
		out.append(["COMBO %d" % d.combo, Palette.VALUE])
	return out


## Pose no frame `frame` desde que apareceu: deslocamento em x, opacidade e o brilho de 1 frame.
static func pose(frame: int) -> Dictionary:
	var dx := 0
	if frame < SLIDE_FRAMES:
		dx = -roundi(float(SLIDE_PX * (SLIDE_FRAMES - frame)) / SLIDE_FRAMES)
	var alpha := 1.0
	if frame >= FRAMES:
		alpha = 0.0
	elif frame > FRAMES - DISSOLVE_FRAMES:
		alpha = float(FRAMES - frame) / DISSOLVE_FRAMES
	return {"dx": dx, "alpha": alpha, "glint": frame == SLIDE_FRAMES}


## Sequência de B2B contada pela Apresentação: soma a cada limpeza B2B e zera numa limpeza que
## não é. T-spin sem linha não mexe.
class Chain:
	var count := 0

	func on_clear(d: Dictionary) -> int:
		if d.lines == 0:
			return count
		count = count + 1 if d.b2b else 0
		return count
