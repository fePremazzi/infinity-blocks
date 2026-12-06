extends GdUnitTestSuite
## Credits.parse: a tabela do CREDITS.md vira as linhas da tela de Créditos.

const MD := """# Créditos

Texto antes da tabela.

| Caminho | Asset | Autor | URL | Licença | Uso |
|---|---|---|---|---|---|
| assets/audio/thirdparty/a.ogg | Space Loop | oragus | https://example.org/a | CC BY 4.0 | Música do menu |
| assets/fonts/thirdparty/monogram.ttf | monogram | datagoblin | https://example.org/m | CC0 | Fonte dos menus |

Texto depois.
"""


func test_reads_each_table_row_and_skips_header_and_separator() -> void:
	var rows := Credits.parse(MD)

	assert_int(rows.size()).is_equal(2)
	assert_dict(rows[0]).is_equal({
		"path": "assets/audio/thirdparty/a.ogg", "asset": "Space Loop", "author": "oragus",
		"url": "https://example.org/a", "license": "CC BY 4.0", "use": "Música do menu",
	})
	assert_str(rows[1].author).is_equal("datagoblin")


func test_file_without_rows_gives_an_empty_list() -> void:
	assert_array(Credits.parse("# Créditos\n\n| Caminho | Asset | Autor | URL | Licença | Uso |\n|---|---|---|---|---|---|\n")).is_empty()


func test_the_real_credits_file_parses() -> void:
	var text := FileAccess.get_file_as_string("res://CREDITS.md")
	assert_str(text).is_not_empty()
	for row: Dictionary in Credits.parse(text):
		assert_str(row.asset).is_not_empty()
