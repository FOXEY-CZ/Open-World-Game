extends "res://scripts/pedestrian.gd"
var deployed := false
var has_contact := false
var returning := false
var destination := Vector3.ZERO
var last_seen := Vector3.ZERO
var unit: Node3D
var exit_wait := 0.0

func _ready() -> void:
	jacket_color = Color("#283c55")
	trouser_color = Color("#222d3a")
	walking_speed = 3.8
	super._ready()
	avatar._ellipsoid(avatar.head,Vector3(0,0.135,0.005),Vector3(0.225,0.105,0.220),Color("#283c55"))
	avatar._box(avatar.head,Vector3(0,0.10,-0.09),Vector3(0.20,0.025,0.13),Color("#17212b"))
	avatar._box(avatar.torso,Vector3(-0.115,0.34,-0.141),Vector3(0.053,0.060,0.014),Color("#d4bb72"))
	avatar._box(avatar.torso,Vector3(0,0.035,-0.13),Vector3(0.34,0.060,0.035),Color("#17212b"))
	retire()

func retire() -> void:
	deployed = false
	has_contact = false
	returning = false
	exit_wait = 0.0
	velocity = Vector3.ZERO
	reset_navigation()
	collision_layer = 0
	collision_mask = 0
	hide()

func deploy(point: Vector3, target: Vector3) -> void:
	global_position = point
	reset_navigation()
	velocity = Vector3.ZERO
	last_seen = target
	destination = target
	deployed = true
	returning = false
	has_contact = false
	collision_layer = 2
	collision_mask = 7
	show()

func observe(target: Vector3, visible_target: bool, return_to_car: bool) -> void:
	if returning!=return_to_car:
		reset_navigation()
	returning = return_to_car
	has_contact = visible_target and not returning
	if has_contact:
		last_seen = target
	destination = unit.global_position if returning else last_seen

func _physics_process(delta: float) -> void:
	if not deployed:
		return
	var desired := navigate_toward(destination,2.2 if returning else walking_speed,2.5 if returning else 1.7,delta)
	if desired.length_squared()>0.01:
		rotation.y = lerp_angle(rotation.y,atan2(-desired.x,-desired.z),minf(delta*8.0,1.0))
	velocity.x = move_toward(velocity.x,desired.x,delta*10.0)
	velocity.z = move_toward(velocity.z,desired.z,delta*10.0)
	if not is_on_floor():
		velocity.y -= 9.8*delta
	move_and_slide()
	var actual := get_real_velocity()
	update_navigation_progress(delta,desired,actual)
	avatar.update_pose(delta,global_transform.basis.inverse()*actual,is_on_floor())
	if returning and global_position.distance_to(unit.global_position)<3.1:
		retire()
