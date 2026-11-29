extends "res://scripts/test_vehicle.gd"
## Short straight-road opponent. Swept collision, no looping or teleport on finish.
const START := Vector3(-2,0.02,58)
const FINISH_Z := 153.0
const CRUISE_SPEED := 12.0
var target_speed := CRUISE_SPEED
var deployed := false
var finished := false
var finish_time := 0.0

func _ready() -> void:
	traffic_visual = true
	body_color = Color("#c18b3b")
	super._ready()
	set_physics_process(false)
	retire()

func clear_start() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.82,1.35,4.35)
	query.shape = shape
	query.transform = Transform3D(Basis(Vector3.UP,PI),START+Vector3(0,0.70,0))
	query.collision_mask = 11
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()

func deploy() -> void:
	global_position = START
	rotation.y = PI
	speed = 0.0
	velocity = Vector3.ZERO
	finished = false
	finish_time = 0.0
	deployed = true
	collision_layer = 8
	collision_mask = 11
	show()

func retire() -> void:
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
