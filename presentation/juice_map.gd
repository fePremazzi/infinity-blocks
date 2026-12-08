class_name JuiceMap
## Quais efeitos visuais e de vibração os eventos de um tick disparam (ticket 15). Função pura,
## como o SoundMap: devolve descrições de efeitos e a Apresentação (BoardView, FxLayer) os mostra.
##
## Efeitos ({kind: ...}):
##   shake       {px, frames, dir}       só o mais forte do tick; nenhum com o tremor desligado
##   shards      {rows, cells, big, tspin}
##   trail       {rows, cells, piece}    rastro do hard drop (linhas que a Peça caiu)
##   dust        {cells, piece}          poeira de cristal no impacto do hard drop
##   lock_flash  {cells, piece}          a Peça travada acende por 4 frames
##   rumble      {strength, ms}          vibração do controle, já escalada pela opção
##   banner      {text, seconds}         texto grande sobre o Tabuleiro (PERFECT CLEAR, NÍVEL N)
##   celebrate   {type}                  "quad" ou "pc" (o PC já cobre a Quadra do mesmo tick)
##   hold_glow   {}                      o painel do hold brilha
##   hold_shake  {}                      hold negado: o painel treme 1 px
## `settings`: {shake: bool, flashes: bool, vibration: 0–100}.

const LOCK_FLASH_FRAMES := 4


static func for_events(events: Array[SimEvent], settings: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var shake := {}
	var rumble := {}
	# Onde a Peça travou: o hard drop vem antes do LOCKED no mesmo tick.
	var locked := {"cells": [], "piece": 0}
	for e in events:
		if e.type == SimEvent.LOCKED:
			locked = {"cells": e.data.get("cells", []), "piece": e.data.kind}
	for e in events:
		match e.type:
			SimEvent.HARD_DROPPED:
				if e.data.rows > 0:
					out.append({"kind": "trail", "rows": e.data.rows, "cells": locked.cells, "piece": locked.piece})
				out.append({"kind": "dust", "cells": locked.cells, "piece": locked.piece})
				shake = _stronger(shake, {"kind": "shake", "px": 1, "frames": 2, "dir": Vector2i.DOWN})
			SimEvent.LOCKED:
				out.append({"kind": "lock_flash", "cells": locked.cells, "piece": locked.piece})
			SimEvent.LINES_CLEARED:
				var d := e.data
				var tspin_big: bool = d.tspin == TSpin.FULL and d.lines >= 2
				if d.lines > 0:
					out.append({"kind": "shards", "rows": d.rows, "cells": d.cells,
						"big": d.lines == 4 or d.perfect_clear, "tspin": d.tspin != TSpin.NONE})
				if d.perfect_clear:
					out.append({"kind": "banner", "text": "PERFECT CLEAR", "seconds": 2.0})
					out.append({"kind": "celebrate", "type": "pc"})
				elif d.lines == 4:
					out.append({"kind": "celebrate", "type": "quad"})
				if d.perfect_clear:
					shake = _stronger(shake, {"kind": "shake", "px": 3, "frames": 15, "dir": Vector2i.ZERO})
					rumble = {"kind": "rumble", "strength": 1.0, "ms": 400}
				elif d.lines == 4 or tspin_big:
					shake = _stronger(shake, {"kind": "shake", "px": 2, "frames": 10, "dir": Vector2i.ZERO})
					rumble = {"kind": "rumble", "strength": 0.6, "ms": 200}
			SimEvent.LEVEL_UP:
				out.append({"kind": "banner", "text": Loc.f("BANNER_LEVEL", [e.data.level]), "seconds": 1.0})
			SimEvent.HELD:
				out.append({"kind": "hold_glow"})
			SimEvent.HOLD_DENIED:
				out.append({"kind": "hold_shake"})
			SimEvent.TOP_OUT:
				shake = _stronger(shake, {"kind": "shake", "px": 3, "frames": 15, "dir": Vector2i.ZERO})
				rumble = {"kind": "rumble", "strength": 1.0, "ms": 500}
	if not shake.is_empty() and settings.shake:
		out.append(shake)
	if not rumble.is_empty() and settings.vibration > 0:
		rumble.strength = rumble.strength * settings.vibration / 100.0
		out.append(rumble)
	return out


static func _stronger(current: Dictionary, candidate: Dictionary) -> Dictionary:
	if current.is_empty() or candidate.px >= current.px:
		return candidate
	return current
