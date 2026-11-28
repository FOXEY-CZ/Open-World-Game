extends RefCounted
## Counts actual horizontal displacement, excluding loads, mode changes and large jumps.
const MAX_SECONDS := 315360000.0
const MAX_DISTANCE := 1000000000.0
var active_seconds := 0.0
var walking_metres := 0.0
var driving_metres := 0.0
var previous_point := Vector2.ZERO
var previous_driving := false
var has_previous := false

func reset_sample() -> void:
	has_previous = false

func advance(delta: float, point: Vector2, driving: bool) -> void:
	if not is_finite(delta) or delta<=0.0 or not point.is_finite():
		reset_sample()
		return
	active_seconds = minf(MAX_SECONDS,active_seconds+delta)
	if has_previous and previous_driving==driving:
		var distance := previous_point.distance_to(point)
		var maximum_step := (24.0 if driving else 12.0)*delta+0.12
		if distance<=maximum_step and distance>0.0001:
			if driving:
				driving_metres = minf(MAX_DISTANCE,driving_metres+distance)
			else:
				walking_metres = minf(MAX_DISTANCE,walking_metres+distance)
	previous_point = point
	previous_driving = driving
	has_previous = true

func snapshot() -> Dictionary:
	return {"active_seconds":active_seconds,"walking_metres":walking_metres,"driving_metres":driving_metres}

func valid_snapshot(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	for key in ["active_seconds","walking_metres","driving_metres"]:
		var number: Variant = value.get(key,0.0)
		if not (number is int or number is float):
			return false
		var limit := MAX_SECONDS if key=="active_seconds" else MAX_DISTANCE
		if not is_finite(float(number)) or float(number)<0.0 or float(number)>limit:
			return false
	return true

func restore(value: Dictionary) -> void:
	if not valid_snapshot(value):
		return
	active_seconds = float(value.get("active_seconds",0.0))
	walking_metres = float(value.get("walking_metres",0.0))
	driving_metres = float(value.get("driving_metres",0.0))
	reset_sample()

func time_text() -> String:
	var seconds := floori(active_seconds)
	return "%02d:%02d:%02d" % [floori(float(seconds)/3600.0),floori(float(seconds%3600)/60.0),seconds%60]
