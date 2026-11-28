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
var social_clock := 0.0
var social_offset := 0.0

func _ready() -> void:
	# NPCs yield to world/player/car; on-foot and car collision masks are unchanged.
	collision_layer = 2
	collision_mask = 3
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
	# Existing persistent identities provide stable cosmetic variation.
	var appearance_index := int(identity_id.substr(1)) if identity_id.begins_with("p") else 0
	social_offset = float(appearance_index)*1.73
	avatar.face_style = posmod(appearance_index,3)
	avatar.hair_style = posmod(appearance_index+1,3)
	var eye_palette: Array[Color] = [Color("#39413e"),Color("#63503d"),Color("#496575")]
	avatar.eye_color = eye_palette[posmod(appearance_index,eye_palette.size())]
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
	return "%s: Hey, good to see you! / Ahoj, rád tě vidím!" % display_name

func update_social_pose(delta: float) -> void:
	social_clock += maxf(delta,0.0)
	if greeting_active and pause_remaining>0.0:
		var elapsed := clampf(3.0-pause_remaining,0.0,3.0)
		var wave := smoothstep(0.0,0.32,elapsed)*(1.0-smoothstep(1.05,1.65,elapsed))
		var nod := 0.10*sin(clampf((elapsed-0.18)/0.70,0.0,1.0)*PI)
		avatar.set_social_pose(0.0,wave,nod,elapsed*TAU*2.2)
	else:
		# Offset each resident's periodic glance; no random calls or physics queries.
		var cycle := fposmod(social_clock+social_offset,8.0)
		var envelope := smoothstep(0.0,0.55,cycle)*(1.0-smoothstep(1.35,2.1,cycle))
		var look := envelope*0.28*sin(cycle*2.1+social_offset)
		avatar.set_social_pose(look,0.0,0.0,0.0)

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
		var offset := route[waypoint_index] - global_position
		offset.y = 0.0
		if offset.length() < 0.35:
			waypoint_index = (waypoint_index + 1) % route.size()
			pause_remaining = 0.65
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
			waypoint_index = (waypoint_index + 1) % route.size()
			pause_remaining = 0.5
			blocked_time = 0.0
	else:
		blocked_time = 0.0
	update_social_pose(delta)
	avatar.update_pose(delta,global_transform.basis.inverse()*actual,is_on_floor())
