class_name FrameStats
extends RefCounted
## Collects samples (frame times, ms per tick, bytes per second) and reports
## average, max and percentiles. Used by stress scenes and spikes (TEST_PLAN §6.2).

var _samples: PackedFloat64Array = PackedFloat64Array()


func add(value: float) -> void:
	_samples.append(value)


func size() -> int:
	return _samples.size()


func clear() -> void:
	_samples.clear()


func average() -> float:
	if _samples.is_empty():
		return 0.0
	var total: float = 0.0
	for value: float in _samples:
		total += value
	return total / _samples.size()


func max_value() -> float:
	if _samples.is_empty():
		return 0.0
	var result: float = _samples[0]
	for value: float in _samples:
		result = maxf(result, value)
	return result


## Value below which [param fraction] (0..1) of samples fall (nearest-rank).
func percentile(fraction: float) -> float:
	if _samples.is_empty():
		return 0.0
	var sorted: PackedFloat64Array = _samples.duplicate()
	sorted.sort()
	var rank: int = clampi(ceili(clampf(fraction, 0.0, 1.0) * sorted.size()) - 1, 0, sorted.size() - 1)
	return sorted[rank]
