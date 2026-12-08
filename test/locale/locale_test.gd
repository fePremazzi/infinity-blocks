extends GdUnitTestSuite
## Localização (fatia 8): o CSV de textos está completo, toda chave usada no código existe, as
## fontes têm todos os caracteres dos dois idiomas e os textos com valor formatam certo.

const CSV := "res://locale/strings.csv"
const LANGS := ["pt_BR", "en"]
## Onde procurar chaves usadas no código.
const SOURCE_DIRS := ["res://ui", "res://game", "res://presentation", "res://autoload"]
## Chaves desenhadas na Micro (HUD, texto de ação, banners); o resto vai na monogram.
const MICRO_PREFIXES := ["HUD_", "ACTION_", "BANNER_", "MODE_MARATHON", "MODE_SPRINT", "MODE_ULTRA", "MODE_INFINITE"]
const KEY_PATTERN := "\"([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+)\""


func after() -> void:
	TranslationServer.set_locale("pt_BR")


## {chave: {pt_BR: texto, en: texto}} lido direto do CSV.
func _table() -> Dictionary:
	var f := FileAccess.open(CSV, FileAccess.READ)
	assert_object(f).is_not_null()
	var header := f.get_csv_line()
	var out := {}
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < header.size() or row[0] == "":
			continue
		var texts := {}
		for i in range(1, header.size()):
			texts[header[i]] = row[i]
		assert_bool(out.has(row[0])).override_failure_message("chave repetida: " + row[0]).is_false()
		out[row[0]] = texts
	return out


func test_every_key_has_text_in_both_languages() -> void:
	var table := _table()
	assert_int(table.size()).is_greater(50)
	for key: String in table:
		for lang: String in LANGS:
			assert_str(table[key].get(lang, "")).override_failure_message("%s sem texto em %s" % [key, lang]).is_not_empty()


func _source_files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_source_files(dir.path_join(d)))
	return out


## Chaves no formato GRUPO_NOME citadas no código.
func _keys_in_code() -> Dictionary:
	var re := RegEx.create_from_string(KEY_PATTERN)
	var found := {}
	for dir: String in SOURCE_DIRS:
		for path in _source_files(dir):
			for m in re.search_all(FileAccess.get_file_as_string(path)):
				found[m.get_string(1)] = path
	return found


func test_every_key_used_in_code_exists() -> void:
	var table := _table()
	var used := _keys_in_code()
	assert_int(used.size()).is_greater(50)
	for key: String in used:
		assert_bool(table.has(key)).override_failure_message("%s (em %s) não está no CSV" % [key, used[key]]).is_true()


func test_every_key_in_the_csv_is_used() -> void:
	var used := _keys_in_code()
	for key: String in _table():
		assert_bool(used.has(key)).override_failure_message("%s está no CSV mas o código não usa" % key).is_true()


func _micro_chars() -> Dictionary:
	var out := {}
	for line in FileAccess.get_file_as_string("res://assets/fonts/micro_chars.txt").split("\n", false):
		out[int(line)] = true
	return out


## Tira os marcadores de formato (%d, %s, %%) antes de conferir os caracteres.
func _visible(text: String) -> String:
	return RegEx.create_from_string("%[0-9]*[ds%]").sub(text, "0", true)


func test_fonts_have_every_character_of_both_languages() -> void:
	var micro := _micro_chars()
	var monogram: Font = UiKit.MONOGRAM
	var table := _table()
	for key: String in table:
		var on_micro := MICRO_PREFIXES.any(func(p: String) -> bool: return key.begins_with(p))
		for lang: String in LANGS:
			var text := _visible(table[key][lang])
			for i in text.length():
				var c := text.unicode_at(i)
				if c == 10:
					continue
				var ok: bool = micro.has(c) if on_micro else monogram.has_char(c)
				assert_bool(ok).override_failure_message("%s (%s): \"%s\" sem o caractere '%s' na %s" % [
					key, lang, table[key][lang], char(c), "Micro" if on_micro else "monogram"]).is_true()


func test_texts_follow_the_language_and_format_values() -> void:
	TranslationServer.set_locale("pt_BR")
	assert_str(Loc.t("MENU_PLAY")).is_equal("JOGAR")
	assert_str(Loc.f("BANNER_LEVEL", [5])).is_equal("NÍVEL 5")
	TranslationServer.set_locale("en")
	assert_str(Loc.t("MENU_PLAY")).is_equal("PLAY")
	assert_str(Loc.f("BANNER_LEVEL", [5])).is_equal("LEVEL 5")
	assert_str(Loc.t("ACTION_QUAD")).is_equal("QUAD")
