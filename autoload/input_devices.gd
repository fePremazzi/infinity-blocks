extends Node
## Instala os binds padrão ao abrir o jogo. Os remapeados salvos entram logo depois, pelo Settings.


func _ready() -> void:
	DefaultBindings.install()
