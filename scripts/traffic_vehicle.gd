extends "res://scripts/test_vehicle.gd"

var traffic_id := ""
var cruise_speed := 6.5
var lane_x := 2.0
var direction := -1.0
var route: Curve3D
var route_distance := 0.0
var blocked := false
var completed_trips := 0
var traffic_active := true
var turning := false
var yielding := false
var junction_owner := ""
var uses_city_junctions := true
var follow_terrain_visual := false

func _ready() -> void:
	traffic_visual = true
	super._ready()
	_add_headlamp(0.0)
	headlamps[0].spot_range = 22.0
	headlamps[0].light_energy = 1.5
	collision_mask = 11 # World, pedestrians and deployed race rival.
	if route != null and route.get_baked_length() > 0.0:
		reset_route_position(global_position)

# Used for initial placement and deterministic test setup, never during driving.
func reset_route_position(point: Vector3) -> void:
	route_distance = route.get_closest_offset(point)
	global_position = route.sample_baked(route_distance)
	rotation.y = _heading(route_distance)
	speed = 0.0
	velocity = Vector3.ZERO

func _sample(distance: float) -> Vector3:
	return route.sample_baked(fposmod(distance,route.get_baked_length()))

func _tangent(distance: float) -> Vector3:
	return (_sample(distance+0.20)-_sample(distance-0.20)).normalized()

func _heading(distance: float) -> float:
	var forward := _tangent(distance)
	return atan2(-forward.x,-forward.z)

func weather_speed_factor() -> float:
	return minf(minf(lerpf(1.0,0.75,road_wetness),lerpf(1.0,0.55,visibility_loss)),lerpf(1.0,0.50,road_snow))

func stopping_look_distance() -> float:
	return maxf(2.0,speed*0.45+speed*speed/(12.0*grip)+1.0)

func _physics_process(delta: float) -> void:
	if not traffic_active or route == null or route.get_baked_length() <= 0.0:
		return
	var length := route.get_baked_length()
	var forward := _tangent(route_distance)
	turning = forward.dot(_tangent(route_distance+4.0)) < 0.96 or forward.dot(_tangent(route_distance-1.0)) < 0.96
	var ahead := _tangent(route_distance+7.0)
	var bend := forward.cross(ahead).y
	set_indicator(1 if bend < -0.07 else (-1 if bend > 0.07 else 0))
	var limit := (minf(cruise_speed,2.8) if turning else cruise_speed)*weather_speed_factor()
	var look_distance := stopping_look_distance()
	var look_motion := _sample(route_distance+look_distance)-global_position
	blocked = test_move(global_transform,look_motion)
	var target := 0.0 if blocked or yielding else limit
	var slowing := target < speed-0.05
	speed = move_toward(speed,target,delta*(7.0 if slowing else 2.6)*grip)
	var next_distance := route_distance+speed*delta
	var next_position := _sample(next_distance)
	var next_yaw := _heading(next_distance)
	var old_yaw := rotation.y
	var candidate := global_transform
	candidate.basis = Basis(Vector3.UP,next_yaw)
	# Reject a rotation that would put the body inside another collider.
	if speed > 0.001 and test_move(candidate,Vector3.ZERO,null,0.001,true):
		speed = 0.0
		blocked = true
	else:
		rotation.y = next_yaw
		var motion := next_position-global_position
		var hit := move_and_collide(motion)
		if hit != null:
			speed = 0.0
			blocked = true
			rotation.y = old_yaw
		else:
			if next_distance >= length:
				completed_trips += 1
			route_distance = fposmod(next_distance,length)
	velocity = _tangent(route_distance)*speed
	if follow_terrain_visual and is_instance_valid(terrain_visual):
		terrain_pose = sample_terrain_pose(global_position,rotation.y)
		terrain_visual.rotation = Vector3(terrain_pose.y,0.0,terrain_pose.z)
	wheel_spin = fposmod(wheel_spin-speed*delta/0.34,TAU)
	for rotor in wheel_rotors:
		rotor.rotation.x = wheel_spin
	for wheel in front_wheels:
		wheel.rotation.y = clampf(angle_difference(rotation.y,_heading(route_distance+1.2)),-0.45,0.45)
	_update_signals(blocked or slowing or yielding)
	_update_indicators(delta)

func update_automatic_lights(night_level: float, observer: Vector3) -> void:
	var enabled := traffic_active and night_level>0.35
	if enabled != headlights_on:
		set_headlights(enabled)
	for lamp in headlamps:
		lamp.visible = enabled and global_position.distance_squared_to(observer)<1225.0
