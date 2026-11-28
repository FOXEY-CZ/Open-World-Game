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
var has_daily_schedule := false
var accessory_style := 0
var day_start_hour := 7.0
var day_end_hour := 19.0
var home_point := Vector3.ZERO
var routine_state := "walk"
var navigation_side := 1.0
var navigation_direction := Vector3.ZERO
var navigation_goal := Vector3.ZERO
var navigation_refresh := 0.0
var navigation_detour := 0.0
var navigation_stuck := 0.0
var navigation_avoiding := false
var detail_tier := 0
var pose_interval := 0.0
var pose_elapsed := 0.0
var visual_update_count := 0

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
	if accessory_style==1:
		avatar._ellipsoid(avatar.head,Vector3(0,0.133,0.008),Vector3(0.218,0.105,0.212),jacket_color.darkened(0.22))
		avatar._box(avatar.head,Vector3(0,0.095,-0.09),Vector3(0.20,0.025,0.13),jacket_color.darkened(0.35))
	elif accessory_style==2:
		avatar._box(avatar.torso,Vector3(0,0.23,0.175),Vector3(0.29,0.37,0.16),trouser_color.darkened(0.22))
		for side in [-1.0,1.0]:
			avatar._box(avatar.torso,Vector3(side*0.12,0.30,-0.143),Vector3(0.045,0.30,0.023),trouser_color.darkened(0.22))

func set_detail_distance(distance: float, quality: int) -> void:
	var q := clampi(quality,0,2)
	var near := [20.0,28.0,36.0][q] as float
	var far := [45.0,65.0,90.0][q] as float
	var next_tier := 0 if distance<=near else (1 if distance<=far else 2)
	if next_tier!=detail_tier:
		detail_tier = next_tier
		pose_elapsed = 0.0
	pose_interval = [0.0,0.08,0.25][detail_tier]

func update_visual_pose(delta: float, actual: Vector3) -> void:
	pose_elapsed += maxf(delta,0.0)
	if pose_interval>0.0 and pose_elapsed<pose_interval:
		return
	avatar.update_pose(pose_elapsed,global_transform.basis.inverse()*actual,is_on_floor())
	pose_elapsed = 0.0
	visual_update_count += 1

func reset_navigation() -> void:
	navigation_direction = Vector3.ZERO
	navigation_refresh = 0.0
	navigation_detour = 0.0
	navigation_stuck = 0.0
	navigation_avoiding = false

