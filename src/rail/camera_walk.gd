class_name CameraWalk
extends RefCounted

## One unbroken camera move through timed stops. It starts from the live camera
## (place, speed and aim), so chained walks never stop, jump or cut.

var duration: float = 0.0
var _times: PackedFloat32Array
var _places: PackedVector3Array
var _aims: PackedVector3Array
var _speeds: PackedVector3Array
var _turns: PackedVector3Array


## Every stop is {"time": seconds from the start, "position": , "aim": direction}.
func _init(place: Vector3, speed: Vector3, aim: Vector3, stops: Array, end_speed: Vector3 = Vector3.ZERO) -> void:
	_times.append(0.0)
	_places.append(place)
	_aims.append(aim.normalized())
	for stop: Dictionary in stops:
		_times.append(float(stop.time))
		_places.append(stop.position)
		_aims.append((stop.aim as Vector3).normalized())
	duration = _times[-1]
	var last := _times.size() - 1
	for index in _times.size():
		var before := maxi(0, index - 1)
		var after := mini(last, index + 1)
		var span := maxf(0.001, _times[after] - _times[before])
		_speeds.append((_places[after] - _places[before]) / span)
		_turns.append((_aims[after] - _aims[before]) / span if index > 0 and index < last else Vector3.ZERO)
	_speeds[0] = speed
	_speeds[last] = end_speed


func position_at(time: float) -> Vector3:
	# Past the end the walker keeps its pace until the next walk takes over.
	if time >= duration:
		return _places[-1] + _speeds[-1] * (time - duration)
	return _curve(_places, _speeds, time)


func aim_at(time: float) -> Vector3:
	return _curve(_aims, _turns, minf(time, duration)).normalized()


func speed_at(time: float) -> Vector3:
	return (position_at(time + 0.02) - position_at(maxf(0.0, time - 0.02))) / (0.02 + minf(time, 0.02))


func _curve(points: PackedVector3Array, slopes: PackedVector3Array, time: float) -> Vector3:
	var index := 0
	while index < _times.size() - 2 and time > _times[index + 1]:
		index += 1
	var span := maxf(0.001, _times[index + 1] - _times[index])
	var t := clampf((time - _times[index]) / span, 0.0, 1.0)
	return points[index].bezier_interpolate(
		points[index] + slopes[index] * span / 3.0,
		points[index + 1] - slopes[index + 1] * span / 3.0,
		points[index + 1], t
	)
