extends SceneTree
## Dedicated deterministic runtime test of actual city rival movement.
## Static world collision remains enabled; unrelated moving bodies are isolated.
const STEP := 1.0/60.0
const MAX_STEPS := 7200
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ",description)
	else:
		failures += 1
		push_error("FAIL: "+description)

func _run() -> void:
	var scene := load("res://scenes/prototype.tscn") as PackedScene
	if scene==null:
		push_error("Rival lap: prototype missing")
		quit(1)
		return
	var world = scene.instantiate()
	root.add_child(world)
	world.set_physics_process(false)
	world.set_process(false)
	var rival = world.race_rival
	var traffic = world.traffic[0]
	var traffic_mask: int = traffic.collision_mask
	for child in world.find_children("*","CharacterBody3D",true,false):
		var actor := child as CharacterBody3D
		if actor!=rival:
			actor.set_physics_process(false)
			actor.collision_layer = 0
			actor.collision_mask = 0
	await physics_frame
	await physics_frame
	var course: Curve3D = world.city_rival_route()
	var length := course.get_baked_length()
	if length<232.0:
		push_error("Rival lap: invalid course length")
		quit(1)
		return
	var conditions := {
		"dry":Vector2(0,0),
		"wet":Vector2(1,0),
		"snow":Vector2(0,1)
	}
	var times := {}
	for weather_id in conditions:
		var weather: Vector2 = conditions[weather_id]
		var weather_times := {}
		for difficulty in ["easy","normal","hard"]:
			rival.retire()
			await physics_frame
			if not rival.clear_start(course):
				_check(false,"Clear rival start: %s/%s" % [weather_id,difficulty])
				weather_times[difficulty] = 0.0
				continue
			rival.deploy(course)
			rival.target_speed = float(world.DUEL_LEVELS[difficulty].speed)
			rival.set_road_conditions(weather.x,0.0,weather.y,"asphalt")
			rival.force_update_transform()
			var last_distance := 0.0
			var valid_motion := true
			var elapsed := 0.0
			var max_error := 0.0
			for step in range(MAX_STEPS):
				elapsed = float(step+1)*STEP
				rival.advance_rival(STEP,elapsed)
				var progress: float = rival.route_distance
				var error: float = rival.global_position.distance_to(course.sample_baked(clampf(progress,0.0,length)))
				max_error = maxf(max_error,error)
				valid_motion = valid_motion and is_finite(progress) and progress>=last_distance-0.001 and progress<=length+0.001 and error<=0.3
				last_distance = progress
				if rival.finished:
					break
			var time: float = rival.finish_time
			weather_times[difficulty] = time
			print("Rival lap: %s/%s finished=%s time=%.2f progress=%.2f/%.2f max_error=%.3f" % [weather_id,difficulty,str(rival.finished),time,rival.route_distance,length,max_error])
			_check(rival.finished and time>0.0 and time<=120.0 and valid_motion and absf(rival.route_distance-length)<=0.02 and rival.global_position.distance_to(course.sample_baked(length))<=0.3 and is_zero_approx(rival.speed),"Complete physical city lap: %s/%s" % [weather_id,difficulty])
		times[weather_id] = weather_times
		_check(float(weather_times["hard"])>0.0 and float(weather_times["hard"])<float(weather_times["normal"]) and float(weather_times["normal"])<float(weather_times["easy"]),"Difficulty ordering: "+str(weather_id))
	for difficulty in ["easy","normal","hard"]:
		_check(float(times["dry"][difficulty])>0.0 and float(times["dry"][difficulty])<float(times["wet"][difficulty]) and float(times["wet"][difficulty])<float(times["snow"][difficulty]),"Weather slows rival: "+difficulty)
	_check(float(times["snow"]["easy"])>0.0 and float(times["snow"]["easy"])+15.0<=world.CITY_DUEL_LIMIT,"City duel cap includes at least 15 seconds beyond measured slowest snow lap")
	# Real road traffic body, using the same continuous city lane as the rival.
	# Only the selected traffic body is re-enabled; static scenery remains solid.
	rival.retire()
	traffic.route = course
	traffic.traffic_active = true
	traffic.yielding = false
	traffic.collision_layer = 1
	traffic.collision_mask = traffic_mask
	traffic.set_road_conditions(0.0,0.0,0.0,"asphalt")
	traffic.reset_route_position(course.sample_baked(length-14.0))
	traffic.force_update_transform()
	await physics_frame
	_check((traffic_mask & 8)!=0,"Active traffic detects deployed rival layer")
	rival.deploy(course)
	rival.set_road_conditions(0.0,0.0,0.0,"asphalt")
	rival.force_update_transform()
	await physics_frame
	for step in range(480):
		traffic._physics_process(STEP)
	_check(traffic.blocked and absf(traffic.speed)<0.2 and traffic.brake_lights_on and traffic.global_position.distance_to(rival.global_position)>4.0,"Traffic stops safely before stationary rival")
	var stopped_offset: float = traffic.route_distance
	rival.retire()
	await physics_frame
	for step in range(180):
		traffic._physics_process(STEP)
	_check(not traffic.blocked and traffic.speed>1.0 and fposmod(traffic.route_distance-stopped_offset,length)>1.0,"Traffic resumes after rival retires")
	traffic.reset_route_position(course.sample_baked(12.0))
	traffic.force_update_transform()
	await physics_frame
	rival.deploy(course)
	rival.force_update_transform()
	await physics_frame
	for step in range(480):
		rival.advance_rival(STEP,float(step+1)*STEP)
	_check(rival.route_distance>1.0 and rival.route_distance<12.0 and rival.speed<0.2 and rival.global_position.distance_to(traffic.global_position)>4.0,"Rival stops safely before stationary traffic")
	var blocked_offset: float = rival.route_distance
	traffic.collision_layer = 0
	traffic.collision_mask = 0
	traffic.traffic_active = false
	await physics_frame
	for step in range(MAX_STEPS):
		rival.advance_rival(STEP,8.0+float(step+1)*STEP)
		if rival.finished:
			break
	_check(rival.finished and rival.route_distance>blocked_offset and absf(rival.route_distance-length)<=0.02 and is_zero_approx(rival.speed),"Rival resumes and completes lap after traffic clears")
	rival.retire()
	world.queue_free()
	await process_frame
	print("Rival full lap: ",failures," failures")
	quit(0 if failures==0 else 1)
