class_name Fnv
## FNV-1a de 32 bits.

const OFFSET := 0x811c9dc5
const PRIME := 0x01000193


static func hash32(bytes: PackedByteArray) -> int:
	var h := OFFSET
	for b in bytes:
		h = ((h ^ b) * PRIME) & 0xFFFFFFFF
	return h
