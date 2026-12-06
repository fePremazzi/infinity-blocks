extends GdUnitTestSuite
## Cobertura das fontes (ticket 19): os acentos do PT-BR e os símbolos usados no jogo.

const MICRO := "res://assets/fonts/micro.png"
const MONOGRAM := "res://assets/fonts/thirdparty/monogram-extended.ttf"
const UPPER := "ÁÂÃÀÉÊÍÓÔÕÚÇ"
const LOWER := "áâãàéêíóôõúç"


func _missing(path: String, chars: String) -> String:
	var font: Font = load(path)
	var out := ""
	for ch in chars:
		if not font.has_char(ch.unicode_at(0)):
			out += ch
	return out


func test_micro_has_uppercase_digits_accents_and_symbols() -> void:
	assert_str(_missing(MICRO, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789" + UPPER + "×←→↑.:-+%")).is_empty()


func test_micro_glyphs_are_four_pixels_wide() -> void:
	var font: Font = load(MICRO)
	assert_float(font.get_string_size("ABC", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x).is_equal(12.0)


func test_monogram_has_both_cases_with_accents_and_the_menu_symbols() -> void:
	assert_str(_missing(MONOGRAM, "AZaz09" + UPPER + LOWER + "×←→↑↓◀▶—·∞%")).is_empty()
