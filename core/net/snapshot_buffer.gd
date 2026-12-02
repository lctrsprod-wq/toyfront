class_name SnapshotBuffer
extends RefCounted
## Time-ordered snapshots of a remote entity's transform, sampled with a delay
## to render smooth motion between network updates (see NETWORKING §5.3).

const MAX_SNAPSHOTS: int = 32

## How far past the newest snapshot we may extrapolate, seconds.
var max_extrapolation: float = 0.2

var _times: Array[float] = []
var _positions: Array[Vector3] = []
var _yaws: Array[float] = []


## Adds a snapshot. Snapshots older than or equal to the newest one are ignored.
func push(time: float, position: Vector3, yaw: float) -> void:
	if not _times.is_empty() and time <= _times[_times.size() - 1]:
		return
	_times.append(time)
	_positions.append(position)
	_yaws.append(yaw)
	while _times.size() > MAX_SNAPSHOTS:
		_times.pop_front()
		_positions.pop_front()
		_yaws.pop_front()


func is_empty() -> bool:
	return _times.is_empty()


func size() -> int:
	return _times.size()


func clear() -> void:
	_times.clear()
	_positions.clear()
	_yaws.clear()


func sample_position(time: float) -> Vector3:
	assert(not is_empty(), "sample_position on empty buffer")
	var last: int = _times.size() - 1
	if last == 0 or time <= _times[0]:
		return _positions[0] if time <= _times[0] else _positions[last]
	if time >= _times[last]:
		var span: float = _times[last] - _times[last - 1]
		var ahead: float = minf(time - _times[last], max_extrapolation)
		var velocity: Vector3 = (_positions[last] - _positions[last - 1]) / span
		return _positions[last] + velocity * ahead
	var i: int = _index_before(time)
	var weight: float = (time - _times[i]) / (_times[i + 1] - _times[i])
	return _positions[i].lerp(_positions[i + 1], weight)


func sample_yaw(time: float) -> float:
	assert(not is_empty(), "sample_yaw on empty buffer")
	var last: int = _times.size() - 1
	if time <= _times[0]:
		return _yaws[0]
	if time >= _times[last]:
		return _yaws[last]
	var i: int = _index_before(time)
	var weight: float = (time - _times[i]) / (_times[i + 1] - _times[i])
	return lerp_angle(_yaws[i], _yaws[i + 1], weight)


## Index of the newest snapshot with time <= [param time]. Requires times[0] < time < times[last].
func _index_before(time: float) -> int:
	var i: int = _times.size() - 2
	while i > 0 and _times[i] > time:
		i -= 1
	return i
