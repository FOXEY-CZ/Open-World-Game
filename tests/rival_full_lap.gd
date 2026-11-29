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
	var city_traffic: Array = [world.traffic[0],world.traffic[1]]
	var original_traffic: Array = []
	for npc in city_traffic:
		original_traffic.append({"route":npc.route,"position":npc.global_position,"mask":npc.collision_mask,"layer":npc.collision_layer})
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
	await _moving_traffic_laps(world,course,city_traffic,original_traffic)
	world.queue_free()
	await process_frame
	print("Rival full lap: ",failures," failures")
	quit(0 if failures==0 else 1)

# Verify that the physics query sees the actual body, not its previous spawn pose.
func _physics_has_body(body: CharacterBody3D, point: Vector3) -> bool:
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.25,0.25,0.25)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = body.collision_layer
	query.transform = Transform3D(Basis.IDENTITY,point+Vector3(0,0.70,0))
	for hit in body.get_world_3d().direct_space_state.intersect_shape(query,32):
		if hit.rid==body.get_rid():
			return true
	return false

# Exercise authored routes with both urban civilian cars moving, not a stationary prop.
# Fixed simulation order matches the relevant world/child physics callbacks.
func _moving_traffic_laps(world, course: Curve3D, vehicles: Array, originals: Array) -> void:
	var rival = world.race_rival
	var length := course.get_baked_length()
	for scenario in ["dry","snow","lead_car"]:
		rival.retire()
		world.junction_control.owners.clear()
		var snow := 1.0 if scenario=="snow" else 0.0
		var start_positions: Array[Vector3] = []
		for i in range(vehicles.size()):
			var npc = vehicles[i]
			var fixture: Dictionary = originals[i]
			npc.route = fixture.route
			npc.collision_layer = int(fixture.layer)
			npc.collision_mask = int(fixture.mask)
			npc.traffic_active = true
			npc.yielding = false
			npc.blocked = false
			npc.junction_owner = ""
			npc.completed_trips = 0
			npc.set_road_conditions(0.0,0.0,snow,"asphalt")
			var start: Vector3 = fixture.position
			if scenario=="lead_car" and i==1:
				start = course.sample_baked(12.0)
			npc.reset_route_position(start)
			npc.force_update_transform()
			start_positions.append(npc.global_position)
		await physics_frame
		var clear: bool = rival.clear_start(course)
		_check(clear,"Mixed traffic clear start: "+scenario)
		if not clear:
			continue
		rival.deploy(course)
		rival.target_speed = float(world.DUEL_LEVELS["normal"].speed)
		rival.set_road_conditions(0.0,0.0,snow,"asphalt")
		rival.force_update_transform()
		await physics_frame
		var last_distance := 0.0
		var max_error := 0.0
		var valid_motion := true
		var standstill := 0.0
		var longest_stop := 0.0
		var stop_detail := ""
		var travel: Array[float] = [0.0,0.0]
		var sync_observed: Array[bool] = [false,false]
		var elapsed := 0.0
		for step in range(MAX_STEPS):
			# Scene transforms alone do not advance the physics server's simulation.
			# Let one real physics tick synchronize broadphase data before each step.
			await physics_frame
			for i in range(vehicles.size()):
				var npc = vehicles[i]
				if not sync_observed[i] and npc.global_position.distance_to(start_positions[i])>8.0:
					sync_observed[i] = _physics_has_body(npc,npc.global_position) and not _physics_has_body(npc,start_positions[i])
			elapsed = float(step+1)*STEP
			rival.advance_rival(STEP,elapsed)
			rival.force_update_transform()
			world.junction_control.update_traffic(vehicles)
			for i in range(vehicles.size()):
				var npc = vehicles[i]
				var before: float = npc.route_distance
				npc._physics_process(STEP)
				npc.force_update_transform()
				var route_length: float = npc.route.get_baked_length()
				var delta: float = fposmod(npc.route_distance-before,route_length)
				travel[i] += delta
				var npc_error: float = npc.global_position.distance_to(npc.route.sample_baked(npc.route_distance))
				max_error = maxf(max_error,npc_error)
				valid_motion = valid_motion and is_finite(delta) and delta<=npc.cruise_speed*STEP+0.01 and npc_error<=0.3
			var progress: float = rival.route_distance
			var error: float = rival.global_position.distance_to(course.sample_baked(clampf(progress,0.0,length)))
			max_error = maxf(max_error,error)
			valid_motion = valid_motion and is_finite(progress) and progress>=last_distance-0.001 and progress<=length+0.001 and error<=0.3
			standstill = standstill+STEP if progress-last_distance<0.001 else 0.0
			if standstill>longest_stop:
				longest_stop = standstill
				stop_detail = "rival=%s east=%s blocked=%s yielding=%s owner=%s west=%s blocked=%s yielding=%s owner=%s" % [str(rival.global_position),str(vehicles[0].global_position),str(vehicles[0].blocked),str(vehicles[0].yielding),vehicles[0].junction_owner,str(vehicles[1].global_position),str(vehicles[1].blocked),str(vehicles[1].yielding),vehicles[1].junction_owner]
			last_distance = progress
			if rival.finished:
				break
		print("Mixed traffic lap: %s finished=%s elapsed=%.2f progress=%.2f/%.2f max_error=%.3f longest_stop=%.2f east_travel=%.2f west_travel=%.2f" % [scenario,str(rival.finished),elapsed,rival.route_distance,length,max_error,longest_stop,travel[0],travel[1]])
		print("Mixed traffic longest stop: ",scenario," ",stop_detail)
		_check(sync_observed[0] and sync_observed[1],"Mixed traffic physics bodies follow moved transforms: "+scenario)
		_check(valid_motion and travel[0]>1.0 and travel[1]>1.0,"Mixed traffic follows routes with both civilians moving: "+scenario)
		_check(rival.finished and rival.finish_time>0.0 and rival.finish_time<=world.CITY_DUEL_LIMIT and absf(rival.route_distance-length)<=0.02 and is_zero_approx(rival.speed),"Mixed traffic rival finishes within duel deadline: "+scenario)
	rival.retire()
	for npc in vehicles:
		npc.collision_layer = 0
		npc.collision_mask = 0
		npc.traffic_active = false
