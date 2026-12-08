class_name Loc
## Textos traduzidos (fatia 8). As chaves e os textos em PT-BR e inglês ficam em
## locale/strings.csv; o idioma vem de Opções › Geral › Idioma (Settings.apply troca o locale).
## Para quem não é Node (funções estáticas da Apresentação), no lugar do tr().


static func t(key: String) -> String:
	return String(TranslationServer.translate(key))


## Texto com valores: Loc.f("BANNER_LEVEL", [5]) -> "NÍVEL 5".
static func f(key: String, values: Array) -> String:
	return t(key) % values