func _navigation_clear(direction: Vector3, distance: float) -> bool:
	if direction.length_squared()<0.01:
		return false
	# Raise the sweep slightly so a resting capsule does not hit its own floor.
	var probe := global_transform
	probe.origin.y += 0.06
	if test_move(probe,direction*distance):
		return false
	# Probe the actual ground layer before stepping off a ledge or onto a roof.
	var ahead := global_position+direction*distance
	var ray := PhysicsRayQueryParameters3D.create(ahead+Vector3.UP*0.65,ahead-Vector3.UP*0.85,5,[get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and float(hit.normal.y)>0.55

func navigate_toward(goal: Vector3, speed_limit: float, stop_distance: float, delta: float) -> Vector3:
	var offset := goal-global_position
	offset.y = 0.0
	if offset.length()<=stop_distance or speed_limit<=0.0:
		reset_navigation()
		return Vector3.ZERO
	var direct := offset.normalized()
	navigation_refresh = maxf(0.0,navigation_refresh-delta)
	navigation_detour = maxf(0.0,navigation_detour-delta)
	if goal.distance_squared_to(navigation_goal)>0.64:
		navigation_refresh = 0.0
		navigation_detour = 0.0
	if navigation_refresh>0.0:
		return navigation_direction*speed_limit
	navigation_goal = goal
	navigation_refresh = 0.16
	var look := minf(offset.length(),clampf(speed_limit*0.60+0.4,0.85,2.5))
	# Keep a chosen side briefly to prevent left/right jitter.
	if navigation_detour>0.0 and navigation_avoiding and _navigation_clear(navigation_direction,look):
		return navigation_direction*speed_limit
	if _navigation_clear(direct,look):
		navigation_direction = direct
		navigation_avoiding = false
		return direct*speed_limit
	for degrees in [35.0,65.0,90.0,120.0]:
		for side in [navigation_side,-navigation_side]:
			var candidate := direct.rotated(Vector3.UP,deg_to_rad(float(degrees)*float(side)))
			if _navigation_clear(candidate,look):
				navigation_direction = candidate
				navigation_side = side
				navigation_detour = 0.70
				navigation_avoiding = true
				return candidate*speed_limit
	navigation_direction = Vector3.ZERO
	navigation_avoiding = true
	return Vector3.ZERO

func update_navigation_progress(delta: float, desired: Vector3, actual: Vector3) -> void:
	if navigation_avoiding and (desired.length()<0.15 or Vector2(actual.x,actual.z).length()<0.12):
		navigation_stuck += delta
		if navigation_stuck>1.0:
			navigation_side = -navigation_side
			navigation_refresh = 0.0
			navigation_detour = 0.0
			navigation_stuck = 0.0
	else:
		navigation_stuck = 0.0

func greet(from_position: Vector3) -> String:
	if pause_remaining > 0.0 and greeting_active:
		return ""
	greeting_count += 1
	greeting_target = from_position
	greeting_active = true
	pause_remaining = 3.0
	if stationary_clerk:
		if occupation=="Workshop mechanic":
			return "%s: Need a custom part? / Chceš upravit auto?" % display_name
		if occupation=="Service clerk":
			return "%s: Welcome to Pineway Service! / Vítej v Pineway Service!" % display_name
		return "%s: Welcome to Cedar Market! / Vítej v Cedar Market!" % display_name
	if has_daily_schedule:
		match occupation:
			"Gardener": return "%s: Lovely day for a walk! / Pěkný den na procházku!" % display_name
			"Postal worker": return "%s: Busy day today. / Dnes mám napilno." % display_name
			"Jogger": return "%s: See you around! / Tak zase někdy!" % display_name
	return "%s: Hey, good to see you! / Ahoj, rád tě vidím!" % display_name

func conversation_topic(hour: float,raining: bool) -> String:
	match posmod(greeting_count-2,4):
		0:
			match occupation:
				"Mechanic","Workshop mechanic": return "A little maintenance goes a long way."
				"Courier","Postal worker": return "There are always more packages to deliver."
				"Shopkeeper","Service clerk": return "We keep supplies stocked for travelers."
				"Gardener": return "The gardens need a little attention today."
				"Student": return "I could use a break from studying."
				"Jogger": return "The quiet streets are great for running."
				"Technician": return "There is always something to fix."
				_: return "It is nice to see new faces around here."
		1:
			return "Looks like a wet day. Take care on the roads." if raining else "Good weather to spend some time outside."
		2:
			if hour<11.0 and hour>=5.0:
				return "Good morning. The town is waking up."
			if hour>=18.0 or hour<5.0:
				return "It gets quiet around here after dark."
			return "Hope your day is going well."
		_:
			return local_tip()

func local_tip() -> String:
	match occupation:
		"Mechanic","Workshop mechanic","Technician": return "Pineway Workshop can upgrade your car."
		"Courier","Postal worker","Shopkeeper": return "Cedar Glen Market offers delivery jobs."
		"Service clerk": return "Stop in a fuel bay at Pineway Service to refuel."
		"Gardener": return "Alder Farm offers paid inspection shifts."
		"Jogger": return "Pineway Rest Area has a litter cleanup job."
		"Student","Resident": return "You can choose taxi trips in the work overview."
		_: return "Cedar Glen Market offers delivery jobs."

func local_tip_destination() -> String:
	match occupation:
		"Mechanic","Workshop mechanic","Technician": return "workshop"
		"Courier","Postal worker","Shopkeeper": return "market"
		"Service clerk": return "fuel"
		"Gardener": return "farm"
		"Jogger","Student","Resident": return ""
		_: return "market"

func update_daily_routine(hour: float) -> void:
	if (not rural_resident and not has_daily_schedule) or stationary_clerk:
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
		reset_navigation()
		pause_remaining = maxf(0.0, pause_remaining - delta)
		if greeting_active:
			var toward := greeting_target - global_position
			if Vector2(toward.x,toward.z).length() > 0.1:
				rotation.y = lerp_angle(rotation.y, atan2(-toward.x,-toward.z), minf(delta*8.0,1.0))
	else:
		greeting_active = false
		var target := home_point if stationary_clerk or ((rural_resident or has_daily_schedule) and routine_state!="walk") else route[waypoint_index]
		var offset := target - global_position
		offset.y = 0.0
		if offset.length() < 0.35:
			if (not rural_resident and not has_daily_schedule) or routine_state=="walk":
				waypoint_index = (waypoint_index + 1) % route.size()
				pause_remaining = 0.65
			else:
				routine_state = "home"
			reset_navigation()
		else:
			desired = navigate_toward(target,walking_speed,0.35,delta)
			if desired.length_squared()>0.01:
				rotation.y = lerp_angle(rotation.y, atan2(-desired.x,-desired.z), minf(delta*7.0,1.0))
	velocity.x = move_toward(velocity.x,desired.x,delta*8.0)
	velocity.z = move_toward(velocity.z,desired.z,delta*8.0)
	if not is_on_floor():
		velocity.y -= 9.8*delta
	move_and_slide()
	var actual := get_real_velocity()
	update_navigation_progress(delta,desired,actual)
	if navigation_avoiding and Vector2(actual.x,actual.z).length()<0.15:
		blocked_time += delta
		if blocked_time > 2.0:
			if (not rural_resident and not has_daily_schedule) or routine_state=="walk":
				waypoint_index = (waypoint_index + 1) % route.size()
			pause_remaining = 0.5
			blocked_time = 0.0
			reset_navigation()
	else:
		blocked_time = 0.0
	update_visual_pose(delta,actual)
