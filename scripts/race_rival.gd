extends "res://scripts/test_vehicle.gd"
## Finite straight or curved race opponent. Swept collision, no teleport during driving.
const START := Vector3(-2,0.02,58)
const FINISH_Z := 153.0
const CRUISE_SPEED := 12.0
var target_speed := CRUISE_SPEED
var deployed := false
var finished := false
var finish_time := 0.0
var race_route: Curve3D
var route_distance := 0.0

func _ready() -> void:
	traffic_visual = true
	body_color = Color("#c18b3b")
	super._ready()
	set_physics_process(false)
	retire()

func clear_start(course: Curve3D = null) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.82,1.35,4.35)
	query.shape = shape
	var start := START if course==null else course.sample_baked(0.0)
	var yaw := PI if course==null else route_heading(course,0.0)
	query.transform = Transform3D(Basis(Vector3.UP,yaw),start+Vector3(0,0.70,0))
	query.collision_mask = 11
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func deploy(course: Curve3D = null) -> void:
	race_route = course
	route_distance = 0.0
	global_position = START if course==null else course.sample_baked(0.0)
	rotation.y = PI if course==null else route_heading(course,0.0)
	speed = 0.0
	velocity = Vector3.ZERO
	finished = false
	finish_time = 0.0
	deployed = true
	collision_layer = 8
	collision_mask = 11
	show()

func retire() -> void:
	race_route = null
	route_distance = 0.0
	target_speed = CRUISE_SPEED
	deployed = false
	finished = false
	finish_time = 0.0
	speed = 0.0
	velocity = Vector3.ZERO
	collision_layer = 0
	collision_mask = 0
	hide()

func advance_rival(delta: float, elapsed: float) -> void:
	if not deployed or finished:
		return
	var dt := maxf(delta,0.0)
	if race_route!=null:
		advance_curved(dt,elapsed)
		return
	var limit := target_speed*minf(lerpf(1.0,0.75,road_wetness),lerpf(1.0,0.5,road_snow))
	var blocked := test_move(global_transform,Vector3(0,0,maxf(2.0,speed*0.45+speed*speed/12.0)))
	speed = move_toward(speed,0.0 if blocked else limit,dt*(7.0 if blocked else 3.2))
	var motion := Vector3(0,0,minf(speed*dt,maxf(0.0,FINISH_Z-global_position.z)))
	var hit := move_and_collide(motion)
	if hit!=null:
		speed = 0.0
	wheel_spin = fposmod(wheel_spin-speed*dt/0.34,TAU)
	for rotor in wheel_rotors:
		rotor.rotation.x = wheel_spin
	if global_position.z>=FINISH_Z-0.01:
		finished = true
		finish_time = elapsed
		speed = 0.0
	velocity = Vector3(0,0,speed)

func route_tangent(course: Curve3D, distance: float) -> Vector3:
	var length := course.get_baked_length()
	return (course.sample_baked(minf(length,distance+0.2))-course.sample_baked(maxf(0.0,distance-0.2))).normalized()

func route_heading(course: Curve3D, distance: float) -> float:
	var forward := route_tangent(course,distance)
	return atan2(-forward.x,-forward.z)

func advance_curved(dt: float, elapsed: float) -> void:
	var length := race_route.get_baked_length()
	var forward := route_tangent(race_route,route_distance)
	var turning := forward.dot(route_tangent(race_route,minf(length,route_distance+5.0)))<0.96 or forward.dot(route_tangent(race_route,maxf(0.0,route_distance-1.0)))<0.96
	var weather_factor := minf(lerpf(1.0,0.75,road_wetness),lerpf(1.0,0.5,road_snow))
	var limit := (minf(target_speed,4.0) if turning else target_speed)*weather_factor
	var look_distance := maxf(2.0,speed*0.45+speed*speed/(12.0*maxf(0.2,grip)))
	var blocked := test_move(global_transform,race_route.sample_baked(minf(length,route_distance+look_distance))-global_position)
	speed = move_toward(speed,0.0 if blocked else limit,dt*(7.0 if blocked or speed>limit else 3.2))
	var next_distance := minf(length,route_distance+speed*dt)
	var yaw := route_heading(race_route,next_distance)
	var candidate := global_transform
	candidate.basis = Basis(Vector3.UP,yaw)
	if speed>0.001 and test_move(candidate,Vector3.ZERO,null,0.001,true):
		speed = 0.0
	else:
		var old_yaw := rotation.y
		rotation.y = yaw
		var hit := move_and_collide(race_route.sample_baked(next_distance)-global_position)
		if hit==null:
			route_distance = next_distance
		else:
			speed = 0.0
			rotation.y = old_yaw
	if route_distance>=length-0.01:
		finished = true
		finish_time = elapsed
		speed = 0.0
	velocity = route_tangent(race_route,route_distance)*speed
	wheel_spin = fposmod(wheel_spin-speed*dt/0.34,TAU)
	for rotor in wheel_rotors:
		rotor.rotation.x = wheel_spin
	for wheel in front_wheels:
		wheel.rotation.y = clampf(angle_difference(rotation.y,route_heading(race_route,minf(length,route_distance+1.2))),-0.45,0.45)
