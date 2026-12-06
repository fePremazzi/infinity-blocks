class_name SaveFiles
extends RefCounted
## Arquivos salvos numa pasta (ticket 17). JSON com escrita atômica (.tmp e renomear) e .bak da
## versão anterior. Ao carregar: tenta o arquivo, depois o .bak; se os dois falharem, renomeia o
## quebrado para .corrupt-<data> (nunca apaga) e devolve os padrões.

var base_dir: String
## Carimbo de data para o nome do .corrupt; injetável nos testes.
var clock := func() -> String: return Time.get_datetime_string_from_system(true).replace("-", "").replace(":", "").replace("T", "-")


func _init(p_base_dir: String) -> void:
	base_dir = p_base_dir


func _path(name: String) -> String:
	return base_dir.path_join(name)


func save_json(name: String, data: Dictionary) -> bool:
	return _write_atomic(name, JSON.stringify(data, "\t").to_utf8_buffer())


func load_json(name: String, defaults: Dictionary) -> Dictionary:
	var data: Variant = _load_first(name, _parse)
	return _to_ints(data) if data is Dictionary else defaults.duplicate(true)


## settings.cfg: ConfigFile com a mesma escrita atômica e o mesmo .bak.
func save_config(name: String, cfg: ConfigFile) -> bool:
	return _write_atomic(name, cfg.encode_to_text().to_utf8_buffer())


## Vazio (sem seções) se não houver arquivo bom.
func load_config(name: String) -> ConfigFile:
	var cfg: Variant = _load_first(name, _parse_config)
	return cfg if cfg is ConfigFile else ConfigFile.new()


## Tenta o arquivo e depois o .bak; se nenhum servir, guarda o quebrado como .corrupt-<data>.
func _load_first(name: String, parser: Callable) -> Variant:
	for candidate in [name, name + ".bak"]:
		var data: Variant = parser.call(_path(candidate))
		if data != null:
			return data
	if FileAccess.file_exists(_path(name)):
		DirAccess.rename_absolute(_path(name), _path("%s.corrupt-%s" % [name, clock.call()]))
	return null


func save_bytes(name: String, bytes: PackedByteArray) -> bool:
	return _write_atomic(name, bytes)


## Vazio se o arquivo não existir.
func load_bytes(name: String) -> PackedByteArray:
	if not FileAccess.file_exists(_path(name)):
		return PackedByteArray()
	return FileAccess.get_file_as_bytes(_path(name))


func delete(name: String) -> void:
	if FileAccess.file_exists(_path(name)):
		DirAccess.remove_absolute(_path(name))


## Leva os dados até a versão atual: steps[i] migra da versão i+1 para i+2.
## Sem schema_version, os dados são da versão 1.
static func migrate(data: Dictionary, steps: Array[Callable]) -> Dictionary:
	var version: int = data.get("schema_version", 1)
	while version <= steps.size():
		data = steps[version - 1].call(data)
		version += 1
	data["schema_version"] = version
	return data


func _write_atomic(name: String, bytes: PackedByteArray) -> bool:
	var path := _path(name)
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return false
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bytes)
	f.close()
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(tmp, path) == OK


static func _parse(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return null
	return json.data


static func _parse_config(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var cfg := ConfigFile.new()
	if cfg.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return cfg


## O parser do Godot lê todo número como float; os nossos são inteiros bem abaixo de 2^53.
static func _to_ints(value: Variant) -> Variant:
	if value is float and value == floorf(value):
		return int(value)
	if value is Dictionary:
		var out := {}
		for k: Variant in value:
			out[k] = _to_ints(value[k])
		return out
	if value is Array:
		return value.map(_to_ints)
	return value
