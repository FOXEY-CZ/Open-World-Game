extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ", description)
	else:
		failures.append(description)
		push_error("FAIL: " + description)

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame

func _screen_touch(control, finger: int, point: Vector2, pressed: bool, cancelled: bool = false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = point
	event.pressed = pressed
	event.canceled = cancelled
	control.handle(event)

func _screen_drag(control, finger: int, point: Vector2, relative: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = point
	event.relative = relative
	control.handle(event)

func _run() -> void:
	var scene := load("res://scenes/prototype.tscn") as PackedScene
	if scene == null:
		push_error("Prototype scene could not load")
		quit(1)
		return
	var world := scene.instantiate()
	root.add_child(world)
	var player = world.get_node_or_null("Player")
	if player == null:
		push_error("Player missing")
		quit(1)
		return
	_check(world.traffic_signs.sign_count == 4, "Four US-inspired road signs constructed")
	_check(world.traffic_signs.yield_count==2 and world.traffic_signs.speed_limit_count==2 and world.traffic_signs.DISTRICT_SPEED_LIMIT_KMH==30, "Two yield and two metric speed limit signs")
	var sign_texts: Array[String] = []
	for sign_node in world.traffic_signs.get_children():
		for part in sign_node.get_children():
			if part is Label3D:
				sign_texts.append(part.text)
	_check(sign_texts.count("YIELD")==2 and sign_texts.count("SPEED")==2 and sign_texts.count("LIMIT")==2 and sign_texts.count("30")==2 and sign_texts.count("km/h")==2, "English road sign lettering and metric units present")
	var roads = world.get_node_or_null("RoadNetwork")
	_check(roads != null, "Connected road network exists")
	if roads != null:
		_check(roads.junctions.size() == 6 and roads.edges.size() == 7, "Six junctions and seven connected edges")
		_check(roads.connected("north_west","south_east") and roads.connected("south_west","north_east") and not roads.connected("missing","north_main"), "Road graph connects both residential loops")
		_check(roads.is_road(Vector2(0,0)) and roads.is_road(Vector2(38,0)) and roads.is_road(Vector2(-38,0)) and roads.is_road(Vector2(20,43)) and roads.is_road(Vector2(-20,-43)), "Main and side streets have continuous asphalt")
		_check(not roads.is_road(Vector2(15,0)) and not roads.is_road(Vector2(51,0)), "Residential plots remain outside road surface")
		var curbs := roads.get_node_or_null("StreetCurbs") as MultiMeshInstance3D
		print("Sidewalk diagnostic: regions=",roads.sidewalk_regions.size()," side=",roads.is_sidewalk(Vector2(5,0))," center=",roads.is_sidewalk(Vector2(0,0)))
		_check(roads.sidewalk_regions.size()==40, "40 separate sidewalk regions including approach tiles")
		_check(roads.is_sidewalk(Vector2(5,0)), "Main road sidewalk contains its center")
		_check(not roads.is_sidewalk(Vector2(0,0)), "Sidewalk regions exclude road center")
		_check(curbs!=null and curbs.multimesh.instance_count==14 and curbs.get_child_count()==0, "14 decorative curb runs in one non-colliding batch")
		var curb_clear := true
		for i in range(curbs.multimesh.instance_count):
			var pose: Transform3D = curbs.multimesh.get_instance_transform(i)
			var center := Vector2(pose.origin.x,pose.origin.z)
			curb_clear = curb_clear and roads.is_sidewalk(center) and not roads.is_road(center) and pose.origin.y+pose.basis.y.length()*0.5<0.08
		_check(curb_clear, "Curb runs stay within sidewalks and remain low")
		var slab_material: ShaderMaterial = world.architecture_material(Color("#a5a29a"),12)
		_check(int(slab_material.get_shader_parameter("surface_kind"))==12 and world.materials.values().has(slab_material), "Sidewalk slabs use a cached weather-aware material")
	var audio_fixture = world.AmbientAudioScript.new()
	root.add_child(audio_fixture)
	var sample_bank_ok: bool = audio_fixture.samples.size()==7
	for kind in audio_fixture.samples:
		var variants: Array = audio_fixture.samples[kind]
		sample_bank_ok = sample_bank_ok and variants.size()==3 and variants[0].data!=variants[1].data and variants[0].get_length()>0.1
	_check(sample_bank_ok, "Seven footstep surfaces each have three distinct generated samples")
	_check(world.footstep_surface_at(Vector2(0,0))=="asphalt" and world.footstep_surface_at(Vector2(5,0))=="concrete" and world.footstep_surface_at(Vector2(25,10))=="grass", "Footstep classification distinguishes road sidewalk and verge")
	audio_fixture.update_steps(1.0,4.2,true,false,"gravel",0.0,0.0)
	_check(audio_fixture.step_count==1 and audio_fixture.last_surface=="gravel", "Grounded travel triggers gravel step")
	audio_fixture.update_steps(1.0,4.2,false,false,"gravel",0.0,0.0)
	audio_fixture.update_steps(1.0,4.2,true,true,"gravel",0.0,0.0)
	_check(audio_fixture.step_count==1, "No footsteps while airborne or driving")
	audio_fixture.update_steps(1.0,4.2,true,false,"grass",0.0,0.8)
	_check(audio_fixture.last_surface=="snow" and audio_fixture.last_variant==1, "Snow overrides ground and alternates variants")
	audio_fixture.update_steps(1.0,4.2,true,false,"grass",0.3,0.8)
	_check(audio_fixture.last_surface=="water" and audio_fixture.last_variant==2, "Wading overrides snow footstep")
	audio_fixture.update_steps(1.0,1.0,true,false,"asphalt",0.0,0.0)
	var quiet_step: float = audio_fixture.step_voice.volume_db
	audio_fixture.update_steps(1.0,7.0,true,false,"asphalt",0.0,0.0)
	_check(audio_fixture.step_voice.volume_db>quiet_step+5.0, "Sprint footsteps have stronger impact than slow walking")
	audio_fixture.update_rain(2.0,1.0,false)
	_check(is_equal_approx(audio_fixture.rain_level,1.0) and audio_fixture.rain_voice.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD, "Rain fades in with bounded loop")
	audio_fixture.update_rain(2.0,1.0,true)
	_check(is_equal_approx(audio_fixture.rain_level,0.42), "Vehicle attenuates rain ambience")
	_check(is_equal_approx(audio_fixture.rain_voice.pitch_scale,0.78), "Cabin rain uses softer lower pitched loop")
	audio_fixture.update_rain(2.0,0.0,false)
	_check(is_zero_approx(audio_fixture.rain_level) and not audio_fixture.rain_voice.playing, "Dry weather fades out rain")
	_check(is_equal_approx(audio_fixture.rain_voice.pitch_scale,1.0), "Leaving cabin restores outdoor rain pitch")
	audio_fixture.queue_free()
	var vehicle_audio_fixture = world.VehicleAudioScript.new()
	root.add_child(vehicle_audio_fixture)
	var sound_car := Node3D.new()
	root.add_child(sound_car)
	var sound_npc := Node3D.new()
	root.add_child(sound_npc)
	vehicle_audio_fixture.register_vehicle(sound_car,true)
	vehicle_audio_fixture.register_vehicle(sound_npc,false)
	var car_sound: Dictionary = vehicle_audio_fixture.voices[sound_car]
	var npc_sound: Dictionary = vehicle_audio_fixture.voices[sound_npc]
	_check(car_sound["engine"].stream==npc_sound["engine"].stream and car_sound["tires"].stream==npc_sound["tires"].stream and npc_sound["brake"]==null, "Vehicle audio shares loops and limits NPC voices")
	_check(vehicle_audio_fixture.engine_stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and vehicle_audio_fixture.tire_stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and vehicle_audio_fixture.brake_stream.loop_mode==AudioStreamWAV.LOOP_FORWARD, "Three generated vehicle sound loops")
	vehicle_audio_fixture.update_vehicle(sound_car,1.0,0.0,true,false,"asphalt",0.0,Vector3.ZERO)
	_check(car_sound["engine_level"]>0.1 and is_zero_approx(car_sound["tire_level"]), "Occupied stationary vehicle idles without tire noise")
	var idle_pitch: float = car_sound["engine"].pitch_scale
	vehicle_audio_fixture.update_vehicle(sound_car,0.01,12.0,true,false,"asphalt",0.0,Vector3.ZERO)
	_check(car_sound["engine"].pitch_scale>idle_pitch and car_sound["engine"].pitch_scale-idle_pitch<0.03 and float(car_sound["engine_load"])<0.04, "Engine acceleration transients are smoothed")
	vehicle_audio_fixture.update_vehicle(sound_car,1.0,12.0,true,false,"asphalt",0.0,Vector3.ZERO)
	_check(car_sound["engine"].pitch_scale>idle_pitch and car_sound["tire_level"]>0.1, "Engine pitch and rolling noise respond to speed")
	var dry_tires: float = car_sound["tire_level"]
	vehicle_audio_fixture.update_vehicle(sound_car,1.0,12.0,true,true,"gravel",1.0,Vector3.ZERO)
	_check(car_sound["tire_level"]>dry_tires and car_sound["brake_level"]>0.1, "Rough wet surface and braking increase sound levels")
	vehicle_audio_fixture.update_vehicle(sound_car,1.0,12.0,true,true,"gravel",1.0,Vector3(100,0,0))
	_check(is_zero_approx(car_sound["engine_level"]) and is_zero_approx(car_sound["tire_level"]) and is_zero_approx(car_sound["brake_level"]), "Distant vehicle audio fades out")
	vehicle_audio_fixture.update_vehicle(sound_car,1.0,0.0,false,false,"asphalt",0.0,Vector3.ZERO)
	_check(not car_sound["engine"].playing and not car_sound["tires"].playing, "Unoccupied vehicle audio stops")
	sound_car.queue_free()
	sound_npc.queue_free()
	vehicle_audio_fixture.queue_free()
	var nature_fixture = world.NatureAudioScript.new()
	root.add_child(nature_fixture)
	_check(nature_fixture.bird_samples.size()==3 and nature_fixture.bird_samples[0].data!=nature_fixture.bird_samples[1].data and nature_fixture.wind_voice.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and nature_fixture.insect_voice.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD, "Nature sound bank contains three bird variants and two loops")
	_check(nature_fixture.nearest_site(Vector3(-25,0,-18))==0 and nature_fixture.nearest_site(Vector3(-115,4,130))==-1 and nature_fixture.nearest_site(Vector3(0,-2,0))==-1, "Town nature sources do not overlap rural or underground ambience")
	nature_fixture.update_ambience(5.0,Vector3(-25,0,-18),1.0,2.0,0.0,20.0,true)
	_check(nature_fixture.bird_count==1 and nature_fixture.wind_level>0.05 and is_zero_approx(nature_fixture.insect_level), "Day ambience plays birds and wind without insects")
	nature_fixture.update_ambience(2.0,Vector3(-25,0,-18),0.0,7.0,0.0,20.0,true)
	_check(nature_fixture.insect_level>0.10 and nature_fixture.wind_level>0.10 and not nature_fixture.bird_voice.playing, "Warm night activates insects and stronger wind")
	nature_fixture.update_ambience(2.0,Vector3(-25,0,-18),0.0,7.0,1.0,20.0,true)
	_check(is_zero_approx(nature_fixture.insect_level), "Heavy rain suppresses insects")
	nature_fixture.update_ambience(2.0,Vector3(-25,0,-18),0.0,2.0,0.0,0.0,true)
	_check(is_zero_approx(nature_fixture.insect_level), "Cold weather suppresses insects")
	nature_fixture.update_ambience(2.0,Vector3(-25,0,-18),1.0,2.0,0.0,20.0,false)
	_check(nature_fixture.active_site==-1 and is_zero_approx(nature_fixture.wind_level) and not nature_fixture.wind_voice.playing, "Driving disables town nature playback")
	nature_fixture.queue_free()
	var landscape = world.get_node_or_null("Landscape")
	_check(landscape != null, "Landscape module present")
	if landscape != null:
		var near_trunks := landscape.get_node_or_null("bark_near") as MultiMeshInstance3D
		_check(near_trunks != null and near_trunks.multimesh != null and near_trunks.multimesh.instance_count == 48, "48 local tree trunks batched")
		var detailed_crowns := true
		for crown_name in ["pine_near","leaf_dark_near","leaf_light_near"]:
			var crown := landscape.get_node_or_null(crown_name) as MultiMeshInstance3D
			detailed_crowns = detailed_crowns and crown!=null and crown.multimesh.mesh is ArrayMesh
		_check(detailed_crowns, "Nearby crown batches use irregular custom meshes")
		var near_pine := landscape.get_node("pine_near") as MultiMeshInstance3D
		var near_pine_geometry := near_pine.multimesh.mesh as ArrayMesh
		_check(near_pine_geometry!=null and near_pine_geometry.surface_get_array_index_len(0)==714, "Nearby conifer crown has layered 238-triangle silhouette")
		var crown_tints: PackedColorArray = near_pine_geometry.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		var shade_min := 1.0
		var shade_max := 0.0
		for tint in crown_tints:
			shade_min = minf(shade_min,tint.r)
			shade_max = maxf(shade_max,tint.r)
		_check(crown_tints.size()==near_pine_geometry.surface_get_array_len(0) and shade_max-shade_min>0.10, "Nearby crowns contain baked tip and interior shading")
		var canopy_twigs := landscape.get_node("CanopyTwigs") as MultiMeshInstance3D
		var canopy_leaves := landscape.get_node("CanopyLeafSprays") as MultiMeshInstance3D
		_check(landscape.canopy_detail_count==576 and canopy_twigs.multimesh.instance_count==288 and canopy_leaves.multimesh.instance_count==288, "576 canopy detail instances in two batches")
		var leaf_spray_geometry := canopy_leaves.multimesh.mesh as ArrayMesh
		_check(leaf_spray_geometry!=null and leaf_spray_geometry.surface_get_array_len(0)==84, "Each spray has seven folded leaf meshes")
		var limbs := landscape.get_node_or_null("limb_near") as MultiMeshInstance3D
		_check(limbs!=null and limbs.multimesh.instance_count==96 and limbs.multimesh.mesh==near_trunks.multimesh.mesh, "96 nearby branch forks reuse the trunk mesh in one batch")
		var far_trunks := landscape.get_node_or_null("bark_far") as MultiMeshInstance3D
		_check(far_trunks != null and far_trunks.multimesh != null and far_trunks.multimesh.instance_count > 0, "Distant forest batched")
		var horizon_pines := landscape.get_node_or_null("HorizonPines") as MultiMeshInstance3D
		var horizon_broadleaf := landscape.get_node_or_null("HorizonBroadleaf") as MultiMeshInstance3D
		_check(landscape.horizon_tree_count==240 and horizon_pines!=null and horizon_broadleaf!=null and horizon_pines.multimesh.instance_count==120 and horizon_broadleaf.multimesh.instance_count==120, "240 distant trees in two batches")
		var outside := true
		var grounded_horizon := true
		var north_west_horizon := false
		for batch in [horizon_pines,horizon_broadleaf]:
			for i in range(batch.multimesh.instance_count):
				var transform: Transform3D = batch.multimesh.get_instance_transform(i)
				var p: Vector3 = transform.origin
				var point := Vector2(p.x,p.z)
				if Rect2(-85,-55,170,460).grow(5.0).has_point(point) or Rect2(-145,-245,70,650).grow(5.0).has_point(point):
					outside = false
				if absf(p.y-transform.basis.y.length()*0.5-landscape._backdrop_ground_height(p.x,p.z)+0.06)>0.015:
					grounded_horizon = false
				if p.x< -150.0 and p.z< -160.0:
					north_west_horizon = true
		_check(outside, "Horizon woodland stays outside both playable arms with crown clearance")
		_check(grounded_horizon, "Horizon woodland follows triangulated backdrop height")
		_check(north_west_horizon, "Horizon woodland extends along northern western arm")
		var woodland_roots := landscape.get_node("WoodlandRoots") as MultiMeshInstance3D
		var woodland_deadwood := landscape.get_node("WoodlandDeadwood") as MultiMeshInstance3D
		var woodland_ferns := landscape.get_node("WoodlandFerns") as MultiMeshInstance3D
		_check(landscape.woodland_detail_count==504 and woodland_roots.multimesh.instance_count==144 and woodland_deadwood.multimesh.instance_count==48 and woodland_ferns.multimesh.instance_count==144, "Original woodland root, branch and fern counts retained")
		var stump_batch := landscape.get_node("WoodlandStumps") as MultiMeshInstance3D
		var mushroom_batch := landscape.get_node("WoodlandMushrooms") as MultiMeshInstance3D
		_check(stump_batch.multimesh.instance_count==24 and mushroom_batch.multimesh.instance_count==144 and mushroom_batch.multimesh.mesh.get_surface_count()==2, "Woodland stumps and two-surface mushrooms are batched")
		_check(woodland_roots.multimesh.mesh==near_trunks.multimesh.mesh and woodland_deadwood.multimesh.mesh==near_trunks.multimesh.mesh, "Roots and deadwood share existing bark mesh")
		var pine_mesh := horizon_pines.multimesh.mesh as ArrayMesh
		var leaf_mesh := horizon_broadleaf.multimesh.mesh as ArrayMesh
		_check(pine_mesh!=null and leaf_mesh!=null and pine_mesh.surface_get_array_index_len(0)==540 and leaf_mesh.surface_get_array_index_len(0)==420, "Custom horizon crowns retain compact triangle budgets")
		_check(landscape._hill_height(80.0, 50.0) < 0.0 and landscape._hill_height(-80.0, -50.0) < 0.0, "Backdrop stays below playable corners")
	for profile in [[Color("#59644b"), 1], [Color("#414348"), 2], [Color("#a5a29a"), 3], [Color("#b4b2a1"), 4], [Color("#56514e"), 5], [Color("#e5d7a4"), 6]]:
		var material := world._material(profile[0]) as ShaderMaterial
		_check(material != null and int(material.get_shader_parameter("surface_kind")) == profile[1], "Surface profile %s assigned" % profile[1])
	var siding_node := world.find_child("ResidentialSidingWall",true,false) as MeshInstance3D
	var gable_node := world.find_child("ResidentialSidingGable",true,false) as MeshInstance3D
	var plaster_node := world.find_child("ResidentialPlasterWall",true,false) as MeshInstance3D
	var brick_node := world.find_child("ResidentialBrickChimney",true,false) as MeshInstance3D
	var siding := siding_node.mesh.surface_get_material(0) as ShaderMaterial
	var brick := brick_node.mesh.surface_get_material(0) as ShaderMaterial
	_check(int(siding.get_shader_parameter("surface_kind"))==10 and int(brick.get_shader_parameter("surface_kind"))==11, "Siding and chimney use distinct semantic material profiles")
	_check(int(plaster_node.mesh.surface_get_material(0).get_shader_parameter("surface_kind"))==4 and gable_node.mesh.surface_get_material(0)==siding, "Residential plaster and continuous siding gable materials")
	_check(world.materials.values().has(siding) and world.materials.values().has(brick), "Architecture materials registered for weather updates")
	world.set_surface_quality(0)
	_check(int(siding.get_shader_parameter("surface_quality"))==0 and int(brick.get_shader_parameter("surface_quality"))==0, "Architecture materials follow Low preset")
	world.set_surface_quality(2)
	_check(int(siding.get_shader_parameter("surface_quality"))==2 and int(brick.get_shader_parameter("surface_quality"))==2, "Architecture materials restore High preset")
	var seal_batch := world.get_node_or_null("ResidentialWindowSeals") as MultiMeshInstance3D
	var door_batch := world.get_node_or_null("ResidentialDoorDetails") as MultiMeshInstance3D
	var roof_batch := world.get_node_or_null("ResidentialRoofEdges") as MultiMeshInstance3D
	_check(seal_batch!=null and seal_batch.multimesh.instance_count==584, "146 residential windows have four batched seals each")
	_check(door_batch!=null and door_batch.multimesh.instance_count==42, "14 residential doors have two panels and one slot")
	_check(roof_batch!=null and roof_batch.multimesh.instance_count==84 and world.architecture_detail_count==710, "Residential roofs have 56 fascia sections and 28 gutter joins")
	var decorative_only := true
	for detail_batch in [seal_batch,door_batch,roof_batch]:
		decorative_only = decorative_only and detail_batch.get_child_count()==0 and detail_batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and detail_batch.multimesh.mesh is BoxMesh
	_check(decorative_only, "Architecture details use three shadow-free non-colliding batches")
	var npc_count: int = world.pedestrians.size()
	_check(npc_count == 4, "Four pedestrians spawned")
	var identities: Dictionary = {}
	var routes_valid := true
	for npc in world.pedestrians:
		identities[npc.identity_id] = npc.display_name
		for point in npc.route:
			if absf(absf(point.x) - 5.15) > 0.01 or absf(point.z) > 38.1:
				routes_valid = false
	_check(identities.size() == 4, "Pedestrians have unique identities")
	var face_styles: Dictionary = {}
	var hair_styles: Dictionary = {}
	var npc_face_budget := true
	for npc in world.pedestrians:
		face_styles[npc.avatar.face_style] = true
		hair_styles[npc.avatar.hair_style] = true
		npc_face_budget = npc_face_budget and npc.avatar.lightweight and npc.avatar.facial_detail_count==0 and npc.avatar.face_profile.mesh.surface_get_array_index_len(0)==288 and npc.avatar.hair_profile.mesh.surface_get_array_index_len(0)==192
	_check(face_styles.size()==3 and hair_styles.size()==3, "Town residents have three deterministic face and hair variants")
	_check(npc_face_budget, "NPC faces retain existing lightweight triangle budget")
	_check(player.avatar.facial_detail_count==4 and player.avatar.face_profile.get_parent()==player.avatar.head and player.avatar.hair_profile.get_parent()==player.avatar.head, "Player eyebrows and ear details follow articulated head")
	_check(routes_valid, "Pedestrian waypoints stay on sidewalks")
	_check(world.traffic.size() == 2, "Two traffic vehicles spawned")
	if world.traffic.size() != 2:
		quit(1)
		return
	var north = world.traffic[0]
	var south = world.traffic[1]
	_check(north.route.get_baked_length()>200.0 and south.route.get_baked_length()>200.0 and north.route.get_point_position(0).is_equal_approx(north.route.get_point_position(north.route.point_count-1)) and south.route.get_point_position(0).is_equal_approx(south.route.get_point_position(south.route.point_count-1)), "Both cars have closed district routes")
	var all_on_road := true
	for npc_car in world.traffic:
		for point in npc_car.route.get_baked_points():
			if not roads.is_road(Vector2(point.x,point.z)):
				all_on_road = false
	_check(all_on_road, "All baked lane route samples stay on asphalt")
	_check(not roads.is_road(Vector2(world.car.global_position.x,world.car.global_position.z)), "Player vehicle starts outside travel lanes")
	var north_start: float = north.global_position.z
	var south_start: float = south.global_position.z
	_check(north.direction == -1.0 and south.direction == 1.0 and north.lane_x > 0.0 and south.lane_x < 0.0, "Opposing right-hand traffic lanes")
	await _frames(90)
	_check(north.global_position.z < north_start - 0.5 and south.global_position.z > south_start + 0.5, "Autonomous cars drive in opposite directions")
	_check(absf(north.global_position.x-north.lane_x) < 0.01 and absf(south.global_position.x-south.lane_x) < 0.01, "Traffic stays in assigned lanes")
	# Isolate the original deterministic walking and driving checks from ambient traffic.
	for npc_car in world.traffic:
		npc_car.traffic_active = false
		npc_car.collision_layer = 0
		npc_car.collision_mask = 0
		npc_car.hide()
	var walker = world.pedestrians[0]
	var walk_start: Vector3 = walker.global_position
	await _frames(90)
	_check(walker.global_position.distance_to(walk_start) > 0.8 and walker.avatar.blend > 0.2, "Pedestrian walks and animates")
	_check(not world.greet_pedestrian(), "Greeting rejected out of range")
	_check(player.is_on_floor(), "Player lands on ground")
	_check(absf(player.position.y) < 0.15, "Ground contact height")
	_check(not player.first_person and player.third_camera.current, "Initial third-person camera")
	player.toggle_camera()
	_check(player.first_person and player.first_camera.current and not player.avatar.visible, "First-person camera and hidden avatar")
	player.toggle_camera()
	_check(not player.first_person and player.third_camera.current and player.avatar.visible, "Third-person camera and visible avatar")
	_check(player.avatar.thighs.size() == 2 and player.avatar.upper_arms.size() == 2, "Articulated avatar joints")
	_check(player.avatar.feet.size() == 2, "Articulated ankles present")
	_check(player.avatar.clothing_detail_count==13 and walker.avatar.clothing_detail_count==0, "Player has thirteen clothing details and NPC keeps lightweight geometry")
	var jacket_mesh := player.avatar.torso_profile.mesh as ArrayMesh
	var jacket_colors: PackedColorArray = jacket_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var tint_low := 1.0
	var tint_high := 0.0
	for tint in jacket_colors:
		tint_low = minf(tint_low,tint.r)
		tint_high = maxf(tint_high,tint.r)
	_check(jacket_colors.size()==jacket_mesh.surface_get_array_len(0) and tint_high-tint_low>0.10, "Jacket mesh includes shaded cloth folds")
	_check(jacket_mesh.surface_get_array_index_len(0)==576 and walker.avatar.torso_profile.mesh.surface_get_array_index_len(0)==288, "Player and NPC retain existing torso triangle budgets")
	_check(player.avatar.torso_profile.get_parent()==player.avatar.torso and player.avatar.torso_profile.mesh.surface_get_material(0).vertex_color_use_as_albedo, "Clothing shading follows articulated torso")
	_check(player.avatar.profile_palette[player.avatar.skin_color].roughness<player.avatar.profile_palette[player.avatar.jacket_color].roughness and player.avatar.profile_palette[player.avatar.hair_color].roughness<0.9, "Avatar skin, hair and fabric use distinct material finish")
	# Separate visual rig fixture avoids disturbing live movement tests.
	var pose_fixture = player.AvatarScript.new()
	root.add_child(pose_fixture)
	for i in range(60):
		pose_fixture.update_pose(1.0/60.0,Vector3(4.2,0,0),true)
	_check(pose_fixture.strafe_blend>0.95 and pose_fixture.thighs[0].rotation.z>0.08 and pose_fixture.torso.rotation.z< -0.05, "Lateral gait leans and articulates sideways")
	var frozen_phase: float = pose_fixture.phase
	for i in range(30):
		pose_fixture.update_pose(1.0/60.0,Vector3(0,0,-4.2),false)
	_check(is_equal_approx(pose_fixture.phase,frozen_phase) and pose_fixture.grounded_blend<0.02, "Airborne walking phase pauses")
	pose_fixture.set_social_pose(0.9,2.0,-0.9,0.0)
	_check(is_equal_approx(pose_fixture.social_look,0.38) and is_equal_approx(pose_fixture.social_wave,1.0) and is_equal_approx(pose_fixture.social_nod,-0.12), "Social animation inputs are clamped")
	pose_fixture.set_social_pose(0.0,0.0,0.0,0.0)
	for i in range(60):
		pose_fixture.update_pose(1.0/60.0,Vector3.ZERO,true)
	_check(absf(pose_fixture.forearms[1].rotation.z)<0.02 and absf(pose_fixture.head.rotation.y)<0.05, "Social animation returns to neutral")
	pose_fixture.update_pose(1.0/60.0,Vector3(0,-5.5,0),false)
	_check(is_zero_approx(pose_fixture.landing_weight) and pose_fixture.fall_speed>=5.5, "Airborne rig records downward speed without landing compression")
	pose_fixture.update_pose(1.0/60.0,Vector3.ZERO,true)
	_check(pose_fixture.landing_weight>0.95 and is_zero_approx(pose_fixture.fall_speed), "Landing creates bounded compression from prior falling speed")
	for i in range(30):
		pose_fixture.update_pose(1.0/60.0,Vector3.ZERO,true)
	_check(is_zero_approx(pose_fixture.landing_weight), "Landing recovery returns to ordinary locomotion")
	pose_fixture.update_pose(1.0/60.0,Vector3(0,-0.5,0),false)
	pose_fixture.update_pose(1.0/60.0,Vector3.ZERO,true)
	_check(is_zero_approx(pose_fixture.landing_weight), "Small step down does not trigger heavy landing")
	pose_fixture.queue_free()
	var start: Vector3 = player.position
	player.touch_move = Vector2(0, -1)
	await _frames(60)
	_check(player.avatar.blend > 0.5, "Movement drives avatar animation")
	_check(player.avatar.shins[0].rotation.x <= 0.01 and player.avatar.shins[1].rotation.x <= 0.01, "Knees flex backward during locomotion")
	player.touch_move = Vector2.ZERO
	await _frames(15)
	_check(player.position.z < start.z - 2.0, "Forward movement")
	player.touch_move = Vector2(0, -1)
	player.touch_sprint = true
	await _frames(60)
	_check(Vector2(player.velocity.x, player.velocity.z).length() > 5.5, "Sprint speed")
	_check(player.avatar.run_blend>0.45 and player.avatar.run_blend<=1.0, "Sprint blends into running pose")
	player.touch_move = Vector2.ZERO
	player.touch_sprint = false
	await _frames(30)
	_check(player.avatar.blend < 0.1, "Avatar returns toward idle")
	_check(player.avatar.run_blend<0.10 and absf(player.avatar.pelvis.position.x)<=0.013, "Running pose fades into bounded idle weight shift")
	var jump_start: float = player.position.y
	player.jump_requested = true
	await _frames(15)
	_check(player.position.y > jump_start + 0.3, "Jump raises player")
	_check(player.avatar.grounded_blend<0.25, "Airborne pose blends out of grounded gait")
	await _frames(90)
	_check(player.is_on_floor(), "Player lands after jumping")
	player.position = Vector3(8.0, 0.1, -27.0)
	player.velocity = Vector3.ZERO
	await _frames(20)
	player.touch_move = Vector2(1, 0)
	await _frames(90)
	player.touch_move = Vector2.ZERO
	_check(player.position.x < 10.0, "House collision stops movement")
	var car = world.get_node_or_null("TestCar")
	_check(car != null, "Test vehicle exists")
	if car != null:
		var vehicle_paint: StandardMaterial3D = car.palette[car.body_color]
		_check(vehicle_paint.metallic>0.25 and vehicle_paint.clearcoat_enabled and is_equal_approx(vehicle_paint.roughness,0.48), "Vehicle paint has metallic clearcoat finish")
		_check(car.rim_detail_count==8 and car.rim_spoke_mesh!=null and car.rim_ring_mesh!=null, "Four alloy wheels use shared five-spoke and ring meshes")
		var rim_meshes_shared := true
		for rotor in car.wheel_rotors:
			var spokes := rotor.get_node_or_null("AlloySpokes") as MeshInstance3D
			var ring := rotor.get_node_or_null("AlloyRimRing") as MeshInstance3D
			rim_meshes_shared = rim_meshes_shared and spokes!=null and ring!=null and spokes.mesh==car.rim_spoke_mesh and ring.mesh==car.rim_ring_mesh
		_check(rim_meshes_shared, "Rim details rotate with wheels and reuse resources")
		_check(car.lamp_housing_count==4 and north.lamp_housing_count==4 and north.rim_detail_count==8, "Player and NPC vehicles share exterior detail design")
		_check(car.exterior_detail_count==12 and north.exterior_detail_count==12 and car.exterior_detail_batches.size()==2 and north.exterior_detail_batches.size()==2, "Player and NPC exterior trim uses twelve pieces in two batches")
		var vehicle_trim_valid := true
		for batch in car.exterior_detail_batches:
			vehicle_trim_valid = vehicle_trim_valid and batch.get_child_count()==0 and batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_check(vehicle_trim_valid, "Vehicle exterior trim adds no collision or shadows")
		_check(car.palette[Color("#44484b")].roughness>0.9 and car.palette[Color("#a5aaad")].metallic>0.4, "Vehicle fabric and bright trim have distinct material finish")
		_check(not world.interact_vehicle(), "Vehicle entry rejected at distance")
		_check(world.interaction_message=="Nothing to interact with nearby" and world.interaction_feedback_remaining>0.0, "Out-of-range interaction explains failure")
		world._advance_interaction_feedback(3.1)
		_check(world.interaction_message.is_empty(), "Interaction feedback expires")
		# Retain the original isolated driving fixture on the main road.
		car.global_position = Vector3(2.15,0.02,26.0)
		await _frames(3)
		player.global_position = car.to_global(Vector3(-1.65, 0.05, 0))
		player.velocity = Vector3.ZERO
		await _frames(8)
		_check(world.vehicle_in_reach(player.global_position) and world.vehicle_interaction_key(player.global_position,true)=="Enter car", "Vehicle entry hint matches actual eligibility")
		_check(world.interact_vehicle() and player.driving and car.occupied and car.camera.current, "Enter vehicle and switch camera")
		_check(car.driver_camera != null and car.steering_wheel != null and car.speed_display != null, "Cockpit components present")
		_check(car.cockpit_detail_count==35 and car.cockpit_detail_batches.size()==4 and north.cockpit_detail_batches.is_empty(), "35 interior details in four player-only batches")
		var steering_details := car.steering_wheel.get_node_or_null("SteeringWheelDetails") as MultiMeshInstance3D
		_check(steering_details!=null and steering_details.multimesh.instance_count==5, "Steering controls follow wheel rotation")
		var cockpit_decorative := true
		for detail_batch in car.cockpit_detail_batches:
			cockpit_decorative = cockpit_decorative and detail_batch.get_child_count()==0 and detail_batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_check(cockpit_decorative, "Cockpit detail geometry has no new collision or shadows")
		car.toggle_view()
		_check(car.cockpit_view and car.driver_camera.current, "Driver camera active")
		var camera_heading: float = car.rotation.y
		car.look_around(Vector2(10000,-10000),1.0)
		_check(is_equal_approx(car.camera_look_target.x,-1.15) and is_equal_approx(car.camera_look_target.y,0.30), "Cockpit look remains within bounded angles")
		car._update_camera_look(0.016)
		_check(car.camera_look_offset.x<0.0 and car.camera_look_offset.x>car.camera_look_target.x and is_equal_approx(car.rotation.y,camera_heading), "Camera smooths look without turning vehicle")
		car.toggle_view()
		_check(not car.cockpit_view and car.camera.current, "Chase camera restored")
		_check(car.camera_look_target==Vector2.ZERO and car.camera_look_offset==Vector2.ZERO, "View switch recenters camera")
		car.look_around(Vector2(-10000,10000),1.0)
		car._update_camera_look(1.0)
		_check(is_equal_approx(car.camera_look_target.x,2.45) and absf(car.arm.rotation.y-2.45)<0.001, "Chase orbit supports wider bounded view")
		car.reset_camera_look()
		car.set_indicator(-1)
		_check(car.indicator_left.emission_energy_multiplier>1.0 and car.indicator_right.emission_energy_multiplier==0.0, "Left indicator illuminates independently")
		await _frames(35)
		_check(not car.indicator_lit and car.indicator_left.emission_energy_multiplier==0.0, "Indicator has an off phase")
		car.set_indicator(2)
		_check(car.indicator_left.emission_energy_multiplier>1.0 and car.indicator_right.emission_energy_multiplier>1.0, "Hazard lights illuminate both sides")
		car.set_indicator(0)
		_check(not car.indicator_lit and car.indicator_right.emission_energy_multiplier==0.0, "Indicators switch off")
		car.toggle_headlights()
		_check(car.headlights_on and car.headlamps.size() == 2 and car.headlamps[0].visible, "Headlights switch on")
		_check(is_equal_approx(car.cockpit_backlight.emission_energy_multiplier,0.8), "Dashboard illumination follows headlights")
		car._update_signals(false)
		car.set_headlights(false)
		car.set_headlights(true)
		_check(is_equal_approx(car.brake_material.emission_energy_multiplier,0.45), "Tail lamps immediately follow headlight switch")
		car._update_signals(true)
		car.set_headlights(false)
		_check(is_equal_approx(car.brake_material.emission_energy_multiplier,3.0), "Headlight switch preserves braking lamp intensity")
		car._update_signals(false)
		car.set_headlights(true)
		car.toggle_headlights()
		_check(not car.headlights_on and not car.headlamps[0].visible, "Headlights switch off")
		_check(is_zero_approx(car.cockpit_backlight.emission_energy_multiplier), "Dashboard illumination turns off with headlights")
		var car_start: Vector3 = car.global_position
		car.drive_axis = Vector2(0, -1)
		await _frames(60)
		_check(car.speed > 3.0 and car.global_position.distance_to(car_start) > 1.0, "Vehicle accelerates and moves")
		_check(car.speed_display.text == "%d km/h" % roundi(absf(car.speed) * 3.6), "Cockpit speed display follows speed")
		_check(not world.interact_vehicle() and player.driving, "Moving vehicle blocks exit")
		_check(world.vehicle_interaction_key(car.global_position,false)=="Stop car" and world.interaction_message=="Stop the car before exiting / Nejdrive zastav", "Moving vehicle explains blocked exit")
		var heading: float = car.rotation.y
		car.drive_axis = Vector2(0.7, -0.5)
		await _frames(20)
		_check(absf(car.rotation.y - heading) > 0.1, "Vehicle steering changes heading")
		_check(absf(car.steering_wheel.rotation.z) > 0.15, "Steering wheel responds to input")
		car.drive_axis = Vector2.ZERO
		car.brake = true
		await _frames(60)
		_check(absf(car.speed) < 0.1, "Vehicle brake stops car")
		_check(car.brake_lights_on and car.brake_material.emission_energy_multiplier > 1.0, "Brake lamps illuminate")
		car.brake = false
		car.drive_axis = Vector2(0, 1)
		await _frames(35)
		_check(car.speed < -0.5 and car.reverse_lights_on, "Reverse gear illuminates reversing lamps")
		car.handbrake = true
		await _frames(30)
		_check(absf(car.speed) < 0.1 and car.brake_lights_on and not car.reverse_lights_on, "Handbrake overrides throttle and stops car")
		car.handbrake = false
		car.drive_axis = Vector2.ZERO
		car.global_position = Vector3(0, 0.02, -44.0)
		car.rotation.y = 0.0
		await _frames(3)
		var impacts_before: int = car.impact_count
		car.drive_axis = Vector2(0, -1)
		await _frames(100)
		_check(car.impact_count > impacts_before and car.global_position.z > -47.5 and absf(car.speed) < 0.5, "Vehicle stops against boundary collision")
		car.drive_axis = Vector2.ZERO
		car.brake = true
		await _frames(15)
		car.global_position = Vector3(2.15, 0.02, 26.0)
		await _frames(5)
		_check(world.interact_vehicle() and not player.driving and not car.occupied and player.third_camera.current and player.avatar.visible and player.collision_layer != 0, "Exit restores on-foot state")
		await _frames(25)
		_check(player.is_on_floor(), "Player lands safely after vehicle exit")
	player.global_position = walker.global_position + Vector3(1.3,0.04,0)
	player.velocity = Vector3.ZERO
	await _frames(3)
	_check(world.greet_pedestrian() and walker.greeting_active and walker.greeting_count == 1, "Nearby pedestrian responds to greeting")
	_check(not world.greet_pedestrian() and walker.greeting_count == 1, "Greeting cooldown prevents repeat")
	await _frames(35)
	_check(walker.avatar.social_wave>0.8 and walker.avatar.upper_arms[1].rotation.z>0.65, "Greeting raises a resident's waving arm")
	_check(walker.avatar.social_nod>=0.0 and walker.avatar.social_nod<=0.12, "Greeting nod stays bounded")
	# Observe actual resumed walking within a bounded window. A single fixed
	# frame can fall into the normal waypoint pause after the greeting ends.
	var resumed_walking := false
	var resumed_distance := 0.0
	for i in range(330):
		var previous: Vector3 = walker.global_position
		await _frames(1)
		if not walker.greeting_active and walker.pause_remaining <= 0.0:
			resumed_distance += walker.global_position.distance_to(previous)
			if resumed_distance > 0.45 and walker.avatar.blend > 0.2:
				resumed_walking = true
				break
	_check(resumed_walking, "Pedestrian resumes route after greeting")
	# Real player collider is the obstruction for the autonomous driving check.
	south.reset_route_position(Vector3(-2,0.02,-20))
	south.collision_layer = 1
	south.collision_mask = 3
	south.traffic_active = true
	south.show()
	player.global_position = Vector3(-2,0.05,-15)
	player.velocity = Vector3.ZERO
	await _frames(110)
	_check(south.blocked and absf(south.speed) < 0.2 and south.global_position.z < -17.3, "Traffic brakes before the player")
	_check(south.brake_lights_on, "Traffic braking illuminates rear lamps")
	player.global_position = Vector3(0,0.05,0)
	player.velocity = Vector3.ZERO
	var stopped_z: float = south.global_position.z
	await _frames(100)
	_check(not south.blocked and south.speed > 1.0 and south.global_position.z > stopped_z + 0.5, "Traffic resumes after obstacle clears")
	# Observe a real right turn across the north-east branch and route seam.
	south.traffic_active = false
	south.collision_layer = 0
	south.collision_mask = 0
	north.collision_layer = 1
	north.collision_mask = 3
	north.traffic_active = true
	north.show()
	north.reset_route_position(Vector3(2,0.02,-35.0))
	var trips: int = north.completed_trips
	var max_step := 0.0
	var saw_turn := false
	var saw_signal := false
	var turn_speed := 0.0
	for i in range(330):
		var previous: Vector3 = north.global_position
		await _frames(1)
		max_step = maxf(max_step,north.global_position.distance_to(previous))
		if north.indicator_mode==1 and north.indicator_lit:
			saw_signal = true
		if north.turning:
			saw_turn = true
			turn_speed = maxf(turn_speed,north.speed)
	_check(north.completed_trips > trips and max_step < 0.3, "Closed route wraps continuously without teleport")
	_check(saw_turn and turn_speed < 4.0, "Autonomous car slows for curved junction")
	_check(saw_signal, "AI signals a right turn automatically")
	_check(north.global_position.x > 5.0 and absf(north.global_position.z+41.0)<0.6 and absf(angle_difference(north.rotation.y,-PI*0.5))<0.25, "Autonomous car turns onto east-west street")
	north.traffic_active = false
	north.collision_layer = 0
	north.collision_mask = 0
	# Drive across the new east-west road with the actual player vehicle.
	if car != null:
		south.traffic_active = false
		south.collision_layer = 0
		south.collision_mask = 0
		car.global_position = Vector3(8,0.02,43)
		car.rotation.y = -PI*0.5
		car.speed = 0.0
		player.global_position = car.to_global(Vector3(-1.65,0.05,0))
		player.velocity = Vector3.ZERO
		await _frames(8)
		_check(world.interact_vehicle(), "Player enters car on new cross street")
		car.drive_axis = Vector2(0,-1)
		await _frames(180)
		_check(car.global_position.x > 25.0 and absf(car.global_position.z-43.0)<0.2 and car.speed>8.0, "Player drives across new east-west street")
		car.brake = true
		car.drive_axis = Vector2.ZERO
		await _frames(90)
		_check(world.interact_vehicle() and not player.driving, "Player exits safely in expanded district")
	# Both vehicles request the north junction in the same physics interval.
	world.junction_control.owners.clear()
	north.reset_route_position(Vector3(2,0.02,-33.5))
	south.reset_route_position(Vector3(-11,0.02,-41))
	for npc_car in [north,south]:
		npc_car.collision_layer = 1
		npc_car.collision_mask = 3
		npc_car.traffic_active = true
		npc_car.show()
	await _frames(3)
	_check(north.junction_owner=="north_main" and south.yielding and not north.yielding, "Main-road car receives simultaneous junction priority")
	var wait_start: Vector3 = south.global_position
	await _frames(60)
	_check(south.global_position.distance_to(wait_start)<0.3 and south.brake_lights_on, "Yielding car waits with brake lights")
	var released := false
	for i in range(420):
		await _frames(1)
		if not south.yielding and south.global_position.distance_to(wait_start)>0.8:
			released = true
			break
	_check(released, "Waiting vehicle resumes after junction owner clears")
	var clock = world.world_clock
	clock.running = false
	world.climate.running = false
	clock.set_seasonal_sun(12.0,65.0)
	_check(clock.street_lights.size()==18, "Eighteen street lamps registered")
	clock.set_hour(12.0)
	_check(clock.sun.visible and clock.sun.light_energy>0.7 and clock.daylight>0.95 and clock.active_lamp_count()==0, "Noon sun and unlit street lamps")
	_check(clock.cloud_dome!=null and clock.cloud_material!=null and float(clock.cloud_material.get_shader_parameter("daylight"))>0.95, "Cloud dome receives noon daylight")
	clock.set_cloud_quality(0)
	_check(not clock.cloud_dome.visible, "Low graphics disables cloud dome")
	clock.set_cloud_quality(1)
	_check(clock.cloud_dome.visible and not bool(clock.cloud_material.get_shader_parameter("fine_detail")), "Balanced graphics uses basic clouds")
	clock.set_cloud_quality(2)
	_check(clock.cloud_dome.visible and bool(clock.cloud_material.get_shader_parameter("fine_detail")), "High graphics enables cloud detail")
	var saved_cloud_cover: float = clock.cloud_cover
	clock.cloud_cover = 0.5
	clock.set_hour(12.0)
	_check(clock.cloud_shadow_strength>0.15, "Partial daytime cloud cover produces surface shade")
	clock.set_cloud_quality(0)
	_check(is_zero_approx(clock.cloud_shadow_strength), "Low graphics disables moving surface shade")
	clock.set_cloud_quality(2)
	clock.cloud_cover = 0.0
	clock.set_hour(clock.sunrise_hour()+0.2)
	_check(clock.morning_mist>0.5 and clock.environment.fog_density>0.004, "Morning mist increases clear-weather fog")
	clock.cloud_cover = saved_cloud_cover
	clock.set_hour(12.0)
	_check(is_zero_approx(clock.morning_mist), "Morning mist dissipates by noon")
	var noon_ambient: float = clock.environment.ambient_light_energy
	_check(noon_ambient<=0.301 and noon_ambient>0.20, "Daylight ambient fill uses restrained palette")
	var noon_sky: Color = clock.sky_material.sky_top_color
	clock.set_hour(0.0)
	_check(not clock.sun.visible and clock.sun.light_energy<0.01 and clock.daylight<0.01, "Midnight sunlight disabled")
	_check(clock.environment.ambient_light_energy<noon_ambient and clock.sky_material.sky_top_color.get_luminance()<noon_sky.get_luminance(), "Night sky and ambient darken")
	_check(clock.active_lamp_count()==8 and clock.street_lights[0].light_energy>1.5 and clock.lamp_material.emission_energy_multiplier>2.0, "Street lamps emit light at midnight")
	clock.set_hour(18.0)
	_check(clock.daylight>0.0 and clock.daylight<1.0 and clock.street_light_level>0.0 and clock.street_light_level<1.0, "Twilight blends lighting continuously")
	clock.set_hour(10.0)
	clock.advance(300.0)
	_check(absf(clock.hour-11.0)<0.001 and clock.time_text()=="11:00", "Five real minutes advance one game hour")
	var day_before: int = clock.day
	clock.set_hour(23.5)
	clock.advance(300.0)
	_check(clock.day==day_before+1 and absf(clock.hour-0.5)<0.001 and clock.time_text()=="00:30", "Clock wraps midnight and advances day")
	clock.set_hour(7.0)
	day_before = clock.day
	clock.advance(7200.0)
	_check(clock.day==day_before+1 and absf(clock.hour-7.0)<0.001, "Full game day lasts 7200 seconds")
	clock.set_hour(12.0)
	_check(not clock.celestial.visible and clock.window_materials[0].emission_energy_multiplier==0.0, "Stars moon and windows inactive in daylight")
	var clear_glass_color: Color = clock.window_materials[2].albedo_color
	var clear_glass_roughness: float = clock.window_materials[2].roughness
	_check(clock.window_materials.size()==3 and clock.window_materials[0].albedo_color!=clock.window_materials[2].albedo_color, "Window tint variation retains three shared materials")
	var glass_old_cloud: float = clock.cloud_cover
	var glass_old_precipitation: float = clock.precipitation
	clock.cloud_cover = 1.0
	clock.precipitation = 1.0
	clock._apply()
	_check(clock.window_materials[2].roughness<clear_glass_roughness and clock.window_materials[2].albedo_color!=clear_glass_color, "Wet overcast windows change tint and roughness")
	clock.cloud_cover = glass_old_cloud
	clock.precipitation = glass_old_precipitation
	clock._apply()
	_check(clock.window_materials[2].albedo_color.is_equal_approx(clear_glass_color) and is_equal_approx(clock.window_materials[2].roughness,clear_glass_roughness), "Clearing weather restores glass appearance")
	clock.set_hour(20.0)
	_check(clock.celestial.visible and clock.stars.multimesh.instance_count==180 and clock.moon.visible, "Moon and batched star field visible at night")
	var lunar_test_day: int = clock.day
	var lunar_test_hour: float = clock.hour
	clock.day = 1
	clock.set_hour(0.0)
	_check(clock.moon_illumination>0.99 and clock.moon_light.visible, "Full moon provides weak night lighting")
	var star_angle: float = clock.stars.rotation.y
	clock.set_hour(2.0)
	_check(not is_equal_approx(clock.stars.rotation.y,star_angle), "Star field rotates with game time")
	clock.day = 16
	clock.set_hour(0.0)
	_check(clock.moon_illumination<0.01 and not clock.moon_light.visible, "New moon suppresses moonlight")
	clock.day = lunar_test_day
	clock.set_hour(lunar_test_hour)
	_check(clock.window_count>100 and clock.window_materials[0].emission_energy_multiplier>0.5 and clock.window_materials[1].emission_energy_multiplier>0.5 and clock.window_materials[2].emission_energy_multiplier==0.0, "Night windows use lit and dark shared materials")
	clock.set_hour(0.0)
	_check(clock.window_materials[1].emission_energy_multiplier==0.0 and clock.window_materials[0].emission_energy_multiplier>1.0, "Some windows go dark after bedtime")
	_check(clock.window_materials[2].albedo_color.get_luminance()<clear_glass_color.get_luminance() and is_zero_approx(clock.window_materials[2].emission_energy_multiplier), "Unlit windows become darker at night")
	clock.observer_position = Vector3(-42,2,0)
	clock._update_lamp_budget()
	var farthest_active := 0.0
	var nearest_inactive := INF
	for lamp in clock.street_lights:
		var distance: float = lamp.global_position.distance_squared_to(clock.observer_position)
		if lamp.visible:
			farthest_active = maxf(farthest_active,distance)
		else:
			nearest_inactive = minf(nearest_inactive,distance)
	_check(clock.active_lamp_count()==mini(clock.active_lamp_budget,clock.street_lights.size()) and clock.active_lamp_count()>0 and farthest_active<=nearest_inactive+0.001, "Nearest street lamps obey active light budget")
	var prior_lamp_observer: Vector3 = clock.lamp_last_observer
	clock.observer_position += Vector3(1,0,0)
	clock._refresh_lamp_budget_if_needed(0.1)
	_check(is_equal_approx(clock.lamp_refresh_elapsed,0.1) and clock.lamp_last_observer==prior_lamp_observer, "Small camera movement defers lamp sorting within interval")
	clock._refresh_lamp_budget_if_needed(0.11)
	_check(is_zero_approx(clock.lamp_refresh_elapsed) and clock.lamp_last_observer==clock.observer_position, "Lamp interval triggers updated observer selection")
	clock.observer_position += Vector3(10,0,0)
	clock._refresh_lamp_budget_if_needed(0.01)
	_check(is_zero_approx(clock.lamp_refresh_elapsed) and clock.lamp_last_observer==clock.observer_position, "Large camera jump refreshes lamps immediately")
	clock.set_hour(12.0)
	clock._refresh_lamp_budget_if_needed(0.4)
	_check(clock.active_lamp_count()==0 and is_zero_approx(clock.lamp_refresh_elapsed), "Daylight skips periodic lamp sorting")
	clock.set_hour(0.0)
	north.update_automatic_lights(1.0,north.global_position)
	_check(north.headlights_on and north.headlamps.size()==1 and north.headlamps[0].visible and north.headlamp_material.emission_energy_multiplier>1.0, "Nearby NPC automatically illuminates headlights at night")
	north.update_automatic_lights(1.0,north.global_position+Vector3(100,0,0))
	_check(north.headlights_on and not north.headlamps[0].visible, "Distant NPC keeps glowing lenses without active beam")
	north.update_automatic_lights(0.0,north.global_position)
	_check(not north.headlights_on and not north.headlamps[0].visible and not car.headlights_on, "NPC daylight shuts off headlights without changing player lights")
	clock.set_hour(10.0)
	clock.running = true
	var weather = world.weather
	weather.running = false
	weather.automatic = false
	clock.running = false
	clock.set_hour(12.0)
	weather.set_weather("Clear",true)
	var clear_sun: float = clock.sun.light_energy
	var clear_fog: float = clock.environment.fog_density
	_check(weather.state==Vector3.ZERO and not weather.rain.emitting, "Clear weather has no precipitation")
	_check(not weather.set_weather("Invalid") and weather.target_name=="Clear", "Invalid weather profile rejected")
	weather.set_weather("Rain")
	weather.advance(5.0)
	weather._apply()
	_check(weather.state.y>0.0 and weather.state.y<0.9 and weather.wetness>0.0, "Rain and wetness transition gradually")
	weather.advance(40.0)
	weather._apply()
	_check(weather.state.is_equal_approx(Vector3(1.0,0.9,0.35)) and weather.rain.emitting and weather.rain.amount==320, "Rain reaches target within bounded particle budget")
	_check(clock.sun.light_energy<clear_sun*0.5 and clock.environment.fog_density>clear_fog, "Rain reduces sunlight and visibility")
	_check(is_equal_approx(float(clock.cloud_material.get_shader_parameter("coverage")),clock.cloud_cover), "Cloud coverage follows weather state")
	_check(is_equal_approx(float(clock.cloud_material.get_shader_parameter("precipitation")),weather.state.y), "Cloud shading follows continuous precipitation state")
	var rain_top: Color = clock.sky_material.sky_top_color
	var rain_horizon: Color = clock.sky_material.sky_horizon_color
	var previous_precipitation: float = clock.precipitation
	clock.precipitation = 0.0
	clock._apply()
	var dry_top: Color = clock.sky_material.sky_top_color
	_check(rain_top.get_luminance()<dry_top.get_luminance(), "Wet sky is darker than equally cloudy dry sky")
	clock.precipitation = previous_precipitation
	clock._apply()
	_check(rain_horizon.get_luminance()>rain_top.get_luminance(), "Wet sky retains a vertical gradient")
	clock.set_cloud_quality(0)
	_check(not clock.cloud_dome.visible and clock.sky_material.sky_top_color==rain_top, "Low graphics preserves wet sky palette without cloud dome")
	clock.set_cloud_quality(2)
	var asphalt = world.materials[Color("#414348")]
	_check(absf(float(asphalt.get_shader_parameter("weather_wetness"))-weather.wetness)<0.001 and weather.wetness>0.7, "Weather updates shared asphalt wetness shader")
	weather.set_weather("Clear",true)
	var wet_before: float = weather.wetness
	weather.advance(10.0)
	weather._apply()
	_check(not weather.rain.emitting and weather.wetness>0.0 and weather.wetness<wet_before, "Wet roads dry gradually after rain ends")
	weather.advance(150.0)
	weather._apply()
	_check(weather.wetness==0.0 and is_equal_approx(clock.sun.light_energy,clear_sun), "Clear weather restores dry surfaces and daylight")
	weather.set_weather("Fog",true)
	_check(clock.environment.fog_density>0.05 and not weather.rain.emitting, "Dense fog does not require rainfall")
	_check(is_zero_approx(clock.precipitation) and is_zero_approx(float(clock.cloud_material.get_shader_parameter("precipitation"))), "Dry fog clears wet cloud tint")
	var storm_old_temp: float = weather.air_temperature
	weather.set_air_temperature(20.0)
	weather.set_weather("Storm",true)
	_check(weather.state.is_equal_approx(Vector3(1.0,1.0,0.55)) and weather.rain.emitting, "Storm profile has heavy rain and stronger fog")
	var lightning_before: int = weather.lightning_count
	weather.advance(23.0)
	_check(weather.lightning_count==lightning_before+1 and weather.storm_flash.visible and weather.storm_flash.light_energy<=0.35, "Storm triggers a bounded single lightning flash")
	_check(weather.lightning_bolt.visible and weather.bolt_segments==19 and weather.lightning_bolt.mesh is ArrayMesh, "Storm creates a bounded branching bolt mesh")
	var thunder_before: int = weather.thunder_count
	weather.advance(4.0)
	_check(weather.thunder_count==thunder_before+1 and not weather.storm_flash.visible and weather.thunder.stream is AudioStreamWAV, "Thunder follows flash with a delay and generated audio")
	_check(not weather.lightning_bolt.visible, "Expired lightning bolt is hidden")
	weather.set_air_temperature(storm_old_temp)
	weather.set_weather("Fog",true)
	clock.set_hour(0.0)
	weather.set_weather("Overcast",true)
	_check(clock.night_visibility<0.2 and not clock.sun.visible, "Overcast night hides most celestial detail without sunlight")
	weather.set_weather("Clear",true)
	weather.automatic = true
	weather.remaining = 0.0
	weather.advance(0.1)
	_check(weather.target_name!="Clear" and weather.remaining>=180.0 and weather.remaining<=360.0, "Seeded weather scheduler chooses a new profile")
	weather.set_weather("Clear",true)
	clock.set_hour(10.0)
	weather.automatic = false
	weather.set_weather("Clear",true)
	weather.wetness = 0.0
	for npc_car in [north,south]:
		npc_car.traffic_active = false
		npc_car.collision_layer = 0
		npc_car.collision_mask = 0
		npc_car.hide()
	player.global_position = Vector3(0,0.05,-15)
	player.velocity = Vector3.ZERO
	var stopping_distances: Array[float] = []
	var clean_stops := true
	for sample in [0.0,0.9]:
		weather.wetness = float(sample)
		weather._apply()
		car.set_occupied(true)
		car.global_position = Vector3(0,0.02,20)
		car.rotation.y = 0.0
		car.speed = 0.0
		await _frames(3)
		car.speed = 10.0
		car.brake = true
		var initial_impacts: int = car.impact_count
		var origin: Vector3 = car.global_position
		await _frames(120)
		stopping_distances.append(car.global_position.distance_to(origin))
		clean_stops = clean_stops and absf(car.speed)<0.05 and car.impact_count==initial_impacts
	_check(clean_stops and stopping_distances[0]>2.5 and stopping_distances[0]<4.0, "Dry and wet braking both stop without collision")
	_check(stopping_distances[1]>stopping_distances[0]*1.4 and stopping_distances[1]<7.0, "Wet road increases actual stopping distance")
	print("Stopping distance dry/wet at 36 km/h: ",stopping_distances)
	_check(car.grip<0.7 and car.steering_grip()<0.8, "Wet road reduces braking and steering grip")
	var spray_old_speed: float = car.speed
	car.speed = 12.0
	car.set_road_conditions(1.0,0.0,0.0,"asphalt")
	car.set_rain_visuals(1.0,8.0)
	_check(car.paint_wetness>0.99 and car.palette[car.body_color].roughness<0.25, "Rain wets vehicle paint and reduces roughness")
	_check(is_equal_approx(car.palette[car.body_color].clearcoat_roughness,0.12), "Rain smooths the paint clearcoat")
	_check(car.windshield_water>0.99 and car.wipers_active and car.wiper_pivots.size()==2, "Rain accumulates on windshield and activates two wipers")
	var old_wiper_angle: float = car.wiper_angle
	car.set_rain_visuals(1.0,0.2)
	_check(not is_equal_approx(car.wiper_angle,old_wiper_angle) and is_equal_approx(car.wiper_pivots[0].rotation.z,car.wiper_angle), "Wipers animate along windshield")
	_check(is_equal_approx(float(car.windshield_material.get_shader_parameter("wiper_angle")),car.wiper_angle), "Windshield clearing follows wiper motion")
	_check(car.wheel_spray.size()==2 and car.wheel_spray[0].emitting and car.spray_strength>0.9, "Wet road and speed activate two bounded wheel spray emitters")
	car.set_spray_quality(0)
	_check(not car.wheel_spray[0].emitting and car.wheel_spray[0].amount==8, "Low graphics disables tire spray")
	car.set_spray_quality(2)
	car.speed = 0.0
	car.set_rain_visuals(0.0,90.0)
	_check(not car.wheel_spray[0].emitting and is_zero_approx(car.paint_wetness), "Stationary dry vehicle has no spray and restores dry paint")
	car.set_rain_visuals(0.0,0.1)
	_check(is_zero_approx(car.windshield_water) and not car.wipers_active, "Windshield dries and wipers park")
	car.speed = spray_old_speed
	car.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover)
	car.set_occupied(false)
	car.global_position = Vector3(7.25,0.02,18)
	north.set_road_conditions(0.0,0.0)
	north.speed = 6.0
	var dry_look: float = north.stopping_look_distance()
	north.set_road_conditions(0.9,1.0)
	_check(north.stopping_look_distance()>dry_look and north.weather_speed_factor()<0.6, "NPC anticipates longer braking and reduces target speed")
	north.collision_layer = 1
	north.collision_mask = 3
	north.traffic_active = true
	north.show()
	world.junction_control.owners.clear()
	weather.wetness = 0.0
	weather.set_weather("Clear",true)
	north.reset_route_position(Vector3(2,0.02,25))
	await _frames(180)
	var dry_cruise: float = north.speed
	weather.wetness = 0.9
	weather.set_weather("Fog",true)
	north.reset_route_position(Vector3(2,0.02,25))
	await _frames(180)
	_check(dry_cruise>5.5 and north.speed>2.0 and north.speed<dry_cruise*0.65, "Autonomous vehicle drives slower in dense fog")
	weather.set_weather("Rain",true)
	weather.advance(10.0)
	weather._apply()
	var wind_before: Vector3 = weather.wind
	_check(wind_before.length()>3.0 and weather.rain.direction.y<0.0 and absf(weather.rain.direction.x)>0.1 and weather.rain.particle_flag_align_y, "Wind tilts velocity-aligned rain streaks")
	weather.advance(10.0)
	weather._apply()
	_check(weather.wind.distance_to(wind_before)>0.1, "Wind gusts and direction evolve")
	weather.set_weather("Clear",true)
	weather.wetness = 0.0
	weather._apply()
	await _frames(3)
	_check(is_equal_approx(car.grip,1.0) and is_equal_approx(north.weather_speed_factor(),1.0), "Dry clear conditions restore normal vehicle handling")
	_check(landscape.grass_count==480 and landscape.get_node("VergeGrass").multimesh.instance_count==480, "Grass clumps are batched")
	_check(landscape.foliage_materials.size()==6, "Trees grass and shrubs share six foliage materials")
	var tree_bark_material := landscape._mesh("bark").material as ShaderMaterial
	var tree_needle_material := landscape._mesh("pine").material as ShaderMaterial
	var tree_leaf_material := landscape._mesh("leaf_dark").material as ShaderMaterial
	_check(tree_bark_material!=null and tree_bark_material.shader.resource_path=="res://shaders/tree_bark.gdshader" and tree_needle_material.get_shader_parameter("needle_foliage")==true and tree_leaf_material.get_shader_parameter("needle_foliage")==false, "Bark and needle/leaf profiles use shared procedural materials")
	var grass_variation_mat := landscape.get_node("VergeGrass").multimesh.mesh.surface_get_material(0) as ShaderMaterial
	_check(is_equal_approx(float(grass_variation_mat.get_shader_parameter("instance_variation")),0.14), "Grass has restrained per-instance palette variation")
	_check(is_equal_approx(float(tree_needle_material.get_shader_parameter("instance_variation")),0.06) and is_equal_approx(float(tree_leaf_material.get_shader_parameter("instance_variation")),0.10), "Needle and broadleaf palettes use distinct variation budgets")
	landscape.update_foliage(Vector3(4,0,2),12.5)
	var wind_valid := true
	for material in landscape.foliage_materials:
		if material.get_shader_parameter("wind_vector")!=Vector3(4,0,2) or not is_equal_approx(float(material.get_shader_parameter("wind_phase")),12.5):
			wind_valid = false
	_check(wind_valid, "Wind vector and phase reach all foliage materials")
	landscape.set_seasonal_tint(Color(1.0,0.7,0.4))
	var tint_valid := true
	for material in landscape.foliage_materials:
		if material.get_shader_parameter("seasonal_tint")!=Color(1.0,0.7,0.4):
			tint_valid = false
	_check(tint_valid, "Shared foliage tint can support future seasons")
	landscape.set_seasonal_tint(Color.WHITE)
	weather.set_weather("Rain",true)
	weather.advance(5.0)
	weather._apply()
	await process_frame
	await process_frame
	_check(landscape.foliage_wind.is_equal_approx(weather.wind) and is_equal_approx(landscape.foliage_phase,weather.wind_time), "Live weather drives landscape shader")
	var climate = world.climate
	climate.running = false
	clock.running = false
	weather.automatic = false
	weather.set_weather("Clear",true)
	clock.day = 1
	clock.set_hour(15.0)
	climate.refresh()
	_check(climate.year==1 and climate.season=="Summer" and climate.season_day==46, "Initial calendar starts in midsummer")
	var summer_temperature: float = climate.temperature_c
	var summer_leaf: Color = climate.leaf_color
	clock.set_hour(3.0)
	climate.refresh()
	_check(summer_temperature-climate.temperature_c>10.0, "Day and night change air temperature")
	clock.set_hour(15.0)
	weather.set_weather("Rain",true)
	climate.refresh()
	_check(climate.temperature_c<summer_temperature-4.0, "Rain and cloud cover cool daytime air")
	weather.set_weather("Clear",true)
	clock.day = 45
	clock.set_hour(23.95)
	climate.refresh()
	var boundary_leaf: Color = climate.leaf_color
	_check(climate.season=="Summer" and climate.season_day==90, "Calendar reaches last summer day")
	clock.advance(30.0)
	climate.refresh()
	_check(climate.season=="Autumn" and climate.season_day==1 and absf(climate.leaf_color.r-boundary_leaf.r)<0.02 and absf(climate.leaf_color.g-boundary_leaf.g)<0.02, "Midnight changes season without abrupt color jump")
	clock.day = 91
	clock.set_hour(15.0)
	climate.refresh()
	_check(climate.leaf_color.r>summer_leaf.r+0.2 and climate.leaf_color.r>climate.leaf_color.g, "Autumn foliage changes from green to warm color")
	var climate_materials_ok := true
	for material in landscape.foliage_materials:
		var kind: String = landscape.foliage_kinds[material]
		var expected: Color = climate.evergreen_color if kind=="evergreen" else (climate.grass_color if kind=="grass" else climate.leaf_color)
		if material.get_shader_parameter("seasonal_color")!=expected:
			climate_materials_ok = false
	_check(climate_materials_ok and climate.evergreen_color.g>climate.evergreen_color.r, "Deciduous grass and evergreen palettes remain distinct")
	var ground_material = world.materials[Color("#59644b")]
	_check(ground_material.get_shader_parameter("climate_grass_color")==climate.grass_color and float(ground_material.get_shader_parameter("climate_grass_amount"))>0.0, "Ground shader receives seasonal grass palette")
	clock.day = 181
	clock.set_hour(3.0)
	climate.refresh()
	_check(climate.season=="Winter" and climate.temperature_c<0.0, "Winter nights can fall below freezing")
	clock.day = 225
	clock.set_hour(23.95)
	clock.advance(30.0)
	climate.refresh()
	_check(climate.year==2 and climate.day_of_year==1 and climate.season=="Spring", "Calendar wraps into next year")
	clock.day = 1
	clock.set_hour(10.0)
	climate.refresh()
	weather.automatic = false
	weather.wetness = 0.0
	weather.snow_cover = 0.0
	clock.day = 181
	clock.set_hour(3.0)
	weather.set_weather("Rain",true)
	climate.refresh()
	weather._apply()
	_check(weather.air_temperature< -1.0 and weather.snow_fraction()>0.99 and weather.snow.emitting and not weather.rain.emitting and weather.display_text()=="Snow", "Cold winter precipitation becomes snow")
	_check(weather.snow.amount==weather.SNOW_BUDGET and weather.snow.amount==180, "Snowfall particle count is bounded")
	weather.advance(60.0)
	weather._apply()
	var first_snow: float = weather.snow_cover
	_check(first_snow>0.2 and first_snow<0.5 and weather.wetness<0.01, "Snow builds gradually without liquid rain")
	weather.advance(180.0)
	weather._apply()
	await process_frame
	await process_frame
	_check(weather.snow_cover>0.99 and is_equal_approx(landscape.snow_cover,weather.snow_cover), "Accumulated snow reaches landscape")
	var roof_material = world.materials[Color("#56514e")]
	_check(float(roof_material.get_shader_parameter("snow_cover"))>0.99 and float(asphalt.get_shader_parameter("snow_cover"))>0.99, "Road and roof shaders receive snow cover")
	var foliage_snow_ok := true
	for material in landscape.foliage_materials:
		if float(material.get_shader_parameter("snow_cover"))<0.99:
			foliage_snow_ok = false
	_check(foliage_snow_ok, "All foliage materials receive snow cover")
	weather.set_weather("Clear",true)
	weather.advance(30.0)
	weather._apply()
	_check(weather.snow_cover>0.99 and not weather.snow.emitting, "Snow persists after snowfall stops in freezing conditions")
	await _frames(3)
	_check(car.grip<0.37 and car.steering_grip()<0.53 and north.weather_speed_factor()<=0.51, "Snow reduces player grip and NPC target speed")
	# Measure actual braking on full snow, using the same speed and clear lane as the wet test.
	for npc_car in [north,south]:
		npc_car.traffic_active = false
		npc_car.collision_layer = 0
		npc_car.collision_mask = 0
		npc_car.hide()
	player.global_position = Vector3(0,0.05,-15)
	player.velocity = Vector3.ZERO
	car.set_occupied(true)
	car.global_position = Vector3(0,0.02,20)
	car.rotation.y = 0.0
	car.speed = 0.0
	await _frames(3)
	car.speed = 10.0
	car.brake = true
	var snow_origin: Vector3 = car.global_position
	var snow_impacts: int = car.impact_count
	await _frames(150)
	var snow_stop: float = car.global_position.distance_to(snow_origin)
	_check(absf(car.speed)<0.05 and car.impact_count==snow_impacts and snow_stop>stopping_distances[1]*1.4 and snow_stop<11.0, "Snow braking distance exceeds wet braking distance without collision")
	print("Stopping distance snow at 36 km/h: ",snow_stop)
	car.set_occupied(false)
	weather.set_air_temperature(0.5)
	weather.set_weather("Rain",true)
	_check(weather.snow.emitting and weather.rain.emitting and weather.display_text()=="Sleet", "Near-freezing precipitation mixes rain and snow")
	clock.day = 1
	clock.set_hour(15.0)
	weather.set_weather("Clear",true)
	climate.refresh()
	weather.advance(60.0)
	weather._apply()
	_check(weather.snow_cover>0.0 and weather.snow_cover<0.8 and weather.wetness>0.1, "Warming melts snow gradually into surface wetness")
	weather.advance(300.0)
	weather._apply()
	_check(weather.snow_cover==0.0 and not weather.snow.emitting, "Warm conditions eventually remove snow cover")
	weather.wetness = 0.0
	weather._apply()
	# Physics and idle processing can run at different rates on software rendering.
	await process_frame
	await process_frame
	await _frames(3)
	print("Dry thaw diagnostics: grip=",car.grip," wetness=",weather.wetness," snow=",weather.snow_cover," landscape_snow=",landscape.snow_cover)
	_check(is_equal_approx(car.grip,1.0) and is_equal_approx(landscape.snow_cover,0.0), "Dry thaw restores baseline grip and vegetation")
	weather.set_weather("Clear",true)
	clock.day = 1
	clock.set_hour(12.0)
	climate.refresh()
	var summer_daylight: float = clock.daylight_hours
	var summer_altitude: float = clock.noon_altitude
	_check(is_equal_approx(summer_daylight,15.5) and is_equal_approx(clock.sunrise_hour(),4.25) and is_equal_approx(clock.sunset_hour(),19.75), "Summer has earlier sunrise and longer daylight")
	clock.set_hour(19.0)
	_check(clock.solar_elevation()>0.0 and clock.sun.visible, "Summer evening still has sunlight")
	clock.day = 181
	climate.refresh()
	_check(is_equal_approx(clock.daylight_hours,8.5) and clock.noon_altitude<summer_altitude and clock.sunrise_hour()>7.0 and clock.sunset_hour()<17.0, "Winter has shorter days and lower sun")
	_check(clock.solar_elevation()<0.0 and not clock.sun.visible and clock.street_light_level>0.9, "Same winter evening is dark with street lamps")
	clock.set_hour(12.0)
	_check(clock.sun.visible and absf(clock.sun.rotation_degrees.x+clock.noon_altitude)<0.01, "Winter noon sun uses seasonal altitude")
	var thermal = player.thermal
	thermal.exposure = 0.0
	thermal.set_outfit(1)
	thermal.advance(1.0,-10.0,8.0,0.0,false)
	_check(absf(thermal.exposure)<0.03 and is_equal_approx(thermal.movement_factor,1.0), "Brief cold exposure has no movement penalty")
	thermal.advance(120.0,-10.0,8.0,0.0,false)
	var cold_exposure: float = thermal.exposure
	_check(cold_exposure< -0.65 and thermal.movement_factor<0.92, "Prolonged cold reduces movement")
	thermal.exposure = 0.0
	thermal.set_outfit(2)
	thermal.advance(120.0,-10.0,8.0,0.0,false)
	_check(thermal.exposure>cold_exposure+0.3, "Winter outfit reduces cold exposure")
	thermal.advance(120.0,-10.0,8.0,0.0,true)
	_check(thermal.sheltered and absf(thermal.exposure)<0.01 and is_equal_approx(thermal.movement_factor,1.0), "Vehicle shelter restores comfort")
	thermal.set_outfit(2)
	thermal.advance(120.0,38.0,0.0,0.0,false)
	var hot_exposure: float = thermal.exposure
	thermal.exposure = 0.0
	thermal.set_outfit(0)
	thermal.advance(120.0,38.0,0.0,0.0,false)
	_check(hot_exposure>thermal.exposure+0.2 and thermal.exposure>0.25, "Light outfit reduces heat exposure")
	_check(not thermal.set_outfit(-1) and thermal.outfit==0, "Invalid clothing choice rejected")
	thermal.cycle_outfit()
	_check(thermal.outfit==1 and thermal.summary_text().contains("Everyday"), "Outfit cycles and displays correctly")
	thermal.exposure = 0.0
	thermal.advance(120.0,-15.0,8.0,0.0,false)
	clock.day = 1
	clock.set_hour(10.0)
	climate.refresh()
	var exposed_factor: float = thermal.movement_factor
	player.global_position = Vector3(0,0.05,10)
	player.rotation.y = 0.0
	player.velocity = Vector3.ZERO
	player.touch_move = Vector2(0,-1)
	await _frames(30)
	var exposed_speed: float = Vector2(player.velocity.x,player.velocity.z).length()
	_check(exposed_factor<0.85 and exposed_speed<player.WALK*0.94 and exposed_speed>2.0, "Thermal condition influences actual walking speed")
	player.touch_move = Vector2.ZERO
	thermal.advance(120.0,20.0,0.0,0.0,true)
	_check(absf(thermal.exposure)<0.01 and is_equal_approx(thermal.movement_factor,1.0), "Comfort recovery removes movement penalty")
	# Exercise real file I/O using an isolated temporary slot, never the player's save.
	var save = world.local_save
	save.path = "user://ryu_smoke_%d.json" % Time.get_ticks_usec()
	player.set_driving(false)
	car.set_occupied(false)
	car.speed = 0.0
	car.global_position = Vector3(7.25,0.02,18)
	car.rotation.y = 0.0
	player.global_position = Vector3(0,0.05,16)
	player.rotation.y = 0.2
	player.pitch = -0.3
	player.first_person = true
	player._apply_camera()
	player.velocity = Vector3.ZERO
	player.touch_move = Vector2.ZERO
	clock.day = 181
	clock.set_hour(9.5)
	weather.set_weather("Overcast",true)
	weather.wetness = 0.4
	weather.snow_cover = 0.35
	weather.remaining = 215.0
	weather.wind_time = 123.0
	climate.refresh()
	weather._apply()
	thermal.set_outfit(2)
	thermal.exposure = -0.4
	await _frames(20)
	var original: Dictionary = save.capture(world)
	_check(save.save_world(world) and FileAccess.file_exists(save.path), "Personal world writes a validated local save")
	var saved: Dictionary = save._read(save.path,world)
	_check(not saved.is_empty() and saved.weather.random_state==original.weather.random_state and saved.version==1, "Save preserves schema and exact random state")
	player.global_position = Vector3(0,0.05,-10)
	player.first_person = false
	player._apply_camera()
	car.global_position = Vector3(0,0.02,30)
	car.set_headlights(not bool(original.car.lights))
	clock.day = 1
	clock.set_hour(15.0)
	weather.set_weather("Clear",true)
	weather.wetness = 0.0
	weather.snow_cover = 0.0
	weather.remaining = 40.0
	weather.random.randi()
	thermal.set_outfit(0)
	thermal.exposure = 0.0
	_check(save.load_world(world), "Local snapshot loads successfully")
	_check(player.global_position.distance_to(Vector3(0,0.05,16))<0.1 and player.first_person and player.first_camera.current and absf(player.pitch+0.3)<0.001 and thermal.outfit==2, "Load restores player position view and outfit")
	_check(car.global_position.distance_to(Vector3(7.25,0.02,18))<0.1 and car.speed==0.0 and car.headlights_on==bool(original.car.lights), "Load restores parked car and headlights without motion")
	_check(clock.day==181 and absf(clock.hour-9.5)<0.001 and weather.target_name=="Overcast" and absf(weather.snow_cover-0.35)<0.001 and absf(weather.wetness-0.4)<0.001 and str(weather.random.state)==original.weather.random_state, "Load restores calendar weather snow moisture and random state")
	await _frames(15)
	clock.set_hour(11.0)
	_check(save.save_world(world) and FileAccess.file_exists(save.path+".bak"), "Second save retains previous valid backup")
	var broken := FileAccess.open(save.path,FileAccess.WRITE)
	broken.store_string("invalid json")
	broken.close()
	_check(save.load_world(world) and save.message=="Backup restored" and absf(clock.hour-9.5)<0.001, "Malformed primary recovers previous backup")
	var interrupted: Dictionary = saved.duplicate(true)
	interrupted.clock.hour = 12.5
	var interrupted_file := FileAccess.open(save.path+".tmp",FileAccess.WRITE)
	interrupted_file.store_string(JSON.stringify(interrupted))
	interrupted_file.close()
	_check(save.load_world(world) and save.message=="Backup restored" and absf(clock.hour-9.5)<0.001, "Committed backup takes precedence over interrupted temporary save")
	DirAccess.remove_absolute(save.path+".bak")
	_check(save.has_save_files() and save.load_world(world) and save.message=="Interrupted save recovered" and absf(clock.hour-12.5)<0.001, "Complete temporary save recovers when primary and backup fail")
	DirAccess.remove_absolute(save.path)
	_check(save.has_save_files(), "Temporary-only save is protected from automatic replacement")
	await _frames(12)
	clock.set_hour(13.5)
	_check(save.save_world(world) and FileAccess.file_exists(save.path+".bak"), "Saving after temporary recovery preserves the recovered snapshot")
	var recovered_backup: Dictionary = save._read(save.path+".bak",world)
	_check(not recovered_backup.is_empty() and absf(float(recovered_backup.clock.hour)-12.5)<0.001, "Recovered snapshot is retained in backup")
	interrupted_file = FileAccess.open(save.path+".tmp",FileAccess.WRITE)
	interrupted_file.store_string(JSON.stringify(interrupted))
	interrupted_file.close()
	_check(save.load_world(world) and save.message=="Personal world loaded" and absf(clock.hour-13.5)<0.001, "Valid primary takes precedence over stale temporary save")
	DirAccess.remove_absolute(save.path)
	DirAccess.remove_absolute(save.path+".bak")
	interrupted_file = FileAccess.open(save.path+".tmp",FileAccess.WRITE)
	interrupted_file.store_string("incomplete json")
	interrupted_file.close()
	var before_interrupted: Vector3 = player.global_position
	_check(not save.load_world(world) and player.global_position==before_interrupted, "Truncated temporary save does not mutate live world")
	var invalid: Dictionary = original.duplicate(true)
	invalid.version = 99
	_check(not save.validate(invalid,world), "Unsupported save version rejected")
	invalid = original.duplicate(true)
	invalid.player.position = [15.0,0.05,-31.0]
	_check(save.validate(invalid,world) and not save._safe_positions(invalid,world), "Saved location inside building rejected before mutation")
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(save.path+suffix):
			DirAccess.remove_absolute(save.path+suffix)
	var before_missing: Vector3 = player.global_position
	_check(not save.load_world(world) and player.global_position==before_missing, "Missing save does not alter live world")
	save.path = save.DEFAULT_PATH
	# New session flow is independent from the original sandbox checks.
	world.queue_free()
	await process_frame
	var session_scene := load("res://scenes/session.tscn") as PackedScene
	var session = session_scene.instantiate()
	root.add_child(session)
	var session_world = session.world
	var slot = session_world.local_save
	slot.path = "user://ryu_session_smoke_%d.json" % Time.get_ticks_usec()
	session.show_title()
	_check(paused and session.menu_state=="title" and session.overlay.visible, "Title menu pauses the world")
	_check(session.buttons.get_child(0).disabled, "Continue disabled for absent save")
	_check(session.overview_map.road_lines.size()==11 and session.overview_map.discovered_markers().is_empty(), "Map uses eleven authored rural road lines and hides undiscovered labels")
	_check(session.overview_map.markers.size()==17 and session_world.minimap.road_regions.size()>10, "Map contains seventeen discovery-gated markers and authored road regions")
	_check(session_world.residential_footprints.size()==14 and session.overview_map.building_regions.size()==26, "Cartography includes fourteen actual residential footprints and twelve rural building sites")
	_check(session.overview_map.water_regions.has(session_world.country.GREYWATER_BASIN) and session.overview_map.water_regions.has(session_world.country.POND_CUTOUT), "Cartography uses authored reservoir and pond bounds")
	_check(session.overview_map.forest_regions.has(session_world.country.BLACKPINE_SITE) and session.overview_map.rocky_regions.has(session_world.country.QUARRY_SITE), "Cartography depicts forest and quarry regions")
	_check(session.overview_map.building_regions==session_world.minimap.building_regions and session.overview_map.water_regions==session_world.minimap.water_regions, "Minimap and overview share cartographic footprints")
	_check(session.menu_scroll is ScrollContainer and session.menu_scroll.follow_focus and session.menu_scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED, "Menu uses scrollable keyboard and touch layout")
	_check(session.menu_shade.color.a<0.5 and not session.loading_progress.visible, "Title keeps the real game backdrop visible")
	var title_button := session.buttons.get_child(1) as Button
	_check(title_button.custom_minimum_size.y>=44.0 and title_button.get_theme_stylebox("normal")==session.menu_button_styles["normal"] and title_button.get_theme_stylebox("focus")==session.menu_button_styles["focus"], "Menu buttons share readable styles and focus outline")
	session.start_new()
	await _frames(30)
	_check(not paused and session.menu_state=="playing" and session.save_authorized and not session.overlay.visible, "New game resumes world and authorizes empty slot")
	session.pause_game()
	session.show_map("playing")
	_check(paused and session.menu_state=="map" and session.overview_map.visible, "World map pauses simulation")
	session_world.country.ranger_discovered = true
	_check(session.overview_map.discovered_markers().size()==1 and session.overview_map.discovered_markers()[0].name=="Old Pine Ranger Station", "Discovered locations appear without revealing other markers")
	session_world.country.ranger_discovered = false
	var map_player_pos: Vector3 = session_world.player.global_position
	_check(session_world.minimap.player_point().is_equal_approx(Vector2(map_player_pos.x,map_player_pos.z)), "Minimap tracks actual player coordinates")
	await process_frame
	await process_frame
	var target_point := Vector2(0,120)
	var target_pixel: Vector2 = session.overview_map.map_point(target_point)
	var projected_target: Vector2 = session.overview_map.world_point(target_pixel)
	print("Map projection diagnostic: size=",session.overview_map.size," pixel=",target_pixel," point=",projected_target)
	_check(projected_target.distance_to(target_point)<0.01, "Map projection round trips world coordinates within one centimetre")
	var map_control = session.overview_map
	var zoom_anchor: Vector2 = map_control.size*0.5+Vector2(12,18)
	var world_anchor: Vector2 = map_control.world_point(zoom_anchor)
	map_control.zoom_at(2.0,zoom_anchor)
	_check(is_equal_approx(map_control.overview_zoom,2.0) and map_control.world_point(zoom_anchor).distance_to(world_anchor)<0.01, "Zoom preserves world point under cursor")
	var original_center: Vector2 = map_control.overview_center
	map_control.pan_by(Vector2(20,0))
	_check(map_control.overview_center.x<original_center.x, "Map pans opposite screen drag")
	map_control.center_on_player()
	_check(map_control.overview_center.distance_to(map_control.player_point())<0.01, "Map centers on current player")
	map_control.zoom_at(100.0,map_control.size*0.5)
	_check(is_equal_approx(map_control.overview_zoom,5.0), "Map zoom has upper limit")
	map_control.reset_view()
	_check(is_equal_approx(map_control.overview_zoom,1.0) and map_control.overview_center.distance_to(map_control.WORLD_BOUNDS.get_center())<0.01, "Map reset restores full overview")
	map_control._begin_pointer(map_control.size*0.5)
	map_control._end_pointer(map_control.size*0.5+Vector2(30,0))
	_check(not session_world.waypoint_active, "Dragging does not create a destination")
	map_control.reset_view()
	_check(session.map_toolbar.visible, "Map toolbar visible only in map state")
	_check(session.overview_map.select_target(target_pixel) and session_world.waypoint_active and session_world.waypoint_position.distance_to(target_point)<0.01, "Map selection sets shared waypoint")
	_check(not session_world.set_waypoint(Vector2(50,-180)) and session_world.waypoint_position.distance_to(target_point)<0.01, "Waypoint rejects blank area without replacing valid target")
	_check(absf(session_world.waypoint_distance()-Vector2(map_player_pos.x,map_player_pos.z).distance_to(target_point))<0.01, "Waypoint distance uses actual horizontal position")
	var map_edge: Vector2 = session_world.minimap.waypoint_screen_point()
	_check(Rect2(Vector2.ZERO,session_world.minimap.size).has_point(map_edge), "Offscreen waypoint stays inside minimap")
	session_world.clear_waypoint()
	_check(not session_world.waypoint_active and is_zero_approx(session_world.waypoint_distance()), "Clearing destination removes guidance")
	var nav = session_world.road_navigation
	_check(nav.graph.get_point_count()>200, "Navigation graph contains sampled authored road centerlines")
	_check(nav.update_route(Vector2(0,-43),Vector2(38,43)) and nav.route_length>120.0 and nav.route_length<126.0, "Town navigation follows junctions rather than diagonal shortcut")
	var queries_before: int = nav.query_count
	nav.update_route(Vector2(0,-43),Vector2(38,43))
	_check(nav.query_count==queries_before, "Unchanged route endpoints reuse cached path")
	_check(nav.update_route(Vector2(38,-43),Vector2(38,43)) and absf(nav.route_length-86.0)<0.1 and nav.query_count==queries_before+1, "Changed starting road recalculates shortest route")
	_check(nav.update_route(Vector2(0,49),Vector2(14,320)) and nav.route_length>280.0, "Town route connects to southern quarry approach")
	_check(nav.update_route(Vector2(14,320),Vector2(session_world.country.meridian_road_x(-180),-180)) and nav.route_length>500.0, "Highland and western roads connect to Meridian")
	_check(not nav.update_route(Vector2(25,0),Vector2(0,120)) and nav.route.is_empty(), "Off-road start falls back without invented route")
	nav.clear_route()
	# Synthetic right-angle fixtures isolate maneuver classification from AStar tie choices.
	nav.route = PackedVector2Array([Vector2(0,0),Vector2(0,-4),Vector2(0,-8),Vector2(4,-8),Vector2(8,-8)])
	nav.route_length = 16.0
	var right_turn: Dictionary = nav.next_maneuver(Vector2(0,-1),Vector2.UP,Vector2(8,-8))
	_check(right_turn.kind=="right" and absf(float(right_turn.distance)-7.0)<0.01, "Guidance identifies right turn and along-road distance")
	nav.route = PackedVector2Array([Vector2(0,0),Vector2(0,-4),Vector2(0,-8),Vector2(-4,-8)])
	nav.route_length = 12.0
	var left_turn: Dictionary = nav.next_maneuver(Vector2.ZERO,Vector2.UP,Vector2(-4,-8))
	_check(left_turn.kind=="left" and absf(float(left_turn.distance)-8.0)<0.01, "Guidance identifies left turn")
	_check(nav.next_maneuver(Vector2.ZERO,Vector2.DOWN,Vector2(-4,-8)).kind=="uturn", "Guidance recognizes opposite heading")
	nav.route = PackedVector2Array([Vector2.ZERO,Vector2(0,-4),Vector2(0,-8)])
	nav.route_length = 8.0
	_check(nav.next_maneuver(Vector2.ZERO,Vector2.UP,Vector2(0,-8)).kind=="straight", "Guidance keeps straight on unbroken segment")
	_check(nav.next_maneuver(Vector2(0,-7),Vector2.UP,Vector2(0,-8)).kind=="arrived", "Arrival takes precedence over maneuver")
	nav.clear_route()
	_check(nav.next_maneuver(Vector2.ZERO,Vector2.UP,Vector2(40,40)).kind=="direct", "Missing route returns direct guidance")
	session._go_back()
	_check(session.menu_state=="playing" and not paused, "Map back returns to original gameplay")
	var statistics_fixture = session_world.PlayerStatisticsScript.new()
	statistics_fixture.advance(1.0,Vector2.ZERO,false)
	statistics_fixture.advance(1.0,Vector2(3,4),false)
	_check(is_equal_approx(statistics_fixture.walking_metres,5.0) and is_equal_approx(statistics_fixture.active_seconds,2.0), "Statistics count horizontal foot distance and active time")
	statistics_fixture.advance(1.0,Vector2(10,10),true)
	statistics_fixture.advance(1.0,Vector2(20,10),true)
	_check(is_equal_approx(statistics_fixture.driving_metres,10.0) and is_equal_approx(statistics_fixture.walking_metres,5.0), "Vehicle transition does not add teleport distance")
	statistics_fixture.advance(0.1,Vector2(100,100),true)
	_check(is_equal_approx(statistics_fixture.driving_metres,10.0), "Large displacement excluded from statistics")
	statistics_fixture.reset_sample()
	statistics_fixture.advance(1.0,Vector2(101,100),true)
	_check(is_equal_approx(statistics_fixture.driving_metres,10.0), "Reset sample avoids counting load or pause displacement")
	statistics_fixture.restore({"active_seconds":3661.0,"walking_metres":1234.0,"driving_metres":5678.0})
	_check(statistics_fixture.time_text()=="01:01:01" and is_equal_approx(statistics_fixture.walking_metres,1234.0), "Statistics restore and time format")
	_check(not statistics_fixture.valid_snapshot({"walking_metres":-1.0}) and not statistics_fixture.valid_snapshot({"active_seconds":"invalid"}), "Statistics reject malformed values")
	session_world.player_statistics.restore(statistics_fixture.snapshot())
	session.pause_game()
	session.show_statistics()
	_check(session.menu_state=="statistics" and paused and session.detail.text.contains("01:01:01"), "Statistics page displays stored active time")
	session._go_back()
	_check(session.menu_state=="pause" and paused, "Statistics back returns to pause")
	session.resume_game()
	var exploration_grid = session_world.map_exploration
	_check(exploration_grid.valid_cells.size()==1152 and exploration_grid.TOTAL==1152, "Exploration grid covers exactly authored land")
	exploration_grid.restore([])
	var empty_rects: Array[Rect2] = exploration_grid.unvisited_rects()
	_check(empty_rects.size()==72, "Unexplored map batches 1152 cells into 72 row rectangles")
	_check(exploration_grid.cell_rect(0).position==Vector2(-140,-240) and exploration_grid.cell_rect(418).position==Vector2(-140,-50), "Legacy exploration IDs retain their positions")
	exploration_grid.restore([0,2,418])
	var partial_rects: Array[Rect2] = exploration_grid.unvisited_rects()
	var exact_hidden := true
	var hidden_area := 0.0
	for rect in partial_rects:
		hidden_area += rect.get_area()
	for cell_id in exploration_grid.valid_cells:
		var covers := 0
		var cell_center: Vector2 = exploration_grid.cell_rect(cell_id).get_center()
		for rect in partial_rects:
			if rect.has_point(cell_center):
				covers += 1
		if covers!=(0 if exploration_grid.visited.has(cell_id) else 1):
			exact_hidden = false
	_check(exact_hidden and is_equal_approx(hidden_area,114900.0), "Map overlay batches preserve exact unvisited coverage")
	exploration_grid.restore(exploration_grid.valid_cells)
	_check(exploration_grid.unvisited_rects().is_empty(), "Fully explored map needs no dimming rectangles")
	exploration_grid.restore([])
	exploration_grid.reveal(Vector2(0,16))
	var explored_before: int = exploration_grid.visited.size()
	_check(explored_before>0 and exploration_grid.percent()>0.0 and exploration_grid.percent()<2.0, "Exploration reveals nearby cells")
	exploration_grid.reveal(Vector2(0,16))
	_check(exploration_grid.visited.size()==explored_before, "Revisiting does not inflate exploration")
	exploration_grid.reveal(Vector2(50,-180))
	_check(exploration_grid.visited.size()==explored_before, "Blank northeast cannot be explored")
	exploration_grid.reveal(Vector2(-125,-180))
	_check(exploration_grid.visited.size()>explored_before, "Western region adds distinct cells")
	exploration_grid.reveal(Vector2(-125,-280))
	_check(exploration_grid.visited.has(exploration_grid._cell_id(1,-4)), "Silvercrest reveals appended cells without shifting legacy IDs")
	var grid_snapshot: Dictionary = slot.capture(session_world)
	var expected_grid: Array = exploration_grid.snapshot()
	_check(grid_snapshot.map_exploration==expected_grid and slot.validate(grid_snapshot,session_world), "Exploration grid captured in valid save")
	var invalid_grid: Dictionary = grid_snapshot.duplicate(true)
	invalid_grid.map_exploration = [0,0]
	_check(not slot.validate(invalid_grid,session_world), "Duplicate exploration cell IDs rejected")
	invalid_grid.map_exploration = [10]
	_check(not slot.validate(invalid_grid,session_world), "Out-of-world exploration cell IDs rejected")
	grid_snapshot.erase("map_exploration")
	_check(slot.validate(grid_snapshot,session_world), "Legacy save without map grid remains valid")
	var stats_snapshot: Dictionary = session_world.player_statistics.snapshot()
	var stats_legacy: Dictionary = slot.capture(session_world)
	stats_legacy.erase("player_statistics")
	_check(slot.validate(stats_legacy,session_world), "Legacy save without statistics remains valid")
	var stats_invalid: Dictionary = slot.capture(session_world)
	stats_invalid.player_statistics = {"driving_metres":-1}
	_check(not slot.validate(stats_invalid,session_world), "Invalid statistics save rejected")
	_check(slot.save_world(session_world), "Session creates an isolated save")
	session_world.player_statistics.restore({})
	exploration_grid.restore([])
	_check(session_world.set_waypoint(Vector2(0,120)), "Transient destination set before save restore")
	_check(slot.load_world(session_world) and exploration_grid.snapshot()==expected_grid, "Saved map exploration restores from disk")
	_check(not session_world.waypoint_active and session_world.road_navigation.route.is_empty(), "All successful load paths clear transient route")
	_check(session_world.player_statistics.snapshot()==stats_snapshot and not session_world.player_statistics.has_previous, "Statistics restore from actual save without displacement carryover")
	var saved_hour: float = session_world.world_clock.hour
	session.pause_game()
	var pause_hour: float = session_world.world_clock.hour
	for i in range(10):
		await process_frame
	_check(paused and session.menu_state=="pause" and session_world.world_clock.hour==pause_hour, "Pause freezes world clock")
	session.resume_game()
	session.start_new()
	_check(not session.save_authorized and not session.can_save(), "New session protects an existing save")
	session_world.save_request = 1
	await _frames(3)
	_check(slot.message.contains("protected") and absf(float(slot._read(slot.path,session_world).clock.hour)-saved_hour)<0.001, "Quick save cannot bypass overwrite protection")
	session.autosave_elapsed = session.AUTOSAVE_SECONDS
	await _frames(3)
	_check(absf(float(slot._read(slot.path,session_world).clock.hour)-saved_hour)<0.001, "Autosave cannot overwrite protected slot")
	session.pause_game()
	session.request_manual_save()
	_check(paused and session.menu_state=="confirm_save" and not session.save_authorized, "Protected save requires explicit confirmation")
	session._show_pause()
	session.request_load_from_game()
	_check(paused and session.menu_state=="confirm_load" and not session.pending_load, "In-game load requires confirmation before discarding progress")
	session._go_back()
	_check(paused and session.menu_state=="pause" and not session.pending_load, "Cancel load returns to pause without replacing world")
	session.resume_game()
	session_world.world_clock.set_hour(10.0)
	var quick_load_event := InputEventKey.new()
	quick_load_event.physical_keycode = KEY_F9
	quick_load_event.pressed = true
	session_world._unhandled_input(quick_load_event)
	_check(paused and session.menu_state=="confirm_load" and not session.pending_load and absf(session_world.world_clock.hour-10.0)<0.001, "F9 opens load confirmation without changing live world")
	session_world.save_request = 1
	session.request_continue()
	_check(session_world.save_request==0, "Confirmed load discards pending quick-save")
	_check(session.menu_state=="loading" and session.loading_progress.visible and is_zero_approx(session.loading_progress.value) and session.buttons.get_child_count()==0, "Continue shows preparation progress without active buttons")
	await _frames(8)
	_check(not session.loading_progress.visible, "Loading indicator is hidden after resuming")
	_check(session_world.save_feedback>0.0 and not slot.message.is_empty(), "Continue exposes load result in HUD")
	_check(session.menu_state=="playing" and session.save_authorized and not paused and absf(session_world.world_clock.hour-saved_hour)<0.05, "Continue loads and authorizes existing world")
	session_world.world_clock.set_hour(12.0)
	session.autosave_elapsed = session.AUTOSAVE_SECONDS
	await _frames(15)
	_check(session.autosave_elapsed<1.0 and absf(float(slot._read(slot.path,session_world).clock.hour)-12.0)<0.05, "Autosave writes at a safe point")
	session.autosave_elapsed = 75.0
	session_world.save_request = 1
	await _frames(3)
	_check(session.autosave_elapsed<1.0 and slot.message=="Personal world saved", "Successful manual quick-save restarts autosave interval")
	session.pause_game()
	session.confirm_title()
	_check(paused and session.menu_state=="confirm_title", "Return to title requires confirmation")
	session.resume_game()
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(slot.path+suffix):
			DirAccess.remove_absolute(slot.path+suffix)
	session.request_load_from_game()
	_check(session.menu_state=="playing" and not session.pending_load and slot.message=="No saved world found.", "Missing save from gameplay reports feedback without leaving world")
	# Preferences use a separate isolated file, not the real user's settings.
	session.language.path = "user://ryu_language_smoke_%d.cfg" % Time.get_ticks_usec()
	session.language.set_locale("en",false)
	session.show_title()
	_check(session.heading.text=="Personal world" and session.buttons.get_child(0).text=="Continue", "English title menu")
	session.show_settings("title")
	session.change_language("cs")
	_check(session.menu_state=="settings" and session.heading.text=="Nastavení" and session.language.locale=="cs", "Czech selected immediately in settings")
	session._leave_settings()
	_check(session.heading.text=="Osobní svět" and session.buttons.get_child(0).text=="Pokračovat" and session.buttons.get_child(1).text=="Nová hra", "Czech title menu labels")
	var reopened = session.LanguageScript.new()
	reopened.path = session.language.path
	reopened.load_preferences()
	_check(reopened.locale=="cs" and reopened.label("Snow")=="Sníh", "Language preference survives recreation")
	_check(not reopened.set_locale("xx") and reopened.locale=="cs" and reopened.label("unknown_key")=="unknown_key", "Unsupported language rejected and unknown strings fall back")
	session.start_new()
	_check(session_world.hud.text.contains("Léto") and session_world.hud.text.contains("O: oblečení"), "HUD updates immediately when resuming in Czech")
	await process_frame
	await process_frame
	print("Localized HUD: ",session_world.hud.text)
	_check(session_world.language==session.language and session_world.hud.text.contains("Léto") and session_world.hud.text.contains("O: oblečení"), "Live HUD reflects Czech localization after rendered frames")
	session_world.refresh_hud()
	session_world.hud.text = "HUD schedule sentinel"
	session_world._update_hud(0.04)
	_check(session_world.hud.text=="HUD schedule sentinel", "HUD text composition deferred before interval")
	session_world._update_hud(0.07)
	_check(session_world.hud.text.contains("Léto") and is_zero_approx(session_world.hud_text_elapsed), "HUD interval updates localized text")
	session_world.hud.text = "HUD explicit sentinel"
	session_world.refresh_hud()
	_check(session_world.hud.text.contains("Léto") and is_zero_approx(session_world.hud_text_elapsed), "Explicit HUD refresh bypasses interval")
	session.pause_game()
	session.show_settings("pause")
	session.change_language("en")
	session._leave_settings()
	_check(paused and session.menu_state=="pause" and session.heading.text=="Paused" and session.language.locale=="en", "Settings returns to pause and restores English")
	DirAccess.remove_absolute(session.language.path)
	session.resume_game()
	var device = session.device_settings
	device.path = "user://ryu_device_smoke_%d.cfg" % Time.get_ticks_usec()
	session.pause_game()
	session.show_settings("pause")
	session.show_device_settings()
	_check(session.menu_state=="device_settings" and session.heading.text=="Graphics and controls", "Graphics settings accessible from pause")
	var snow_before: float = session_world.weather.snow_cover
	var graphics_day_before: int = session_world.world_clock.day
	session.change_device_options(0,0,0)
	var horizon_batch := session_world.landscape.get_node("HorizonPines") as MultiMeshInstance3D
	_check(horizon_batch.multimesh.visible_instance_count==40, "Low quality limits horizon forest density")
	var fern_budget_batch := session_world.landscape.get_node("WoodlandFerns") as MultiMeshInstance3D
	var mushroom_budget_batch := session_world.landscape.get_node("WoodlandMushrooms") as MultiMeshInstance3D
	_check(fern_budget_batch.multimesh.visible_instance_count==48 and mushroom_budget_batch.multimesh.visible_instance_count==48, "Low quality limits woodland floor density")
	var canopy_budget_batch := session_world.landscape.get_node("CanopyLeafSprays") as MultiMeshInstance3D
	_check(canopy_budget_batch.multimesh.visible_instance_count==0 and canopy_budget_batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Low quality disables fine canopy geometry and shadows")
	var low_foliage := true
	for material in session_world.landscape.foliage_materials:
		low_foliage = low_foliage and int(material.get_shader_parameter("foliage_quality"))==0
	_check(low_foliage, "Low quality disables fine shader noise on all foliage materials")
	_check(int(session_world.landscape._mesh("bark").material.get_shader_parameter("bark_quality"))==0, "Bark detail follows graphics quality 0")
	var sun: DirectionalLight3D = session_world.get_node("Sun")
	var grass: MultiMeshInstance3D = session_world.landscape.get_node("VergeGrass")
	_check(not sun.shadow_enabled and grass.multimesh.visible_instance_count==120 and session_world.weather.rain.amount==100 and session_world.weather.snow.amount==60, "Low quality reduces actual graphics budgets")
	_check(is_equal_approx(grass.visibility_range_end,135.0) and is_equal_approx(fern_budget_batch.visibility_range_end,145.0) and is_equal_approx(canopy_budget_batch.visibility_range_end,165.0), "Low quality culls distant local detail batches")
	_check(is_equal_approx(grass.visibility_range_end_margin,12.0) and grass.visibility_range_fade_mode==GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED, "Local detail culling uses renderer-compatible hysteresis")
	var main_trunk_batch := session_world.landscape.get_node("bark_near") as MultiMeshInstance3D
	_check(is_zero_approx(main_trunk_batch.visibility_range_end) and is_zero_approx(horizon_batch.visibility_range_end) and main_trunk_batch.multimesh.instance_count==48, "Main tree silhouettes retain authored bounds and count")
	_check(session_world.world_clock.active_lamp_budget==3 and Engine.max_fps==30 and is_equal_approx(session_world.player.look_sensitivity,0.65), "Low preset and input choices applied")
	_check(session_world.weather.snow_cover==snow_before and session_world.world_clock.day==graphics_day_before, "Graphics settings do not change simulation state")
	var restored = session.DeviceSettingsScript.new()
	restored.path = device.path
	restored.load_preferences()
	_check(restored.quality==0 and restored.fps_option==0 and restored.sensitivity==0, "Device settings persist across recreation")
	_check(not restored.set_options(3,0,0) and restored.quality==0, "Invalid device settings rejected")
	session.change_device_options(1,1,2)
	_check(sun.shadow_enabled and is_equal_approx(sun.directional_shadow_max_distance,55.0) and grass.multimesh.visible_instance_count==280 and horizon_batch.multimesh.visible_instance_count==80 and Engine.max_fps==60, "Balanced settings apply intermediate budget")
	var balanced_foliage := true
	for material in session_world.landscape.foliage_materials:
		balanced_foliage = balanced_foliage and int(material.get_shader_parameter("foliage_quality"))==1
	_check(balanced_foliage, "Balanced quality applies intermediate foliage shader detail")
	_check(int(session_world.landscape._mesh("bark").material.get_shader_parameter("bark_quality"))==1, "Bark detail follows graphics quality 1")
	_check(is_equal_approx(grass.visibility_range_end,175.0) and is_equal_approx(fern_budget_batch.visibility_range_end,185.0) and is_equal_approx(canopy_budget_batch.visibility_range_end,205.0), "Balanced quality increases local detail distance")
	session.change_device_options(2,2,1)
	var high_foliage := true
	for material in session_world.landscape.foliage_materials:
		high_foliage = high_foliage and int(material.get_shader_parameter("foliage_quality"))==2
	_check(high_foliage, "High quality restores foliage shader detail")
	_check(int(session_world.landscape._mesh("bark").material.get_shader_parameter("bark_quality"))==2, "Bark detail follows graphics quality 2")
	var unrestricted_detail := true
	for detail_name in ["VergeGrass","WoodlandRoots","WoodlandDeadwood","WoodlandFerns","WoodlandStumps","WoodlandMushrooms","CanopyTwigs","CanopyLeafSprays"]:
		var detail_batch := session_world.landscape.get_node(detail_name) as MultiMeshInstance3D
		unrestricted_detail = unrestricted_detail and is_zero_approx(detail_batch.visibility_range_end) and is_zero_approx(detail_batch.visibility_range_end_margin)
	_check(unrestricted_detail, "High quality removes all new local detail range limits")
	_check(fern_budget_batch.multimesh.visible_instance_count==144 and mushroom_budget_batch.multimesh.visible_instance_count==144, "High quality restores woodland floor density")
	_check(canopy_budget_batch.multimesh.visible_instance_count==288 and canopy_budget_batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "High quality restores fine canopy geometry and shadows")
	session_world.landscape.set_canopy_light(0.65)
	var canopy_mat := canopy_budget_batch.multimesh.mesh.surface_get_material(0) as ShaderMaterial
	_check(is_equal_approx(float(canopy_mat.get_shader_parameter("canopy_daylight")),0.65), "Canopy material receives daylight level")
	session_world.landscape.set_canopy_light(0.0)
	_check(is_zero_approx(float(canopy_mat.get_shader_parameter("canopy_daylight"))), "Canopy backlighting switches off at night")
	_check(sun.shadow_enabled and grass.multimesh.visible_instance_count==480 and horizon_batch.multimesh.visible_instance_count==120 and session_world.weather.rain.amount==320 and session_world.weather.snow.amount==180 and Engine.max_fps==0 and is_equal_approx(session_world.player.look_sensitivity,1.0), "Default settings restore original budgets")
	session.language.set_locale("cs",false)
	session.show_device_settings()
	_check(session.heading.text=="Grafika a ovládání" and session.buttons.get_child(0).text=="Kvalita grafiky: Vysoká", "Graphics settings localized in Czech")
	DirAccess.remove_absolute(device.path)
	session.resume_game()
	session_world.build_touch_overlay()
	var mobile = session_world.touch_controls
	session_world.refresh_hud()
	_check(session_world.hud.get_theme_stylebox("normal")==session_world.hud_background and not session_world.speed_panel.visible, "Walking HUD uses readable backdrop and hides speed panel")
	var layout_valid := true
	for screen_size in [Vector2(640,360),Vector2(960,540),Vector2(1280,720),Vector2(1600,720),Vector2(720,1280)]:
		for driving_mode in [false,true]:
			var layout: Dictionary = mobile.button_rects(screen_size,driving_mode)
			var regions: Array = layout.values()
			for i in range(regions.size()):
				if not Rect2(Vector2.ZERO,screen_size).encloses(regions[i]):
					layout_valid = false
				for j in range(i+1,regions.size()):
					if regions[i].intersects(regions[j]):
						layout_valid = false
	_check(layout_valid, "Touch layouts stay within five viewport sizes without overlapping buttons")
	var touch_view: Vector2 = mobile.get_viewport_rect().size
	var foot_buttons: Dictionary = mobile.button_rects(touch_view,false)
	_check(foot_buttons.has("talk") and foot_buttons.has("outfit") and not foot_buttons.has("lights"), "Walking layout shows contextual actions")
	var touch_player = session_world.player
	var touch_car = session_world.car
	mobile.refresh_visuals(true)
	_check(not mobile.refresh_visuals(), "Idle mobile overlay skips redundant redraw")
	var previous_flashlight: bool = touch_player.flashlight_on
	touch_player.toggle_flashlight()
	_check(mobile.refresh_visuals() and not mobile.refresh_visuals(), "External flashlight state invalidates overlay only once")
	if touch_player.flashlight_on!=previous_flashlight:
		touch_player.toggle_flashlight()
	mobile.refresh_visuals(true)
	var previous_language: String = session_world.language.locale
	session_world.language.set_locale("cs" if previous_language=="en" else "en",false)
	_check(mobile.refresh_visuals() and not mobile.refresh_visuals(), "Locale change invalidates mobile overlay")
	session_world.language.set_locale(previous_language,false)
	mobile.refresh_visuals(true)
	var prompt_country = session_world.country
	var mobile_car_point: Vector3 = session_world.car.to_global(Vector3(-1.65,0.05,0))
	_check(mobile.interaction_key(Vector3(1000,0,1000),true)=="Interact" and mobile.interaction_key(mobile_car_point,true)=="Enter car" and mobile.interaction_key(mobile_car_point,false)=="Exit car", "Mobile interaction uses distance-aware vehicle fallback and exit")
	var old_prompt_speed: float = session_world.car.speed
	session_world.car.speed = 2.0
	_check(mobile.interaction_key(mobile_car_point,true)=="Car moving" and mobile.interaction_key(mobile_car_point,false)=="Stop car", "Mobile prompt reflects moving vehicle restrictions")
	session_world.car.speed = old_prompt_speed
	_check(mobile.interaction_key(prompt_country.RANGER_NOTE_POSITION,true)=="Read log", "Ranger note uses contextual mobile read label")
	var prompt_old_north: bool = prompt_country.north_station_found
	var prompt_old_ashfall: bool = prompt_country.ashfall_archive_found
	var prompt_old_ember: bool = prompt_country.emberwatch_transmission_found
	var prompt_old_meridian: bool = prompt_country.meridian_activated
	prompt_country.north_station_found = true
	# The interaction accepts a standing player beside the console, not
	# the elevated equipment mesh center. Match the gameplay fixture below.
	var grey_prompt_point := Vector3(-102.15,2.85,230)
	_check(prompt_country.can_inspect_greywater(grey_prompt_point,true) and mobile.interaction_key(grey_prompt_point,true)=="Inspect", "Greywater console uses contextual mobile inspect label")
	_check(mobile.interaction_key(prompt_country.GREYWATER_CONSOLE,true)=="Interact", "Greywater prompt rejects equipment height rather than bypassing eligibility")
	prompt_country.ashfall_archive_found = true
	var prompt_gate: Vector3 = Vector3(prompt_country.CINDER_GATE_CENTER.x,prompt_country.CINDER_LEVEL,-59.5)
	_check(mobile.interaction_key(prompt_gate,true)=="Open", "Cinder gate uses contextual mobile open label")
	prompt_country.emberwatch_transmission_found = true
	prompt_country.meridian_activated = false
	var meridian_prompt_point := Vector3(-105.75,13.05,-225)
	_check(prompt_country.can_activate_meridian(meridian_prompt_point,true) and mobile.interaction_key(meridian_prompt_point,true)=="Activate", "Meridian terminal uses contextual mobile activation label")
	_check(mobile.interaction_key(prompt_country.MERIDIAN_TERMINAL,true)=="Interact", "Meridian prompt rejects elevated terminal center")
	prompt_country.meridian_activated = true
	_check(mobile.interaction_key(meridian_prompt_point,true)=="Read log", "Completed Meridian terminal uses contextual mobile read label")
	prompt_country.north_station_found = prompt_old_north
	prompt_country.ashfall_archive_found = prompt_old_ashfall
	prompt_country.emberwatch_transmission_found = prompt_old_ember
	prompt_country.meridian_activated = prompt_old_meridian
	session_world.language.set_locale("cs",false)
	_check(session_world.language.label("Open")=="Otevřít" and session_world.language.label("Activate")=="Aktivovat", "Mobile open and activate labels are localized")
	session_world.language.set_locale("en",false)
	var move_start := Vector2(touch_view.x*0.2,touch_view.y*0.6)
	var move_end := move_start+Vector2(0,-85.0*mobile.layout_scale(touch_view))
	_screen_touch(mobile,10,move_start,true)
	_screen_drag(mobile,10,move_end,move_end-move_start)
	_check(touch_player.touch_move.y< -0.95 and session_world.move_finger==10, "Touch drag produces full movement axis")
	_check(mobile.visual_state.has(mobile.move_axis) and not mobile.refresh_visuals(), "Touch drag immediately updates cached joystick presentation")
	_screen_touch(mobile,11,foot_buttons.run.get_center(),true)
	_check(touch_player.touch_sprint and touch_player.touch_move.y< -0.95 and session_world.move_finger==10, "Independent sprint finger preserves movement")
	_screen_touch(mobile,10,move_end,false)
	_check(touch_player.touch_move==Vector2.ZERO and touch_player.touch_sprint, "Releasing movement does not release sprint")
	_screen_touch(mobile,11,foot_buttons.run.get_center(),false)
	_check(not touch_player.touch_sprint, "Sprint release clears held state")
	var look_start := Vector2(touch_view.x*0.75,touch_view.y*0.35)
	var touch_yaw: float = touch_player.rotation.y
	_screen_touch(mobile,12,look_start,true)
	_screen_drag(mobile,12,look_start+Vector2(24,0),Vector2(24,0))
	_screen_touch(mobile,12,look_start,false)
	_check(absf(angle_difference(touch_player.rotation.y,touch_yaw))>0.03 and session_world.look_finger==-1, "Independent look finger rotates player and releases")
	_screen_touch(mobile,13,foot_buttons.jump.get_center(),true)
	_check(touch_player.jump_requested, "Touch jump queues a jump")
	touch_player.set_driving(true)
	touch_car.set_occupied(true)
	mobile._check_mode()
	var drive_buttons: Dictionary = mobile.button_rects(touch_view,true)
	var vehicle_yaw_before_look: float = touch_car.rotation.y
	_screen_touch(mobile,18,look_start,true)
	_screen_drag(mobile,18,look_start+Vector2(32,0),Vector2(32,0))
	_screen_touch(mobile,18,look_start,false)
	_check(touch_car.camera_look_target.x< -0.03 and is_equal_approx(touch_car.rotation.y,vehicle_yaw_before_look) and session_world.look_finger==-1, "Mobile driving look controls camera independently")
	touch_car.reset_camera_look()
	var old_hud_speed: float = touch_car.speed
	touch_car.speed = 10.0
	touch_car.set_headlights(true)
	touch_car.set_indicator(-1)
	session_world.refresh_hud()
	_check(session_world.speed_panel.visible and session_world.speed_value.text=="36 km/h" and is_equal_approx(session_world.speed_meter.value,36.0), "Driving HUD displays real speed and proportional meter")
	_check(mobile.action_highlighted("lights") and mobile.action_highlighted("left") and not mobile.action_highlighted("right"), "Touch toggles highlight persistent vehicle state")
	_check(not Rect2(session_world.speed_panel.position,session_world.speed_panel.size).intersects(drive_buttons["menu"]), "Driving speed card stays below mobile menu")
	touch_car.speed = old_hud_speed
	touch_car.set_headlights(false)
	touch_car.set_indicator(0)
	_check(not touch_player.jump_requested and drive_buttons.has("lights") and drive_buttons.has("hazard") and not drive_buttons.has("talk"), "Entering vehicle resets held inputs and switches action set")
	_screen_touch(mobile,14,move_start,true)
	_screen_drag(mobile,14,move_end,move_end-move_start)
	_screen_touch(mobile,15,drive_buttons.jump.get_center(),true)
	_screen_touch(mobile,16,drive_buttons.run.get_center(),true)
	_check(touch_car.drive_axis.y< -0.95 and touch_car.brake and touch_car.handbrake, "Three independent touches steer and hold both brakes")
	_screen_touch(mobile,15,drive_buttons.jump.get_center(),false,true)
	_check(not touch_car.brake and touch_car.handbrake and touch_car.drive_axis.y< -0.95, "Canceled brake touch releases only its own action")
	_screen_touch(mobile,17,drive_buttons.menu.get_center(),true)
	_check(paused and session.menu_state=="pause" and touch_car.drive_axis==Vector2.ZERO and not touch_car.handbrake and mobile.action_fingers.is_empty() and session_world.move_finger==-1, "Touch menu pauses and clears all held input")
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	session.resume_game()
	_check(not session_world.speed_panel.visible, "Leaving car hides the dedicated speed display")
	_screen_touch(mobile,31,move_start,true)
	_screen_drag(mobile,31,move_end,move_end-move_start)
	session_world.interaction_requested = true
	session_world.greeting_requested = true
	session._set_mobile_suspended(true)
	_check(paused and session.mobile_suspended and session.menu_state=="pause" and touch_player.touch_move==Vector2.ZERO and session_world.move_finger==-1, "Mobile suspension pauses gameplay and releases movement")
	_check(not session_world.interaction_requested and not session_world.greeting_requested and mobile.action_fingers.is_empty(), "Mobile interruption clears queued contextual actions")
	session.resume_game()
	_check(paused and session.menu_state=="pause", "Backgrounded session cannot resume gameplay")
	session._set_mobile_suspended(false)
	_check(paused and not session.mobile_suspended and session.menu_state=="pause", "Foreground return requires explicit gameplay resume")
	session.resume_game()
	_check(not paused and session.menu_state=="playing" and touch_player.touch_move==Vector2.ZERO, "Explicit mobile resume starts with neutral input")
	session.pause_game()
	session.show_map("pause")
	session.overview_map.pointer_touch = 32
	session._set_mobile_suspended(true)
	_check(session.menu_state=="map" and session.overview_map.pointer_touch==-1, "Mobile suspension cancels active map gesture without leaving menu")
	session._set_mobile_suspended(false)
	session.resume_game()
	var mobile_preferences = session.DeviceSettingsScript.new()
	mobile_preferences.path = "user://ryu_mobile_defaults_%d.cfg" % Time.get_ticks_usec()
	mobile_preferences.load_preferences(true)
	_check(mobile_preferences.quality==0 and mobile_preferences.fps_option==0 and mobile_preferences.sensitivity==1, "Fresh mobile device defaults use low graphics and 30 FPS")
	_check(mobile_preferences.set_options(1,1,2), "Mobile graphics preference can be overridden")
	mobile_preferences.load_preferences(true)
	_check(mobile_preferences.quality==1 and mobile_preferences.fps_option==1 and mobile_preferences.sensitivity==2, "Mobile startup preserves explicit preferences")
	DirAccess.remove_absolute(mobile_preferences.path)
	session._go_back()
	_check(paused and session.menu_state=="pause", "System back action opens pause rather than exiting")
	session._go_back()
	_check(not paused and session.menu_state=="playing", "System back action resumes from pause")
	# Actual traversal across the former southern boundary and persistence in the extension.
	var country = session_world.country
	_check(country!=null and country.landmark_names.size()==33 and country.tree_count==24, "Thirty-three country landmarks and batched trees constructed")
	var shoulder_sample := Vector3(12,0,350)
	var shoulder_road := Color("#9b907d")
	var shoulder_grass := Color("#596a43")
	_check(country.terrain_shoulder_tint(shoulder_sample,0.0,2.0,shoulder_road,shoulder_grass).is_equal_approx(shoulder_road), "Terrain shoulder preserves road core tint")
	_check(country.terrain_shoulder_tint(shoulder_sample,8.0,2.0,shoulder_road,shoulder_grass).is_equal_approx(shoulder_grass), "Terrain shoulder preserves distant meadow tint")
	var shoulder_mid: Color = country.terrain_shoulder_tint(shoulder_sample,3.2,2.0,shoulder_road,shoulder_grass)
	_check(not shoulder_mid.is_equal_approx(shoulder_road) and not shoulder_mid.is_equal_approx(shoulder_grass), "Terrain shoulder blends soil between road and meadow")
	_check(shoulder_mid.is_equal_approx(country.terrain_shoulder_tint(shoulder_sample,-3.2,2.0,shoulder_road,shoulder_grass)), "Terrain shoulder is symmetric in distance")
	_check(not shoulder_mid.is_equal_approx(country.terrain_shoulder_tint(shoulder_sample+Vector3(0,0,5),3.2,2.0,shoulder_road,shoulder_grass)), "Terrain shoulder variation follows world position")
	_check(session_world.road_network.is_road(Vector2(0,49)) and session_world.road_network.is_road(Vector2(0,100)) and session_world.road_network.is_road(Vector2(0,136)), "Continuous southern road surface")
	_check(session_world.landscape._hill_height(0,100)<0.0 and session_world.landscape._hill_height(80,140)<0.0, "Backdrop stays below new playable terrain")
	var country_space: PhysicsDirectSpaceState3D = session_world.get_world_3d().direct_space_state
	_check(country.crop_count==240, "Farm crops are constructed in a single 240-instance batch")
	_check(country.ranger_wall_count==12 and country.driving_surface_at(Vector2(49,72))=="gravel", "Ranger station has segmented walls and gravel access")
	var door_ray := PhysicsRayQueryParameters3D.create(Vector3(49,1.0,70),Vector3(49,1.0,66),1)
	var wall_ray := PhysicsRayQueryParameters3D.create(Vector3(46,1.0,70),Vector3(46,1.0,66),1)
	_check(country_space.intersect_ray(door_ray).is_empty() and not country_space.intersect_ray(wall_ray).is_empty(), "Ranger entrance is unobstructed while adjacent wall blocks passage")
	country.update_discovery(0.0,Vector3(49,0.05,64),false)
	_check(not country.ranger_discovered, "Driving through site does not discover it")
	country.update_discovery(0.0,Vector3(49,0.05,64),true)
	_check(country.ranger_discovered and country.discovery_remaining==5.0, "Exploring station on foot unlocks discovery")
	country.update_discovery(6.0,Vector3(49,0.05,64),true)
	_check(country.discovery_remaining==0.0, "Discovery notification expires without repeating")
	_check(not country.read_ranger_note(Vector3(46,0.05,59),true) and not country.read_ranger_note(Vector3(46,0.05,62),false), "Ranger log cannot be read through wall or while driving")
	_check(country.read_ranger_note(Vector3(46,0.05,62),true) and country.ranger_note_found and country.note_remaining==12.0, "Nearby player reads first story clue")
	var exploration_snapshot: Dictionary = slot.capture(session_world)
	_check(exploration_snapshot.exploration.ranger_discovered and exploration_snapshot.exploration.ranger_note_found and slot.validate(exploration_snapshot,session_world), "Save captures discovered location and story clue")
	var legacy_exploration: Dictionary = exploration_snapshot.duplicate(true)
	legacy_exploration.erase("exploration")
	_check(slot.validate(legacy_exploration,session_world), "Older saves without exploration progress remain valid")
	var malformed_exploration: Dictionary = exploration_snapshot.duplicate(true)
	malformed_exploration.exploration.ranger_discovered = false
	_check(not slot.validate(malformed_exploration,session_world), "Inconsistent exploration progress is rejected")
	var ridge_ray := PhysicsRayQueryParameters3D.create(Vector3(49,4,83),Vector3(49,-1,83),4)
	var ridge_hit: Dictionary = country_space.intersect_ray(ridge_ray)
	_check(country.relay_tower_legs==4 and not ridge_hit.is_empty() and absf(float(ridge_hit.get("position",Vector3.ZERO).y)-1.608)<0.05, "Relay ridge has walkable elevated collision and a four-legged mast")
	_check(not country.read_relay(Vector3(49,1.66,70),true) and not country.read_relay(Vector3(50,1.66,83),false), "Relay interaction requires nearby pedestrian")
	country.update_discovery(0.0,Vector3(50,1.66,83),true)
	_check(country.relay_discovered and country.discovery_name=="Old Pine Relay" and country.discovery_remaining==5.0, "Exploring ridge discovers relay")
	_check(country.read_relay(Vector3(50,1.66,83),true) and country.relay_note_found and country.relay_remaining==12.0, "Relay investigation reveals second story clue")
	var relay_snapshot: Dictionary = slot.capture(session_world)
	_check(relay_snapshot.exploration.relay_discovered and relay_snapshot.exploration.relay_note_found and slot.validate(relay_snapshot,session_world), "Relay progress is captured in local save")
	relay_snapshot.exploration.relay_discovered = false
	_check(not slot.validate(relay_snapshot,session_world), "Inconsistent relay progress is rejected")
	_check(country.farm_track_count==2, "Two connected gravel track surfaces constructed")
	_check(country.SOUTH_END==400.0 and country.AREA==99200.0 and country.southwood_tree_count==48 and country.southwood_rock_count==36, "Southwood expands playable terrain and adds 48 trees")
	var southwood_ray := PhysicsRayQueryParameters3D.create(Vector3(0,5,170),Vector3(0,-2,170),5)
	var southwood_hit: Dictionary = country_space.intersect_ray(southwood_ray)
	_check(not southwood_hit.is_empty() and absf(float(southwood_hit.get("position",Vector3.ZERO).y))<0.03, "New southern ground has physical collision")
	_check(session_world.road_network.is_road(Vector2(0,150)) and country.contains_position(Vector3(30,0,180)) and session_world.landscape._hill_height(0,190)<0.0, "Road crosses former boundary and backdrop stays below Southwood")
	var southwood_snapshot: Dictionary = slot.capture(session_world)
	southwood_snapshot.player.position = [30.0,0.05,180.0]
	_check(slot.validate(southwood_snapshot,session_world), "New southern coordinates accepted by local save validation")
	_check(country.ridge_forest_tree_count==72 and country.contains_position(Vector3(14,0,245)), "Ridge forest expands southern playable area")
	_check(is_equal_approx(country.ridge_forest_height(28,200),country.southwood_height(28,200)), "Ridge terrain matches old boundary height")
	var forest_ridge_ray := PhysicsRayQueryParameters3D.create(Vector3(14,5,230),Vector3(14,-2,230),4)
	var forest_ridge_hit: Dictionary = country_space.intersect_ray(forest_ridge_ray)
	_check(not forest_ridge_hit.is_empty() and absf(forest_ridge_hit.position.y-country.ridge_forest_height(14,230))<0.03, "Ridge terrain has physical collision")
	_check(country.driving_surface_at(Vector2(14,230))=="gravel" and session_world.landscape._hill_height(0,250)<0.0, "Ridge trail surface and backdrop follow new boundary")
	var ridge_snapshot: Dictionary = slot.capture(session_world)
	ridge_snapshot.player.position = [14.0,0.05,230.0]
	_check(slot.validate(ridge_snapshot,session_world), "Ridge coordinates accepted by save validation")
	_check(is_equal_approx(country.quarry_height(44,260),country.ridge_forest_height(44,260)), "Quarry terrain matches former southern boundary")
	var quarry_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(14,5,290),Vector3(14,-2,290),4)
	var quarry_ground_hit: Dictionary = country_space.intersect_ray(quarry_ground_ray)
	_check(not quarry_ground_hit.is_empty() and absf(quarry_ground_hit.position.y-country.quarry_height(14,290))<0.03, "Quarry floor has physical collision")
	_check(country.quarry_height(-32,290)-country.quarry_height(14,290)>3.0 and country.quarry_rock_count==64, "Quarry has stepped rock banks and rubble")
	_check(country.driving_surface_at(Vector2(14,270))=="gravel" and country.driving_surface_at(Vector2(14,258))=="gravel", "Quarry haul road joins forest trail")
	var quarry_snapshot: Dictionary = slot.capture(session_world)
	quarry_snapshot.player.position = [14.0,0.05,290.0]
	_check(slot.validate(quarry_snapshot,session_world) and country.contains_position(Vector3(14,0,290)), "Quarry coordinates accepted by local save")
	country.update_discovery(0.0,Vector3(14,0.05,290),true)
	_check(country.quarry_discovered and country.discovery_name=="Abandoned Quarry" and slot.capture(session_world).exploration.quarry_discovered, "Quarry discovery registers and persists")
	var hall_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(2,1.3,290),Vector3(2,1.3,300),1)
	var hall_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-5,1.3,299),Vector3(-3,1.3,299),1)
	_check(country.processing_wall_count==8 and country_space.intersect_ray(hall_entry_ray).is_empty() and not country_space.intersect_ray(hall_wall_ray).is_empty(), "Processing hall has open loading bay and solid walls")
	var hall_side_ray := PhysicsRayQueryParameters3D.create(Vector3(9,1.3,300),Vector3(6,1.3,300),1)
	_check(country_space.intersect_ray(hall_side_ray).is_empty(), "Processing hall side door is clear")
	var crusher_ray := PhysicsRayQueryParameters3D.create(Vector3(-1.5,1.0,301),Vector3(-1.5,1.0,305),1)
	_check(not country_space.intersect_ray(crusher_ray).is_empty(), "Abandoned crusher has physical collision")
	_check(country.conveyor_roller_count==16 and country.quarry_container_count==2, "Conveyor rollers and storage containers built")
	_check(absf(country.quarry_height(2,300)-country.PROCESSING_HALL_LEVEL)<0.001 and country.driving_surface_at(Vector2(2,300))=="concrete", "Hall sits on level concrete yard")
	var hall_roof_ray := PhysicsRayQueryParameters3D.create(Vector3(2,6.0,300),Vector3(2,2.0,300),1)
	_check(not country_space.intersect_ray(hall_roof_ray).is_empty(), "Processing hall roof is physically present")
	_check(country.quarry_vehicle_count==2 and country.quarry_pile_count==3 and country.quarry_fence_sections==4, "Quarry yard has machinery, aggregate piles and fencing")
	var parked_excavator_ray := PhysicsRayQueryParameters3D.create(Vector3(-16,1.3,291),Vector3(-16,1.3,286),1)
	var parked_truck_ray := PhysicsRayQueryParameters3D.create(Vector3(25,1.7,269),Vector3(25,1.7,273),1)
	_check(not country_space.intersect_ray(parked_excavator_ray).is_empty() and not country_space.intersect_ray(parked_truck_ray).is_empty(), "Parked equipment has solid collision")
	var crew_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-3,1.3,281),Vector3(-6,1.3,281),1)
	var crew_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-7,1.3,277),Vector3(-7,1.3,279),1)
	_check(country.crew_cabin_wall_count==6 and country_space.intersect_ray(crew_entry_ray).is_empty() and not country_space.intersect_ray(crew_wall_ray).is_empty(), "Crew room has clear entrance and solid walls")
	var pile_ray := PhysicsRayQueryParameters3D.create(Vector3(-13,5,311),Vector3(-13,-1,311),4)
	var pile_hit: Dictionary = country_space.intersect_ray(pile_ray)
	_check(not pile_hit.is_empty() and pile_hit.position.y-country.quarry_height(-13,311)>1.0, "Aggregate pile has physical ground collision")
	var yard_road_ray := PhysicsRayQueryParameters3D.create(Vector3(14,1.0,270),Vector3(14,1.0,312),1)
	_check(country_space.intersect_ray(yard_road_ray).is_empty(), "Haul road remains physically clear")
	var lookout_entrance := PhysicsRayQueryParameters3D.create(Vector3(27,2.7,246),Vector3(29,2.7,246),1)
	var lookout_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(31,2.7,242),Vector3(31,2.7,244),1)
	_check(country.lookout_wall_count==10 and country_space.intersect_ray(lookout_entrance).is_empty() and not country_space.intersect_ray(lookout_wall_ray).is_empty(), "Lookout has open entrance and solid timber walls")
	_check(country.ridge_detail_count==34 and country.driving_surface_at(Vector2(22,245))=="gravel", "Lookout has rock and deadwood details and connected path")
	country.update_discovery(0.0,Vector3(32,1.70,246),false)
	_check(not country.lookout_discovered, "Lookout discovery requires on-foot arrival")
	country.update_discovery(0.0,Vector3(32,1.70,246),true)
	_check(country.lookout_discovered and country.discovery_name=="Southwood Lookout", "Lookout discovery notification registers")
	var ridge_pines := country.get_node("RidgeForestCrowns") as MultiMeshInstance3D
	var ridge_leaves := country.get_node("RidgeBroadleafCrowns") as MultiMeshInstance3D
	_check(ridge_pines.multimesh.instance_count==48 and ridge_leaves.multimesh.instance_count==24, "Ridge mixes conifer and broadleaf crowns")
	var ridge_grass := country.get_node("RidgeGrass") as MultiMeshInstance3D
	var ridge_shrubs := country.get_node("RidgeShrubs") as MultiMeshInstance3D
	var ridge_fungi := country.get_node("RidgeFungi") as MultiMeshInstance3D
	_check(country.ridge_understory_count==384 and ridge_grass.multimesh.instance_count==240, "Ridge adds batched understory")
	var ridge_clear := true
	for batch in [ridge_grass,ridge_shrubs,ridge_fungi]:
		for i in range(batch.multimesh.instance_count):
			var at: Vector3 = batch.multimesh.get_instance_transform(i).origin
			if not country._ridge_detail_allowed(Vector2(at.x,at.z)):
				ridge_clear = false
	_check(ridge_clear, "Ridge vegetation avoids paths and lookout")
	country.set_nature_quality(0)
	_check(ridge_grass.multimesh.visible_instance_count==80 and ridge_shrubs.multimesh.visible_instance_count==32 and ridge_fungi.multimesh.visible_instance_count==16, "Low graphics reduces ridge understory")
	country.set_nature_quality(2)
	_check(ridge_grass.multimesh.visible_instance_count==240 and ridge_fungi.multimesh.visible_instance_count==48, "High graphics restores ridge understory")
	_check(country.ridge_bird_audio.stream is AudioStreamWAV and country.ridge_bird_audio.max_distance==23.0, "Ridge has bounded synthesized spatial bird audio")
	_check(slot.capture(session_world).exploration.lookout_discovered, "Lookout discovery is captured by local save")
	var creek_floor_ray := PhysicsRayQueryParameters3D.create(Vector3(-26,5,220),Vector3(-26,-1,220),4)
	var creek_floor_hit: Dictionary = country_space.intersect_ray(creek_floor_ray)
	_check(not creek_floor_hit.is_empty() and absf(creek_floor_hit.position.y-country.ridge_forest_height(-26,220))<0.03, "Creek has physical shallow bed")
	_check(country.creek_depth_at(Vector3(-26,country.ridge_forest_height(-26,220),220))>0.35 and country.creek_depth_at(Vector3(-20,0,220))==0.0, "Creek depth limited to shallow channel")
	var creek_bridge_ray := PhysicsRayQueryParameters3D.create(Vector3(-26,5,230),Vector3(-26,-1,230),4)
	var creek_bridge_hit: Dictionary = country_space.intersect_ray(creek_bridge_ray)
	_check(not creek_bridge_hit.is_empty() and absf(creek_bridge_hit.position.y-country.creek_level(230)-0.25)<0.03, "Bridge deck has ground collision above creek")
	_check(country.creek_depth_at(Vector3(-26,country.creek_level(230)+0.25,230))==0.0, "Bridge stays dry above creek")
	_check(country.creek_bank_rock_count==64 and country.driving_surface_at(Vector2(-10,230))=="gravel", "Creek banks and connected path constructed")
	_check(country.creek_audio.stream is AudioStreamWAV and country.creek_audio.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD, "Creek uses bounded looping spatial audio")
	_check(country.creek_level(238)-country.creek_level(240)>0.48, "Creek drops through physical cascade")
	_check(country.creek_water_radius(246)>3.0 and country.creek_bed_depth(246)>0.5, "Downstream pool is wider and deeper")
	var pool_ray := PhysicsRayQueryParameters3D.create(Vector3(-26,5,246),Vector3(-26,-1,246),4)
	var pool_hit: Dictionary = country_space.intersect_ray(pool_ray)
	_check(not pool_hit.is_empty() and absf(pool_hit.position.y-country.ridge_forest_height(-26,246))<0.03 and country.creek_depth_at(pool_hit.position)>0.5, "Pool has physical wadeable floor")
	_check(country.cascade_rock_count==24 and country.cascade_moss_count==24 and country.driving_surface_at(Vector2(-33,244))=="gravel", "Mossy stones and connected shore path constructed")
	var shelter_door := PhysicsRayQueryParameters3D.create(Vector3(-24,1,171),Vector3(-24,1,175),1)
	var shelter_baffle := PhysicsRayQueryParameters3D.create(Vector3(-24,1,176),Vector3(-24,1,180),1)
	_check(country.shelter_wall_count==9 and country_space.intersect_ray(shelter_door).is_empty() and not country_space.intersect_ray(shelter_baffle).is_empty(), "Shelter entrance is open and internal baffle is solid")
	touch_player.toggle_flashlight()
	_check(touch_player.flashlight_on and touch_player.flashlight.visible and touch_player.flashlight.get_parent()==touch_player.pivot, "Flashlight illuminates in player look direction")
	touch_player.set_driving(true)
	_check(not touch_player.flashlight.visible, "Flashlight is hidden in vehicle")
	touch_player.set_driving(false)
	_check(touch_player.flashlight.visible, "Flashlight resumes on foot")
	touch_player.toggle_flashlight()
	_check(not touch_player.flashlight_on and not touch_player.flashlight.visible, "Flashlight toggles off without resource chores")
	var post_door := PhysicsRayQueryParameters3D.create(Vector3(30,1,175),Vector3(30,1,179),1)
	var post_wall := PhysicsRayQueryParameters3D.create(Vector3(27.5,1,175),Vector3(27.5,1,179),1)
	_check(country.post_wall_count==6 and country_space.intersect_ray(post_door).is_empty() and not country_space.intersect_ray(post_wall).is_empty(), "Listening post entrance is clear and wall has collision")
	_check(not country.read_post(Vector3(30,0.05,184),true) and not country.read_post(Vector3(30,0.05,181),false), "Receiver requires nearby on-foot interaction inside")
	country.update_discovery(0.0,Vector3(30,0.05,181),true)
	_check(country.post_discovered and country.discovery_name=="Southwood Listening Post", "Southwood post discovery registers")
	_check(country.read_post(Vector3(30,0.05,181),true) and country.post_note_found, "Receiver reveals third story clue")
	var post_snapshot: Dictionary = slot.capture(session_world)
	_check(post_snapshot.exploration.post_discovered and post_snapshot.exploration.post_note_found and slot.validate(post_snapshot,session_world), "Receiver clue is saved")
	post_snapshot.exploration.post_discovered = false
	_check(not slot.validate(post_snapshot,session_world), "Inconsistent receiver progress rejected")
	var soil_material := session_world._material(Color("#655645")) as ShaderMaterial
	var gravel_material := session_world._material(Color("#8c8370")) as ShaderMaterial
	_check(soil_material!=null and gravel_material!=null and int(soil_material.get_shader_parameter("surface_kind"))==7 and int(gravel_material.get_shader_parameter("surface_kind"))==8, "Farm soil and gravel use separate material profiles")
	var meadow_grass := country.get_node("MeadowGrass") as MultiMeshInstance3D
	var meadow_shrubs := country.get_node("MeadowShrubs") as MultiMeshInstance3D
	var meadow_stones := country.get_node("MeadowStones") as MultiMeshInstance3D
	_check(country.nature_detail_count==444 and meadow_grass.multimesh.instance_count==360 and meadow_shrubs.multimesh.instance_count==48 and meadow_stones.multimesh.instance_count==36, "444 decorative meadow instances in three batches")
	country.set_nature_quality(0)
	_check(meadow_grass.multimesh.visible_instance_count==90 and meadow_shrubs.multimesh.visible_instance_count==16 and meadow_stones.multimesh.visible_instance_count==12, "Low meadow detail budgets applied")
	country.set_nature_quality(2)
	_check(meadow_grass.multimesh.visible_instance_count==360 and meadow_shrubs.multimesh.visible_instance_count==48 and meadow_stones.multimesh.visible_instance_count==36, "High meadow detail budgets restored")
	var shed_ray := PhysicsRayQueryParameters3D.create(Vector3(-48,6,68),Vector3(-48,0,68),1)
	var shed_hit: Dictionary = country_space.intersect_ray(shed_ray)
	_check(not shed_hit.is_empty() and float(shed_hit.get("position",Vector3.ZERO).y)>3.2, "Farm equipment shed has solid exterior collision")
	var country_ground := PhysicsRayQueryParameters3D.create(Vector3(0,4,100),Vector3(0,-2,100),1)
	var country_hit: Dictionary = country_space.intersect_ray(country_ground)
	_check(not country_hit.is_empty() and absf(float(country_hit.get("position",Vector3(0,99,0)).y))<0.1, "New district has a solid level ground collider")
	mobile.reset()
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	mobile._check_mode()
	touch_player.global_position = Vector3(0,0.05,47)
	touch_player.rotation.y = PI
	touch_player.velocity = Vector3.ZERO
	await _frames(6)
	touch_player.touch_move = Vector2(0,-1)
	await _frames(90)
	_check(touch_player.global_position.z>51.0 and touch_player.is_on_floor(), "Player walks through former boundary into country district")
	touch_player.touch_move = Vector2.ZERO
	touch_car.global_position = Vector3(0,0.02,47)
	touch_car.rotation.y = PI
	touch_car.speed = 0.0
	touch_player.set_driving(true)
	touch_car.set_occupied(true)
	mobile._check_mode()
	touch_car.drive_axis = Vector2(0,-1)
	await _frames(150)
	_check(touch_car.global_position.z>57.0 and touch_car.speed>3.0, "Vehicle drives through former boundary without obstruction")
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	mobile._check_mode()
	touch_car.speed = 0.0
	touch_car.global_position = Vector3(18,0.02,120)
	touch_car.rotation.y = 0.0
	touch_player.global_position = Vector3(0,0.05,110)
	touch_player.velocity = Vector3.ZERO
	await _frames(15)
	_check(slot.save_world(session_world), "Save accepts an actual position in the extended district")
	touch_player.global_position = Vector3(0,0.05,16)
	touch_car.global_position = Vector3(7.25,0.02,18)
	country.restore_exploration(false,false)
	_check(slot.load_world(session_world) and touch_player.global_position.z>109.9 and touch_car.global_position.z>119.9, "Local save restores both positions in the extension")
	_check(country.ranger_discovered and country.ranger_note_found and country.note_remaining==0.0, "Save restores exploration without replaying notifications")
	_check(country.relay_discovered and country.relay_note_found and country.relay_remaining==0.0, "Save restores relay discovery and clue without replay")
	_check(country.post_discovered and country.post_note_found and country.post_remaining==0.0, "Save restores listening post progress")
	var flat_pose: Vector3 = touch_car.sample_terrain_pose(Vector3(0,0,100),0.0)
	_check(flat_pose.is_equal_approx(Vector3.ZERO), "Four-wheel terrain sampling preserves flat-road baseline")
	var uphill_pose: Vector3 = touch_car.sample_terrain_pose(Vector3(50,0,99),PI)
	_check(uphill_pose.x>0.3 and uphill_pose.y>0.1 and absf(uphill_pose.z)<0.05, "Four-wheel terrain sampling detects uphill pitch")
	# Walk up and down the actual mesh, not just teleport to its summit.
	touch_player.global_position = Vector3(50,0.05,94)
	touch_player.rotation.y = PI
	touch_player.velocity = Vector3.ZERO
	await _frames(8)
	touch_player.touch_move = Vector2(0,-1)
	var climbed := false
	for i in range(240):
		await physics_frame
		if touch_player.global_position.y>0.95 and touch_player.is_on_floor():
			climbed = true
			break
		if touch_player.global_position.z>108.0:
			break
	touch_player.touch_move = Vector2.ZERO
	_check(climbed, "Player climbs the actual meadow slope on foot")
	touch_player.touch_move = Vector2(0,-1)
	var descended := false
	for i in range(240):
		await physics_frame
		if touch_player.global_position.z>109.0 and touch_player.global_position.y<0.15 and touch_player.is_on_floor():
			descended = true
			break
	touch_player.touch_move = Vector2.ZERO
	_check(descended, "Player walks down the meadow slope to level ground")
	# Ground height and save roundtrip at the pedestrian terrain benchmark.
	touch_player.global_position = Vector3(50,1.4,102)
	touch_player.velocity = Vector3.ZERO
	await _frames(45)
	_check(touch_player.is_on_floor() and touch_player.global_position.y>1.1 and touch_player.global_position.y<1.4, "Player stands on raised meadow collider")
	var elevated_save: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(0,0.05,110)
	_check(elevated_save and slot.load_world(session_world) and touch_player.global_position.y>1.2 and absf(touch_player.global_position.x-50.0)<0.1, "Local save restores elevated player ground height")
	_check(country.driving_surface_at(Vector2(0,100))=="asphalt" and country.driving_surface_at(Vector2(21,80))=="asphalt" and country.driving_surface_at(Vector2(-32,77.4))=="gravel" and country.driving_surface_at(Vector2(-32,100))=="soil" and country.driving_surface_at(Vector2(40,100))=="grass" and country.driving_surface_at(Vector2(34,120))=="concrete", "Rural surface classification matches authored ground")
	# Measure actual braking on a clear flat meadow lane and main road.
	session_world.weather.automatic = false
	session_world.weather.set_weather("Clear",true)
	session_world.weather.wetness = 0.0
	session_world.weather.snow_cover = 0.0
	var surface_stops: Array[float] = []
	var clean_surface_stops := true
	touch_player.global_position = Vector3(40,0.05,94)
	touch_player.set_driving(true)
	touch_car.set_occupied(true)
	mobile._check_mode()
	for x in [0.0,40.0]:
		touch_car.global_position = Vector3(x,0.02,120)
		touch_car.rotation.y = 0.0
		touch_car.speed = 0.0
		await _frames(5)
		touch_car.speed = 10.0
		touch_car.brake = true
		var surface_brake_origin: Vector3 = touch_car.global_position
		var impacts: int = touch_car.impact_count
		await _frames(150)
		surface_stops.append(touch_car.global_position.distance_to(surface_brake_origin))
		clean_surface_stops = clean_surface_stops and touch_car.impact_count==impacts and absf(touch_car.speed)<0.05
	_check(clean_surface_stops and surface_stops[0]>2.5 and surface_stops[0]<4.0 and surface_stops[1]>surface_stops[0]*1.35 and surface_stops[1]<7.0, "Dry grass lengthens actual braking distance compared with asphalt")
	print("Dry surface stopping distances: ",surface_stops)
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	mobile._check_mode()
	var pond_water_mesh := country.get_node("PondWater") as MeshInstance3D
	var pond_bank_mesh := country.get_node("PondBank") as MeshInstance3D
	_check(country.pond_bank_segments==48 and pond_water_mesh.mesh!=null and pond_bank_mesh.mesh!=null and country.pond_contains(Vector2(51,126)) and not country.pond_contains(Vector2(40,126)), "Irregular pond mesh and footprint constructed")
	var reeds_batch := country.get_node("PondReeds") as MultiMeshInstance3D
	var shore_stones_batch := country.get_node("PondStones") as MultiMeshInstance3D
	_check(country.pond_detail_count==108 and reeds_batch.multimesh.instance_count==72 and shore_stones_batch.multimesh.instance_count==36, "Pond shoreline has 108 decorative instances")
	country.set_nature_quality(0)
	_check(reeds_batch.multimesh.visible_instance_count==24 and shore_stones_batch.multimesh.visible_instance_count==12, "Low quality limits shoreline details")
	country.set_nature_quality(2)
	_check(reeds_batch.multimesh.visible_instance_count==72 and shore_stones_batch.multimesh.visible_instance_count==36, "High quality restores shoreline details")
	# Actual vehicle ascent and descent at the dedicated terrain benchmark.
	touch_player.global_position = Vector3(40,0.05,94)
	touch_car.global_position = Vector3(50,0.02,92)
	touch_car.rotation.y = PI
	touch_car.speed = 0.0
	touch_player.set_driving(true)
	touch_car.set_occupied(true)
	mobile._check_mode()
	touch_car.drive_axis = Vector2(0,-0.6)
	var car_climbed := false
	for i in range(240):
		await physics_frame
		if touch_car.global_position.y>0.65 and touch_car.terrain_visual.rotation.x>0.04:
			car_climbed = true
			break
		if touch_car.global_position.z>108.0:
			break
	_check(car_climbed, "Vehicle climbs meadow with sampled height and pitch")
	var car_descended := false
	for i in range(240):
		await physics_frame
		if touch_car.global_position.z>111.0 and absf(touch_car.global_position.y-0.02)<0.06 and absf(touch_car.terrain_visual.rotation.x)<0.04:
			car_descended = true
			break
		if touch_car.global_position.z>118.0:
			break
	_check(car_descended, "Vehicle descends and returns to level ground")
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	mobile._check_mode()
	touch_car.speed = 0.0
	touch_car.global_position = Vector3(50,0.02,102)
	await _frames(8)
	var parked_height: float = touch_car.global_position.y
	var slope_saved: bool = slot.save_world(session_world)
	touch_car.global_position = Vector3(18,0.02,120)
	_check(parked_height>0.8 and slope_saved and slot.load_world(session_world) and absf(touch_car.global_position.y-parked_height)<0.06, "Local save restores parked vehicle terrain height")
	# Step into the actual shallow basin, then save and restore its ground height.
	touch_car.global_position = Vector3(18,0.02,120)
	touch_car.speed = 0.0
	touch_player.global_position = Vector3(51,0.25,126)
	touch_player.velocity = Vector3.ZERO
	await _frames(65)
	_check(touch_player.is_on_floor() and absf(touch_player.global_position.y+0.65)<0.10 and touch_player.water_depth>0.60, "Player stands on actual pond bottom and detects water depth")
	_check(country.pond_ripple_count>0, "Entering shallow water triggers surface ripple")
	_check(country.splash_count==country.pond_ripple_count and country.splash_drops.multimesh.instance_count==24 and country.splash_audio.stream is AudioStreamWAV, "Wading entry triggers bounded splash pool and generated audio")
	country.set_nature_quality(0)
	_check(country.drops_per_step==4, "Low graphics limits splash droplets")
	country.set_nature_quality(2)
	_check(country.drops_per_step==12, "High graphics restores splash droplets")
	var before_water_steps: int = country.pond_ripple_count
	touch_player.rotation.y = 0.0
	touch_player.touch_move = Vector2(0,-1)
	await _frames(55)
	touch_player.touch_move = Vector2.ZERO
	_check(country.pond_ripple_count>before_water_steps, "Actual wading movement generates additional ripples")
	_check(country.splash_count==country.pond_ripple_count, "Each wading ripple triggers one splash event")
	var pond_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(40,0.05,126)
	_check(pond_saved and slot.load_world(session_world) and touch_player.global_position.y<-0.50, "Local save restores shallow pond bottom position")
	var blocked_pond_car: Dictionary = slot.capture(session_world)
	blocked_pond_car.car.position = [51.0,0.02,126.0]
	_check(not slot._safe_positions(blocked_pond_car,session_world), "Vehicle saves inside the pond patch are rejected")
	var beyond_country: Dictionary = slot.capture(session_world)
	beyond_country.player.position = [0.0,0.05,410.0]
	_check(not slot.validate(beyond_country,session_world), "Out-of-bounds country position rejected")
	touch_player.global_position = Vector3(-11,0.12,174)
	touch_player.rotation.y = PI
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var cellar_entered := false
	for i in range(360):
		await physics_frame
		if touch_player.global_position.z>185.0 and touch_player.global_position.y< -2.8 and touch_player.is_on_floor():
			cellar_entered = true
			break
	touch_player.touch_move = Vector2.ZERO
	await _frames(12)
	_check(cellar_entered, "Player walks down physical ramp into underground cellar")
	var cellar_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(-11,0.1,174)
	_check(cellar_saved and slot.load_world(session_world) and touch_player.global_position.y< -2.8, "Save restores underground floor instead of surface")
	var invalid_depth: Dictionary = slot.capture(session_world)
	invalid_depth.player.position = [0.0,-3.0,170.0]
	_check(not slot.validate(invalid_depth,session_world), "Underground save depth is restricted to cellar")
	var cellar_car: Dictionary = slot.capture(session_world)
	cellar_car.car.position = [-11.0,0.02,180.0]
	_check(not slot._safe_positions(cellar_car,session_world), "Cellar excludes saved vehicles")
	touch_player.rotation.y = 0.0
	touch_player.touch_move = Vector2(0,-1)
	var cellar_exited := false
	for i in range(360):
		await physics_frame
		if touch_player.global_position.z<175.5 and touch_player.global_position.y> -0.15 and touch_player.is_on_floor():
			cellar_exited = true
			break
	touch_player.touch_move = Vector2.ZERO
	print("Cellar ascent diagnostic: position=",touch_player.global_position," velocity=",touch_player.velocity," floor=",touch_player.is_on_floor()," terrain_lip=",country.southwood_height(-11.0,176.0))
	_check(cellar_exited, "Player walks back up ramp to surface")
	var radio_door_ray := PhysicsRayQueryParameters3D.create(Vector3(-11,-1.7,188),Vector3(-11,-1.7,190),1)
	_check(not country.cellar_door_open and not country_space.intersect_ray(radio_door_ray).is_empty(), "Closed security door physically blocks radio room")
	_check(not country.open_cellar_door(Vector3(-11,0,188),true) and not country.open_cellar_door(Vector3(-11,-2.95,188),false) and not country.open_cellar_door(Vector3(-11,-2.95,185),true), "Door interaction requires nearby underground pedestrian")
	_check(country.open_cellar_door(Vector3(-11,-2.95,188),true) and country.cellar_door_open, "Security door opens from access corridor")
	_check(country.cellar_door_progress<1.0 and country.cellar_door_audio.stream is AudioStreamWAV, "Opening begins with synthesized spatial audio and unfinished movement")
	await _frames(30)
	_check(country.cellar_door_progress>0.0 and country.cellar_door_progress<1.0 and country.cellar_door.position.x>country.CELLAR_DOOR_CENTER.x, "Security door slides progressively")
	await _frames(55)
	_check(country.cellar_door_progress==1.0 and country_space.intersect_ray(radio_door_ray).is_empty(), "Opened door clears physical passage")
	_check(country.cellar_emergency_lights.size()==2 and not country.cellar_emergency_lights[0].shadow_enabled and country.cellar_emergency_lights[0].light_energy>0.0, "Cellar has two bounded shadow-free emergency lights")
	var door_snapshot: Dictionary = slot.capture(session_world)
	_check(door_snapshot.exploration.cellar_door_open and slot.validate(door_snapshot,session_world), "Save stores opened security door")
	var invalid_door: Dictionary = door_snapshot.duplicate(true)
	invalid_door.exploration.cellar_door_open = 1
	_check(not slot.validate(invalid_door,session_world), "Malformed door save flag rejected")
	var transmitter_near := Vector3(-9,-2.95,190.8)
	_check(not country.read_cellar(Vector3(-9,0.05,190.8),true) and not country.read_cellar(transmitter_near,false), "Transmitter cannot be inspected from surface or vehicle")
	_check(not country.read_cellar(Vector3(-11,-2.95,185),true), "Transmitter requires close proximity")
	_check(country.read_cellar(transmitter_near,true) and country.cellar_note_found and country.cellar_remaining>0.0, "Underground transmitter reveals fourth clue")
	var transmitter_snapshot: Dictionary = slot.capture(session_world)
	_check(transmitter_snapshot.exploration.cellar_note_found and slot.validate(transmitter_snapshot,session_world), "Save captures transmitter clue")
	var invalid_transmitter: Dictionary = transmitter_snapshot.duplicate(true)
	invalid_transmitter.exploration.cellar_note_found = "yes"
	_check(not slot.validate(invalid_transmitter,session_world), "Malformed transmitter save flag rejected")
	var transmitter_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(transmitter_saved and slot.load_world(session_world) and country.cellar_note_found and country.cellar_remaining==0.0, "Transmitter clue restores without repeating notification")
	_check(country.cellar_door_open and country.cellar_door_progress==1.0 and is_equal_approx(country.cellar_door.position.x,country.CELLAR_DOOR_CENTER.x+2.0), "Opened door restores from save")
	var archive_ray := PhysicsRayQueryParameters3D.create(Vector3(-8,-1.7,191),Vector3(2,-1.7,191),1)
	_check(not country.archive_panel_open and not country_space.intersect_ray(archive_ray).is_empty(), "Concealed panel physically blocks corridor")
	_check(not country.open_archive_panel(Vector3(-7,0,191),true) and not country.open_archive_panel(Vector3(-7,-2.95,191),false), "Secret mechanism requires nearby underground pedestrian")
	_check(country.open_archive_panel(Vector3(-7,-2.95,191),true), "Wall mechanism opens concealed panel")
	await _frames(3)
	_check(country_space.intersect_ray(archive_ray).is_empty(), "Hidden corridor is physically unobstructed")
	touch_player.global_position = Vector3(-7,-2.95,191)
	touch_player.rotation.y = -PI/2.0
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var archive_entered := false
	for i in range(360):
		await physics_frame
		if touch_player.global_position.x>2.0 and touch_player.global_position.y< -2.8 and touch_player.is_on_floor():
			archive_entered = true
			break
	touch_player.touch_move = Vector2.ZERO
	await _frames(12)
	_check(archive_entered, "Player walks through hidden corridor into archive")
	var archive_near := Vector3(7.5,-2.95,190.8)
	_check(not country.read_archive(Vector3(7.5,0.05,190.8),true) and not country.read_archive(archive_near,false), "Archive document is inaccessible from surface or vehicle")
	_check(country.read_archive(archive_near,true) and country.archive_note_found, "Archive reveals fifth story clue")
	var archive_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(-11,0.1,174)
	country.restore_exploration(false,false)
	_check(archive_saved and slot.load_world(session_world) and touch_player.global_position.x>2.0 and touch_player.global_position.y< -2.8 and country.archive_note_found and country.archive_remaining==0.0, "Archive position and clue restore from local save")
	var archive_invalid: Dictionary = slot.capture(session_world)
	archive_invalid.exploration.archive_note_found = 1
	_check(not slot.validate(archive_invalid,session_world), "Malformed archive clue flag rejected")
	_check(country.archive_panel_open and slot.capture(session_world).exploration.archive_panel_open, "Secret panel state persists")
	var journal_entries: Array[String] = country.journal_entries()
	_check(journal_entries.has(country.ARCHIVE_TEXT) and journal_entries.has(country.CELLAR_TEXT) and journal_entries.size()<=14, "Journal includes found clues without duplicates")
	country.restore_exploration(false,false)
	_check(country.journal_entries().is_empty() and not country.archive_panel_open, "Fresh exploration hides all undiscovered clues")
	_check(country.open_archive_panel(Vector3(-4.8,-2.95,191),true), "Concealed panel can open from archive side")
	_check(slot.load_world(session_world) and country.journal_entries()==journal_entries, "Journal restores from saved discovery flags")
	touch_player.global_position = Vector3(-21,country.ridge_forest_height(-21,230)+0.10,230)
	touch_player.rotation.y = PI/2.0
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var bridge_crossed := false
	for i in range(360):
		await physics_frame
		if touch_player.global_position.x< -30.5 and touch_player.is_on_floor():
			bridge_crossed = true
			break
	touch_player.touch_move = Vector2.ZERO
	_check(bridge_crossed, "Player physically walks across creek bridge")
	var cave_passage_ray := PhysicsRayQueryParameters3D.create(Vector3(-49,1.85,246),Vector3(-35,1.85,246),1)
	var cave_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-44,1.85,246),Vector3(-44,1.85,250),1)
	_check(country_space.intersect_ray(cave_passage_ray).is_empty() and not country_space.intersect_ray(cave_wall_ray).is_empty(), "Rock shelter has open ends and physical rock walls")
	touch_player.global_position = Vector3(-49,country.ROCK_CAVE_LEVEL+0.10,246)
	touch_player.rotation.y = -PI/2.0
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var cave_crossed := false
	for i in range(420):
		await physics_frame
		if touch_player.global_position.x> -35.5 and touch_player.is_on_floor():
			cave_crossed = true
			break
	touch_player.touch_move = Vector2.ZERO
	_check(cave_crossed, "Player physically walks through rock shelter")
	var cave_near := Vector3(-42,0.85,246)
	_check(not country.read_rock_cave(cave_near,false) and not country.read_rock_cave(Vector3(-42,4,246),true), "Cave clue requires nearby pedestrian on floor")
	_check(country.read_rock_cave(cave_near,true) and country.journal_entries().has(country.ROCK_CAVE_TEXT), "Cave adds sixth story clue to journal")
	touch_player.global_position = cave_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var cave_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(14,0.1,230)
	_check(cave_saved and slot.load_world(session_world) and country.cave_note_found and country.cave_remaining==0.0 and absf(touch_player.global_position.x+42.0)<0.1, "Cave clue and interior position restore")
	var cave_invalid: Dictionary = slot.capture(session_world)
	cave_invalid.exploration.cave_note_found = "yes"
	_check(not slot.validate(cave_invalid,session_world), "Malformed cave clue flag rejected")
	var office_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(8,1.3,281),Vector3(4,1.3,281),1)
	var office_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(3,1.3,277),Vector3(3,1.3,279),1)
	_check(country.quarry_office_wall_count==6 and country_space.intersect_ray(office_entry_ray).is_empty() and not country_space.intersect_ray(office_wall_ray).is_empty(), "Quarry office has open entrance and physical walls")
	var office_near := Vector3(1,0.23,280.2)
	_check(not country.read_quarry_report(office_near,false) and not country.read_quarry_report(Vector3(1,3.4,280.2),true), "Supervisor log requires pedestrian on office floor")
	_check(country.read_quarry_report(office_near,true) and country.journal_entries().has(country.QUARRY_REPORT_TEXT), "Supervisor log adds seventh story clue")
	touch_player.global_position = office_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var office_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(14,0.1,270)
	_check(office_saved and slot.load_world(session_world) and country.quarry_report_found and country.quarry_report_remaining==0.0 and absf(touch_player.global_position.x-1.0)<0.1, "Office position and supervisor log restore silently")
	var invalid_office: Dictionary = slot.capture(session_world)
	invalid_office.exploration.quarry_report_found = 1
	_check(not slot.validate(invalid_office,session_world), "Malformed quarry report flag rejected")
	var pump_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-5,1.4,268),Vector3(-10,1.4,268),1)
	var pump_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-12,1.4,263),Vector3(-12,1.4,265),1)
	_check(country.pump_wall_count==6 and country_space.intersect_ray(pump_entry_ray).is_empty() and not country_space.intersect_ray(pump_wall_ray).is_empty(), "Pumping station has clear doorway and solid walls")
	_check(country.pump_machine_count==2 and country.driving_surface_at(Vector2(0,267))=="gravel", "Pumping equipment and access track constructed")
	_check(absf(country.pump_depth_at(Vector3(-14,0.18,268))-0.32)<0.01 and country.pump_depth_at(Vector3(-10,0.18,268))==0.0, "Pumping station has shallow wet bay and dry aisle")
	var pump_near := Vector3(-9,0.23,266.4)
	_check(not country.read_pump_receiver(pump_near,false) and not country.read_pump_receiver(Vector3(-9,3.7,266.4),true), "Pump receiver requires nearby pedestrian on floor")
	_check(country.read_pump_receiver(pump_near,true) and country.pump_station_seen and country.journal_entries().has(country.PUMP_RECEIVER_TEXT), "Pumping receiver adds eighth story clue")
	touch_player.global_position = pump_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var pump_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(14,0.1,270)
	_check(pump_saved and slot.load_world(session_world) and country.pump_station_seen and country.pump_receiver_found and country.pump_receiver_remaining==0.0, "Station discovery and receiver clue restore silently")
	var tunnel_floor_ray := PhysicsRayQueryParameters3D.create(Vector3(49,4,309),Vector3(49,-3,309),4)
	var tunnel_floor_hit: Dictionary = country_space.intersect_ray(tunnel_floor_ray)
	_check(not tunnel_floor_hit.is_empty() and absf(tunnel_floor_hit.position.y+2.0)<0.03 and country.underground_contains(Vector2(49,309)), "Lower quarry terrain cutout exposes physical underground floor")
	var tunnel_roof_ray := PhysicsRayQueryParameters3D.create(Vector3(49,3,309),Vector3(49,-1,309),1)
	_check(not country_space.intersect_ray(tunnel_roof_ray).is_empty() and country.quarry_tunnel_lights.size()==2, "Lower quarry has solid roof and two bounded lights")
	var tunnel_car: Dictionary = slot.capture(session_world)
	tunnel_car.car.position = [49.0,1.0,296.0]
	_check(not slot._safe_positions(tunnel_car,session_world), "Lower quarry excludes saved vehicles")
	touch_player.global_position = Vector3(49,1.10,292.5)
	touch_player.rotation.y = PI
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var tunnel_entered := false
	for i in range(420):
		await physics_frame
		if touch_player.global_position.z>306.0 and touch_player.global_position.y< -1.8 and touch_player.is_on_floor():
			tunnel_entered = true
			break
	touch_player.touch_move = Vector2.ZERO
	await _frames(12)
	_check(tunnel_entered, "Player physically descends quarry access ramp")
	var tunnel_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(49,1.10,292.5)
	_check(tunnel_saved and slot.load_world(session_world) and touch_player.global_position.y< -1.8 and touch_player.global_position.z>306.0, "Underground quarry position restores")
	touch_player.rotation.y = 0.0
	touch_player.touch_move = Vector2(0,-1)
	var tunnel_exited := false
	for i in range(420):
		await physics_frame
		if touch_player.global_position.z<293.5 and touch_player.global_position.y>0.8 and touch_player.is_on_floor():
			tunnel_exited = true
			break
	touch_player.touch_move = Vector2.ZERO
	_check(tunnel_exited, "Player physically climbs quarry access ramp back to surface")
	var mine_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(52,-0.8,310),Vector3(57,-0.8,310),1)
	var mine_branch_ray := PhysicsRayQueryParameters3D.create(Vector3(66,-0.8,307),Vector3(66,-0.8,301),1)
	_check(country_space.intersect_ray(mine_entry_ray).is_empty() and country_space.intersect_ray(mine_branch_ray).is_empty(), "Mine gallery and branch entrances remain physically open")
	var mine_floor_ray := PhysicsRayQueryParameters3D.create(Vector3(66,4,300),Vector3(66,-3,300),4)
	var mine_floor_hit: Dictionary = country_space.intersect_ray(mine_floor_ray)
	_check(not mine_floor_hit.is_empty() and absf(mine_floor_hit.position.y+2.0)<0.03 and country.underground_contains(Vector2(66,300)), "Mine technical room has continuous underground floor")
	_check(country.mine_rail_tie_count==26 and country.mine_cart_count==1 and country.mine_support_count==4, "Mine rails, parked cart and support details built")
	touch_player.global_position = Vector3(52,-1.95,310)
	touch_player.rotation.y = -PI/2.0
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var mine_entered := false
	for i in range(360):
		await physics_frame
		if touch_player.global_position.x>60.0 and touch_player.global_position.y< -1.8 and touch_player.is_on_floor():
			mine_entered = true
			break
	touch_player.touch_move = Vector2.ZERO
	_check(mine_entered, "Player physically walks from lower access into mine gallery")
	var mine_near := Vector3(66.6,-1.95,296.5)
	_check(not country.read_mine_report(mine_near,false) and not country.read_mine_report(Vector3(66.6,1.05,296.5),true), "Mine report requires nearby underground pedestrian")
	_check(country.read_mine_report(mine_near,true) and country.journal_entries().has(country.MINE_REPORT_TEXT), "Mine inspection log adds ninth story clue")
	touch_player.global_position = mine_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var mine_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(49,1.1,292.5)
	_check(mine_saved and slot.load_world(session_world) and country.mine_report_found and country.mine_report_remaining==0.0 and touch_player.global_position.y< -1.8, "Mine position and ninth clue restore silently")
	var signal_ray := PhysicsRayQueryParameters3D.create(Vector3(66,-0.8,295.8),Vector3(66,-0.8,292.0),1)
	_check(not country.signal_door_open and not country_space.intersect_ray(signal_ray).is_empty(), "Signal chamber door physically blocks passage")
	country.mine_report_found = false
	_check(not country.open_signal_door(Vector3(66,-1.95,295.3),true), "Signal door requires inspection log")
	country.mine_report_found = true
	_check(not country.open_signal_door(Vector3(66,-1.95,295.3),false) and country.open_signal_door(Vector3(66,-1.95,295.3),true), "Signal door opens for nearby pedestrian with clue")
	_check(country.signal_door_progress==0.0 and country.signal_door_audio.stream is AudioStreamWAV, "Signal door starts gradual motion with spatial sound")
	await _frames(30)
	_check(country.signal_door_progress>0.0 and country.signal_door_progress<1.0, "Signal door moves progressively")
	await _frames(55)
	_check(country.signal_door_progress==1.0 and country_space.intersect_ray(signal_ray).is_empty(), "Opened signal door clears physical passage")
	touch_player.global_position = Vector3(66,-1.95,295.5)
	touch_player.rotation.y = 0.0
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	touch_player.touch_move = Vector2(0,-1)
	var signal_entered := false
	for i in range(240):
		await physics_frame
		if touch_player.global_position.z<292.0 and touch_player.is_on_floor():
			signal_entered = true
			break
	touch_player.touch_move = Vector2.ZERO
	_check(signal_entered, "Player physically enters signal chamber")
	_check(country.signal_audio.stream is AudioStreamWAV and country.signal_audio.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and not country.signal_light.shadow_enabled, "Signal chamber has bounded synthesized hum and pulse light")
	var signal_near := Vector3(62,-1.95,286.3)
	_check(not country.read_signal_record(signal_near,false) and country.read_signal_record(signal_near,true) and country.journal_entries().has(country.SIGNAL_RECORD_TEXT), "Signal chamber record adds tenth clue")
	touch_player.global_position = signal_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var signal_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(49,1.1,292.5)
	_check(signal_saved and slot.load_world(session_world) and country.signal_door_open and country.signal_record_found and country.signal_record_remaining==0.0, "Signal door and record restore silently")
	var invalid_signal: Dictionary = slot.capture(session_world)
	invalid_signal.exploration.signal_door_open = false
	_check(not slot.validate(invalid_signal,session_world), "Impossible signal clue without open door rejected")
	var event_near := Vector3(67,-1.95,290.25)
	country.signal_record_found = false
	_check(not country.activate_signal(event_near,true), "Signal event requires chamber record")
	country.signal_record_found = true
	_check(not country.activate_signal(event_near,false) and country.activate_signal(event_near,true) and not country.activate_signal(event_near,true), "Signal event starts once for nearby pedestrian")
	_check(not slot.save_world(session_world), "Save waits for short signal event to complete")
	country.advance_signal_event(3.0)
	_check(country.signal_event_running and country.signal_light.light_energy>0.9 and not country.signal_event_done, "Signal event smoothly increases light at midpoint")
	country.advance_signal_event(3.0)
	_check(country.signal_event_done and not country.signal_event_running and country.journal_entries().has(country.SIGNAL_EVENT_TEXT) and not country.activate_signal(event_near,true), "Completed signal decodes next destination once")
	var event_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(event_saved and slot.load_world(session_world) and country.signal_event_done and not country.signal_event_running and country.signal_event_remaining==0.0 and country.signal_door_progress==1.0, "Signal completion and fully open door restore silently")
	var invalid_event: Dictionary = slot.capture(session_world)
	invalid_event.exploration.signal_record_found = false
	_check(not slot.validate(invalid_event,session_world), "Impossible decoded signal without record rejected")
	_check(is_equal_approx(country.highland_height(14,320),country.quarry_height(14,320)), "Highland terrain joins quarry seam")
	var mountain_x: float = country.highland_road_x(380.0)
	var mountain_ray := PhysicsRayQueryParameters3D.create(Vector3(mountain_x,24,380),Vector3(mountain_x,-1,380),4)
	var mountain_hit: Dictionary = country_space.intersect_ray(mountain_ray)
	_check(not mountain_hit.is_empty() and mountain_hit.position.y>5.0 and absf(mountain_hit.position.y-country.highland_height(mountain_x,380))<0.15, "Highland road has elevated physical ground")
	_check(country.driving_surface_at(Vector2(mountain_x,380))=="gravel" and country.driving_surface_at(Vector2(14,316))=="gravel" and country.highland_rock_count==96, "Winding gravel route connects quarry and rock formations")
	var mountain_pose: Vector3 = session_world.car.sample_terrain_pose(Vector3(mountain_x,8,380),0.0)
	_check(mountain_pose.x>5.0 and absf(mountain_pose.x-mountain_hit.position.y)<0.4, "Vehicle terrain ray supports mountain elevation")
	var mountain_save: Dictionary = slot.capture(session_world)
	mountain_save.player.position = [mountain_x,mountain_hit.position.y+0.05,380.0]
	_check(slot.validate(mountain_save,session_world) and slot._safe_positions(mountain_save,session_world) and slot._player_ground_position(Vector3(mountain_x,8,380),session_world).y>5.0, "Elevated mountain player save is supported")
	_check(absf(country.highland_height(28,389)-country.OBSERVATORY_LEVEL)<0.01 and country.driving_surface_at(Vector2(28,389))=="concrete", "Future observatory foundation is level")
	country.update_discovery(0.0,Vector3(mountain_x,8,380),true)
	_check(country.highland_seen and slot.capture(session_world).exploration.highland_seen, "Highland discovery is saved")
	var obs_entry := PhysicsRayQueryParameters3D.create(Vector3(28,9.7,382),Vector3(28,9.7,388),1)
	var obs_wall := PhysicsRayQueryParameters3D.create(Vector3(21,9.7,389),Vector3(23,9.7,389),1)
	_check(country.observatory_wall_count==8 and country_space.intersect_ray(obs_entry).is_empty() and not country_space.intersect_ray(obs_wall).is_empty(), "Observatory has clear entrance and solid walls")
	_check(is_instance_valid(country.observatory_dome) and country.observatory_dome.mesh.get_surface_count()==1 and is_instance_valid(country.observatory_dish), "Astronomical dome and radio dish constructed")
	_check(country.driving_surface_at(Vector2(15,377))=="asphalt" and country.driving_surface_at(Vector2(6,380))=="gravel", "Observatory parking and access route surfaces")
	_check(country.highland_tree_count==30 and is_instance_valid(country.get_node_or_null("HighlandCrowns")), "Highland conifer batches constructed")
	country.update_discovery(0.0,Vector3(28,8.45,387),true)
	_check(country.observatory_seen and slot.capture(session_world).exploration.observatory_seen, "Observatory discovery persists")
	var obs_save: Dictionary = slot.capture(session_world)
	obs_save.player.position = [28.0,8.45,387.0]
	_check(slot.validate(obs_save,session_world) and slot._safe_positions(obs_save,session_world), "Elevated observatory interior accepts save position")
	var lab_entry := PhysicsRayQueryParameters3D.create(Vector3(28,9.7,388),Vector3(28,9.7,390),1)
	var lab_wall := PhysicsRayQueryParameters3D.create(Vector3(25,9.7,388),Vector3(25,9.7,390),1)
	_check(country.observatory_partition_count==3 and country_space.intersect_ray(lab_entry).is_empty() and not country_space.intersect_ray(lab_wall).is_empty(), "Observatory laboratory has clear central door and partitions")
	var terrace_entry := PhysicsRayQueryParameters3D.create(Vector3(33,9.7,390),Vector3(38,9.7,390),1)
	var terrace_edge := PhysicsRayQueryParameters3D.create(Vector3(42,9.1,390),Vector3(45,9.1,390),1)
	_check(country_space.intersect_ray(terrace_entry).is_empty() and not country_space.intersect_ray(terrace_edge).is_empty() and country.observatory_terrace_rail_count==3, "Terrace is accessible and protected by solid rails")
	_check(country.observatory_monitor_count==3 and absf(country.highland_height(40,390)-country.OBSERVATORY_LEVEL)<0.01, "Control monitors and level terrace constructed")
	var terminal_near := Vector3(31.3,8.45,387.2)
	country.signal_event_done = false
	_check(not country.analyze_observatory(terminal_near,true), "Observatory analysis needs decoded quarry signal")
	country.signal_event_done = true
	_check(not country.analyze_observatory(terminal_near,false) and country.analyze_observatory(terminal_near,true) and country.journal_entries().has(country.OBSERVATORY_RECORD_TEXT), "Observatory analysis adds twelfth story entry")
	touch_player.global_position = terminal_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var observatory_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(observatory_saved and slot.load_world(session_world) and country.observatory_record_found and country.observatory_record_remaining==0.0 and touch_player.global_position.y>8.0, "Observatory analysis and elevated interior position restore")
	var invalid_observatory: Dictionary = slot.capture(session_world)
	invalid_observatory.exploration.signal_event_done = false
	_check(not slot.validate(invalid_observatory,session_world), "Impossible observatory analysis without decoded signal rejected")
	_check(is_equal_approx(country.west_ridge_height(-80,360),country.highland_height(-80,360)) and country.contains_position(Vector3(-120,11,370)), "Western ridge joins existing highland seam")
	var west_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(-128,24,372),Vector3(-128,-1,372),4)
	var west_ground_hit: Dictionary = country_space.intersect_ray(west_ground_ray)
	_check(not west_ground_hit.is_empty() and absf(west_ground_hit.position.y-country.WEST_RELAY_LEVEL)<0.03 and country.west_ridge_rock_count==48, "Western ridge has physical terrain and rock details")
	var west_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-128,12.8,375),Vector3(-128,12.8,372),1)
	_check(country_space.intersect_ray(west_entry_ray).is_empty() and country.west_tower_support_count==4 and country.driving_surface_at(Vector2(-100,country.west_ridge_trail_z(-100)))=="gravel", "Relay cabin and trail are accessible")
	var west_near := Vector3(-129.4,11.55,372.7)
	country.observatory_record_found = false
	_check(not country.inspect_west_relay(west_near,true), "Western relay requires observatory analysis")
	country.observatory_record_found = true
	_check(not country.inspect_west_relay(west_near,false) and country.inspect_west_relay(west_near,true) and country.journal_entries().has(country.WEST_RELAY_TEXT), "Western relay adds thirteenth entry")
	touch_player.global_position = west_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var west_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(west_saved and slot.load_world(session_world) and country.west_relay_found and country.west_relay_remaining==0.0 and touch_player.global_position.x< -120.0, "Western ridge position and relay result restore")
	var west_invalid: Dictionary = slot.capture(session_world)
	west_invalid.player.position = [-120.0,11.5,-330.0]
	_check(not slot.validate(west_invalid,session_world), "Save rejects coordinates outside L-shaped map")
	_check(country.west_forest_count==36 and is_instance_valid(country.get_node_or_null("WestRidgeCrowns")), "Western ridge forest uses batched conifers")
	var lookout_rail_ray := PhysicsRayQueryParameters3D.create(Vector3(-112,12.7,334),Vector3(-112,12.7,331),1)
	var lookout_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-112,12.7,341),Vector3(-112,12.7,337),1)
	_check(country.west_lookout_rail_count==3 and not country_space.intersect_ray(lookout_rail_ray).is_empty() and country_space.intersect_ray(lookout_entry_ray).is_empty(), "Westwind lookout has open entrance and protective rails")
	_check(absf(country.west_ridge_height(-112,336)-country.WEST_LOOKOUT_LEVEL)<0.01 and country.driving_surface_at(Vector2(-112,350))=="gravel", "Westwind lookout and footpath follow graded terrain")
	country.update_discovery(0.0,Vector3(-112,12.05,336),true)
	_check(country.west_lookout_seen and country.west_wind.stream is AudioStreamWAV and country.west_wind.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD, "Lookout discovery and looping mountain ambience available")
	var west_archive_near := Vector3(-125.2,11.55,372.4)
	country.west_relay_found = false
	_check(not country.read_west_archive(west_archive_near,true), "Western archive requires relay inspection")
	country.west_relay_found = true
	_check(not country.read_west_archive(west_archive_near,false) and country.read_west_archive(west_archive_near,true) and country.journal_entries().has(country.WEST_ARCHIVE_TEXT), "Western archive adds fourteenth clue")
	touch_player.global_position = west_archive_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var west_archive_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(west_archive_saved and slot.load_world(session_world) and country.west_archive_found and country.west_lookout_seen and country.west_archive_remaining==0.0, "Archive and lookout restore silently")
	_check(is_equal_approx(country.north_valley_height(-128,320),country.west_ridge_height(-128,320)) and country.contains_position(Vector3(-128,8,300)), "Northern valley joins western ridge")
	var nv_road_x: float = country.north_valley_road_x(300.0)
	var nv_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(nv_road_x,24,300),Vector3(nv_road_x,-1,300),4)
	var nv_ground_hit: Dictionary = country_space.intersect_ray(nv_ground_ray)
	_check(not nv_ground_hit.is_empty() and nv_ground_hit.position.y>5.0 and country.north_valley_rock_count==40, "Northern valley has elevated physical terrain")
	var nv_seam_ray := PhysicsRayQueryParameters3D.create(Vector3(-128,12.5,322),Vector3(-128,12.5,318),1)
	_check(country_space.intersect_ray(nv_seam_ray).is_empty() and country.driving_surface_at(Vector2(-128,320))=="gravel" and country.driving_surface_at(Vector2(nv_road_x,300))=="gravel", "Northern road crosses former boundary")
	var nv_station_ray := PhysicsRayQueryParameters3D.create(Vector3(-113,4.4,261),Vector3(-107,4.4,261),1)
	# Check the constructed station before advancing local moving agents.
	var nv_station_clear: bool = country_space.intersect_ray(nv_station_ray).is_empty()
	_check(country.north_station_wall_count==6 and country.north_valley_house_count==4 and nv_station_clear, "Valley settlement and station entrance constructed")
	var nv_pose: Vector3 = session_world.car.sample_terrain_pose(Vector3(nv_road_x,8,300),0.0)
	_check(nv_pose.x>5.0 and absf(nv_pose.x-nv_ground_hit.position.y)<0.4, "Vehicle supports elevated northern valley")
	var nv_save: Dictionary = slot.capture(session_world)
	nv_save.player.position = [nv_road_x,nv_ground_hit.position.y+0.05,300.0]
	_check(slot.validate(nv_save,session_world) and slot._safe_positions(nv_save,session_world), "Northern valley accepts elevated save position")
	country.update_discovery(0.0,Vector3(nv_road_x,nv_ground_hit.position.y+0.05,300),true)
	_check(country.north_valley_seen and slot.capture(session_world).exploration.north_valley_seen, "Northern valley discovery is persisted")
	_check(country.north_valley_house_count==4 and country.valley_garden_count==2, "Valley has four homes and two gardens")
	_check(country.driving_surface_at(Vector2(country.north_valley_road_x(280),280))=="asphalt" and country.driving_surface_at(Vector2(country.north_valley_road_x(300),300))=="gravel" and country.driving_surface_at(Vector2(-113,274))=="asphalt", "Village asphalt transitions to mountain gravel")
	var valley_shop_entry := PhysicsRayQueryParameters3D.create(Vector3(-112,5.6,274),Vector3(-107,5.6,274),1)
	var valley_shop_wall := PhysicsRayQueryParameters3D.create(Vector3(-112,5.6,272),Vector3(-107,5.6,272),1)
	_check(country.valley_store_wall_count==6 and country_space.intersect_ray(valley_shop_entry).is_empty() and not country_space.intersect_ray(valley_shop_wall).is_empty(), "General store has clear entry and solid wall")
	_check(is_instance_valid(country.valley_bus_stop) and country.valley_lamp_count==3 and session_world.world_clock.street_lights.size()==18, "Bus shelter and budgeted village lamps constructed")
	var valley_shop_save: Dictionary = slot.capture(session_world)
	valley_shop_save.player.position = [-106.0,4.45,274.0]
	_check(slot.validate(valley_shop_save,session_world) and slot._safe_positions(valley_shop_save,session_world), "General store interior accepts saved position")
	_check(session_world.valley_pedestrians.size()==3 and session_world.valley_traffic.size()==1 and session_world.valley_parked.size()==2, "Village population and vehicles spawned separately from town")
	var valley_routes_ok := true
	for villager in session_world.valley_pedestrians:
		for waypoint in villager.route:
			if not country.NORTH_VALLEY_SITE.has_point(Vector2(waypoint.x,waypoint.z)) or absf(waypoint.x-country.north_valley_road_x(waypoint.z))<3.0:
				valley_routes_ok = false
		if (villager.collision_mask&4)==0:
			valley_routes_ok = false
	_check(valley_routes_ok, "Village pedestrian routes avoid road and collide with valley terrain")
	var valley_moving = session_world.valley_traffic[0]
	_check(valley_moving.route.get_baked_length()>45.0 and valley_moving.route.get_point_position(0).is_equal_approx(valley_moving.route.get_point_position(valley_moving.route.point_count-1)), "Local traffic has closed route")
	var village_car_start: float = valley_moving.route_distance
	await _frames(90)
	_check(absf(valley_moving.route_distance-village_car_start)>0.25, "Village car moves on local route")
	_check(session_world.valley_parked[0].traffic_active==false and session_world.valley_parked[1].traffic_active==false and country.valley_street_detail_count==4 and country.valley_bird.stream is AudioStreamWAV, "Parked cars, street furniture and daytime ambience constructed")
	_check(country.valley_tree_count==12 and country.get_node_or_null("ValleyTrunks") is MultiMeshInstance3D and country.get_node_or_null("ValleyCrowns") is MultiMeshInstance3D, "Valley conifers use shared batches")
	_check(country.valley_station_detail_count==3 and is_instance_valid(session_world.find_child("ValleyStationRack",true,false)) and nv_station_clear, "Station equipment leaves entrance clear")
	var station_near := Vector3(-106.3,3.25,258.1)
	country.west_archive_found = false
	_check(not country.inspect_north_station(station_near,true), "Forwarding station requires western archive")
	country.west_archive_found = true
	_check(not country.inspect_north_station(station_near,false) and not country.inspect_north_station(Vector3(-120,3.25,261),true), "Forwarding station requires nearby pedestrian")
	_check(country.inspect_north_station(station_near,true) and country.journal_entries().has(country.NORTH_STATION_TEXT) and country.north_station_indicator.albedo_color==Color("#82d3ad"), "Forwarding station reveals fifteenth story clue")
	var station_save: Dictionary = slot.capture(session_world)
	_check(station_save.exploration.north_station_found and slot.validate(station_save,session_world), "Forwarding station result captured")
	station_save.exploration.west_archive_found = false
	_check(not slot.validate(station_save,session_world), "Forwarding station rejects missing prerequisite")
	station_save.exploration.erase("north_station_found")
	station_save.exploration.west_archive_found = true
	_check(slot.validate(station_save,session_world), "Older saves without station flag remain valid")
	touch_player.global_position = station_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var station_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(station_saved and slot.load_world(session_world) and country.north_station_found and country.north_station_remaining==0.0 and country.north_station_indicator.albedo_color==Color("#82d3ad"), "Forwarding station progress restores silently")
	_check(is_equal_approx(country.greywater_height(-125,240),country.north_valley_height(-125,240)) and country.contains_position(Vector3(-126,2.5,200)), "Greywater extends valley with matching terrain seam")
	var grey_road_x: float = country.greywater_road_x(200.0)
	var grey_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(grey_road_x,24,200),Vector3(grey_road_x,-1,200),4)
	var grey_hit: Dictionary = country_space.intersect_ray(grey_ground_ray)
	_check(not grey_hit.is_empty() and grey_hit.position.y>1.5 and country.driving_surface_at(Vector2(grey_road_x,200))=="gravel", "Greywater has physical gravel approach")
	var grey_seam_ray := PhysicsRayQueryParameters3D.create(Vector3(-125,3.8,242),Vector3(-125,3.8,238),1)
	_check(country_space.intersect_ray(grey_seam_ray).is_empty(), "Greywater approach crosses former wall")
	_check(is_instance_valid(country.greywater_water) and is_instance_valid(country.greywater_dam) and country.greywater_rail_count==24 and country.greywater_height(-101,196)<country.GREYWATER_WATER_LEVEL, "Greywater has water, basin, dam and barriers")
	var grey_save: Dictionary = slot.capture(session_world)
	grey_save.player.position = [grey_road_x,2.45,200.0]
	_check(slot.validate(grey_save,session_world) and slot._safe_positions(grey_save,session_world), "Greywater dry approach accepts save")
	grey_save.player.position = [-101.0,0.4,196.0]
	_check(not slot._safe_positions(grey_save,session_world), "Greywater rejects saved positions in water")
	country.update_discovery(0.0,Vector3(grey_road_x,2.45,200),true)
	_check(country.greywater_seen and slot.capture(session_world).exploration.greywater_seen, "Greywater discovery is persisted")
	_check(is_equal_approx(country.greywater_height(-105,230),country.GREYWATER_FACILITY_LEVEL) and is_equal_approx(country.greywater_height(-105,240),country.north_valley_height(-105,240)), "Greywater facility pad preserves valley seam")
	var grey_facility_entry := PhysicsRayQueryParameters3D.create(Vector3(-113,4.0,230),Vector3(-108,4.0,230),1)
	var grey_facility_wall := PhysicsRayQueryParameters3D.create(Vector3(-113,4.0,227.5),Vector3(-108,4.0,227.5),1)
	_check(country.greywater_facility_wall_count==6 and country_space.intersect_ray(grey_facility_entry).is_empty() and not country_space.intersect_ray(grey_facility_wall).is_empty(), "Greywater facility has open door and solid walls")
	_check(country.greywater_facility_equipment_count==4 and is_instance_valid(country.greywater_facility_light) and not country.greywater_facility_light.shadow_enabled, "Facility equipment and bounded interior light constructed")
	var grey_facility_save: Dictionary = slot.capture(session_world)
	grey_facility_save.player.position = [-106.0,2.85,230.0]
	_check(slot.validate(grey_facility_save,session_world) and slot._safe_positions(grey_facility_save,session_world), "Facility dry interior accepts saves")
	_check(country.driving_surface_at(Vector2(-119,230))=="gravel" and is_instance_valid(country.get_node_or_null("GreywaterFacilityAccess")), "Facility approach follows terrain")
	var grey_tree_batch := country.get_node_or_null("GreywaterTrunks") as MultiMeshInstance3D
	var grey_rock_batch := country.get_node_or_null("GreywaterBankRocks") as MultiMeshInstance3D
	var grey_shrub_batch := country.get_node_or_null("GreywaterShrubs") as MultiMeshInstance3D
	_check(country.greywater_tree_count==16 and is_instance_valid(grey_tree_batch) and grey_tree_batch.multimesh.instance_count==16, "Greywater conifers are batched")
	_check(country.greywater_rock_count==24 and country.greywater_shrub_count==32 and is_instance_valid(grey_rock_batch) and is_instance_valid(grey_shrub_batch) and grey_rock_batch.multimesh.instance_count==24 and grey_shrub_batch.multimesh.instance_count==32, "Greywater bank detail batches constructed")
	_check(country.greywater_water.mesh.material is ShaderMaterial and is_equal_approx(country.greywater_water.position.y,country.GREYWATER_WATER_LEVEL), "Greywater animated material preserves water height")
	var grey_tree_y: float = country.greywater_height(-136,166)
	var grey_tree_ray := PhysicsRayQueryParameters3D.create(Vector3(-137,grey_tree_y+1,166),Vector3(-135,grey_tree_y+1,166),1)
	_check(not country_space.intersect_ray(grey_tree_ray).is_empty(), "Greywater tree trunks have physical collision")
	var grey_signal_near := Vector3(-102.15,2.85,230)
	country.north_station_found = false
	_check(not country.inspect_greywater(grey_signal_near,true), "Greywater console requires forwarding station clue")
	country.north_station_found = true
	_check(not country.inspect_greywater(grey_signal_near,false) and not country.inspect_greywater(Vector3(-110,2.85,230),true), "Greywater console requires nearby pedestrian")
	_check(country.inspect_greywater(grey_signal_near,true) and country.journal_entries().has(country.GREYWATER_SIGNAL_TEXT) and country.greywater_signal_indicator.albedo_color==Color("#82d3ad"), "Greywater console reveals sixteenth clue")
	var grey_signal_save: Dictionary = slot.capture(session_world)
	_check(grey_signal_save.exploration.greywater_signal_found and slot.validate(grey_signal_save,session_world), "Greywater signal progress captured")
	grey_signal_save.exploration.north_station_found = false
	_check(not slot.validate(grey_signal_save,session_world), "Greywater save requires forwarding station clue")
	grey_signal_save.exploration.north_station_found = true
	grey_signal_save.exploration.erase("greywater_signal_found")
	_check(slot.validate(grey_signal_save,session_world), "Older saves without Greywater signal flag remain valid")
	touch_player.global_position = grey_signal_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var grey_signal_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(grey_signal_saved and slot.load_world(session_world) and country.greywater_signal_found and country.greywater_signal_remaining==0.0 and country.greywater_signal_indicator.albedo_color==Color("#82d3ad"), "Greywater signal progress restores silently")
	var blackpine_x: float = country.blackpine_road_x(130.0)
	_check(is_equal_approx(country.blackpine_height(-125,160),country.greywater_height(-125,160)) and country.contains_position(Vector3(blackpine_x,3.0,130)), "Blackpine extends Greywater with continuous terrain seam")
	var blackpine_ground := PhysicsRayQueryParameters3D.create(Vector3(blackpine_x,24,130),Vector3(blackpine_x,-1,130),4)
	var blackpine_hit: Dictionary = country_space.intersect_ray(blackpine_ground)
	_check(not blackpine_hit.is_empty() and blackpine_hit.position.y>2.0 and country.driving_surface_at(Vector2(blackpine_x,130))=="gravel", "Blackpine road has physical terrain")
	var blackpine_seam_x: float = country.blackpine_road_x(160.0)
	var blackpine_seam := PhysicsRayQueryParameters3D.create(Vector3(blackpine_seam_x,3.8,162),Vector3(blackpine_seam_x,3.8,158),1)
	_check(country_space.intersect_ray(blackpine_seam).is_empty(), "Blackpine road crosses former boundary")
	var blackpine_batch := country.get_node_or_null("BlackpineTrunks") as MultiMeshInstance3D
	_check(country.blackpine_tree_count>40 and is_instance_valid(blackpine_batch) and blackpine_batch.multimesh.instance_count==country.blackpine_tree_count, "Blackpine forest is batched")
	var blackpine_entry := PhysicsRayQueryParameters3D.create(Vector3(-112,5.4,109),Vector3(-108,5.4,109),1)
	var blackpine_wall := PhysicsRayQueryParameters3D.create(Vector3(-112,5.4,106),Vector3(-108,5.4,106),1)
	_check(country.blackpine_wall_count==6 and country_space.intersect_ray(blackpine_entry).is_empty() and not country_space.intersect_ray(blackpine_wall).is_empty(), "Blackpine station entrance and walls are physical")
	var blackpine_save: Dictionary = slot.capture(session_world)
	blackpine_save.player.position = [-104.0,4.25,109.0]
	_check(slot.validate(blackpine_save,session_world) and slot._safe_positions(blackpine_save,session_world), "Blackpine station accepts dry save position")
	country.update_discovery(0.0,Vector3(blackpine_x,3.1,130),true)
	_check(country.blackpine_seen and slot.capture(session_world).exploration.blackpine_seen, "Blackpine discovery is persisted")
	var blackpine_grass := country.get_node_or_null("BlackpineGrass") as MultiMeshInstance3D
	var blackpine_logs := country.get_node_or_null("BlackpineLogs") as MultiMeshInstance3D
	_check(country.blackpine_detail_count==212 and is_instance_valid(blackpine_grass) and is_instance_valid(blackpine_logs) and blackpine_logs.multimesh.instance_count==8, "Blackpine woodland detail uses five bounded batches")
	country.set_nature_quality(0)
	_check(blackpine_grass.multimesh.visible_instance_count==40, "Blackpine grass follows low nature quality")
	country.set_nature_quality(2)
	_check(blackpine_grass.multimesh.visible_instance_count==120, "Blackpine grass follows high nature quality")
	_check(is_instance_valid(country.get_node_or_null("BlackpineFootpath")) and country.driving_surface_at(Vector2(-115,130))=="soil" and country.driving_surface_at(Vector2(blackpine_x,130))=="gravel", "Blackpine footpath joins station access without altering road")
	var blackpine_path_clear := true
	for tree_site in country.blackpine_tree_sites:
		if country.BLACKPINE_FOOTPATH.grow(2.0).has_point(tree_site):
			blackpine_path_clear = false
	_check(blackpine_path_clear, "Blackpine trail excludes physical tree trunks")
	_check(country.blackpine_wind.stream is AudioStreamWAV and country.blackpine_bird.stream is AudioStreamWAV and country._blackpine_audio_allowed(Vector3(-115,4,130),true) and not country._blackpine_audio_allowed(Vector3(-104,4.2,109),true) and not country._blackpine_audio_allowed(Vector3(-115,4,130),false), "Blackpine ambient sources limited to outdoor pedestrians")
	_check(country.blackpine_equipment_count==4 and is_instance_valid(session_world.find_child("BlackpineSwitchgear",true,false)) and is_instance_valid(session_world.find_child("BlackpineReceiver",true,false)) and is_instance_valid(session_world.find_child("BlackpineMaintenanceBench",true,false)) and is_instance_valid(session_world.find_child("BlackpinePartsShelf",true,false)), "Blackpine station equipment built in world hierarchy")
	_check(country.blackpine_cable_count==7, "Blackpine station overhead cable runs built")
	_check(is_instance_valid(country.blackpine_station_light) and not country.blackpine_station_light.shadow_enabled and country.blackpine_station_light.omni_range<=7.0, "Blackpine station uses bounded interior light")
	var blackpine_aisle := PhysicsRayQueryParameters3D.create(Vector3(-111,5.4,109),Vector3(-102,5.4,109),1)
	var blackpine_switchgear_ray := PhysicsRayQueryParameters3D.create(Vector3(-101,5.4,111.1),Vector3(-98.8,5.4,111.1),1)
	_check(country_space.intersect_ray(blackpine_aisle).is_empty() and not country_space.intersect_ray(blackpine_switchgear_ray).is_empty(), "Blackpine station aisle stays clear and equipment collides")
	var blackpine_interior_save: Dictionary = slot.capture(session_world)
	blackpine_interior_save.player.position = [-104.0,4.25,109.0]
	_check(slot.validate(blackpine_interior_save,session_world) and slot._safe_positions(blackpine_interior_save,session_world), "Blackpine furnished station accepts safe interior save")
	var blackpine_receiver_near := Vector3(-101.1,4.25,109)
	country.greywater_signal_found = false
	_check(not country.inspect_blackpine(blackpine_receiver_near,true), "Blackpine receiver requires reservoir clue")
	country.greywater_signal_found = true
	_check(not country.inspect_blackpine(blackpine_receiver_near,false) and not country.inspect_blackpine(Vector3(-109,4.25,109),true), "Blackpine receiver requires nearby pedestrian")
	_check(country.inspect_blackpine(blackpine_receiver_near,true) and country.journal_entries().has(country.BLACKPINE_TRANSMISSION_TEXT) and country.blackpine_receiver_indicator.albedo_color==Color("#82d3ad"), "Blackpine receiver reveals seventeenth clue")
	_check(country.blackpine_receiver_audio.stream is AudioStreamWAV and is_equal_approx(country.blackpine_receiver_audio.stream.get_length(),3.0), "Blackpine transmission has three-second original audio")
	var blackpine_transmission_save: Dictionary = slot.capture(session_world)
	_check(blackpine_transmission_save.exploration.blackpine_transmission_found and slot.validate(blackpine_transmission_save,session_world), "Blackpine transmission progress captured")
	blackpine_transmission_save.exploration.greywater_signal_found = false
	_check(not slot.validate(blackpine_transmission_save,session_world), "Blackpine save requires reservoir clue")
	blackpine_transmission_save.exploration.greywater_signal_found = true
	blackpine_transmission_save.exploration.erase("blackpine_transmission_found")
	_check(slot.validate(blackpine_transmission_save,session_world), "Older saves without transmission flag remain valid")
	touch_player.global_position = blackpine_receiver_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var blackpine_transmission_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(blackpine_transmission_saved and slot.load_world(session_world) and country.blackpine_transmission_found and country.blackpine_transmission_remaining==0.0 and not country.blackpine_receiver_audio.playing and country.blackpine_receiver_indicator.albedo_color==Color("#82d3ad"), "Blackpine transmission restores silently")
	var ashfall_x: float = country.ashfall_road_x(70.0)
	_check(is_equal_approx(country.ashfall_height(-125,80),country.blackpine_height(-125,80)) and country.contains_position(Vector3(ashfall_x,4.0,70)), "Ashfall extends Blackpine with continuous terrain seam")
	var ashfall_ground := PhysicsRayQueryParameters3D.create(Vector3(ashfall_x,24,70),Vector3(ashfall_x,-1,70),4)
	var ashfall_hit: Dictionary = country_space.intersect_ray(ashfall_ground)
	_check(not ashfall_hit.is_empty() and ashfall_hit.position.y>3.0 and country.driving_surface_at(Vector2(ashfall_x,70))=="gravel", "Ashfall has physical gravel approach")
	var ashfall_seam_x: float = country.ashfall_road_x(80.0)
	var ashfall_seam := PhysicsRayQueryParameters3D.create(Vector3(ashfall_seam_x,5.8,82),Vector3(ashfall_seam_x,5.8,78),1)
	_check(country_space.intersect_ray(ashfall_seam).is_empty(), "Ashfall road crosses former boundary")
	var ashfall_sleepers := country.get_node_or_null("AshfallSleepers") as MultiMeshInstance3D
	_check(country.ashfall_track_count==2 and country.ashfall_sleeper_count==132 and is_instance_valid(ashfall_sleepers) and ashfall_sleepers.multimesh.instance_count==132, "Ashfall sidings use batched sleepers")
	var ashfall_entry := PhysicsRayQueryParameters3D.create(Vector3(-120,5.6,31),Vector3(-116,5.6,31),1)
	var ashfall_wall := PhysicsRayQueryParameters3D.create(Vector3(-120,5.6,24),Vector3(-116,5.6,24),1)
	_check(country.ashfall_wall_count==6 and country_space.intersect_ray(ashfall_entry).is_empty() and not country_space.intersect_ray(ashfall_wall).is_empty(), "Ashfall depot has open entrance and solid walls")
	var ashfall_wagon_ray := PhysicsRayQueryParameters3D.create(Vector3(-104,6.0,24),Vector3(-100,6.0,24),1)
	_check(country.ashfall_wagon_count==3 and not country_space.intersect_ray(ashfall_wagon_ray).is_empty(), "Ashfall parked freight wagons collide")
	var ashfall_save: Dictionary = slot.capture(session_world)
	ashfall_save.player.position = [-112.0,4.45,31.0]
	_check(slot.validate(ashfall_save,session_world) and slot._safe_positions(ashfall_save,session_world), "Ashfall depot accepts safe interior save")
	country.update_discovery(0.0,Vector3(ashfall_x,4.0,70),true)
	_check(country.ashfall_seen and slot.capture(session_world).exploration.ashfall_seen, "Ashfall discovery is persisted")
	_check(country.ashfall_container_count==3 and is_instance_valid(session_world.find_child("AshfallContainer0",true,false)), "Ashfall has three stationary freight containers")
	_check(country.ashfall_signal_count==2 and country.ashfall_fence_count==8, "Ashfall unpowered signals and east fence constructed")
	_check(is_instance_valid(country.ashfall_loading_platform) and is_instance_valid(country.ashfall_loading_ramp) and country.ashfall_loading_ramp.get_parent().rotation.x<0.0, "Ashfall loading platform has sloped physical access")
	var ashfall_container_ray := PhysicsRayQueryParameters3D.create(Vector3(-119,5.5,59),Vector3(-114,5.5,59),1)
	_check(not country_space.intersect_ray(ashfall_container_ray).is_empty(), "Ashfall container blocks physical passage")
	_check(country_space.intersect_ray(ashfall_entry).is_empty() and country_space.intersect_ray(ashfall_seam).is_empty(), "Ashfall industrial details preserve approach and entrance")
	var ashfall_night_point := Vector3(-115,4.45,40)
	_check(country.ashfall_night_lights.size()==2 and is_instance_valid(country.ashfall_beacon_material), "Ashfall has two local lights and one story beacon")
	country.blackpine_transmission_found = false
	_check(not country.ashfall_beacon_allowed(1.0,0.0), "Ashfall beacon requires Blackpine clue")
	country.blackpine_transmission_found = true
	_check(country.ashfall_beacon_allowed(1.0,0.0) and not country.ashfall_beacon_allowed(3.0,0.0) and not country.ashfall_beacon_allowed(23.0,0.0) and not country.ashfall_beacon_allowed(1.0,1.0), "Ashfall beacon follows midnight window and darkness")
	country._update_ashfall_nightfall(0.0,ashfall_night_point,false,0.0,1.0)
	_check(country.ashfall_beacon_active and country.ashfall_night_lights[0].visible and country.ashfall_night_lights[1].visible and not country.ashfall_night_lights[0].shadow_enabled, "Ashfall night illumination activates locally")
	country._update_ashfall_nightfall(0.0,ashfall_night_point,false,1.0,12.0)
	_check(not country.ashfall_beacon_active and not country.ashfall_night_lights[0].visible and country.ashfall_lamp_material.emission_energy_multiplier==0.0, "Ashfall lamps and beacon turn off in daylight")
	country._update_ashfall_nightfall(0.0,Vector3(0,0,0),false,0.0,1.0)
	_check(not country.ashfall_beacon_active and not country.ashfall_night_lights[0].visible and not country.ashfall_night_lights[1].visible, "Ashfall lights are culled outside region")
	_check(country.ashfall_ambient_audio.stream is AudioStreamWAV and country.ashfall_metal_audio.stream is AudioStreamWAV and is_equal_approx(country.ashfall_metal_audio.stream.get_length(),1.5), "Ashfall original spatial audio sources constructed")
	var ashfall_archive_near := Vector3(-109.45,4.45,31)
	country.blackpine_transmission_found = false
	_check(not country.read_ashfall_archive(ashfall_archive_near,true), "Ashfall archive requires Blackpine clue")
	country.blackpine_transmission_found = true
	_check(not country.read_ashfall_archive(ashfall_archive_near,false) and not country.read_ashfall_archive(Vector3(-115,4.45,31),true), "Ashfall archive requires nearby pedestrian")
	session_world.world_clock.set_hour(12.0)
	_check(country.read_ashfall_archive(ashfall_archive_near,true) and country.journal_entries().has(country.ASHFALL_ARCHIVE_TEXT) and country.ashfall_archive_indicator.albedo_color==Color("#82d3ad"), "Ashfall archive reveals eighteenth clue without night wait")
	var ashfall_archive_save: Dictionary = slot.capture(session_world)
	_check(ashfall_archive_save.exploration.ashfall_archive_found and slot.validate(ashfall_archive_save,session_world), "Ashfall archive progress captured")
	ashfall_archive_save.exploration.blackpine_transmission_found = false
	_check(not slot.validate(ashfall_archive_save,session_world), "Ashfall save requires Blackpine clue")
	ashfall_archive_save.exploration.blackpine_transmission_found = true
	ashfall_archive_save.exploration.erase("ashfall_archive_found")
	_check(slot.validate(ashfall_archive_save,session_world), "Older saves without Ashfall archive remain valid")
	touch_player.global_position = ashfall_archive_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var ashfall_archive_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(ashfall_archive_saved and slot.load_world(session_world) and country.ashfall_archive_found and country.ashfall_archive_remaining==0.0 and country.ashfall_archive_indicator.albedo_color==Color("#82d3ad"), "Ashfall archive restores silently")
	var cinder_x: float = country.cinder_road_x(-30.0)
	_check(is_equal_approx(country.cinder_height(-125,0),country.ashfall_height(-125,0)) and country.contains_position(Vector3(cinder_x,4.0,-30)), "Cinder extends Ashfall with continuous terrain seam")
	var cinder_ground := PhysicsRayQueryParameters3D.create(Vector3(cinder_x,24,-30),Vector3(cinder_x,-1,-30),4)
	var cinder_hit: Dictionary = country_space.intersect_ray(cinder_ground)
	_check(not cinder_hit.is_empty() and cinder_hit.position.y>3.0 and country.driving_surface_at(Vector2(cinder_x,-30))=="gravel", "Cinder has physical gravel approach")
	var cinder_seam_x: float = country.cinder_road_x(0.0)
	var cinder_seam := PhysicsRayQueryParameters3D.create(Vector3(cinder_seam_x,5.8,2),Vector3(cinder_seam_x,5.8,-2),1)
	_check(country_space.intersect_ray(cinder_seam).is_empty(), "Cinder road crosses former boundary")
	var cinder_sleepers := country.get_node_or_null("CinderSleepers") as MultiMeshInstance3D
	_check(country.cinder_track_count==2 and country.cinder_sleeper_count==110 and is_instance_valid(cinder_sleepers) and cinder_sleepers.multimesh.instance_count==110, "Cinder static sidings are batched")
	_check(country.cinder_rock_count==48 and is_instance_valid(country.get_node_or_null("CinderRockClusters")), "Cinder has bounded decorative rock clusters")
	var cinder_portal_ray := PhysicsRayQueryParameters3D.create(Vector3(-107,6,-58),Vector3(-107,6,-64),1)
	_check(is_instance_valid(country.cinder_portal_door) and not country_space.intersect_ray(cinder_portal_ray).is_empty(), "Cinder transfer portal is physically sealed")
	var cinder_save: Dictionary = slot.capture(session_world)
	cinder_save.player.position = [cinder_x,cinder_hit.get("position",Vector3(cinder_x,4.0,-30)).y+0.05,-30.0]
	_check(slot.validate(cinder_save,session_world) and slot._safe_positions(cinder_save,session_world), "Cinder accepts safe road save")
	country.update_discovery(0.0,Vector3(cinder_x,4.0,-30),true)
	_check(country.cinder_seen and slot.capture(session_world).exploration.cinder_seen, "Cinder discovery is persisted")
	var cinder_gate_near := Vector3(-106,4.85,-59.6)
	country.ashfall_archive_found = false
	_check(not country.open_cinder_gate(cinder_gate_near,true), "Cinder gate requires Ashfall archive")
	country.ashfall_archive_found = true
	_check(not country.open_cinder_gate(cinder_gate_near,false) and not country.open_cinder_gate(Vector3(-106,4.85,-55),true), "Cinder gate requires nearby pedestrian")
	_check(country.open_cinder_gate(cinder_gate_near,true), "Cinder gate interaction starts opening")
	country.advance_cinder_gate(0.8)
	_check(is_equal_approx(country.cinder_gate_progress,0.5), "Cinder gate animates over time")
	country.advance_cinder_gate(0.8)
	await _frames(3)
	_check(country.cinder_gate_progress==1.0 and country_space.intersect_ray(cinder_portal_ray).is_empty(), "Cinder opened gate clears physical passage")
	_check(country.cinder_tunnel_sleeper_count==20 and country.cinder_tunnel_lights.size()==2, "Cinder tunnel rail details and emergency lights constructed")
	var cinder_tunnel_save: Dictionary = slot.capture(session_world)
	cinder_tunnel_save.player.position = [-106.0,4.85,-70.0]
	_check(slot.validate(cinder_tunnel_save,session_world) and slot._safe_positions(cinder_tunnel_save,session_world), "Cinder open tunnel accepts safe interior save")
	cinder_tunnel_save.exploration.cinder_gate_open = false
	_check(not slot._safe_positions(cinder_tunnel_save,session_world), "Cinder closed gate rejects trapped interior save")
	cinder_tunnel_save.exploration.cinder_gate_open = true
	cinder_tunnel_save.exploration.ashfall_archive_found = false
	_check(not slot.validate(cinder_tunnel_save,session_world), "Cinder save requires Ashfall archive")
	cinder_tunnel_save.exploration.ashfall_archive_found = true
	cinder_tunnel_save.exploration.erase("cinder_gate_open")
	_check(slot.validate(cinder_tunnel_save,session_world), "Older saves without Cinder gate flag remain valid")
	touch_player.global_position = Vector3(-106,4.85,-70)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var cinder_tunnel_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	await _frames(3)
	_check(cinder_tunnel_saved and slot.load_world(session_world) and country.cinder_gate_open and country.cinder_gate_progress==1.0 and not country.cinder_gate_audio.playing, "Cinder gate restores silently with tunnel save")
	var cinder_facility_entry := PhysicsRayQueryParameters3D.create(Vector3(-106,6,-72),Vector3(-112,6,-72),1)
	var cinder_facility_wall := PhysicsRayQueryParameters3D.create(Vector3(-116,6,-72),Vector3(-119,6,-72),1)
	_check(country_space.intersect_ray(cinder_facility_entry).is_empty() and not country_space.intersect_ray(cinder_facility_wall).is_empty(), "Cinder facility side entry and solid outer wall")
	_check(country.cinder_crate_count==3 and country.cinder_transfer_count==1 and is_instance_valid(country.cinder_facility_light), "Cinder transfer equipment and sealed cargo built")
	var cinder_cargo_near := Vector3(-115.8,4.85,-73.5)
	_check(not country.read_cinder_cargo(cinder_cargo_near,false) and not country.read_cinder_cargo(Vector3(-106,4.85,-72),true), "Cinder cargo requires nearby pedestrian")
	_check(country.read_cinder_cargo(cinder_cargo_near,true) and country.journal_entries().has(country.CINDER_CARGO_TEXT), "Cinder cargo reveals nineteenth clue")
	var cinder_cargo_save: Dictionary = slot.capture(session_world)
	cinder_cargo_save.player.position = [-115.8,4.85,-73.5]
	_check(cinder_cargo_save.exploration.cinder_cargo_found and slot.validate(cinder_cargo_save,session_world) and slot._safe_positions(cinder_cargo_save,session_world), "Cinder facility accepts safe cargo save")
	cinder_cargo_save.exploration.cinder_gate_open = false
	_check(not slot.validate(cinder_cargo_save,session_world) and not slot._safe_positions(cinder_cargo_save,session_world), "Cinder facility save requires open gate")
	cinder_cargo_save.exploration.cinder_gate_open = true
	cinder_cargo_save.exploration.erase("cinder_cargo_found")
	_check(slot.validate(cinder_cargo_save,session_world), "Older saves without Cinder cargo flag remain valid")
	var emberwatch_x: float = country.emberwatch_road_x(-125.0)
	_check(is_equal_approx(country.emberwatch_height(-125,-80),country.cinder_height(-125,-80)) and country.contains_position(Vector3(emberwatch_x,10,-125)), "Emberwatch extends Cinder with continuous terrain seam")
	var emberwatch_ground := PhysicsRayQueryParameters3D.create(Vector3(emberwatch_x,24,-125),Vector3(emberwatch_x,-1,-125),4)
	var emberwatch_hit: Dictionary = country_space.intersect_ray(emberwatch_ground)
	_check(not emberwatch_hit.is_empty() and emberwatch_hit.position.y>8.0 and country.driving_surface_at(Vector2(emberwatch_x,-125))=="gravel", "Emberwatch has physical climbing gravel road")
	var emberwatch_seam_x: float = country.emberwatch_road_x(-80)
	var emberwatch_seam := PhysicsRayQueryParameters3D.create(Vector3(emberwatch_seam_x,6.5,-78),Vector3(emberwatch_seam_x,6.5,-82),1)
	_check(country_space.intersect_ray(emberwatch_seam).is_empty(), "Emberwatch road crosses former Cinder boundary")
	_check(country.emberwatch_rock_count==36 and country.emberwatch_tree_count==18 and is_instance_valid(country.get_node_or_null("EmberwatchTrunks")), "Emberwatch woodland and rocks use bounded batches")
	var emberwatch_entry := PhysicsRayQueryParameters3D.create(Vector3(-113,13.2,-138),Vector3(-109,13.2,-138),1)
	var emberwatch_wall := PhysicsRayQueryParameters3D.create(Vector3(-113,13.2,-141),Vector3(-109,13.2,-141),1)
	_check(country.emberwatch_wall_count==6 and country_space.intersect_ray(emberwatch_entry).is_empty() and not country_space.intersect_ray(emberwatch_wall).is_empty(), "Emberwatch relay has open entrance and solid walls")
	_check(is_instance_valid(country.emberwatch_mast), "Emberwatch relay lattice mast constructed")
	var emberwatch_save: Dictionary = slot.capture(session_world)
	emberwatch_save.player.position = [-105.0,12.05,-138.0]
	_check(slot.validate(emberwatch_save,session_world) and slot._safe_positions(emberwatch_save,session_world), "Emberwatch accepts safe relay interior save")
	country.update_discovery(0.0,Vector3(emberwatch_x,10,-125),true)
	_check(country.emberwatch_seen and slot.capture(session_world).exploration.emberwatch_seen, "Emberwatch discovery is persisted")
	var emberwatch_grass := country.get_node_or_null("EmberwatchGrass") as MultiMeshInstance3D
	_check(country.emberwatch_detail_count==150 and is_instance_valid(emberwatch_grass), "Emberwatch small nature details are batched")
	country.set_nature_quality(0)
	_check(emberwatch_grass.multimesh.visible_instance_count==32, "Emberwatch grass follows low nature quality")
	country.set_nature_quality(2)
	_check(emberwatch_grass.multimesh.visible_instance_count==96, "Emberwatch grass follows high nature quality")
	_check(is_instance_valid(country.get_node_or_null("EmberwatchFootpath")) and country.driving_surface_at(Vector2(-115,-120))=="soil" and country.driving_surface_at(Vector2(-115,-138))=="gravel", "Emberwatch path connects gravel access")
	var emberwatch_path_clear := true
	for site in country.emberwatch_nature_sites:
		if country.EMBERWATCH_FOOTPATH.grow(2.0).has_point(site) or country.EMBERWATCH_LOOKOUT.grow(2.0).has_point(site):
			emberwatch_path_clear = false
	_check(emberwatch_path_clear, "Emberwatch path and lookout exclude large nature objects")
	var emberwatch_lookout_entry := PhysicsRayQueryParameters3D.create(Vector3(-115,13.2,-149),Vector3(-115,13.2,-152),1)
	var emberwatch_lookout_rail := PhysicsRayQueryParameters3D.create(Vector3(-114,13.55,-153),Vector3(-111,13.55,-153),1)
	_check(country.emberwatch_lookout_rail_count==5 and country_space.intersect_ray(emberwatch_lookout_entry).is_empty() and not country_space.intersect_ray(emberwatch_lookout_rail).is_empty(), "Emberwatch lookout retains clear entrance and solid rails")
	var emberwatch_lookout_save: Dictionary = slot.capture(session_world)
	emberwatch_lookout_save.player.position = [-115.0,12.55,-153.0]
	_check(slot.validate(emberwatch_lookout_save,session_world) and slot._safe_positions(emberwatch_lookout_save,session_world), "Emberwatch lookout accepts safe save")
	_check(country.emberwatch_wind.stream is AudioStreamWAV and country._emberwatch_audio_allowed(Vector3(-115,12.55,-153),true) and not country._emberwatch_audio_allowed(Vector3(-105,12.05,-138),true) and not country._emberwatch_audio_allowed(Vector3(-115,12.55,-153),false), "Emberwatch wind limited to outdoor pedestrians")
	_check(country.emberwatch_equipment_count==5 and is_instance_valid(session_world.find_child("EmberwatchRadioRack0",true,false)) and is_instance_valid(country.emberwatch_console_display), "Emberwatch relay has five equipment assemblies")
	_check(country.emberwatch_cable_count==8, "Emberwatch relay overhead cable runs constructed")
	_check(country.emberwatch_interior_lights.size()==2 and not country.emberwatch_interior_lights[0].shadow_enabled and not country.emberwatch_interior_lights[1].shadow_enabled and country.emberwatch_interior_lights[0].omni_range<=6.0, "Emberwatch relay uses two bounded shadow-free lights")
	var emberwatch_aisle := PhysicsRayQueryParameters3D.create(Vector3(-111.5,13.2,-138),Vector3(-102,13.2,-138),1)
	var emberwatch_rack_ray := PhysicsRayQueryParameters3D.create(Vector3(-102,13.2,-141),Vector3(-99.7,13.2,-141),1)
	_check(country_space.intersect_ray(emberwatch_aisle).is_empty() and not country_space.intersect_ray(emberwatch_rack_ray).is_empty(), "Emberwatch central aisle remains clear and radio rack collides")
	var emberwatch_furnished_save: Dictionary = slot.capture(session_world)
	emberwatch_furnished_save.player.position = [-105.0,12.05,-138.0]
	_check(slot.validate(emberwatch_furnished_save,session_world) and slot._safe_positions(emberwatch_furnished_save,session_world), "Emberwatch furnished relay accepts safe interior save")
	var emberwatch_console_near := Vector3(-101.8,12.05,-138)
	country.cinder_cargo_found = false
	_check(not country.activate_emberwatch(emberwatch_console_near,true), "Emberwatch sequence requires Cinder cargo clue")
	country.cinder_cargo_found = true
	_check(not country.activate_emberwatch(emberwatch_console_near,false) and not country.activate_emberwatch(Vector3(-108,12.05,-138),true), "Emberwatch requires nearby pedestrian")
	_check(country.activate_emberwatch(emberwatch_console_near,true) and country.emberwatch_sequence_running and not country.emberwatch_transmission_found and not country.activate_emberwatch(emberwatch_console_near,true), "Emberwatch sequence starts once")
	_check(not slot.save_world(session_world), "Save waits for Emberwatch decoding")
	country.advance_emberwatch_sequence(2.0)
	_check(is_equal_approx(country.emberwatch_sequence_elapsed,2.0) and country.emberwatch_sequence_running and country.emberwatch_interior_lights[0].light_energy>0.34 and not country.journal_entries().has(country.EMBERWATCH_TRANSMISSION_TEXT), "Emberwatch sequence smoothly illuminates before clue")
	country.advance_emberwatch_sequence(2.0)
	_check(country.emberwatch_transmission_found and not country.emberwatch_sequence_running and country.journal_entries().has(country.EMBERWATCH_TRANSMISSION_TEXT) and country.emberwatch_console_material.albedo_color==Color("#82d3ad"), "Emberwatch reveals twentieth story clue")
	_check(country.activate_emberwatch(emberwatch_console_near,true) and not country.emberwatch_sequence_running and country.emberwatch_transmission_remaining==18.0 and country.emberwatch_sequence_audio.stream is AudioStreamWAV and is_equal_approx(country.emberwatch_sequence_audio.stream.get_length(),4.0), "Emberwatch completed clue can be reread without replay")
	var emberwatch_transmission_save: Dictionary = slot.capture(session_world)
	_check(emberwatch_transmission_save.exploration.emberwatch_transmission_found and slot.validate(emberwatch_transmission_save,session_world), "Emberwatch transmission progress captured")
	emberwatch_transmission_save.exploration.cinder_cargo_found = false
	_check(not slot.validate(emberwatch_transmission_save,session_world), "Emberwatch save requires Cinder cargo clue")
	emberwatch_transmission_save.exploration.cinder_cargo_found = true
	emberwatch_transmission_save.exploration.erase("emberwatch_transmission_found")
	_check(slot.validate(emberwatch_transmission_save,session_world), "Older saves without Emberwatch transmission remain valid")
	touch_player.global_position = emberwatch_console_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var emberwatch_transmission_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	await _frames(3)
	_check(emberwatch_transmission_saved and slot.load_world(session_world) and country.emberwatch_transmission_found and not country.emberwatch_sequence_running and country.emberwatch_transmission_remaining==0.0 and not country.emberwatch_sequence_audio.playing and country.emberwatch_console_material.albedo_color==Color("#82d3ad"), "Emberwatch completed sequence restores silently")
	var meridian_x: float = country.meridian_road_x(-180.0)
	_check(is_equal_approx(country.meridian_height(-125,-160),country.emberwatch_height(-125,-160)) and country.contains_position(Vector3(meridian_x,13,-180)), "Meridian terrain connects continuously to Emberwatch")
	var meridian_ground := PhysicsRayQueryParameters3D.create(Vector3(meridian_x,24,-180),Vector3(meridian_x,-1,-180),4)
	var meridian_hit: Dictionary = country_space.intersect_ray(meridian_ground)
	_check(not meridian_hit.is_empty() and meridian_hit.position.y>10.0 and country.driving_surface_at(Vector2(meridian_x,-180))=="gravel", "Meridian has physical gravel road")
	var meridian_seam_x: float = country.meridian_road_x(-160)
	var meridian_seam := PhysicsRayQueryParameters3D.create(Vector3(meridian_seam_x,14,-158),Vector3(meridian_seam_x,14,-162),1)
	_check(country_space.intersect_ray(meridian_seam).is_empty(), "Meridian road crosses former boundary")
	_check(country.meridian_dish_count==2 and country.meridian_dish_meshes.size()==2 and country.meridian_dish_meshes[0].mesh.get_aabb().size.x>8.9, "Meridian parabolic dishes have full nine metre diameter")
	var meridian_pier_ray := PhysicsRayQueryParameters3D.create(Vector3(-99,14.2,-185),Vector3(-95,14.2,-185),1)
	_check(not country_space.intersect_ray(meridian_pier_ray).is_empty(), "Meridian antenna support is collidable")
	var meridian_entry := PhysicsRayQueryParameters3D.create(Vector3(-119,14.2,-225),Vector3(-115,14.2,-225),1)
	var meridian_wall := PhysicsRayQueryParameters3D.create(Vector3(-119,14.2,-228),Vector3(-115,14.2,-228),1)
	_check(country.meridian_wall_count==6 and country_space.intersect_ray(meridian_entry).is_empty() and not country_space.intersect_ray(meridian_wall).is_empty(), "Meridian control center has accessible entrance")
	var meridian_save: Dictionary = slot.capture(session_world)
	meridian_save.player.position = [-110.0,13.05,-225.0]
	_check(slot.validate(meridian_save,session_world) and slot._safe_positions(meridian_save,session_world), "Meridian accepts safe interior save")
	country.update_discovery(0.0,Vector3(meridian_x,13,-180),true)
	_check(country.meridian_seen and slot.capture(session_world).exploration.meridian_seen, "Meridian discovery is persisted")
	_check(country.meridian_equipment_count==7 and country.meridian_server_count==3 and is_instance_valid(session_world.find_child("MeridianInstrumentBench",true,false)), "Meridian has seven equipment assemblies including three server racks")
	_check(is_instance_valid(country.meridian_terminal_display) and is_instance_valid(session_world.find_child("MeridianResearchTable",true,false)), "Meridian research sample and main terminal constructed")
	_check(country.meridian_cable_count==9 and country.meridian_lab_lights.size()==2 and not country.meridian_lab_lights[0].shadow_enabled and country.meridian_lab_lights[0].omni_range<=7.0, "Meridian cables and bounded interior lights constructed")
	var meridian_aisle := PhysicsRayQueryParameters3D.create(Vector3(-117.5,14.2,-225),Vector3(-105.5,14.2,-225),1)
	var meridian_rack_ray := PhysicsRayQueryParameters3D.create(Vector3(-107,14.2,-227),Vector3(-107,14.2,-229.2),1)
	_check(country_space.intersect_ray(meridian_aisle).is_empty() and not country_space.intersect_ray(meridian_rack_ray).is_empty(), "Meridian central aisle remains clear and racks collide")
	var meridian_furnished_save: Dictionary = slot.capture(session_world)
	meridian_furnished_save.player.position = [-110.0,13.05,-225.0]
	_check(slot.validate(meridian_furnished_save,session_world) and slot._safe_positions(meridian_furnished_save,session_world), "Meridian furnished control center accepts safe interior save")
	var meridian_terminal_near := Vector3(-105.75,13.05,-225)
	country.emberwatch_transmission_found = false
	_check(not country.activate_meridian(meridian_terminal_near,true), "Meridian activation requires Emberwatch transmission")
	country.emberwatch_transmission_found = true
	_check(not country.activate_meridian(meridian_terminal_near,false) and not country.activate_meridian(Vector3(-112,13.05,-225),true), "Meridian activation requires nearby pedestrian")
	_check(country.activate_meridian(meridian_terminal_near,true) and country.meridian_activation_running and not country.meridian_activated and not country.activate_meridian(meridian_terminal_near,true), "Meridian activation starts once")
	_check(not slot.save_world(session_world), "Save waits for Meridian alignment")
	country.advance_meridian_activation(3.0)
	_check(is_equal_approx(country.meridian_activation_elapsed,3.0) and is_equal_approx(country.meridian_dish_pivots[0].rotation.x,0.03) and is_equal_approx(country.meridian_dish_pivots[0].rotation.y,0.34), "Meridian dishes smoothly rotate during activation")
	_check(country.meridian_lab_lights[0].light_energy>0.42 and not country.journal_entries().has(country.MERIDIAN_RETURN_TEXT), "Meridian illumination changes before clue")
	country.advance_meridian_activation(3.0)
	_check(country.meridian_activated and not country.meridian_activation_running and country.journal_entries().has(country.MERIDIAN_RETURN_TEXT) and country.meridian_terminal_material.albedo_color==Color("#82d3ad"), "Meridian reveals twenty-first story clue")
	_check(is_equal_approx(country.meridian_dish_pivots[0].rotation.x,0.48) and is_equal_approx(country.meridian_dish_pivots[1].rotation.x,0.48) and is_equal_approx(country.meridian_dish_pivots[1].rotation.y,0.68), "Meridian dishes finish aligned")
	_check(country.activate_meridian(meridian_terminal_near,true) and not country.meridian_activation_running and country.meridian_return_remaining==20.0 and is_equal_approx(country.meridian_activation_audio.stream.get_length(),6.0) and is_equal_approx(country.meridian_dish_audio.stream.get_length(),6.0), "Meridian return record rereads without replay")
	var meridian_return_save: Dictionary = slot.capture(session_world)
	_check(meridian_return_save.exploration.meridian_activated and slot.validate(meridian_return_save,session_world), "Meridian return progress captured")
	meridian_return_save.exploration.emberwatch_transmission_found = false
	_check(not slot.validate(meridian_return_save,session_world), "Meridian save requires Emberwatch transmission")
	meridian_return_save.exploration.emberwatch_transmission_found = true
	meridian_return_save.exploration.erase("meridian_activated")
	_check(slot.validate(meridian_return_save,session_world), "Older saves without Meridian activation remain valid")
	touch_player.global_position = meridian_terminal_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var meridian_return_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	await _frames(3)
	_check(meridian_return_saved and slot.load_world(session_world) and country.meridian_activated and not country.meridian_activation_running and country.meridian_return_remaining==0.0 and not country.meridian_activation_audio.playing and not country.meridian_dish_audio.playing and is_equal_approx(country.meridian_dish_pivots[0].rotation.x,0.48), "Meridian completed alignment restores silently")
	var silver_x: float = country.silvercrest_road_x(-270.0)
	_check(is_equal_approx(country.silvercrest_height(-125,-240),country.meridian_height(-125,-240)) and is_equal_approx(country.silvercrest_road_x(-240),country.meridian_road_x(-240)), "Silvercrest joins Meridian terrain and road")
	var silver_ground := PhysicsRayQueryParameters3D.create(Vector3(silver_x,24,-270),Vector3(silver_x,-1,-270),4)
	var silver_hit: Dictionary = country_space.intersect_ray(silver_ground)
	_check(not silver_hit.is_empty() and silver_hit.position.y>10.0 and country.driving_surface_at(Vector2(silver_x,-270))=="gravel", "Silvercrest has physical gravel terrain")
	var silver_seam_x: float = country.silvercrest_road_x(-240)
	var silver_seam := PhysicsRayQueryParameters3D.create(Vector3(silver_seam_x,14,-238),Vector3(silver_seam_x,14,-242),1)
	_check(country_space.intersect_ray(silver_seam).is_empty(), "Silvercrest road opens former northern boundary")
	_check(country.silvercrest_tree_count>0 and is_instance_valid(country.get_node_or_null("SilvercrestCrowns")), "Silvercrest uses bounded tree batches")
	_check(country.silvercrest_marker_count==8, "Silvercrest has eight roadside guideposts")
	var silver_rocks := country.get_node_or_null("SilvercrestRocks") as MultiMeshInstance3D
	_check(silver_rocks!=null and country.silvercrest_rock_count>0 and silver_rocks.multimesh.instance_count==country.silvercrest_rock_count and silver_rocks.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Silvercrest rocks use one shadow-free batch")
	var silver_table_ray := PhysicsRayQueryParameters3D.create(Vector3(-109,16,-287.5),Vector3(-109,14.4,-287.5),1)
	_check(not country_space.intersect_ray(silver_table_ray).is_empty(), "Silvercrest picnic table has collision")
	var silver_clear_x: float = country.silvercrest_road_x(-278)
	var silver_clear_ray := PhysicsRayQueryParameters3D.create(Vector3(silver_clear_x,15.2,-280),Vector3(silver_clear_x,15.2,-276),1)
	_check(country_space.intersect_ray(silver_clear_ray).is_empty(), "Silvercrest guideposts leave through road clear")
	_check(session_world.road_navigation.update_route(Vector2(country.meridian_road_x(-180),-180),Vector2(silver_x,-270)), "Navigation connects Silvercrest to Meridian")
	var silver_save: Dictionary = slot.capture(session_world)
	silver_save.player.position = [silver_x,country.silvercrest_height(silver_x,-270)+0.05,-270.0]
	_check(slot.validate(silver_save,session_world) and slot._safe_positions(silver_save,session_world) and country.contains_position(Vector3(silver_x,14,-270)), "Silvercrest accepts safe player saves")
	_check(session_world.set_waypoint(Vector2(silver_x,-270)), "Silvercrest accepts map destination")
	session_world.clear_waypoint()
	country.update_discovery(0.0,Vector3(silver_x,14,-270),true)
	_check(country.silvercrest_seen and slot.capture(session_world).exploration.silvercrest_seen, "Silvercrest discovery is captured")
	# Alpha regression: a structurally valid but blocked primary must not strand the player.
	var alpha_safe: Dictionary = slot.capture(session_world)
	var alpha_blocked: Dictionary = alpha_safe.duplicate(true)
	alpha_blocked.player.position = [-101.0,2.0,190.0]
	_check(slot.validate(alpha_blocked,session_world) and not slot._safe_positions(alpha_blocked,session_world), "Alpha blocked save fixture is structurally valid")
	var alpha_backup_file := FileAccess.open(slot.path+".bak",FileAccess.WRITE)
	alpha_backup_file.store_string(JSON.stringify(alpha_safe))
	alpha_backup_file.close()
	var alpha_primary_file := FileAccess.open(slot.path,FileAccess.WRITE)
	alpha_primary_file.store_string(JSON.stringify(alpha_blocked))
	alpha_primary_file.close()
	_check(slot.load_world(session_world) and slot.message=="Backup restored" and country.meridian_activated, "Alpha blocked primary restores safe backup")
	await _frames(12)
	_check(slot.save_world(session_world) and slot._safe_positions(slot._read(slot.path+".bak",session_world),session_world), "Alpha saving after recovery preserves safe backup")
	alpha_primary_file = FileAccess.open(slot.path,FileAccess.WRITE)
	alpha_primary_file.store_string(JSON.stringify(alpha_blocked))
	alpha_primary_file.close()
	alpha_backup_file = FileAccess.open(slot.path+".bak",FileAccess.WRITE)
	alpha_backup_file.store_string(JSON.stringify(alpha_blocked))
	alpha_backup_file.close()
	var alpha_before: Vector3 = touch_player.global_position
	_check(not slot.load_world(session_world) and touch_player.global_position==alpha_before and country.meridian_activated, "Alpha two blocked snapshots leave live world unchanged")
	session.show_journal(-1)
	_check(session.menu_state=="journal" and session.detail.text.contains(session.language.label(country.MERIDIAN_RETURN_TEXT)) and session.detail.text.contains(session.language.label("Current alpha story milestone reached. You can continue exploring.")), "Alpha journal opens latest clue and milestone")
	session.show_journal(0)
	_check(session.detail.text.contains(session.language.label(country.journal_entries()[0])) and session.detail.text.contains(session.language.label("Current alpha story milestone reached. You can continue exploring.")), "Alpha journal still navigates earlier clues")
	session.resume_game()
	# Quality budgets must only change rendering, not physics or progression.
	var perf_detail: MeshInstance3D = country.small_visual_details[0]
	var perf_solid := session_world.find_child("MeridianServerRack0",true,false) as MeshInstance3D
	var perf_batch := country.get_node_or_null("EmberwatchGrass") as MultiMeshInstance3D
	var perf_material := session_world._material(Color("#626360")) as ShaderMaterial
	device.set_options(0,2,1,false)
	device.apply(session_world)
	_check(country.small_visual_details.size()>0 and perf_detail.visibility_range_end==45.0 and perf_detail.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Performance low limits small decoration range and shadows")
	_check(perf_batch.visibility_range_end==95.0 and perf_batch.multimesh.visible_instance_count==32, "Performance low limits distant understory")
	_check(perf_material.get_shader_parameter("surface_quality")==0 and session_world._material(Color("#123abc")).get_shader_parameter("surface_quality")==0, "Performance low applies to existing and newly created surface materials")
	_check(is_instance_valid(perf_solid) and perf_solid.visibility_range_end==0.0 and not country_space.intersect_ray(meridian_rack_ray).is_empty() and country.meridian_activated, "Performance low preserves solid furniture and story state")
	device.set_options(1,2,1,false)
	device.apply(session_world)
	_check(perf_detail.visibility_range_end==85.0 and perf_batch.visibility_range_end==145.0 and perf_material.get_shader_parameter("surface_quality")==1, "Performance balanced restores intermediate visual budgets")
	device.set_options(2,2,1,false)
	device.apply(session_world)
	_check(perf_detail.visibility_range_end==140.0 and perf_detail.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON and perf_batch.visibility_range_end==230.0 and perf_material.get_shader_parameter("surface_quality")==2, "Performance high restores distant detail and material quality")
	var lighting_clock = session_world.world_clock
	var lighting_hour: float = lighting_clock.hour
	var lighting_cloud: float = lighting_clock.cloud_cover
	var lighting_fog: float = lighting_clock.weather_fog
	lighting_clock.cloud_cover = 0.0
	lighting_clock.weather_fog = 0.0
	lighting_clock.set_hour(12.0)
	var lighting_noon: Color = lighting_clock.sun.light_color
	var lighting_noon_haze: float = lighting_clock.environment.fog_density
	lighting_clock.set_hour(lighting_clock.sunset_hour()-0.5)
	_check(lighting_clock.golden_hour_strength>0.5 and lighting_clock.sun.light_color.b<lighting_noon.b and lighting_clock.environment.fog_density>lighting_noon_haze, "Lighting clear golden hour is warmer and hazier")
	lighting_clock.cloud_cover = 1.0
	lighting_clock._apply()
	_check(lighting_clock.golden_hour_strength<0.2 and lighting_clock.sun.light_color.b>lighting_clock.sun.light_color.r, "Lighting overcast attenuates golden warmth")
	lighting_clock.weather_fog = 1.0
	lighting_clock._apply()
	_check(lighting_clock.environment.fog_density>=0.05 and is_zero_approx(lighting_clock.environment.fog_sun_scatter), "Lighting dense fog overrides clear atmospheric haze")
	lighting_clock.cloud_cover = 0.0
	lighting_clock.weather_fog = 0.0
	lighting_clock.set_hour(12.0)
	lighting_clock.set_atmosphere_quality(0)
	_check(is_zero_approx(lighting_clock.environment.fog_sun_scatter) and is_equal_approx(lighting_clock.environment.fog_density,lighting_noon_haze), "Lighting low disables sun scattering but preserves fog")
	lighting_clock.set_atmosphere_quality(2)
	_check(lighting_clock.environment.fog_sun_scatter>0.3 and is_equal_approx(lighting_clock.environment.fog_density,lighting_noon_haze), "Lighting high restores sun scattering")
	var grade_env: Environment = lighting_clock.environment
	_check(grade_env.adjustment_enabled and is_equal_approx(grade_env.adjustment_saturation,0.95) and grade_env.adjustment_contrast>1.05, "Clear midday grade adds mild contrast and restrained saturation")
	var noon_grade_contrast: float = grade_env.adjustment_contrast
	lighting_clock.set_atmosphere_quality(0)
	_check(grade_env.adjustment_contrast>1.0 and grade_env.adjustment_contrast<noon_grade_contrast, "Low preset retains a gentler grade")
	lighting_clock.set_atmosphere_quality(2)
	lighting_clock.set_hour(0.0)
	_check(grade_env.adjustment_brightness>1.04 and grade_env.adjustment_saturation<0.85, "Night grade preserves visibility with subdued colors")
	lighting_clock.set_hour(12.0)
	lighting_clock.cloud_cover = 1.0
	lighting_clock.weather_fog = 1.0
	lighting_clock._apply()
	_check(is_equal_approx(grade_env.adjustment_saturation,0.78) and is_equal_approx(grade_env.adjustment_contrast,0.98), "Dense fog grade avoids excessive contrast")
	lighting_clock.cloud_cover = 0.0
	lighting_clock.weather_fog = 0.0
	lighting_clock.set_hour(lighting_clock.sunset_hour()-0.5)
	_check(grade_env.adjustment_saturation>0.90 and grade_env.adjustment_saturation<=1.0 and grade_env.adjustment_brightness>=0.98, "Golden hour grade remains bounded")
	lighting_clock.cloud_cover = lighting_cloud
	lighting_clock.weather_fog = lighting_fog
	lighting_clock.set_hour(lighting_hour)
	var terrain_material: ShaderMaterial = session_world.terrain_surface_material()
	var terrain_regions := ["NorthstarHighlandTerrain","WesternRidgeTerrain","NorthernValleyTerrain","GreywaterTerrain","BlackpineTerrain","AshfallTerrain","CinderTerrain","EmberwatchTerrain","MeridianTerrain"]
	var terrain_shared := 0
	for region in terrain_regions:
		var terrain_node := country.get_node_or_null(region) as MeshInstance3D
		if terrain_node != null and terrain_node.mesh.surface_get_material(0)==terrain_material:
			terrain_shared += 1
	_check(terrain_shared==9 and int(terrain_material.get_shader_parameter("surface_kind"))==9, "Terrain regions share vertex-coloured weather material")
	_check(session_world.terrain_surface_material()==terrain_material and session_world.materials.values().has(terrain_material), "Terrain material is cached and registered")
	session_world.set_surface_quality(0)
	_check(int(terrain_material.get_shader_parameter("surface_quality"))==0, "Terrain material follows Low quality")
	session_world.set_surface_quality(2)
	_check(int(terrain_material.get_shader_parameter("surface_quality"))==2, "Terrain material restores High quality")
	session_world.weather._apply()
	_check(is_equal_approx(float(terrain_material.get_shader_parameter("weather_wetness")),session_world.weather.wetness) and is_equal_approx(float(terrain_material.get_shader_parameter("snow_cover")),session_world.weather.snow_cover), "Terrain material receives weather state")
	session_world.climate.refresh()
	_check(float(terrain_material.get_shader_parameter("climate_grass_amount"))>0.0, "Terrain material receives seasonal tint")
	_check(country.driving_surface_at(Vector2(country.meridian_road_x(-180),-180))=="gravel" and not country_space.intersect_ray(meridian_ground).is_empty(), "Terrain material leaves driving and collisions unchanged")
	for suffix in ["",".bak",".tmp",".bak.tmp"]:
		if FileAccess.file_exists(slot.path+suffix):
			DirAccess.remove_absolute(slot.path+suffix)
	session.queue_free()
	await process_frame
	print("Prototype smoke: ", failures.size(), " failures")
	quit(0 if failures.is_empty() else 1)
