class_name ClockSync
extends RefCounted
## Estimates the offset between the local clock and the server clock from ping/pong samples.
## Uses the median of recent samples so a single delayed packet does not skew the estimate.

const MAX_SAMPLES: int = 8

## Smoothed round-trip time, seconds.
var rtt: float = 0.0
## server_time = local_time + offset, seconds.
var offset: float = 0.0
var has_sample: bool = false

var _rtts: Array[float] = []
var _offsets: Array[float] = []


## Adds one ping/pong measurement. All times are in seconds.
func add_sample(client_send_time: float, server_time: float, client_receive_time: float) -> void:
	var sample_rtt: float = maxf(client_receive_time - client_send_time, 0.0)
	var sample_offset: float = server_time + sample_rtt * 0.5 - client_receive_time
	_push(_rtts, sample_rtt)
	_push(_offsets, sample_offset)
	rtt = _median(_rtts)
	offset = _median(_offsets)
	has_sample = true


func sample_count() -> int:
	return _offsets.size()


func to_server_time(local_time: float) -> float:
	return local_time + offset


func _push(values: Array[float], value: float) -> void:
	values.append(value)
	while values.size() > MAX_SAMPLES:
		values.pop_front()


static func _median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var sorted: Array[float] = []
	sorted.assign(values)
	sorted.sort()
	var count: int = sorted.size()
	var mid: int = count >> 1
	if count % 2 == 1:
		return sorted[mid]
	return (sorted[mid - 1] + sorted[mid]) * 0.5
