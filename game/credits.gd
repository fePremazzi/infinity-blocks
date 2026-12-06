class_name Credits
extends RefCounted
## Lê a tabela do CREDITS.md (Caminho | Asset | Autor | URL | Licença | Uso) para a tela de Créditos.

const COLUMNS := ["path", "asset", "author", "url", "license", "use"]


static func parse(markdown: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var in_table := false
	for line in markdown.split("\n"):
		line = line.strip_edges()
		if not line.begins_with("|"):
			in_table = false
			continue
		var cells := line.trim_prefix("|").trim_suffix("|").split("|")
		if not in_table:
			in_table = true  # cabeçalho
			continue
		if cells.size() != COLUMNS.size() or cells[0].strip_edges().begins_with("-"):
			continue
		var row := {}
		for i in COLUMNS.size():
			row[COLUMNS[i]] = cells[i].strip_edges()
		rows.append(row)
	return rows
