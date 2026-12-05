class_name Codec
## Peças do formato binário: CRC32 (IEEE) e varint (LEB128 sem sinal).

static var _crc_table := PackedInt64Array()


static func crc32(bytes: PackedByteArray) -> int:
	if _crc_table.is_empty():
		_crc_table.resize(256)
		for n in 256:
			var c := n
			for k in 8:
				c = (0xEDB88320 ^ (c >> 1)) if c & 1 else (c >> 1)
			_crc_table[n] = c
	var crc := 0xFFFFFFFF
	for b in bytes:
		crc = _crc_table[(crc ^ b) & 0xFF] ^ (crc >> 8)
	return crc ^ 0xFFFFFFFF


static func put_varint(out: StreamPeerBuffer, value: int) -> void:
	assert(value >= 0, "varint só aceita valores não negativos")
	while value >= 0x80:
		out.put_u8((value & 0x7F) | 0x80)
		value >>= 7
	out.put_u8(value)


## Devolve -1 se os bytes acabarem antes do fim do número.
static func get_varint(src: StreamPeerBuffer) -> int:
	var value := 0
	var shift := 0
	while shift < 63:
		if src.get_available_bytes() < 1:
			return -1
		var b := src.get_u8()
		value |= (b & 0x7F) << shift
		if b & 0x80 == 0:
			return value
		shift += 7
	return -1
