class_name Palette
## Cores placeholder das Peças (tons da Endesga 32, com os ajustes do layout: T roxo mais frio,
## J azul médio mais claro). A arte final (fatia 6) substitui tudo isto por sprites.

const OUTLINE := Color("181425")
const BACKGROUND := Color("0b0a14")
const BOARD_PANEL := Color(0.05, 0.05, 0.1, 0.85)
## Vidro do Tabuleiro: escuro o bastante para as Peças se destacarem, mas deixa ver o fundo rolando.
const BOARD_GLASS := Color(0.05, 0.05, 0.1, 0.65)
const GRID := Color(1, 1, 1, 0.04)
const FRAME := Color("3a4466")
## Lixo: cinza, sem brilho de cor.
const GARBAGE := Color("8b9bb4")
const LABEL := Color("8b9bb4")
const VALUE := Color("ffffff")
const TSPIN_TEXT := Color("9a6bd6")
const B2B_TEXT := Color("feae34")
const QUAD_TEXT := Color("2ce8f5")

## Base e sombra por Peça, na ordem I O T S Z J L.
const BASE: Array[Color] = [
	Color("2ce8f5"), Color("fee761"), Color("9a6bd6"), Color("63c74d"),
	Color("e43b44"), Color("3d7be0"), Color("f77622"),
]
const SHADE: Array[Color] = [
	Color("0099db"), Color("feae34"), Color("5a3d9a"), Color("3e8948"),
	Color("a22633"), Color("124e89"), Color("be4a2f"),
]


static func light(kind: int) -> Color:
	return BASE[kind].lerp(Color.WHITE, 0.45)
