extends CharacterBody3D
const AvatarScript = preload("res://scripts/player_avatar.gd")

var identity_id := ""
var display_name := ""
var occupation := ""
var jacket_color := Color("#785645")
var trouser_color := Color("#39434b")
var skin_color := Color("#b18b70")
var hair_color := Color("#3d342d")
var walking_speed := 1.35
var route: Array[Vector3] = []
var waypoint_index := 1
var avatar: AvatarScript
var pause_remaining := 0.0
var greeting_count := 0
var greeting_target := Vector3.ZERO
var greeting_active := false
var blocked_time := 0.0
var rural_resident := false
var stationary_clerk := false
var day_start_hour := 7.0
var day_end_hour := 19.0
var home_point := Vector3.ZERO
var routine_state := "walk"

func _ready() -> void:
	# NPCs yield to world/player/car; on-foot and car collision masks are unchanged.
	collision_layer = 2
	collision_mask = 7 if rural_resident else 3
	if rural_resident:
		floor_snap_length = 0.4
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.25
	shape.height = 1.75
	collider.shape = shape
	collider.position.y = 0.875
	add_child(collider)
	avatar = AvatarScript.new()
	avatar.name = "Avatar"
	avatar.jacket_color = jacket_color
	avatar.trouser_color = trouser_color
	avatar.skin_color = skin_color
	avatar.hair_color = hair_color
	avatar.walk_reference = walking_speed
	avatar.lightweight = true
	add_child(avatar)

func greet(from_position: Vector3) -> String:
	if pause_remaining > 0.0 and greeting_active:
		return ""
	greeting_count += 1
	greeting_target = from_position
	greeting_active = true
	pause_remaining = 3.0
	if stationary_clerk:
		return "%s: Welcome to Cedar Market! / Vítej v Cedar Market!" % display_name
	return "%s: Hey, good to see you! / Ahoj, rád tě vidím!" % display_name

func update_daily_routine(hour: float) -> void:
	if not rural_resident or stationary_clerk:
		return
	var daytime := hour>=day_start_hour and hour<day_end_hour
	if daytime:
		if routine_state!="walk":
			routine_state = "walk"
			waypoint_index = 1 if global_position.distance_squared_to(route[0])<global_position.distance_squared_to(route[1]) else 0
	else:
		var distance := Vector2(global_position.x-home_point.x,global_position.z-home_point.z).length()
		routine_state = "home" if distance<0.35 else "return"

func _physics_process(delta: float) -> void:
	if route.size() < 2:
		return
	var desired := Vector3.ZERO
	if pause_remaining > 0.0:
		pause_remaining = maxf(0.0, pause_remaining - delta)
		if greeting_active:
			var toward := greeting_target - global_position
			if Vector2(toward.x,toward.z).length() > 0.1:
				rotation.y = lerp_angle(rotation.y, atan2(-toward.x,-toward.z), minf(delta*8.0,1.0))
	else:
		greeting_active = false
		var target := home_point if stationary_clerk or (rural_resident and routine_state!="walk") else route[waypoint_index]
		var offset := target - global_position
		offset.y = 0.0
		if offset.length() < 0.35:
			if not rural_resident or routine_state=="walk":
				waypoint_index = (waypoint_index + 1) % route.size()
				pause_remaining = 0.65
			else:
				routine_state = "home"
		else:
			desired = offset.normalized() * walking_speed
			rotation.y = lerp_angle(rotation.y, atan2(-desired.x,-desired.z), minf(delta*7.0,1.0))
	velocity.x = move_toward(velocity.x,desired.x,delta*8.0)
	velocity.z = move_toward(velocity.z,desired.z,delta*8.0)
	if not is_on_floor():
		velocity.y -= 9.8*delta
	move_and_slide()
	var actual := get_real_velocity()
	if desired.length() > 0.5 and Vector2(actual.x,actual.z).length() < 0.15:
		blocked_time += delta
		if blocked_time > 2.0:
			if not rural_resident or routine_state=="walk":
				waypoint_index = (waypoint_index + 1) % route.size()
			pause_remaining = 0.5
			blocked_time = 0.0
	else:
		blocked_time = 0.0
	avatar.update_pose(delta,global_transform.basis.inverse()*actual,is_on_floor())
