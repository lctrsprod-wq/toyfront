class_name NpcStateCodec
extends RefCounted
## Packs NPC transforms for the batched sync mode of the T-012 spike:
## per NPC, position as 3 x int16 centimetres (+-327 m) and yaw as one byte.

const BYTES_PER_NPC: int = 7
const _CM: float = 100.0
const _LIMIT: int = 32767


## Encodes parallel arrays of positions and yaws (same size) into a byte payload.
static func encode(positions: PackedVector3Array, yaws: PackedFloat32Array) -> PackedByteArray:
	assert(positions.size() == yaws.size(), "positions and yaws must match")
	var out: PackedByteArray = PackedByteArray()
	out.resize(positions.size() * BYTES_PER_NPC)
	for i: int in positions.size():
		var offset: int = i * BYTES_PER_NPC
		var p: Vector3 = positions[i]
		out.encode_s16(offset, _quantize(p.x))
		out.encode_s16(offset + 2, _quantize(p.y))
		out.encode_s16(offset + 4, _quantize(p.z))
		out.encode_u8(offset + 6, encode_yaw(yaws[i]))
	return out


## Number of NPC records in [param payload], or -1 if the size is not a whole number of records.
static func count(payload: PackedByteArray) -> int:
	if payload.size() % BYTES_PER_NPC != 0:
		return -1
	@warning_ignore("integer_division")
	return payload.size() / BYTES_PER_NPC


static func decode_position(payload: PackedByteArray, index: int) -> Vector3:
	var offset: int = index * BYTES_PER_NPC
	return Vector3(
		payload.decode_s16(offset) / _CM,
		payload.decode_s16(offset + 2) / _CM,
		payload.decode_s16(offset + 4) / _CM)


static func decode_yaw(payload: PackedByteArray, index: int) -> float:
	return payload.decode_u8(index * BYTES_PER_NPC + 6) / 256.0 * TAU


## Yaw in radians (any range) to one byte, 1.4 degree steps.
static func encode_yaw(yaw: float) -> int:
	return int(roundf(fposmod(yaw, TAU) / TAU * 256.0)) % 256


static func _quantize(metres: float) -> int:
	return clampi(int(roundf(metres * _CM)), -_LIMIT, _LIMIT)
