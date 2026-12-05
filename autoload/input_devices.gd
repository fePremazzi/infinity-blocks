extends Node
## Instala os binds padrão ao abrir o jogo. A fatia 5 acrescenta o remapeamento salvo.


func _ready() -> void:
	DefaultBindings.install()
