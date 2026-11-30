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
	_check(world.traffic_signs.sign_count == 6, "Six US-inspired road signs constructed")
	_check(world.traffic_signs.yield_count==2 and world.traffic_signs.speed_limit_count==2 and world.traffic_signs.DISTRICT_SPEED_LIMIT_KMH==30, "Two yield and two metric speed limit signs")
	var sign_texts: Array[String] = []
	for sign_node in world.traffic_signs.get_children():
		for part in sign_node.get_children():
			if part is Label3D:
				sign_texts.append(part.text)
	_check(sign_texts.count("YIELD")==2 and sign_texts.count("SPEED")==2 and sign_texts.count("LIMIT")==2 and sign_texts.count("30")==2 and sign_texts.count("km/h")==2, "English road sign lettering and metric units present")
	_check(world.traffic_signs.crossing_count==2 and world.traffic_signs.crossing_posts.size()==2 and sign_texts.count("PED")==2 and sign_texts.count("XING")==2, "Two pedestrian crossing warning signs with English lettering")
	var crossing_placement_ok := true
	for warning in world.traffic_signs.crossing_posts:
		var approach: Vector3 = -warning.transform.basis.z
		var crossing_z := -36.5 if warning.position.z<0.0 else 36.5
		var crossing := Vector3(warning.position.x,warning.position.y,crossing_z)
		var ahead: float = (crossing-warning.position).dot(approach)
		crossing_placement_ok = crossing_placement_ok and is_equal_approx(ahead,8.0) and not world.road_network.is_road(Vector2(warning.position.x,warning.position.z)) and warning.find_children("*","CollisionObject3D",true,false).is_empty()
		for other in world.traffic_signs.get_children():
			if other!=warning:
				crossing_placement_ok = crossing_placement_ok and warning.position.distance_to(other.position)>1.5
	_check(crossing_placement_ok, "Crossing warnings face approaching drivers and stay clear of existing signs and road")
	var roads = world.get_node_or_null("RoadNetwork")
	_check(roads != null, "Connected road network exists")
	if roads != null:
		_check(roads.junctions.size() == 6 and roads.edges.size() == 7, "Six junctions and seven connected edges")
		_check(roads.edge_street_name("north_main","south_main")=="Main Street" and roads.edge_street_name("south_main","north_main")=="Main Street" and roads.edge_street_name("north_west","south_east")=="", "Street names are direction independent and reject nonexistent edges")
		_check(roads.junction_street_names("north_west")==["Alder Avenue","North Street"] and roads.junction_street_names("south_east")==["Pine Avenue","South Street"] and roads.junction_street_names("missing").is_empty(), "Junction street names come from current graph")
		_check(world.traffic_signs.street_post_count==6 and world.traffic_signs.street_board_count==12 and world.traffic_signs.street_posts.size()==6, "Six junction street posts with twelve boards")
		var street_labels_ok := true
		var street_verges_ok := true
		for street_id in roads.junctions:
			var street_post: Node3D = world.traffic_signs.street_posts[street_id]
			var street_names: Array[String] = roads.junction_street_names(street_id)
			for i in range(2):
				var street_board := street_post.get_node("VerticalStreet" if i==0 else "HorizontalStreet")
				street_labels_ok = street_labels_ok and street_board.get_child_count()==2
				for street_label in street_board.get_children():
					street_labels_ok = street_labels_ok and street_label is Label3D and street_label.text==street_names[i]
			var point := Vector2(street_post.position.x,street_post.position.z)
			street_verges_ok = street_verges_ok and not roads.is_road(point) and street_post.find_children("*","CollisionObject3D",true,false).is_empty()
		_check(street_labels_ok, "All street boards are named on both sides")
		_check(street_verges_ok, "Street posts stay off asphalt and add no driving colliders")
		_check(roads.connected("north_west","south_east") and roads.connected("south_west","north_east") and not roads.connected("missing","north_main"), "Road graph connects both residential loops")
		_check(roads.is_road(Vector2(0,0)) and roads.is_road(Vector2(38,0)) and roads.is_road(Vector2(-38,0)) and roads.is_road(Vector2(20,43)) and roads.is_road(Vector2(-20,-43)), "Main and side streets have continuous asphalt")
		_check(not roads.is_road(Vector2(15,0)) and not roads.is_road(Vector2(51,0)), "Residential plots remain outside road surface")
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
		for batch in [horizon_pines,horizon_broadleaf]:
			for i in range(batch.multimesh.instance_count):
				var p: Vector3 = batch.multimesh.get_instance_transform(i).origin
				if absf(p.x)<=85.0 and p.z>=-55.0 and p.z<=405.0:
					outside = false
		_check(outside, "Horizon woodland stays outside playable rectangle")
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
	var npc_count: int = world.pedestrians.size()
	_check(npc_count == 15, "Fifteen civilian NPCs spawned")
	var identities: Dictionary = {}
	var routes_valid := true
	for npc in world.pedestrians:
		identities[npc.identity_id] = npc.display_name
		for point in npc.route:
			if npc.stationary_clerk:
				if not world.country.CEDAR_MARKET_SITE.has_point(Vector2(point.x,point.z)) and not world.country.SERVICE_SHOP_SITE.has_point(Vector2(point.x,point.z)) and not world.country.WORKSHOP_SITE.has_point(Vector2(point.x,point.z)):
					routes_valid = false
			elif npc.rural_resident:
				if not world.country.CEDAR_WEST_WALK.has_point(Vector2(point.x,point.z)) and not world.country.CEDAR_EAST_WALK.has_point(Vector2(point.x,point.z)):
					routes_valid = false
			elif npc.has_daily_schedule:
				if (absf(absf(point.x)-43.05)>0.01 and absf(absf(point.x)-32.95)>0.01) or absf(point.z)>34.1:
					routes_valid = false
			elif absf(absf(point.x) - 5.15) > 0.01 or absf(point.z) > 38.1:
				routes_valid = false
	_check(identities.size() == 15, "Pedestrians have unique identities")
	_check(routes_valid, "Pedestrian waypoints stay on sidewalks")
	_check(world.traffic.size() == 3, "Three traffic vehicles spawned")
	if world.traffic.size() != 3:
		quit(1)
		return
	var north = world.traffic[0]
	var south = world.traffic[1]
	_check(north.route.get_baked_length()>200.0 and south.route.get_baked_length()>200.0 and north.route.get_point_position(0).is_equal_approx(north.route.get_point_position(north.route.point_count-1)) and south.route.get_point_position(0).is_equal_approx(south.route.get_point_position(south.route.point_count-1)), "Both cars have closed district routes")
	var all_on_road := true
	for npc_car in world.traffic:
		for point in npc_car.route.get_baked_points():
			if world.country.driving_surface_at(Vector2(point.x,point.z))!="asphalt":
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
	player.touch_move = Vector2.ZERO
	player.touch_sprint = false
	await _frames(30)
	_check(player.avatar.blend < 0.1, "Avatar returns toward idle")
	var jump_start: float = player.position.y
	player.jump_requested = true
	await _frames(15)
	_check(player.position.y > jump_start + 0.3, "Jump raises player")
	await _frames(90)
	_check(player.is_on_floor(), "Player lands after jumping")
	player.position = Vector3(8.0, 0.1, -27.0)
	player.velocity = Vector3.ZERO
	await _frames(20)
	player.touch_move = Vector2(1, 0)
	await _frames(90)
	player.touch_move = Vector2.ZERO
	_check(player.position.x < 10.0, "House collision stops movement")
	_check(world.infill_homes.size()==4, "Four additional urban homes are constructed")
	var infill_clear := true
	var infill_collisions := true
	var infill_meshes := 0
	var infill_statics := 0
	var infill_windows := 0
	var infill_space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var infill_actor_exclusions: Array[RID] = []
	for moving_body in world.find_children("*","CharacterBody3D",true,false):
		infill_actor_exclusions.append(moving_body.get_rid())
	for home in world.infill_homes:
		infill_meshes += int(home.meshes)
		infill_statics += int(home.static_bodies)
		infill_windows += int(home.windows)
		var center: Vector3 = home.center
		var facing: int = home.facing
		var wall: MeshInstance3D = home.wall
		var walk: MeshInstance3D = home.walkway
		var walk_box: BoxMesh = walk.mesh
		var walk_end := absf(walk.global_position.x)+walk_box.size.x*0.5
		var infill_walk_start := absf(walk.global_position.x)-walk_box.size.x*0.5
		infill_clear = infill_clear and absf(center.x)==26.5 and absf(center.z)==20.0 and signf(center.x)==float(facing) and absf(walk_box.size.x-1.5)<0.001 and infill_walk_start<32.0 and walk_end>32.0 and walk_end<34.0
		# Actual static wall must be hit from the sidewalk; the lane and sidewalk remain clear.
		var infill_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(float(facing)*33.8,1.5,center.z),center+Vector3(0,1.5,0),1)
		infill_wall_ray.collide_with_bodies = true
		infill_wall_ray.exclude = infill_actor_exclusions
		var wall_hit := infill_space.intersect_ray(infill_wall_ray)
		infill_collisions = infill_collisions and not wall_hit.is_empty() and wall_hit.get("collider") in wall.get_parent().get_children()
		# Test the whole sidewalk corridor, not just its center line.
		# The NPC capsule radius is 0.25 m and height 1.75 m.
		var corridor := BoxShape3D.new()
		corridor.size = Vector3(0.7,1.75,13.2)
		var sidewalk_query := PhysicsShapeQueryParameters3D.new()
		sidewalk_query.shape = corridor
		sidewalk_query.transform = Transform3D(Basis.IDENTITY,Vector3(float(facing)*32.95,0.925,center.z))
		sidewalk_query.collision_mask = 1
		sidewalk_query.exclude = infill_actor_exclusions
		infill_clear = infill_clear and infill_space.intersect_shape(sidewalk_query,1).is_empty()
	_check(infill_clear, "Infill walkways connect to side sidewalks without entering road and preserve pedestrian lane")
	_check(infill_collisions, "All four infill houses have real wall collision")
	print("Infill geometry: meshes=%d static_bodies=%d windows=%d" % [infill_meshes,infill_statics,infill_windows])
	_check(infill_meshes==272 and infill_statics==4 and infill_windows==36, "Infill geometry stays within the authored four-house budget")
	var roof_size := Vector3(5.55,0.18,12.6)
	var roof_resource_count := 0
	for roof_color in [Color("#3d4247"),Color("#56514e")]:
		var roof_key := "%s|%s" % [str(roof_size),roof_color.to_html()]
		if world.box_meshes.has(roof_key) and world.box_meshes[roof_key] is BoxMesh:
			roof_resource_count += 1
	# Cedar Glen also builds its four homes with world._house(), parenting their
	# meshes directly to world. Count each authored district, not just city roofs.
	var infill_city_roofs := 0
	var infill_rural_roofs := 0
	var infill_city_gables := 0
	var infill_rural_gables := 0
	var infill_roof_resources: Array[Mesh] = []
	var infill_gable_resources: Array[Mesh] = []
	var infill_roofs_shared := true
	for mesh_node in world.get_children():
		if not mesh_node is MeshInstance3D:
			continue
		var infill_rural_mesh: bool = mesh_node.position.x < -80.0
		if mesh_node.mesh is BoxMesh and mesh_node.mesh.size.is_equal_approx(roof_size):
			if infill_rural_mesh:
				infill_rural_roofs += 1
			else:
				infill_city_roofs += 1
			infill_roofs_shared = infill_roofs_shared and mesh_node.mesh in world.box_meshes.values()
			if not mesh_node.mesh in infill_roof_resources:
				infill_roof_resources.append(mesh_node.mesh)
		elif mesh_node.mesh in world.gable_meshes.values():
			if infill_rural_mesh:
				infill_rural_gables += 1
			else:
				infill_city_gables += 1
			if not mesh_node.mesh in infill_gable_resources:
				infill_gable_resources.append(mesh_node.mesh)
	print("House mesh cache: city roofs=%d rural roofs=%d city gables=%d rural gables=%d used roof resources=%d used gable resources=%d cached gables=%d" % [infill_city_roofs,infill_rural_roofs,infill_city_gables,infill_rural_gables,infill_roof_resources.size(),infill_gable_resources.size(),world.gable_meshes.size()])
	_check(roof_resource_count==2 and infill_city_roofs==36 and infill_rural_roofs==8 and infill_roofs_shared and infill_roof_resources.size()==2 and infill_city_gables==36 and infill_rural_gables==8 and infill_gable_resources.size()==12 and world.gable_meshes.size()==12, "City and Cedar Glen houses share two roof meshes and twelve gable meshes across 44 panels and 44 gables")
	var garden_root: Node3D = world.infill_garden_root
	var garden_beds := 0
	var garden_shrubs := 0
	var garden_batches := 0
	var garden_bounds_ok := true
	var garden_shared_ok := true
	for garden_child in garden_root.get_children():
		if garden_child is MeshInstance3D:
			garden_beds += 1
			var garden_bed_at: Vector3 = garden_child.position
			var garden_bed_mesh: BoxMesh = garden_child.mesh
			garden_bounds_ok = garden_bounds_ok and absf(garden_bed_at.x)+garden_bed_mesh.size.x*0.5<32.0 and absf(garden_bed_at.x)-garden_bed_mesh.size.x*0.5>21.0
			for garden_home in world.infill_homes:
				var garden_house_at: Vector3 = garden_home.center
				if signf(garden_house_at.x)==signf(garden_bed_at.x):
					garden_bounds_ok = garden_bounds_ok and absf(garden_house_at.z-garden_bed_at.z)-garden_bed_mesh.size.z*0.5>6.35
		elif garden_child is MultiMeshInstance3D:
			garden_batches += 1
			var garden_group: MultiMesh = garden_child.multimesh
			garden_shrubs += garden_group.instance_count
			garden_shared_ok = garden_shared_ok and garden_group.mesh.material in world.shrub_materials.values() and garden_group.mesh.material in world.landscape.foliage_materials
			for garden_i in range(garden_group.instance_count):
				var garden_transform := garden_group.get_instance_transform(garden_i)
				var garden_radius := 0.34*garden_transform.basis.get_scale().x
				garden_bounds_ok = garden_bounds_ok and absf(garden_transform.origin.x)+garden_radius<32.0
				for garden_home in world.infill_homes:
					var garden_house_at: Vector3 = garden_home.center
					if signf(garden_house_at.x)==signf(garden_transform.origin.x):
						garden_bounds_ok = garden_bounds_ok and absf(garden_house_at.z-garden_transform.origin.z)-garden_radius>6.35
	_check(garden_beds==8 and garden_shrubs==24 and garden_batches==2, "Eight residential planting beds and 24 shrubs use two batches")
	_check(garden_bounds_ok and garden_root.find_children("*","CollisionObject3D",true,false).is_empty(), "Residential gardens remain off sidewalks and house footprints")
	_check(garden_shared_ok, "Residential shrubs reuse existing seasonal foliage materials")
	# Preserve every original Main Street shrub transform and material.
	var main_shrub_expected: Array[Array] = [[],[],[],[]]
	for main_shrub_row in range(4):
		var main_shrub_z := -31.0+19.0*main_shrub_row
		for main_shrub_side in [-1,1]:
			for main_shrub_offset in [-3.4,3.4]:
				for main_shrub_j in range(3):
					var main_shrub_expected_index := (0 if main_shrub_side<0 else 2)+main_shrub_j%2
					var main_shrub_pos := Vector3(float(main_shrub_side)*8.75,0.28,main_shrub_z+(0.0 if main_shrub_side<0 else 4.0)+float(main_shrub_offset)-0.82+main_shrub_j*0.82)
					main_shrub_expected[main_shrub_expected_index].append(main_shrub_pos)
	var main_shrub_total := 0
	var main_shrub_ok: bool = world.main_garden_batches.get_child_count()==4
	for main_shrub_index in range(4):
		var main_shrub_node := world.main_garden_batches.get_node_or_null("Shrubs_%d" % main_shrub_index) as MultiMeshInstance3D
		if main_shrub_node==null:
			main_shrub_ok = false
			continue
		var main_shrub_group: MultiMesh = main_shrub_node.multimesh
		var main_shrub_color := Color("#536944") if main_shrub_index%2==0 else Color("#40563d")
		main_shrub_total += main_shrub_group.instance_count
		main_shrub_ok = main_shrub_ok and main_shrub_group.instance_count==main_shrub_expected[main_shrub_index].size() and main_shrub_group.mesh==world.garden_shrub_meshes[main_shrub_color] and main_shrub_group.mesh.material==world.shrub_materials[main_shrub_color]
		for main_shrub_i in range(mini(main_shrub_group.instance_count,main_shrub_expected[main_shrub_index].size())):
			var main_shrub_transform := main_shrub_group.get_instance_transform(main_shrub_i)
			main_shrub_ok = main_shrub_ok and main_shrub_transform.origin.is_equal_approx(main_shrub_expected[main_shrub_index][main_shrub_i]) and main_shrub_transform.basis.is_equal_approx(Basis.IDENTITY)
	_check(main_shrub_ok and main_shrub_total==48 and world.main_garden_batches.find_children("*","CollisionObject3D",true,false).is_empty(), "All 48 original Main Street shrubs preserve transforms and colors in four batches")
	var main_shrub_resources_ok: bool = world.garden_shrub_meshes.size()==2
	for main_shrub_variant in range(2):
		var main_shrub_infill := world.infill_garden_root.get_node_or_null("Shrubs_%d" % main_shrub_variant) as MultiMeshInstance3D
		var main_shrub_infill_color := Color("#536944") if main_shrub_variant==0 else Color("#40563d")
		main_shrub_resources_ok = main_shrub_resources_ok and main_shrub_infill!=null and main_shrub_infill.multimesh.mesh==world.garden_shrub_meshes[main_shrub_infill_color]
	_check(main_shrub_resources_ok, "Main Street and infill gardens share exactly two shrub meshes")
	var car = world.get_node_or_null("TestCar")
	_check(car != null, "Test vehicle exists")
	if car != null:
		_check(not world.interact_vehicle(), "Vehicle entry rejected at distance")
		# Retain the original isolated driving fixture on the main road.
		car.global_position = Vector3(2.15,0.02,26.0)
		await _frames(3)
		player.global_position = car.to_global(Vector3(-1.65, 0.05, 0))
		player.velocity = Vector3.ZERO
		await _frames(8)
		_check(world.interact_vehicle() and player.driving and car.occupied and car.camera.current, "Enter vehicle and switch camera")
		_check(car.driver_camera != null and car.steering_wheel != null and car.speed_display != null, "Cockpit components present")
		car.toggle_view()
		_check(car.cockpit_view and car.driver_camera.current, "Driver camera active")
		car.toggle_view()
		_check(not car.cockpit_view and car.camera.current, "Chase camera restored")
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
		car.toggle_headlights()
		_check(not car.headlights_on and not car.headlamps[0].visible, "Headlights switch off")
		var car_start: Vector3 = car.global_position
		car.drive_axis = Vector2(0, -1)
		await _frames(60)
		_check(car.speed > 3.0 and car.global_position.distance_to(car_start) > 1.0, "Vehicle accelerates and moves")
		_check(car.speed_display.text == "%d km/h" % roundi(absf(car.speed) * 3.6), "Cockpit speed display follows speed")
		_check(not world.interact_vehicle() and player.driving, "Moving vehicle blocks exit")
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
	_check(not world.greeting_message.contains(" / "), "Greeting displays one language only")
	world.refresh_hud()
	_check(world.dialogue_panel.visible and world.dialogue_label.text==world.greeting_message and world.dialogue_label.text.begins_with(walker.display_name+":") and not world.hud.text.contains(world.greeting_message), "Dedicated subtitle displays named speaker without duplicating HUD")
	world.clear_dialogue()
	_check(not world.dialogue_panel.visible and world.dialogue_label.text.is_empty() and world.greeting_remaining==0.0, "Clearing transient dialogue hides subtitle")
	walker.greeting_count = 2
	_check(walker.conversation_topic(12.0,false)=="A little maintenance goes a long way.", "Mechanic repeat conversation reflects occupation")
	walker.greeting_count = 3
	_check(walker.conversation_topic(12.0,true)!=walker.conversation_topic(12.0,false), "Conversation responds to current rain")
	walker.greeting_count = 4
	_check(walker.conversation_topic(8.0,false)!=walker.conversation_topic(21.0,false), "Conversation responds to time of day")
	walker.greeting_count = 5
	_check(walker.conversation_topic(12.0,false)=="Pineway Workshop can upgrade your car.", "Fourth repeat topic gives a useful local service tip")
	var mapped_tips := true
	var mapped_ids: Array[String] = []
	for tip_npc in world.pedestrians:
		var destination_id: String = tip_npc.local_tip_destination()
		if not destination_id.is_empty():
			mapped_tips = mapped_tips and world.PUBLIC_DESTINATIONS.has(destination_id)
			if not mapped_ids.has(destination_id):
				mapped_ids.append(destination_id)
	_check(mapped_tips and mapped_ids.size()==4, "NPC directions point only at existing mapped services")
	walker.greeting_count = 4
	walker.pause_remaining = 0.0
	_check(world.track_place("fuel") and world.greet_pedestrian() and world.suggested_place_id=="workshop" and world.tracked_place_id=="fuel" and world.greeting_message.contains(world.language.label("NPC recommendation")), "NPC tip provides directions without replacing active navigation")
	world.clear_place_navigation()
	world.clear_dialogue()
	var tip_keys: Array[String] = []
	var tips_localized := true
	for tip_npc in world.pedestrians:
		var tip: String = tip_npc.local_tip()
		if not tip_keys.has(tip):
			tip_keys.append(tip)
		tips_localized = tips_localized and world.language.CZECH.has(tip)
	_check(tips_localized and tip_keys.size()==6, "All civilian roles have localized tips about six real activities")
	walker.greeting_count = 6
	_check(walker.conversation_topic(12.0,false)=="A little maintenance goes a long way.", "Conversation cycle returns to occupation after local tip")
	walker.greeting_count = 1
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
	_check(clock.street_lights.size()==15, "Fifteen street lamps registered")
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
	clock.observer_position = Vector3(-42,2,0)
	clock._update_lamp_budget()
	_check(clock.active_lamp_count()==clock.MAX_ACTIVE_LAMPS and clock.street_lights[7].visible and not clock.street_lights[12].visible, "Nearest street lamps obey active light budget")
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
	weather.wetness = 0.0
	weather._apply()
	car.set_brake_upgrade(true)
	car.set_occupied(true)
	car.global_position = Vector3(0,0.02,20)
	car.rotation.y = 0.0
	car.speed = 0.0
	await _frames(3)
	car.speed = 10.0
	car.brake = true
	var sport_brake_origin: Vector3 = car.global_position
	var sport_brake_impacts: int = car.impact_count
	await _frames(120)
	var sport_brake_distance: float = car.global_position.distance_to(sport_brake_origin)
	_check(absf(car.speed)<0.05 and car.impact_count==sport_brake_impacts and sport_brake_distance<stopping_distances[0]*0.9 and sport_brake_distance>2.0, "Sport brakes shorten actual dry stopping distance")
	print("Sport brake stopping distance at 36 km/h: ",sport_brake_distance)
	car.set_brake_upgrade(false)
	weather.wetness = 0.9
	weather._apply()
	var spray_old_speed: float = car.speed
	car.speed = 12.0
	car.set_road_conditions(1.0,0.0,0.0,"asphalt")
	car.set_rain_visuals(1.0,8.0)
	_check(car.paint_wetness>0.99 and car.palette[car.body_color].roughness<0.25, "Rain wets vehicle paint and reduces roughness")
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
	var invalid: Dictionary = original.duplicate(true)
	invalid.version = 99
	_check(not save.validate(invalid,world), "Unsupported save version rejected")
	invalid = original.duplicate(true)
	invalid.player.position = [15.0,0.05,-31.0]
	_check(save.validate(invalid,world) and not save._safe_positions(invalid,world), "Saved location inside building rejected before mutation")
	for suffix in ["",".bak",".tmp"]:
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
	session.start_new()
	await _frames(30)
	_check(not paused and session.menu_state=="playing" and session.save_authorized and not session.overlay.visible, "New game resumes world and authorizes empty slot")
	_check(slot.save_world(session_world), "Session creates an isolated save")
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
	session.request_continue()
	await _frames(8)
	_check(session.menu_state=="playing" and session.save_authorized and not paused and absf(session_world.world_clock.hour-saved_hour)<0.05, "Continue loads and authorizes existing world")
	session_world.world_clock.set_hour(12.0)
	session.autosave_elapsed = session.AUTOSAVE_SECONDS
	await _frames(15)
	_check(session.autosave_elapsed<1.0 and absf(float(slot._read(slot.path,session_world).clock.hour)-12.0)<0.05, "Autosave writes at a safe point")
	session.pause_game()
	session.confirm_title()
	_check(paused and session.menu_state=="confirm_title", "Return to title requires confirmation")
	session.resume_game()
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(slot.path+suffix):
			DirAccess.remove_absolute(slot.path+suffix)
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
	var sun: DirectionalLight3D = session_world.get_node("Sun")
	var grass: MultiMeshInstance3D = session_world.landscape.get_node("VergeGrass")
	_check(not sun.shadow_enabled and grass.multimesh.visible_instance_count==120 and session_world.weather.rain.amount==100 and session_world.weather.snow.amount==60, "Low quality reduces actual graphics budgets")
	_check(session_world.world_clock.active_lamp_budget==3 and Engine.max_fps==30 and is_equal_approx(session_world.player.look_sensitivity,0.65), "Low preset and input choices applied")
	_check(session_world.weather.snow_cover==snow_before and session_world.world_clock.day==graphics_day_before, "Graphics settings do not change simulation state")
	var restored = session.DeviceSettingsScript.new()
	restored.path = device.path
	restored.load_preferences()
	_check(restored.quality==0 and restored.fps_option==0 and restored.sensitivity==0, "Device settings persist across recreation")
	_check(not restored.set_options(3,0,0) and restored.quality==0, "Invalid device settings rejected")
	session.change_device_options(1,1,2)
	_check(sun.shadow_enabled and is_equal_approx(sun.directional_shadow_max_distance,55.0) and grass.multimesh.visible_instance_count==280 and horizon_batch.multimesh.visible_instance_count==80 and Engine.max_fps==60, "Balanced settings apply intermediate budget")
	session.change_device_options(2,2,1)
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
	var move_start := Vector2(touch_view.x*0.2,touch_view.y*0.6)
	var move_end := move_start+Vector2(0,-85.0*mobile.layout_scale(touch_view))
	_screen_touch(mobile,10,move_start,true)
	_screen_drag(mobile,10,move_end,move_end-move_start)
	_check(touch_player.touch_move.y< -0.95 and session_world.move_finger==10, "Touch drag produces full movement axis")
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
	_check(country!=null and country.landmark_names.size()==28 and country.tree_count==24, "Twenty-eight country landmarks and batched trees constructed")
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
	_check(country.SOUTH_END==400.0 and country.AREA==80000.0 and country.southwood_tree_count==48 and country.southwood_rock_count==36, "Southwood expands playable terrain and adds 48 trees")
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
	var pile_ray := PhysicsRayQueryParameters3D.create(Vector3(-13,5,305),Vector3(-13,-1,305),4)
	var pile_hit: Dictionary = country_space.intersect_ray(pile_ray)
	_check(not pile_hit.is_empty() and pile_hit.position.y-country.quarry_height(-13,305)>1.0, "Aggregate pile has physical ground collision")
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
	_check(country.driving_surface_at(Vector2(0,100))=="asphalt" and country.driving_surface_at(Vector2(18,80))=="asphalt" and country.driving_surface_at(Vector2(21,80))=="concrete" and country.driving_surface_at(Vector2(-32,77.4))=="gravel" and country.driving_surface_at(Vector2(-32,100))=="soil" and country.driving_surface_at(Vector2(40,100))=="grass" and country.driving_surface_at(Vector2(34,120))=="concrete", "Rural surface classification matches authored ground")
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
	_check(journal_entries.has(country.ARCHIVE_TEXT) and journal_entries.has(country.CELLAR_TEXT) and journal_entries.size()<=13, "Journal includes found clues without duplicates")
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
	west_invalid.player.position = [-120.0,11.5,-10.0]
	_check(not slot.validate(west_invalid,session_world), "Save rejects coordinates outside L-shaped map")
	_check(is_equal_approx(country.north_valley_height(-110,320),country.west_ridge_height(-110,320)) and country.contains_position(Vector3(-110,6,290)), "Northern valley joins western ridge")
	var valley_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(-110,24,290),Vector3(-110,-1,290),4)
	var valley_ground_hit: Dictionary = country_space.intersect_ray(valley_ground_ray)
	_check(not valley_ground_hit.is_empty() and absf(valley_ground_hit.position.y-country.north_valley_height(-110,290))<0.03 and country.north_valley_tree_count==40, "Valley physical terrain and forest")
	_check(country.driving_surface_at(Vector2(country.north_valley_road_x(290),290))=="gravel", "Valley maintenance track surface")
	var valley_seam_height: float = country.north_valley_height(-110,320)
	var valley_seam_ray := PhysicsRayQueryParameters3D.create(Vector3(-110,valley_seam_height+1.0,321),Vector3(-110,valley_seam_height+1.0,319),1)
	_check(country_space.intersect_ray(valley_seam_ray).is_empty(), "Ridge to valley passage has no former boundary wall")
	var valley_x: float = country.north_valley_road_x(290)
	touch_player.global_position = Vector3(valley_x,country.north_valley_height(valley_x,290)+0.05,290)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var valley_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(valley_saved and slot.load_world(session_world) and touch_player.global_position.x< -90.0 and absf(touch_player.global_position.z-290.0)<1.0, "Valley elevated player position restores")
	_check(is_equal_approx(country.north_valley_height(-80,314),country.quarry_height(-80,314)), "Valley connector terrain meets quarry seam")
	_check(country.driving_surface_at(Vector2(-90,314))=="gravel" and country.driving_surface_at(Vector2(-40,314))=="gravel", "New connector has gravel surface on both sides")
	var link_level: float = country.valley_link_height(-80,314)
	var link_ray := PhysicsRayQueryParameters3D.create(Vector3(-84,link_level+1.2,314),Vector3(-76,link_level+1.2,314),1)
	_check(country_space.intersect_ray(link_ray).is_empty(), "Valley quarry opening has no old perimeter wall")
	var link_ground := PhysicsRayQueryParameters3D.create(Vector3(-78,24,314),Vector3(-78,-1,314),4)
	var link_hit: Dictionary = country_space.intersect_ray(link_ground)
	_check(not link_hit.is_empty() and absf(link_hit.position.y-country.quarry_height(-78,314))<0.03, "Link uses continuous physical terrain")
	_check(country.valley_cabin_wall_count==9 and is_equal_approx(country.north_valley_height(-126,286),country.VALLEY_CABIN_LEVEL), "Valley cabin on level terrain")
	var cabin_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-120,5.2,286),Vector3(-124,5.2,286),1)
	_check(country_space.intersect_ray(cabin_entry_ray).is_empty() and country.driving_surface_at(Vector2(-119,286))=="gravel", "Forest cabin entrance and path remain open")
	var cabin_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-129,5.5,286),Vector3(-131,5.5,286),1)
	_check(not country_space.intersect_ray(cabin_wall_ray).is_empty(), "Forest cabin has physical wall")
	country.set_nature_quality(0)
	var valley_grass: MultiMeshInstance3D = country.get_node("ValleyGrass")
	var valley_shrubs: MultiMeshInstance3D = country.get_node("ValleyShrubs")
	_check(country.valley_understory_count==192 and valley_grass.multimesh.visible_instance_count==48 and valley_shrubs.multimesh.visible_instance_count==16, "Valley foliage respects low quality budget")
	country.set_nature_quality(2)
	_check(valley_grass.multimesh.visible_instance_count==144 and valley_shrubs.multimesh.visible_instance_count==48, "Valley foliage restores high quality budget")
	_check(is_equal_approx(country.north_valley_height(-94,274),country.VALLEY_CAMP_LEVEL) and country.driving_surface_at(Vector2(-106,274))=="gravel", "Valley camp level site and access")
	var camp_near := Vector3(-94,3.25,274.7)
	country.west_relay_found = false
	_check(not country.read_valley_camp(camp_near,true), "Camp log requires western relay")
	country.west_relay_found = true
	_check(not country.read_valley_camp(camp_near,false) and country.read_valley_camp(camp_near,true) and not country.read_valley_camp(camp_near,true), "Camp clue is on-foot and collectible once")
	_check(country.journal_entries().has(country.VALLEY_CAMP_TEXT) and not country.valley_camp_note_mesh.visible, "Camp log adds fourteenth clue and hides collected note")
	touch_player.global_position = camp_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var camp_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(camp_saved and slot.load_world(session_world) and country.valley_camp_found and country.valley_camp_remaining==0.0 and not country.valley_camp_note_mesh.visible, "Camp log persists across save and restore")
	var camp_invalid: Dictionary = slot.capture(session_world)
	camp_invalid.exploration.west_relay_found = false
	_check(not slot.validate(camp_invalid,session_world), "Save rejects camp log without western relay")
	_check(is_equal_approx(country.waterworks_height(-112,260),country.north_valley_height(-112,260)) and country.contains_position(Vector3(-112,2,240)), "Waterworks district joins valley seam")
	var waterworks_ray := PhysicsRayQueryParameters3D.create(Vector3(-127,24,222),Vector3(-127,-1,222),4)
	var waterworks_hit: Dictionary = country_space.intersect_ray(waterworks_ray)
	_check(not waterworks_hit.is_empty() and absf(waterworks_hit.position.y-country.WATERWORKS_LEVEL)<0.03 and country.waterworks_wall_count==6 and country.waterworks_rock_count==32, "Waterworks physical terrain and building shell")
	var waterworks_seam_height: float = country.waterworks_height(-112,260)
	var waterworks_seam_ray := PhysicsRayQueryParameters3D.create(Vector3(-112,waterworks_seam_height+1.2,261),Vector3(-112,waterworks_seam_height+1.2,259),1)
	_check(country_space.intersect_ray(waterworks_seam_ray).is_empty() and country.driving_surface_at(Vector2(country.waterworks_road_x(240),240))=="gravel", "Waterworks access is open and gravel")
	var waterworks_x: float = country.waterworks_road_x(240)
	touch_player.global_position = Vector3(waterworks_x,country.waterworks_height(waterworks_x,240)+0.05,240)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var waterworks_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(waterworks_saved and slot.load_world(session_world) and touch_player.global_position.x< -90.0 and absf(touch_player.global_position.z-240.0)<1.0, "Waterworks district position restores")
	var waterworks_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-119,3.6,222),Vector3(-124,3.6,222),1)
	_check(country_space.intersect_ray(waterworks_entry_ray).is_empty() and country.waterworks_pump_count==2, "Waterworks doorway and central aisle are open")
	var receiver_near := Vector3(-129.6,2.45,222)
	country.valley_camp_found = false
	_check(not country.inspect_waterworks(receiver_near,true), "Receiver requires camp log")
	country.valley_camp_found = true
	_check(not country.inspect_waterworks(receiver_near,false) and country.inspect_waterworks(receiver_near,true) and not country.inspect_waterworks(receiver_near,true), "Waterworks receiver collectible once on foot")
	_check(country.journal_entries().has(country.WATERWORKS_TEXT), "Waterworks receiver adds fifteenth clue")
	touch_player.global_position = receiver_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var receiver_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(receiver_saved and slot.load_world(session_world) and country.waterworks_record_found and country.waterworks_record_remaining==0.0, "Receiver clue and indoor position persist")
	var receiver_invalid: Dictionary = slot.capture(session_world)
	receiver_invalid.exploration.valley_camp_found = false
	_check(not slot.validate(receiver_invalid,session_world), "Save rejects receiver clue without camp log")
	_check(is_equal_approx(country.reservoir_height(-118,200),country.waterworks_height(-118,200)) and country.contains_position(Vector3(-99,2.3,170)), "Reservoir district joins waterworks seam")
	var reservoir_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(-124,24,165),Vector3(-124,-1,165),4)
	var reservoir_ground_hit: Dictionary = country_space.intersect_ray(reservoir_ground_ray)
	_check(not reservoir_ground_hit.is_empty() and reservoir_ground_hit.position.y<country.RESERVOIR_LEVEL and country.reservoir_reed_count==64, "Reservoir water above physical basin and reed batch")
	var reservoir_edge_ray := PhysicsRayQueryParameters3D.create(Vector3(-106,3.1,165),Vector3(-114,3.1,165),1)
	_check(not country_space.intersect_ray(reservoir_edge_ray).is_empty() and country.reservoir_barrier_count==4, "Reservoir shoreline barriers prevent entry")
	_check(country.driving_surface_at(Vector2(country.reservoir_road_x(170),170))=="gravel", "Reservoir road uses gravel surface")
	var reservoir_bad: Dictionary = slot.capture(session_world)
	reservoir_bad.player.position = [-124.0,0.4,165.0]
	_check(not slot._safe_positions(reservoir_bad,session_world), "Save rejects unsafe reservoir basin position")
	var pier_ray := PhysicsRayQueryParameters3D.create(Vector3(-116,24,174),Vector3(-116,-1,174),4)
	var pier_hit: Dictionary = country_space.intersect_ray(pier_ray)
	_check(not pier_hit.is_empty() and absf(pier_hit.position.y-country.RESERVOIR_PIER_LEVEL)<0.03 and country.reservoir_pier_rail_count==3, "Reservoir pier physical deck and protective rails")
	var pier_entry := PhysicsRayQueryParameters3D.create(Vector3(-106,3.5,174),Vector3(-118,3.5,174),1)
	_check(country_space.intersect_ray(pier_entry).is_empty(), "Pedestrian pier opening is unobstructed")
	var station_entry := PhysicsRayQueryParameters3D.create(Vector3(-95,3.5,189),Vector3(-90,3.5,189),1)
	_check(country_space.intersect_ray(station_entry).is_empty() and country.reservoir_station_wall_count==6, "Reservoir service shelter is accessible")
	country.set_nature_quality(0)
	var reservoir_grass: MultiMeshInstance3D = country.get_node("ReservoirGrass")
	_check(country.reservoir_understory_count==128 and reservoir_grass.multimesh.visible_instance_count==32, "Reservoir vegetation low quality budget")
	country.set_nature_quality(2)
	touch_player.global_position = Vector3(-116,country.RESERVOIR_PIER_LEVEL+0.05,174)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var pier_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(pier_saved and slot.load_world(session_world) and absf(touch_player.global_position.y-country.RESERVOIR_PIER_LEVEL)<0.15 and absf(touch_player.global_position.x+116.0)<0.5, "Safe pier position restores on deck")
	var pier_car_bad: Dictionary = slot.capture(session_world)
	pier_car_bad.car.position = [-116.0,2.52,174.0]
	_check(not slot._safe_positions(pier_car_bad,session_world), "Vehicle saves on pier rejected")
	_check(country.reservoir_equipment_count==4 and is_instance_valid(country.reservoir_console_material), "Reservoir monitoring equipment constructed")
	var reservoir_near := Vector3(-88,2.35,189)
	country.waterworks_record_found = false
	_check(not country.inspect_reservoir(reservoir_near,true), "Reservoir archive requires waterworks record")
	country.waterworks_record_found = true
	_check(not country.inspect_reservoir(reservoir_near,false) and country.inspect_reservoir(reservoir_near,true) and not country.inspect_reservoir(reservoir_near,true), "Reservoir archive collectible once on foot")
	_check(country.journal_entries().has(country.RESERVOIR_RECORD_TEXT), "Reservoir archive adds sixteenth clue")
	touch_player.global_position = reservoir_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var reservoir_archive_saved: bool = slot.save_world(session_world)
	country.restore_exploration(false,false)
	_check(reservoir_archive_saved and slot.load_world(session_world) and country.reservoir_record_found and country.reservoir_record_remaining==0.0, "Reservoir archive persists")
	var reservoir_invalid: Dictionary = slot.capture(session_world)
	reservoir_invalid.exploration.waterworks_record_found = false
	_check(not slot.validate(reservoir_invalid,session_world), "Save rejects reservoir archive without waterworks record")
	_check(is_equal_approx(country.dam_height(-99,140),country.reservoir_height(-99,140)) and country.contains_position(Vector3(-99,2.3,120)), "Dam district joins reservoir seam")
	var dam_floor_ray := PhysicsRayQueryParameters3D.create(Vector3(-124,24,124),Vector3(-124,-1,124),4)
	var dam_floor_hit: Dictionary = country_space.intersect_ray(dam_floor_ray)
	_check(not dam_floor_hit.is_empty() and absf(dam_floor_hit.position.y-country.DAM_PASSAGE_LEVEL)<0.03 and country.dam_passage_segment_count==6 and country.dam_passage_lamp_count==3, "Dry inspection gallery physical floor and structure")
	var dam_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-124,3.5,136),Vector3(-124,3.5,124),1)
	var dam_end_ray := PhysicsRayQueryParameters3D.create(Vector3(-124,3.5,114),Vector3(-124,3.5,110),1)
	_check(country_space.intersect_ray(dam_entry_ray).is_empty() and not country_space.intersect_ray(dam_end_ray).is_empty(), "Inspection gallery entrance open and continuation sealed")
	touch_player.global_position = Vector3(-124,country.DAM_PASSAGE_LEVEL+0.05,124)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var dam_gallery_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(dam_gallery_saved and slot.load_world(session_world) and absf(touch_player.global_position.y-country.DAM_PASSAGE_LEVEL)<0.15 and absf(touch_player.global_position.x+124.0)<0.5, "Dry gallery player position restores below roof")
	var dam_gallery_car_bad: Dictionary = slot.capture(session_world)
	dam_gallery_car_bad.car.position = [-124.0,2.32,124.0]
	_check(not slot._safe_positions(dam_gallery_car_bad,session_world), "Vehicle saves in pedestrian gallery rejected")
	var dam_gate_near := Vector3(-124,2.35,113.3)
	country.reservoir_record_found = false
	_check(not country.open_dam_access(dam_gate_near,true), "Dam access requires reservoir archive")
	country.reservoir_record_found = true
	_check(not country.open_dam_access(dam_gate_near,false) and country.open_dam_access(dam_gate_near,true) and not country.open_dam_access(dam_gate_near,true), "Dam access gate opens once on foot")
	await _frames(3)
	_check(country_space.intersect_ray(dam_end_ray).is_empty() and not country.dam_gate_mesh.visible, "Opened gate removes obstruction")
	var dam_room_ray := PhysicsRayQueryParameters3D.create(Vector3(-124,24,108),Vector3(-124,-1,108),4)
	var dam_room_hit: Dictionary = country_space.intersect_ray(dam_room_ray)
	_check(not dam_room_hit.is_empty() and absf(dam_room_hit.position.y-country.DAM_PASSAGE_LEVEL)<0.03, "Access chamber floor is level")
	var dam_terminal_near := Vector3(-124,2.35,106)
	_check(not country.inspect_dam_access(dam_terminal_near,false) and country.inspect_dam_access(dam_terminal_near,true) and not country.inspect_dam_access(dam_terminal_near,true) and country.journal_entries().has(country.DAM_ACCESS_TEXT), "Chamber archive adds seventeenth clue")
	touch_player.global_position = dam_terminal_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var dam_room_saved: bool = slot.save_world(session_world)
	var dam_room_invalid: Dictionary = slot.capture(session_world)
	dam_room_invalid.exploration.dam_access_open = false
	_check(not slot.validate(dam_room_invalid,session_world) and not slot._safe_positions(dam_room_invalid,session_world), "Save rejects locked chamber and inconsistent clue")
	country.restore_exploration(false,false)
	await _frames(3)
	_check(dam_room_saved and slot.load_world(session_world) and country.dam_access_open and country.dam_access_found and absf(touch_player.global_position.z-106.0)<0.5, "Chamber gate clue and interior position restore")
	var research_floor_ray := PhysicsRayQueryParameters3D.create(Vector3(-104,24,107),Vector3(-104,-4,107),4)
	var research_floor_hit: Dictionary = country_space.intersect_ray(research_floor_ray)
	_check(not research_floor_hit.is_empty() and absf(research_floor_hit.position.y-country.RESEARCH_LEVEL)<0.03 and country.research_rack_count==4 and country.research_light_count==5, "Subterranean research station physical floor and equipment")
	var research_ramp_ray := PhysicsRayQueryParameters3D.create(Vector3(-114,24,107),Vector3(-114,-4,107),4)
	var research_ramp_hit: Dictionary = country_space.intersect_ray(research_ramp_ray)
	_check(not research_ramp_hit.is_empty() and absf(research_ramp_hit.position.y-country.research_floor_height(-114))<0.03, "Research ramp graded floor replaces surface terrain")
	var research_open_ray := PhysicsRayQueryParameters3D.create(Vector3(-121,3.4,107),Vector3(-119,3.4,107),1)
	_check(country_space.intersect_ray(research_open_ray).is_empty(), "Access chamber opens into research ramp")
	touch_player.global_position = Vector3(-104,country.RESEARCH_LEVEL+0.05,107)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var research_position_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(research_position_saved and slot.load_world(session_world) and absf(touch_player.global_position.y-country.RESEARCH_LEVEL)<0.15 and absf(touch_player.global_position.x+104.0)<0.5, "Research station saves restore below ground")
	var research_car_bad: Dictionary = slot.capture(session_world)
	research_car_bad.car.position = [-104.0,0.02,107.0]
	_check(not slot._safe_positions(research_car_bad,session_world), "Research station rejects vehicle save")
	_check(country.research_equipment_count==3 and is_instance_valid(country.research_display_material), "Research equipment and status display constructed")
	var research_console_near := Vector3(-102.8,-1.45,107)
	country.dam_access_found = false
	_check(not country.start_research_analysis(research_console_near,true), "Research analysis requires chamber archive")
	country.dam_access_found = true
	_check(not country.start_research_analysis(research_console_near,false) and country.start_research_analysis(research_console_near,true) and not country.start_research_analysis(research_console_near,true), "Research analysis starts only on foot and once at a time")
	country.advance_research_analysis(1.0,Vector3(-104,-1.45,110.5),true)
	_check(country.research_analysis_time==0.0 and not country.research_analysis_done, "Leaving console cancels incomplete analysis")
	_check(country.start_research_analysis(research_console_near,true), "Canceled research analysis can restart")
	country.advance_research_analysis(2.0,research_console_near,true)
	_check(country.research_analysis_time>0.0 and not country.research_analysis_done, "Research analysis waits for timer")
	country.advance_research_analysis(3.0,research_console_near,true)
	_check(country.research_analysis_done and country.journal_entries().has(country.RESEARCH_RECORD_TEXT) and not country.start_research_analysis(research_console_near,true), "Research analysis adds eighteenth clue once")
	touch_player.global_position = research_console_near
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var research_analysis_saved: bool = slot.save_world(session_world)
	var research_analysis_invalid: Dictionary = slot.capture(session_world)
	research_analysis_invalid.exploration.dam_access_found = false
	_check(not slot.validate(research_analysis_invalid,session_world), "Save rejects analysis without chamber archive")
	country.restore_exploration(false,false)
	_check(research_analysis_saved and slot.load_world(session_world) and country.research_analysis_done and country.research_analysis_time==0.0 and country.research_record_remaining==0.0, "Completed research analysis restores without replay")
	_check(is_equal_approx(country.north_meadow_height(-97,100),country.dam_height(-97,100)) and country.contains_position(Vector3(-97,2.4,70)), "North meadow joins dam district seam")
	var north_meadow_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(-126,24,68.5),Vector3(-126,-1,68.5),4)
	var north_meadow_ground_hit: Dictionary = country_space.intersect_ray(north_meadow_ground_ray)
	_check(not north_meadow_ground_hit.is_empty() and absf(north_meadow_ground_hit.position.y-country.NORTH_MEADOW_LEVEL)<0.03, "North meadow picnic clearing physical terrain")
	var north_meadow_seam_y: float = country.north_meadow_height(country.dam_road_x(100),100)
	var north_meadow_seam_x: float = country.dam_road_x(100)
	var north_meadow_seam_ray := PhysicsRayQueryParameters3D.create(Vector3(north_meadow_seam_x,north_meadow_seam_y+1.2,101),Vector3(north_meadow_seam_x,north_meadow_seam_y+1.2,99),1)
	_check(country_space.intersect_ray(north_meadow_seam_ray).is_empty() and country.driving_surface_at(Vector2(country.north_meadow_road_x(70),70))=="gravel", "North meadow road is unobstructed")
	country.set_nature_quality(0)
	var north_meadow_grass: MultiMeshInstance3D = country.get_node("NorthMeadowGrass")
	_check(country.north_meadow_vegetation_count==208 and country.north_meadow_rock_count==24 and north_meadow_grass.multimesh.visible_instance_count==50, "North meadow foliage low quality budget")
	country.set_nature_quality(2)
	_check(north_meadow_grass.multimesh.visible_instance_count==160, "North meadow foliage high quality budget")
	var north_meadow_save_x: float = country.north_meadow_road_x(70)
	touch_player.global_position = Vector3(north_meadow_save_x,country.north_meadow_height(north_meadow_save_x,70)+0.05,70)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var north_meadow_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(north_meadow_saved and slot.load_world(session_world) and absf(touch_player.global_position.z-70.0)<0.5, "North meadow position restores")
	_check(is_equal_approx(country.cedar_glen_height(-104,50),country.north_meadow_height(-104,50)) and country.contains_position(Vector3(-104,2.4,20)), "Cedar Glen connects to meadow terrain")
	var cedar_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(-104,24,20),Vector3(-104,-1,20),4)
	var cedar_ground_hit: Dictionary = country_space.intersect_ray(cedar_ground_ray)
	_check(not cedar_ground_hit.is_empty() and absf(cedar_ground_hit.position.y-country.CEDAR_GLEN_LEVEL)<0.03 and country.cedar_glen_house_count==4 and country.cedar_glen_mailbox_count==4, "Cedar Glen road and residential exteriors")
	var cedar_wall_ray := PhysicsRayQueryParameters3D.create(Vector3(-118,3.8,12),Vector3(-123,3.8,12),1)
	_check(not country_space.intersect_ray(cedar_wall_ray).is_empty(), "Cedar Glen residential collision")
	var cedar_seam_x: float = country.north_meadow_road_x(50)
	var cedar_seam_y: float = country.cedar_glen_height(cedar_seam_x,50)
	var cedar_seam_ray := PhysicsRayQueryParameters3D.create(Vector3(cedar_seam_x,cedar_seam_y+1.2,51),Vector3(cedar_seam_x,cedar_seam_y+1.2,49),1)
	_check(country_space.intersect_ray(cedar_seam_ray).is_empty() and country.driving_surface_at(Vector2(-104,20))=="asphalt" and country.driving_surface_at(Vector2(-114,12))=="gravel", "Cedar Glen road and driveways")
	touch_player.global_position = Vector3(-104,country.CEDAR_GLEN_LEVEL+0.05,20)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var cedar_position_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(cedar_position_saved and slot.load_world(session_world) and absf(touch_player.global_position.z-20.0)<0.5, "Cedar Glen player position restores")
	_check(is_equal_approx(country.cedar_glen_height(-80,43),0.0) and is_equal_approx(country.cedar_glen_height(-80,50),country.north_meadow_height(-80,50)), "Cedar link grade meets town and preserves meadow seam")
	var cedar_link_ray := PhysicsRayQueryParameters3D.create(Vector3(-82,1.1,43),Vector3(-78,1.1,43),1)
	_check(country_space.intersect_ray(cedar_link_ray).is_empty(), "Cedar link crosses both former boundary walls")
	_check(country.driving_surface_at(Vector2(-90,43))=="asphalt" and session_world.road_network.is_road(Vector2(-65,43)), "Cedar link joins town asphalt network")
	var cedar_link_ground_ray := PhysicsRayQueryParameters3D.create(Vector3(-84,24,44),Vector3(-84,-1,44),4)
	var cedar_link_ground_hit: Dictionary = country_space.intersect_ray(cedar_link_ground_ray)
	_check(not cedar_link_ground_hit.is_empty() and absf(cedar_link_ground_hit.position.y-country.cedar_glen_height(-84,44))<0.03, "Cedar link has physical graded terrain")
	var cedar_link_pose: Vector3 = session_world.car.sample_terrain_pose(Vector3(-84,1,43),PI/2.0)
	_check(cedar_link_pose.x>=0.0 and cedar_link_pose.x<1.6 and absf(cedar_link_pose.y)<0.35 and absf(cedar_link_pose.z)<0.35, "Cedar link vehicle terrain pose remains drivable")
	touch_player.global_position = Vector3(-84,country.cedar_glen_height(-84,43)+0.05,43)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var cedar_link_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(cedar_link_saved and slot.load_world(session_world) and absf(touch_player.global_position.z-43.0)<0.5, "Cedar connector player position restores")
	var cedar_npc = session_world.traffic[2]
	_check(cedar_npc.traffic_id=="t003" and not cedar_npc.uses_city_junctions and cedar_npc.route.get_baked_length()>120.0 and cedar_npc.route.get_point_position(0).is_equal_approx(cedar_npc.route.get_point_position(cedar_npc.route.point_count-1)), "Cedar NPC has separate closed shuttle route")
	var cedar_npc_min := 100.0
	var cedar_npc_max := -100.0
	var cedar_npc_on_asphalt := true
	for point in cedar_npc.route.get_baked_points():
		cedar_npc_min = minf(cedar_npc_min,point.y)
		cedar_npc_max = maxf(cedar_npc_max,point.y)
		if country.driving_surface_at(Vector2(point.x,point.z))!="asphalt":
			cedar_npc_on_asphalt = false
	_check(cedar_npc_on_asphalt and cedar_npc_min<0.15 and cedar_npc_max>2.3, "Cedar NPC route stays on paved lanes and follows slope")
	cedar_npc.collision_layer = 1
	cedar_npc.collision_mask = 3
	cedar_npc.traffic_active = true
	cedar_npc.show()
	cedar_npc.reset_route_position(Vector3(-83,country.cedar_glen_height(-83,44.5)+0.07,44.5))
	await _frames(150)
	_check(cedar_npc.global_position.x> -79.0 and absf(cedar_npc.global_position.y)<0.2 and not cedar_npc.yielding, "Cedar NPC drives across sloped town seam")
	cedar_npc.traffic_active = false
	cedar_npc.collision_layer = 0
	cedar_npc.collision_mask = 0
	cedar_npc.hide()
	var cedar_resident = session_world.pedestrians[4]
	var cedar_resident_east = session_world.pedestrians[5]
	_check(country.cedar_walk_count==2 and cedar_resident.rural_resident and cedar_resident_east.rural_resident and cedar_resident.collision_mask==7, "Cedar resident paths and terrain collision")
	session_world.world_clock.set_hour(10.0)
	cedar_resident.global_position = Vector3(-113.5,2.45,18)
	cedar_resident.velocity = Vector3.ZERO
	cedar_resident.pause_remaining = 0.0
	cedar_resident.update_daily_routine(10.0)
	cedar_resident.waypoint_index = 1
	await _frames(90)
	_check(cedar_resident.is_on_floor() and cedar_resident.global_position.z>18.6 and cedar_resident.routine_state=="walk", "Cedar resident walks on elevated terrain in daytime")
	session_world.world_clock.set_hour(22.0)
	cedar_resident.global_position = cedar_resident.home_point+Vector3(0,0.05,1.4)
	cedar_resident.velocity = Vector3.ZERO
	cedar_resident.pause_remaining = 0.0
	await _frames(150)
	_check(cedar_resident.routine_state=="home" and cedar_resident.global_position.distance_to(cedar_resident.home_point)<0.45, "Cedar resident returns home area at night")
	var cedar_home_position: Vector3 = cedar_resident.global_position
	await _frames(60)
	_check(cedar_resident.global_position.distance_to(cedar_home_position)<0.15, "Cedar resident rests without teleporting")
	session_world.world_clock.set_hour(10.0)
	await _frames(90)
	_check(cedar_resident.routine_state=="walk" and cedar_resident.global_position.distance_to(cedar_home_position)>0.6, "Cedar resident resumes daytime routine")
	_check(country.cedar_market_wall_count==6 and country.cedar_market_shelf_count==4 and country.cedar_market_product_count==48, "Cedar market shell and stocked shelves")
	var cedar_market_entry_ray := PhysicsRayQueryParameters3D.create(Vector3(-94,3.6,23),Vector3(-89,3.6,23),1)
	_check(country_space.intersect_ray(cedar_market_entry_ray).is_empty() and country.driving_surface_at(Vector2(-99,26))=="asphalt", "Cedar market open entrance and paved parking bay")
	var cedar_market_clerk = session_world.pedestrians[6]
	_check(cedar_market_clerk.stationary_clerk and cedar_market_clerk.identity_id=="p007" and cedar_market_clerk.is_on_floor(), "Market clerk stands on physical floor")
	touch_player.global_position = Vector3(-87.15,2.45,23)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.language.locale=="cs" and session_world.nearby_pedestrian()==cedar_market_clerk and session_world.greet_pedestrian() and session_world.greeting_message==cedar_market_clerk.display_name+": Vítej v Cedar Market!", "Player can greet clerk across counter in Czech")
	# Reset the greeting fixture to exercise the same first greeting in English.
	cedar_market_clerk.greeting_count = 0
	cedar_market_clerk.greeting_active = false
	cedar_market_clerk.pause_remaining = 0.0
	session.language.set_locale("en",false)
	_check(session_world.nearby_pedestrian()==cedar_market_clerk and session_world.greet_pedestrian() and session_world.greeting_message==cedar_market_clerk.display_name+": Welcome to Cedar Market!", "Player can greet clerk across counter in English")
	session.language.set_locale("cs",false)
	touch_player.global_position = Vector3(-89,2.45,23)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var cedar_market_saved: bool = slot.save_world(session_world)
	touch_player.global_position = Vector3(14,0.1,290)
	_check(cedar_market_saved and slot.load_world(session_world) and absf(touch_player.global_position.x+89.0)<0.5 and absf(touch_player.global_position.z-23.0)<0.5, "Cedar market indoor player position restores")
	_check(session_world.economy.cash==100 and session_world.economy.inventory.is_empty(), "New player starts with 100 dollars and empty inventory")
	_check(not session_world.purchase_market_item("water"), "Purchase rejected outside shop")
	touch_player.global_position = Vector3(-87.15,2.45,23)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.open_market() and session.menu_state=="market" and paused, "Market opens paused purchase menu at counter")
	_check(session.buy_market("water") and session.buy_market("snack") and session_world.economy.cash==92 and session_world.economy.inventory.get("water",0)==1 and session_world.economy.inventory.get("snack",0)==1, "Purchases deduct balance and add inventory")
	_check(not session.buy_market("unknown") and session_world.economy.cash==92, "Unknown item purchase does not mutate cash")
	session_world.economy.cash = 2
	_check(not session.buy_market("water") and session_world.economy.inventory.get("water",0)==1, "Insufficient balance prevents purchase")
	session_world.economy.cash = 92
	session_world.economy.inventory["water"] = 20
	_check(not session.buy_market("water") and session_world.economy.cash==92, "Full item stack prevents purchase")
	session_world.economy.inventory["water"] = 1
	session.resume_game()
	touch_player.global_position = Vector3(-89,2.45,23)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var market_economy_saved: bool = slot.save_world(session_world)
	var market_economy_snapshot: Dictionary = slot.capture(session_world)
	var market_economy_invalid: Dictionary = market_economy_snapshot.duplicate(true)
	market_economy_invalid.economy.cash = -1
	_check(not slot.validate(market_economy_invalid,session_world), "Negative saved cash rejected")
	market_economy_invalid = market_economy_snapshot.duplicate(true)
	market_economy_invalid.economy.inventory["unknown"] = 1
	_check(not slot.validate(market_economy_invalid,session_world), "Unknown saved inventory item rejected")
	market_economy_invalid = market_economy_snapshot.duplicate(true)
	market_economy_invalid.economy.inventory["water"] = 21
	_check(not slot.validate(market_economy_invalid,session_world), "Overfull saved item stack rejected")
	market_economy_invalid = market_economy_snapshot.duplicate(true)
	market_economy_invalid.erase("economy")
	_check(slot.validate(market_economy_invalid,session_world), "Old saves without economy remain valid")
	session_world.economy.restore({})
	_check(market_economy_saved and slot.load_world(session_world) and session_world.economy.cash==92 and session_world.economy.inventory.get("water",0)==1 and session_world.economy.inventory.get("snack",0)==1, "Save restores wallet and inventory")
	_check(not session_world.use_inventory_item("water") and not session_world.accept_market_delivery(), "Supplies and jobs require appropriate menu")
	session.pause_game()
	session.show_inventory()
	_check(session.use_supply("water") and session_world.economy.inventory.get("water",0)==0 and session_world.player.supply_sprint_bonus, "Water grants voluntary sprint boost")
	_check(session.use_supply("snack") and session_world.economy.sprint_bonus_remaining==40.0 and not session.use_supply("snack"), "Snack extends sprint boost without stacking duration")
	session_world.economy.inventory["flashlight_batteries"] = 1
	_check(session.use_supply("flashlight_batteries") and session_world.player.flashlight.spot_range==25.0, "Batteries improve flashlight range temporarily")
	session_world.economy.advance(91.0)
	session_world.apply_supply_bonuses()
	_check(not session_world.player.supply_sprint_bonus and session_world.player.flashlight.spot_range==18.0, "Supply effects expire")
	session.resume_game()
	touch_player.global_position = Vector3(-87.15,2.45,23)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.open_market() and session.accept_delivery() and not session.accept_delivery() and session_world.economy.delivery_active, "One active market delivery")
	session.resume_game()
	_check(not session_world.deliver_market_package(), "Delivery rejected at wrong location")
	var delivery_saved: bool = slot.save_world(session_world)
	session_world.economy.delivery_active = false
	_check(delivery_saved and slot.load_world(session_world) and session_world.economy.delivery_active, "Active delivery persists on save")
	touch_player.global_position = country.MARKET_DELIVERY_POINT+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.deliver_market_package() and session_world.economy.cash==117 and session_world.economy.deliveries_completed==1 and not session_world.deliver_market_package(), "Delivery pays 25 dollars exactly once")
	var delivery_invalid: Dictionary = slot.capture(session_world)
	delivery_invalid.economy.sprint_bonus_remaining = 41.0
	_check(not slot.validate(delivery_invalid,session_world), "Save rejects invalid supply duration")
	delivery_invalid = slot.capture(session_world)
	delivery_invalid.economy.deliveries_completed = -1
	_check(not slot.validate(delivery_invalid,session_world), "Save rejects negative delivery count")
	var completed_delivery_saved: bool = slot.save_world(session_world)
	session_world.economy.restore({})
	_check(completed_delivery_saved and slot.load_world(session_world) and session_world.economy.cash==117 and session_world.economy.deliveries_completed==1 and not session_world.economy.delivery_active, "Completed delivery and earnings persist")
	_check(session_world.economy.recorded_delivery_count==1 and session_world.economy.recorded_delivery_earnings==25, "Recorded delivery earnings persist and pay once")
	var old_earnings: Dictionary = slot.capture(session_world)
	old_earnings.economy.erase("recorded_delivery_count")
	old_earnings.economy.erase("recorded_delivery_earnings")
	_check(slot.validate(old_earnings,session_world), "Legacy save without earnings ledger remains valid")
	var earnings_fixture = session_world.economy.get_script().new()
	earnings_fixture.restore(old_earnings.economy)
	_check(earnings_fixture.deliveries_completed==1 and earnings_fixture.recorded_delivery_count==0 and earnings_fixture.recorded_delivery_earnings==0, "Legacy delivery earnings remain unknown rather than invented")
	_check(earnings_fixture.accept_delivery("cabin") and earnings_fixture.complete_delivery() and earnings_fixture.recorded_delivery_count==1 and earnings_fixture.recorded_delivery_earnings==60, "New reward recorded accurately after migration")
	_check(earnings_fixture.accept_delivery("waterworks") and earnings_fixture.cancel_delivery() and earnings_fixture.recorded_delivery_earnings==60, "Cancelled job does not add recorded earnings")
	var invalid_earnings: Dictionary = slot.capture(session_world)
	invalid_earnings.economy.recorded_delivery_earnings = 61
	_check(not slot.validate(invalid_earnings,session_world), "Impossible recorded reward rejected")
	invalid_earnings = slot.capture(session_world)
	invalid_earnings.economy.recorded_delivery_count = 2
	_check(not slot.validate(invalid_earnings,session_world), "Recorded count cannot exceed completed count")
	_check(session_world.economy.accept_delivery(), "Parcel test starts new contract")
	session_world.refresh_parcel_visual()
	_check(touch_player.parcel_carried and touch_player.avatar.carrying_parcel and not session_world.economy.parcel_in_trunk, "Accepted parcel has carried visual")
	_check(not session_world.transfer_parcel(), "Trunk transfer rejected away from vehicle")
	touch_car.global_position = Vector3(-104,2.42,20)
	touch_car.rotation.y = 0.0
	touch_car.speed = 0.0
	touch_car.velocity = Vector3.ZERO
	touch_player.global_position = Vector3(-104,2.45,23.1)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.can_transfer_parcel() and session_world.transfer_parcel() and session_world.economy.parcel_in_trunk and not touch_player.parcel_carried, "Parcel stored at rear of stopped car")
	var parcel_saved: bool = slot.save_world(session_world)
	session_world.economy.parcel_in_trunk = false
	_check(parcel_saved and slot.load_world(session_world) and session_world.economy.parcel_in_trunk and not touch_player.parcel_carried, "Trunk cargo state persists")
	touch_player.global_position = country.MARKET_DELIVERY_POINT+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(not session_world.deliver_market_package(), "Delivery rejected while parcel remains in car")
	touch_player.global_position = touch_car.to_global(Vector3(0,0.05,3.1))
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.transfer_parcel() and touch_player.parcel_carried and not session_world.economy.parcel_in_trunk, "Parcel retrieved from trunk")
	var parcel_invalid: Dictionary = slot.capture(session_world)
	parcel_invalid.economy.delivery_active = false
	parcel_invalid.economy.parcel_in_trunk = true
	_check(not slot.validate(parcel_invalid,session_world), "Save rejects orphaned trunk cargo")
	parcel_invalid = slot.capture(session_world)
	parcel_invalid.economy.erase("parcel_in_trunk")
	_check(slot.validate(parcel_invalid,session_world), "Legacy active delivery defaults to carried parcel")
	touch_player.global_position = touch_car.to_global(Vector3(1.7,0.05,0))
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.interact_vehicle() and session_world.economy.parcel_in_trunk and not touch_player.parcel_carried, "Entering car automatically stores parcel")
	_check(session_world.interact_vehicle() and not touch_player.driving and session_world.economy.parcel_in_trunk, "Leaving car keeps parcel in trunk")
	# Finish the existing trunk contract before selecting an alternate destination.
	session_world.economy.transfer_parcel()
	_check(session_world.economy.complete_delivery(), "Previous parcel contract completed for destination test")
	var delivery_cash_before: int = session_world.economy.cash
	_check(not session_world.economy.accept_delivery("unknown") and session_world.economy.accept_delivery("waterworks"), "Only registered delivery destinations are accepted")
	session_world.refresh_parcel_visual()
	_check(session_world.economy.delivery_reward()==45 and session_world.delivery_target().z==222.0, "Waterworks delivery selects its reward and target")
	touch_player.global_position = country.MARKET_DELIVERY_POINT+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(not session_world.deliver_market_package() and session_world.delivery_navigation().contains(" m"), "Wrong delivery location rejected and direction available")
	var destination_saved: bool = slot.save_world(session_world)
	session_world.economy.restore({})
	_check(destination_saved and slot.load_world(session_world) and session_world.economy.delivery_id=="waterworks" and session_world.economy.delivery_active, "Selected destination persists")
	var destination_invalid: Dictionary = slot.capture(session_world)
	destination_invalid.economy.delivery_id = "unknown"
	_check(not slot.validate(destination_invalid,session_world), "Unknown saved delivery destination rejected")
	touch_player.global_position = session_world.delivery_target()+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.deliver_market_package() and session_world.economy.cash==delivery_cash_before+45, "Waterworks pays selected reward")
	_check(session_world.economy.accept_delivery("cabin") and session_world.economy.delivery_reward()==60 and session_world.delivery_target().z==286.0, "Forest cabin route available")
	session_world.refresh_parcel_visual()
	touch_player.global_position = session_world.delivery_target()+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.deliver_market_package() and session_world.economy.cash==delivery_cash_before+105, "Forest cabin pays selected reward")
	var public_delivery_baseline: Dictionary = session_world.economy.snapshot()
	var public_delivery_origin: Vector3 = touch_player.global_position
	for new_job in ["farm_supplies","rest_supplies"]:
		var expected_reward := 40 if new_job=="farm_supplies" else 35
		var expected_point := Vector3(-14,0,68) if new_job=="farm_supplies" else Vector3(24,0,120)
		var before: int = session_world.economy.cash
		_check(session_world.economy.accept_delivery(new_job) and session_world.economy.delivery_reward()==expected_reward and session_world.delivery_target()==expected_point, "New public delivery has distinct target and reward: "+new_job)
		_check(slot.validate(slot.capture(session_world),session_world), "New public delivery is save compatible: "+new_job)
		session_world.refresh_parcel_visual()
		touch_player.global_position = expected_point+Vector3.UP*0.05
		touch_player.velocity = Vector3.ZERO
		await _frames(12)
		_check(session_world.deliver_market_package() and session_world.economy.cash==before+expected_reward and not session_world.deliver_market_package(), "New public delivery pays exactly once: "+new_job)
	_check(session_world.economy.recorded_delivery_earnings==int(public_delivery_baseline.recorded_delivery_earnings)+75, "Both new rewards update recorded earnings")
	session_world.economy.restore(public_delivery_baseline)
	session_world.refresh_parcel_visual()
	touch_player.global_position = public_delivery_origin
	touch_player.velocity = Vector3.ZERO
	# Abandonment requires explicit confirmation, clears both parcel modes and never pays.
	var cancel_cash: int = session_world.economy.cash
	var cancel_count: int = session_world.economy.deliveries_completed
	_check(not session.abandon_delivery() and not session_world.economy.cancel_delivery(), "No contract or confirmation cannot cancel")
	_check(session_world.economy.accept_delivery("cabin"), "Cancellation test starts cabin delivery")
	session_world.refresh_parcel_visual()
	session.pause_game()
	session.show_inventory()
	session.confirm_abandon_delivery()
	_check(session.menu_state=="confirm_delivery_cancel" and session_world.economy.delivery_active, "Abandonment prompts before changing contract")
	session._go_back()
	_check(session.menu_state=="inventory" and session_world.economy.delivery_active and touch_player.parcel_carried, "Back keeps delivery and carried parcel")
	session.confirm_abandon_delivery()
	_check(session.abandon_delivery() and session.menu_state=="inventory" and not session_world.economy.delivery_active and not touch_player.parcel_carried and session_world.economy.delivery_id=="meadows", "Confirmed cancellation clears carried parcel and target")
	_check(session_world.economy.cash==cancel_cash and session_world.economy.deliveries_completed==cancel_count, "Cancellation grants no reward or completion")
	_check(session_world.economy.accept_delivery("waterworks") and session_world.economy.transfer_parcel(), "New job and trunk cargo available after cancellation")
	session_world.refresh_parcel_visual()
	session.show_inventory()
	session.confirm_abandon_delivery()
	_check(session.abandon_delivery() and not session_world.economy.parcel_in_trunk and not session_world.economy.delivery_active, "Cancellation also clears trunk cargo")
	session.resume_game()
	await _frames(12)
	var cancelled_save: bool = slot.save_world(session_world)
	session_world.economy.accept_delivery("cabin")
	_check(cancelled_save and slot.load_world(session_world) and not session_world.economy.delivery_active and not session_world.economy.parcel_in_trunk and session_world.economy.cash==cancel_cash and session_world.economy.deliveries_completed==cancel_count, "Cancelled contract remains cleared after save and load")
	var cleanup_origin: Vector3 = touch_player.global_position
	var cleanup_baseline: Dictionary = session_world.economy.snapshot()
	var cleanup_cash: int = session_world.economy.cash
	_check(not session_world.interact_cleanup(), "Cleanup cannot start remotely")
	touch_player.global_position = country.CLEANUP_BOARD+Vector3.UP*0.05
	_check(session_world.interact_cleanup() and session_world.economy.cleanup_active and not session_world.economy.can_start_farm() and not session_world.economy.can_accept_delivery(), "Cleanup starts at board and excludes other jobs")
	_check(not session_world.interact_cleanup() and country.cleanup_props[0].visible, "Incomplete cleanup cannot pay and litter is visible")
	for cleanup_index in [2,0,1]:
		touch_player.global_position = country.CLEANUP_POINTS[cleanup_index]+Vector3.UP*0.05
		_check(session_world.interact_cleanup() and not country.cleanup_props[cleanup_index].visible and not session_world.interact_cleanup(), "Litter can be collected once in any order")
	_check(session_world.economy.cleanup_count()==3 and slot.validate(slot.capture(session_world),session_world), "Completed collection progress is save compatible")
	touch_player.global_position = country.CLEANUP_BOARD+Vector3.UP*0.05
	_check(session_world.interact_cleanup() and session_world.economy.cash==cleanup_cash+30 and session_world.economy.cleanup_shifts==1 and not session_world.economy.cleanup_active, "Cleanup pays at board exactly once")
	_check(session_world.interact_cleanup() and session_world.economy.cash==cleanup_cash+30, "New cleanup starts without another payment")
	session.pause_game()
	session.show_inventory()
	session.confirm_abandon_cleanup()
	_check(session.abandon_cleanup() and not session_world.economy.cleanup_active and session_world.economy.cash==cleanup_cash+30, "Confirmed cleanup cancellation has no reward")
	session_world.economy.restore(cleanup_baseline)
	session.resume_game()
	touch_player.global_position = cleanup_origin
	var taxi_baseline: Dictionary = session_world.economy.snapshot()
	var taxi_origin: Vector3 = touch_player.global_position
	var taxi_car_origin: Vector3 = session_world.car.global_position
	var taxi_cash: int = session_world.economy.cash
	_check(not session.accept_taxi_trip(), "Taxi contract requires work menu")
	session.pause_game()
	session.show_inventory()
	session.show_work_overview()
	session.show_taxi_jobs()
	_check(session.menu_state=="taxi_jobs" and session.buttons.get_child_count()==4 and not session.accept_taxi_trip("unknown"), "Taxi menu lists three routes and rejects unknown contract")
	_check(session.accept_taxi_trip() and session_world.economy.taxi_stage==1 and session_world.taxi_passenger.visible and not session_world.economy.can_start_cleanup(), "Taxi contract spawns waiting passenger and excludes other jobs")
	session.resume_game()
	_check(not session_world.interact_taxi(), "Taxi cannot board while player is on foot")
	session_world.car.set_occupied(true)
	touch_player.set_driving(true)
	session_world.car.global_position = session_world.TAXI_PICKUP
	session_world.car.speed = 2.0
	_check(not session_world.interact_taxi(), "Moving taxi cannot board passenger")
	session_world.car.speed = 0.0
	_check(session_world.interact_taxi() and session_world.economy.taxi_stage==2 and session_world.taxi_animation_kind==1, "Stopped taxi starts boarding transition")
	session_world.advance_taxi_animation(0.7)
	_check(session_world.taxi_passenger.global_position.is_equal_approx(session_world.taxi_animation_side) and not session_world.interact_taxi(), "Boarding reaches car side and blocks repeat interaction")
	session_world.advance_taxi_animation(0.7)
	_check(session_world.taxi_animation_kind==0 and session_world.taxi_passenger.global_position.is_equal_approx(session_world.car.to_global(Vector3(0.37,0.70,0.88))), "Boarding ends in passenger seat")
	_check(not session_world.interact_taxi() and slot.validate(slot.capture(session_world),session_world), "Taxi cannot finish at pickup and onboard state is save compatible")
	session_world.car.global_position = session_world.TAXI_DROPOFF
	_check(session_world.interact_taxi() and session_world.economy.cash==taxi_cash+65 and session_world.economy.taxi_trips==1 and session_world.taxi_animation_kind==2 and not session_world.interact_taxi(), "Taxi pays exactly once and begins exit transition")
	session_world.advance_taxi_animation(0.7)
	_check(session_world.taxi_passenger.visible and session_world.taxi_passenger.global_position.is_equal_approx(session_world.taxi_animation_side), "Exiting passenger reaches side of car")
	session_world.advance_taxi_animation(0.7)
	_check(session_world.taxi_animation_kind==0 and not session_world.taxi_passenger.visible, "Passenger leaves after exit transition")
	session_world.car.set_occupied(false)
	touch_player.set_driving(false)
	session_world.car.global_position = taxi_car_origin
	touch_player.global_position = taxi_origin
	_check(session_world.economy.start_taxi(), "Repeat taxi contract available")
	session.pause_game()
	session.show_inventory()
	session.confirm_cancel_taxi()
	_check(session.cancel_taxi_trip() and session_world.economy.cash==taxi_cash+65 and session_world.economy.taxi_stage==0, "Confirmed taxi cancellation grants no reward")
	var taxi_old: Dictionary = session_world.economy.snapshot()
	taxi_old.erase("taxi_earnings")
	taxi_old.erase("taxi_id")
	taxi_old.erase("taxi_rated_trips")
	taxi_old.erase("taxi_stars_total")
	var taxi_fixture = session_world.economy.get_script().new()
	taxi_fixture.restore(taxi_old)
	_check(taxi_fixture.taxi_earnings==55 and taxi_fixture.taxi_id=="rest_town", "Legacy fixed fare migrates exactly")
	session.show_work_overview()
	session.show_taxi_jobs()
	_check(session.accept_taxi_trip("town_service") and session_world.taxi_target()==session_world.TAXI_DROPOFF and session_world.economy.taxi_reward()==35, "Alternate route selects distinct pickup and fare")
	_check(slot.validate(slot.capture(session_world),session_world), "Selected taxi route is save compatible")
	var bad_taxi: Dictionary = slot.capture(session_world)
	bad_taxi.economy.taxi_id = "invalid"
	_check(not slot.validate(bad_taxi,session_world), "Unknown taxi route rejected in save")
	session.resume_game()
	session_world.car.set_occupied(true)
	touch_player.set_driving(true)
	session_world.car.global_position = session_world.TAXI_DROPOFF
	session_world.car.speed = 0.0
	_check(session_world.interact_taxi() and session_world.taxi_target()==session_world.TAXI_SERVICE, "Second route boards and updates destination")
	session_world.car.speed = 2.0
	session_world.advance_taxi_animation(0.1)
	_check(session_world.taxi_animation_kind==0 and session_world.taxi_passenger.global_position.is_equal_approx(session_world.car.to_global(Vector3(0.37,0.70,0.88))), "Moving vehicle safely completes visual boarding transition")
	session_world.car.speed = 0.0
	_check(session_world.taxi_passenger_style=="town_service", "Alternate taxi route uses its own passenger palette")
	_check(session_world.active_navigation_target().get("point")==session_world.TAXI_SERVICE and session_world.minimap.tracked_point().get("point")==Vector2(8,69), "Active taxi destination shared by marker and minimap")
	var taxi_gps: PackedVector2Array = session_world.public_road_route()
	_check(taxi_gps.size()>=2 and taxi_gps[taxi_gps.size()-1]==Vector2(0,69), "Taxi routes to mapped service approach rather than through forecourt")
	_check(session_world.track_custom_waypoint(Vector2(0,20)) and session_world.minimap.tracked_point().get("point")==Vector2(0,20), "Manual waypoint takes precedence over taxi navigation")
	session_world.clear_place_navigation()
	_check(session_world.minimap.tracked_point().get("point")==Vector2(8,69), "Clearing manual waypoint restores taxi navigation")
	var original_taxi_condition: float = session_world.car.condition
	session_world.economy.sample_taxi_condition(maxf(0.0,original_taxi_condition-8.0))
	session_world.economy.sample_taxi_condition(original_taxi_condition)
	_check(session_world.economy.taxi_damage>=7.9 and session_world.economy.taxi_stars()==3 and session_world.economy.taxi_bonus()==0, "Damage persists despite subsequent repair and removes clean bonus")
	_check(slot.validate(slot.capture(session_world),session_world), "Active taxi damage and rating state save correctly")
	session_world.car.global_position = session_world.TAXI_SERVICE
	_check(session_world.interact_taxi() and session_world.economy.taxi_earnings==100 and session_world.economy.cash==taxi_cash+100, "Variable fare and clean bonus update exact earnings")
	_check(session_world.economy.taxi_rated_trips==2 and session_world.economy.taxi_stars_total==8, "Completed taxi ratings aggregate accurately")
	var invalid_rating: Dictionary = slot.capture(session_world)
	invalid_rating.economy.taxi_stars_total = 11
	_check(not slot.validate(invalid_rating,session_world), "Impossible taxi star total rejected")
	session_world.advance_taxi_animation(1.4)
	session_world.car.set_occupied(false)
	touch_player.set_driving(false)
	session_world.car.global_position = taxi_car_origin
	touch_player.global_position = taxi_origin
	session_world.economy.restore(taxi_baseline)
	session.resume_game()
	var farm_cash: int = session_world.economy.cash
	_check(not session_world.interact_farm_work(), "Farm shift cannot start remotely")
	touch_player.global_position = country.FARM_BOARD+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.interact_farm_work() and session_world.economy.farm_step==1 and not session_world.economy.accept_delivery(), "Farm board starts exclusive shift")
	_check(not session_world.interact_farm_work(), "Farm board cannot skip checkpoints")
	touch_player.global_position = country.FARM_CHECKPOINTS[1]+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(not session_world.interact_farm_work(), "Farm checkpoints must be inspected in order")
	touch_player.global_position = country.FARM_CHECKPOINTS[0]+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.interact_farm_work() and session_world.economy.farm_step==2, "First farm checkpoint advances shift")
	var farm_saved: bool = slot.save_world(session_world)
	session_world.economy.cancel_farm()
	_check(farm_saved and slot.load_world(session_world) and session_world.economy.farm_step==2, "Farm progress persists")
	var farm_invalid: Dictionary = slot.capture(session_world)
	farm_invalid.economy.farm_step = 5
	_check(not slot.validate(farm_invalid,session_world), "Invalid farm step rejected")
	farm_invalid = slot.capture(session_world)
	farm_invalid.economy.delivery_active = true
	_check(not slot.validate(farm_invalid,session_world), "Concurrent saved jobs rejected")
	for index in [1,2]:
		touch_player.global_position = country.FARM_CHECKPOINTS[index]+Vector3.UP*0.05
		touch_player.velocity = Vector3.ZERO
		await _frames(12)
		_check(session_world.interact_farm_work(), "Remaining farm checkpoint inspected")
	touch_player.global_position = country.FARM_BOARD+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.interact_farm_work() and session_world.economy.cash==farm_cash+40 and session_world.economy.farm_shifts==1 and session_world.economy.farm_step==0, "Farm shift pays once on return")
	session.show_work_overview()
	_check(session.menu_state=="playing", "Work overview cannot be opened from unauthorized gameplay state")
	session.pause_game()
	session.show_inventory()
	session.show_work_overview()
	_check(session.menu_state=="work_overview" and session.detail.text.contains(session_world.language.label("No active work")) and session.detail.text.contains("%s: 1" % session_world.language.label("Completed farm shifts")), "Idle work overview reports actual completed farm count")
	_check(session.detail.text.contains("%s: $40" % session_world.language.label("Farm earnings")) and session.detail.text.contains(session_world.language.label("Recorded delivery earnings")), "Work overview separates farm earnings and recorded deliveries")
	session._go_back()
	_check(session.menu_state=="inventory", "Work overview back returns to inventory")
	session.resume_game()
	_check(session_world.interact_farm_work() and session_world.economy.cash==farm_cash+40, "New farm shift starts without duplicate reward")
	session.pause_game()
	session.show_inventory()
	session.show_work_overview()
	_check(session.detail.text.contains(session_world.farm_progress_text()) and session.detail.text.contains("$40") and session_world.economy.cash==farm_cash+40, "Active farm overview shows progress and reward without awarding cash")
	session._go_back()
	session.confirm_abandon_farm()
	_check(session.abandon_farm() and session_world.economy.farm_step==0 and session_world.economy.cash==farm_cash+40, "Confirmed farm cancellation grants no reward")
	session.resume_game()
	var fuel_cash: int = session_world.economy.cash
	touch_car.fuel = 100.0
	touch_car.consume_fuel(100.0)
	_check(is_equal_approx(touch_car.fuel,100.0), "Parked car consumes no fuel")
	touch_car.set_occupied(true)
	touch_player.set_driving(true)
	touch_car.consume_fuel(100.0)
	_check(is_equal_approx(touch_car.fuel,98.8), "Occupied car fuel use follows distance")
	touch_car.fuel = 0.0
	_check(is_equal_approx(touch_car.fuel_speed_limit(),2.2), "Empty tank retains emergency driving speed")
	touch_car.fuel = 50.0
	_check(not session_world.open_fuel_station() and not session_world.buy_fuel(25.0), "Fuel purchase rejected away from pump and menu")
	touch_car.global_position = Vector3(10.4,0.02,80)
	touch_car.rotation.y = 0.0
	touch_car.speed = 2.0
	_check(not session_world.can_refuel(), "Moving vehicle cannot refuel")
	touch_car.speed = 0.0
	touch_car.velocity = Vector3.ZERO
	_check(session_world.open_fuel_station() and session.menu_state=="fuel_station", "Parked driver opens fuel station")
	_check(session_world.fuel_quote(25.0)==10 and session_world.fuel_quote(100.0)==20 and session_world.fuel_quote(1.0)==0, "Fuel pricing is capped by missing fuel and valid choices")
	_check(session.purchase_fuel(25.0) and is_equal_approx(touch_car.fuel,75.0) and session_world.economy.cash==fuel_cash-10, "Quarter tank purchase deducts exact cost")
	session_world.economy.cash = 0
	_check(not session.purchase_fuel(100.0) and is_equal_approx(touch_car.fuel,75.0), "Insufficient balance prevents refuel")
	session_world.economy.cash = fuel_cash-10
	_check(session.purchase_fuel(100.0) and is_equal_approx(touch_car.fuel,100.0) and session_world.economy.cash==fuel_cash-20 and not session.purchase_fuel(25.0), "Full tank purchase cannot overfill or charge again")
	session._go_back()
	_check(session.menu_state=="playing", "Fuel menu back resumes driving")
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	touch_player.global_position = Vector3(6.5,0.05,80)
	touch_player.velocity = Vector3.ZERO
	touch_car.fuel = 63.0
	await _frames(12)
	var fuel_saved: bool = slot.save_world(session_world)
	var fuel_invalid: Dictionary = slot.capture(session_world)
	fuel_invalid.car.fuel = 101.0
	_check(not slot.validate(fuel_invalid,session_world), "Invalid fuel level rejected")
	fuel_invalid.car.erase("fuel")
	_check(slot.validate(fuel_invalid,session_world), "Legacy save without fuel accepted")
	touch_car.fuel = 100.0
	_check(fuel_saved and slot.load_world(session_world) and is_equal_approx(touch_car.fuel,63.0) and session_world.economy.cash==fuel_cash-20, "Fuel and wallet persist")
	var repair_cash: int = session_world.economy.cash
	touch_car.condition = 100.0
	touch_car.apply_impact_damage(12.0)
	_check(is_equal_approx(touch_car.condition,100.0), "Unoccupied vehicle does not take player impact damage")
	touch_car.set_occupied(true)
	touch_player.set_driving(true)
	touch_car.apply_impact_damage(2.0)
	_check(is_equal_approx(touch_car.condition,100.0), "Minor contact does not damage vehicle")
	touch_car.apply_impact_damage(10.0)
	_check(touch_car.condition<95.0 and touch_car.condition>60.0, "Hard impact reduces vehicle condition")
	for i in range(10):
		touch_car.apply_impact_damage(15.0)
	_check(is_equal_approx(touch_car.condition,0.0) and is_equal_approx(touch_car.condition_speed_limit(),3.0), "Severe damage is bounded and keeps emergency mobility")
	touch_car.condition = 50.0
	_check(session_world.repair_quote()==30 and not session_world.buy_vehicle_repair(), "Repair quote and menu guard")
	touch_car.global_position = Vector3(10.4,0.02,80)
	touch_car.rotation.y = 0.0
	touch_car.speed = 0.0
	touch_car.velocity = Vector3.ZERO
	_check(session_world.open_fuel_station(), "Pineway service opens for repair")
	session_world.economy.cash = 0
	_check(not session.purchase_repair() and is_equal_approx(touch_car.condition,50.0), "Repair rejected with insufficient balance")
	session_world.economy.cash = repair_cash
	_check(session.purchase_repair() and is_equal_approx(touch_car.condition,100.0) and session_world.economy.cash==repair_cash-30 and not session.purchase_repair(), "Repair restores condition and charges only once")
	session.resume_game()
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	touch_player.global_position = Vector3(6.5,0.05,80)
	touch_player.velocity = Vector3.ZERO
	touch_car.condition = 37.0
	await _frames(12)
	var repair_saved: bool = slot.save_world(session_world)
	var repair_invalid: Dictionary = slot.capture(session_world)
	repair_invalid.car.condition = -1.0
	_check(not slot.validate(repair_invalid,session_world), "Invalid vehicle condition rejected")
	repair_invalid.car.erase("condition")
	_check(slot.validate(repair_invalid,session_world), "Legacy save without condition accepted")
	touch_car.condition = 100.0
	_check(repair_saved and slot.load_world(session_world) and is_equal_approx(touch_car.condition,37.0) and session_world.economy.cash==repair_cash-30, "Vehicle condition and repair costs persist")
	_check(session_world.owned_vehicles.starter and not session_world.owned_vehicles.sport and not session_world.owned_vehicles.trail, "New world owns only starter car")
	_check(not session_world.purchase_vehicle("sport") and not session_world.owns_vehicle_profile("sport"), "Locked vehicle and its profile require purchase")
	var sale_sport = session_world.fleet.sport
	touch_player.global_position = sale_sport.to_global(Vector3(-1.65,0.05,0))
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(not session_world.interact_vehicle() and not touch_player.driving, "Unpurchased parked car rejects entry")
	var prior_sale_cash: int = session_world.economy.cash
	session_world.economy.cash = 0
	touch_player.global_position = country.DEALER_POINT+Vector3.UP*0.05
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.open_dealership() and session.menu_state=="dealership", "On-foot player opens physical dealership")
	_check(not session.buy_vehicle("sport") and not session_world.owned_vehicles.sport, "Insufficient balance prevents vehicle purchase")
	session_world.economy.cash = 500
	_check(session.buy_vehicle("sport") and session_world.owned_vehicles.sport and session_world.economy.cash==320 and session_world.owns_vehicle_profile("sport"), "Sport purchase unlocks vehicle and profile")
	_check(not session.buy_vehicle("sport") and session_world.economy.cash==320, "Duplicate purchase cannot charge twice")
	_check(session.buy_vehicle("trail") and session_world.owned_vehicles.trail and session_world.economy.cash==80, "Trail purchase deducts separate price")
	_check(not session_world.can_sell_vehicle("starter") and not session_world.sell_vehicle("sport"), "Starter protected and sales require confirmation")
	var original_sale_position: Vector3 = sale_sport.global_position
	var original_sale_condition: float = sale_sport.condition
	sale_sport.global_position += Vector3(0,0,4)
	_check(not session_world.can_sell_vehicle("sport"), "Vehicle must be returned to its sales bay")
	sale_sport.global_position = original_sale_position
	sale_sport.condition = 50.0
	_check(session_world.resale_quote("sport")==81 and session_world.can_sell_vehicle("sport"), "Resale quote reflects condition")
	session.show_vehicle_sale("sport")
	_check(session.menu_state=="confirm_vehicle_sale", "Sale requires explicit confirmation")
	_check(not session.confirm_vehicle_sale("trail") and not session_world.sell_vehicle("trail") and session_world.owned_vehicles.trail, "Confirmation cannot sell another vehicle")
	session._go_back()
	_check(session.menu_state=="dealership" and session_world.owned_vehicles.sport and session_world.economy.cash==80, "Cancel sale preserves ownership and balance")
	session.show_vehicle_sale("sport")
	_check(session.confirm_vehicle_sale("sport") and not session_world.owned_vehicles.sport and session_world.economy.cash==161, "Confirmed resale revokes access and pays quote")
	_check(not session.confirm_vehicle_sale("sport") and not session_world.can_sell_vehicle("sport"), "Resale cannot pay twice")
	var resale_snapshot: Dictionary = slot.capture(session_world)
	_check(not resale_snapshot.owned_vehicles.sport and slot.validate(resale_snapshot,session_world), "Sold ownership state validates in save")
	session_world.economy.cash = 300
	_check(session.buy_vehicle("sport") and sale_sport.condition==50.0 and session_world.economy.cash==120, "Repurchase retains vehicle condition and charges list price")
	sale_sport.condition = original_sale_condition
	session._go_back()
	_check(session.menu_state=="playing", "Dealership back resumes game")
	session_world.economy.cash = prior_sale_cash
	touch_player.global_position = Vector3(26.0,0.05,68.0)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var sale_saved: bool = slot.save_world(session_world)
	var sale_data: Dictionary = slot.capture(session_world)
	sale_data.owned_vehicles.starter = false
	_check(not slot.validate(sale_data,session_world), "Save cannot revoke starter ownership")
	session_world.owned_vehicles.sport = false
	_check(sale_saved and slot.load_world(session_world) and session_world.owned_vehicles.sport and session_world.owned_vehicles.trail, "Purchased ownership persists through save")
	_check(touch_car.vehicle_profile=="standard" and is_equal_approx(touch_car.profile_max_speed(),15.0), "Legacy vehicle profile defaults to standard")
	_check(not session_world.change_vehicle_profile("sport"), "Variant changes require service menu")
	touch_car.set_occupied(true)
	touch_player.set_driving(true)
	touch_car.global_position = Vector3(10.4,0.02,80)
	touch_car.rotation.y = 0.0
	touch_car.speed = 0.0
	touch_car.velocity = Vector3.ZERO
	_check(session_world.open_fuel_station(), "Service menu available for variant selection")
	session.show_vehicle_profiles()
	_check(session.menu_state=="vehicle_profiles" and not session.select_vehicle_profile("unknown"), "Variant menu rejects unknown profile")
	var profile_cash: int = session_world.economy.cash
	var profile_fuel: float = touch_car.fuel
	var profile_condition: float = touch_car.condition
	_check(session.select_vehicle_profile("sport") and touch_car.sport_trim.visible and not touch_car.trail_trim.visible and touch_car.profile_max_speed()>15.0 and touch_car.profile_acceleration()>5.0, "Sport variant has visible trim and faster profile")
	_check(is_equal_approx(touch_car.profile_fuel_rate(),0.017) and touch_car.profile_surface_grip("gravel")<0.78, "Sport variant uses more fuel and has lower gravel grip")
	_check(session.select_vehicle_profile("trail") and not touch_car.sport_trim.visible and touch_car.trail_trim.visible and touch_car.profile_max_speed()<15.0 and touch_car.profile_surface_grip("gravel")>0.78, "Trail variant has visible rack and improved gravel grip")
	_check(is_equal_approx(touch_car.fuel,profile_fuel) and is_equal_approx(touch_car.condition,profile_condition) and session_world.economy.cash==profile_cash, "Changing variant cannot replenish fuel or repair damage")
	session._go_back()
	_check(session.menu_state=="fuel_station", "Variant back returns to service")
	session.resume_game()
	touch_car.set_occupied(false)
	touch_player.set_driving(false)
	touch_player.global_position = Vector3(6.5,0.05,80)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var profile_saved: bool = slot.save_world(session_world)
	var profile_invalid: Dictionary = slot.capture(session_world)
	profile_invalid.car.profile = "unknown"
	_check(not slot.validate(profile_invalid,session_world), "Unknown saved profile rejected")
	profile_invalid.car.erase("profile")
	_check(slot.validate(profile_invalid,session_world), "Old saves without profile remain valid")
	touch_car.set_vehicle_profile("standard")
	_check(profile_saved and slot.load_world(session_world) and touch_car.vehicle_profile=="trail" and touch_car.trail_trim.visible and is_equal_approx(touch_car.condition,profile_condition), "Selected vehicle profile persists")
	_check(session_world.fleet.size()==3 and session_world.fleet.starter==touch_car and session_world.active_vehicle_id=="starter", "Three separate owned vehicle bodies exist")
	var sport_car = session_world.fleet.sport
	var trail_car = session_world.fleet.trail
	_check(sport_car!=trail_car and sport_car.vehicle_profile=="sport" and trail_car.vehicle_profile=="trail", "Parked cars have distinct profiles")
	touch_player.global_position = sport_car.to_global(Vector3(-1.65,0.05,0))
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	session_world.economy.accept_delivery()
	session_world.economy.transfer_parcel()
	_check(not session_world.interact_vehicle() and session_world.car==touch_car, "Cannot teleport trunk parcel between owned cars")
	session_world.economy.cancel_delivery()
	_check(session_world.interact_vehicle() and session_world.car==sport_car and session_world.active_vehicle_id=="sport" and sport_car.occupied and not touch_car.occupied and sport_car.camera.current, "Nearby parked sport car becomes active and gets camera")
	sport_car.fuel = 42.0
	sport_car.condition = 73.0
	sport_car.speed = 0.0
	_check(session_world.interact_vehicle() and not touch_player.driving and not sport_car.occupied, "Exit independently owned vehicle")
	touch_player.global_position = trail_car.to_global(Vector3(-1.65,0.05,0))
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.interact_vehicle() and session_world.car==trail_car and trail_car.occupied and not sport_car.occupied, "Trail car independently selectable")
	trail_car.speed = 0.0
	_check(session_world.interact_vehicle(), "Exit trail before saving")
	touch_player.global_position = Vector3(26.0,0.05,68.0)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var fleet_saved: bool = slot.save_world(session_world)
	var fleet_data: Dictionary = slot.capture(session_world)
	_check(fleet_data.active_vehicle=="trail" and fleet_data.parked_vehicles.size()==2, "Fleet snapshot preserves active vehicle identity")
	var bad_fleet: Dictionary = fleet_data.duplicate(true)
	bad_fleet.parked_vehicles.sport.fuel = -1.0
	_check(not slot.validate(bad_fleet,session_world), "Invalid parked car fuel rejected")
	bad_fleet = fleet_data.duplicate(true)
	bad_fleet.active_vehicle = "unknown"
	_check(not slot.validate(bad_fleet,session_world), "Unknown active vehicle rejected")
	bad_fleet = fleet_data.duplicate(true)
	bad_fleet.parked_vehicles.sport.position = bad_fleet.car.position.duplicate()
	_check(not slot._safe_positions(bad_fleet,session_world), "Overlapping parked vehicles rejected")
	sport_car.fuel = 100.0
	sport_car.condition = 100.0
	_check(fleet_saved and slot.load_world(session_world) and session_world.car==trail_car and is_equal_approx(sport_car.fuel,42.0) and is_equal_approx(sport_car.condition,73.0), "Independent fleet conditions persist on load")
	_check(not session_world.track_vehicle("unknown") and not session.select_tracked_vehicle("sport"), "Invalid vehicle and wrong menu rejected")
	session.pause_game()
	session.show_inventory()
	session.show_my_vehicles()
	_check(session.menu_state=="my_vehicles" and session.detail.text.contains(sport_car.profile_label()) and session.detail.text.contains("42%") and session.detail.text.contains("73%"), "Vehicle overview lists separate fuel and condition")
	_check(session.select_tracked_vehicle("sport") and session.menu_state=="playing" and session_world.tracked_vehicle_id=="sport", "Selecting owned parked vehicle resumes navigation")
	session_world.refresh_hud()
	_check(session_world.navigation_panel.visible and session_world.navigation_label.text.contains(sport_car.profile_label()) and session_world.tracked_vehicle_navigation().contains(" m"), "HUD tracks parked vehicle with distance")
	var locator_yaw: float = touch_player.rotation.y
	touch_player.rotation.y = 0.0
	_check(session_world.navigation_to(touch_player.global_position+Vector3(0,0,-10))=="↑ 10 m", "Vehicle navigation uses player-relative direction")
	touch_player.rotation.y = locator_yaw
	session.pause_game()
	session.show_inventory()
	session.show_my_vehicles()
	session.clear_vehicle_tracking()
	_check(session_world.tracked_vehicle_id.is_empty() and session.menu_state=="my_vehicles", "Vehicle tracking can be cleared")
	session._go_back()
	_check(session.menu_state=="inventory", "Vehicle overview back returns to inventory")
	session.resume_game()
	_check(session_world.track_vehicle("sport"), "Parked vehicle can be tracked again")
	sport_car.set_occupied(true)
	_check(session_world.tracked_vehicle_navigation().is_empty() and session_world.tracked_vehicle_id.is_empty(), "Tracking ends when vehicle becomes occupied")
	sport_car.set_occupied(false)
	_check(session_world.track_vehicle("sport") and slot.load_world(session_world) and session_world.tracked_vehicle_id.is_empty(), "Loading clears transient vehicle tracking")
	_check(session_world.PUBLIC_DESTINATIONS.size()==7 and not session_world.track_place("unknown") and not session.select_destination("fuel"), "Navigation exposes public destinations and rejects invalid selection")
	_check(session_world.track_vehicle("sport"), "Car tracking available before selecting destination")
	session.pause_game()
	session.show_inventory()
	session.show_navigation()
	_check(session.menu_state=="navigation" and session.buttons.get_child_count()==10, "Navigation menu lists seven destinations, map, minimap toggle and back")
	session_world.suggested_place_id = "workshop"
	session.show_navigation()
	var recommended_buttons := 0
	for nav_button in session.buttons.get_children():
		if nav_button.text.begins_with(session.language.label("NPC recommendation")+":"):
			recommended_buttons += 1
	_check(recommended_buttons==1 and session.buttons.get_child_count()==10 and session_world.tracked_vehicle_id=="sport", "Navigation highlights recommendation without adding buttons or replacing tracked vehicle")
	session_world.suggested_place_id = ""
	session.toggle_minimap()
	_check(not session_world.minimap_enabled and not session_world.minimap.visible, "Minimap can be disabled from navigation menu")
	session.toggle_minimap()
	_check(session_world.minimap_enabled and session_world.minimap.visible, "Minimap can be restored inside public area")
	var mm_center: Vector2 = session_world.minimap.project(session_world.minimap.origin())
	_check(mm_center.is_equal_approx(session_world.minimap.size*0.5) and session_world.minimap.surfaces.size()>0, "Minimap centers current player on actual road data")
	var direct_road: PackedVector2Array = session_world.road_router.shortest_path(Vector2(0,0),Vector2(0,20))
	_check(direct_road.size()==2 and direct_road[0]==Vector2.ZERO and direct_road[1]==Vector2(0,20), "Same-road route uses direct road segment")
	var cross_road: PackedVector2Array = session_world.road_router.shortest_path(Vector2(0,0),Vector2(38,0))
	var cross_length := 0.0
	for route_index in range(1,cross_road.size()):
		cross_length += cross_road[route_index-1].distance_to(cross_road[route_index])
	_check(cross_road.size()==4 and is_equal_approx(cross_length,124.0), "Cross-town route follows junctions rather than crossing buildings")
	var right_instruction: Dictionary = session_world.road_router.next_instruction(PackedVector2Array([Vector2(0,0),Vector2(0,-10),Vector2(20,-10)]))
	_check(right_instruction.label=="Turn right" and right_instruction.distance==10 and right_instruction.remaining==30, "Road instructions identify right turn and remaining length")
	var left_instruction: Dictionary = session_world.road_router.next_instruction(PackedVector2Array([Vector2(0,0),Vector2(0,10),Vector2(20,10)]))
	_check(left_instruction.label=="Turn left" and left_instruction.distance==10, "Road instructions identify left turn")
	var straight_instruction: Dictionary = session_world.road_router.next_instruction(PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2(0,10),Vector2(0,20)]))
	_check(straight_instruction.label=="Continue straight" and straight_instruction.remaining==20, "Straight route ignores duplicate points")
	_check(session_world.road_router.next_instruction(PackedVector2Array()).is_empty(), "Missing route does not invent driving instructions")
	var heading_route := PackedVector2Array([Vector2.ZERO,Vector2(0,-20),Vector2(20,-20)])
	var reverse_instruction: Dictionary = session_world.road_router.heading_instruction(heading_route,Vector2.DOWN)
	_check(reverse_instruction.label=="Turn around" and reverse_instruction.distance==0 and reverse_instruction.remaining==40, "Opposite vehicle heading requests immediate turn around")
	_check(session_world.road_router.heading_instruction(heading_route,Vector2.UP).label=="Turn right", "Aligned vehicle retains next turn instruction")
	_check(session_world.road_router.heading_instruction(heading_route,Vector2.RIGHT).label=="Turn right", "Perpendicular heading avoids false U-turn warning")
	var short_corner := PackedVector2Array([Vector2.ZERO,Vector2(0,-0.5),Vector2(20,-0.5)])
	_check(session_world.road_router.heading_instruction(short_corner,Vector2.RIGHT).label!="Turn around", "Junction lookahead avoids false U-turn from tiny initial segment")
	_check(session_world.road_router.heading_instruction(PackedVector2Array(),Vector2.UP).is_empty(), "Heading guidance requires a valid route")
	_check(session_world.road_router.route_for(Vector2.ZERO,Vector2(0,20))==direct_road and session_world.road_router.route_for(Vector2.ZERO,Vector2(0,10))[1]==Vector2(0,10), "Route cache updates when destination changes")
	_check(session_world.road_router.shortest_path(Vector2(0,0),Vector2(19,0)).is_empty(), "Off-road target does not invent a route")
	var cedar_route: PackedVector2Array = session_world.road_router.shortest_path(Vector2(0,80),Vector2(-104,26))
	_check(cedar_route.size()>=5 and cedar_route[cedar_route.size()-1].is_equal_approx(Vector2(-104,26)), "Public western link connects Cedar Glen to town")
	var mm_rect: Rect2 = session_world.minimap_rect(Vector2(960,540),true)
	_check(not mm_rect.intersects(mobile.button_rects(Vector2(960,540),false).menu) and mm_rect.end.x<=960.0 and session_world.minimap.mouse_filter==Control.MOUSE_FILTER_IGNORE, "Mobile minimap avoids menu button and ignores input")
	session.show_public_map()
	_check(session.menu_state=="public_map" and session.public_map.visible and session.public_map.contains_world(Vector3(0,0,0)), "Public map opens with actual town bounds")
	var map_labels_valid := true
	for label_size in [Vector2(400,280),Vector2(680,460)]:
		var street_labels: Array[Dictionary] = session.public_map.street_label_layout(label_size)
		var label_names: Array[String] = []
		var label_bounds: Array[Rect2] = []
		var frame: Rect2 = session.public_map._map_rect_for(label_size)
		for entry in street_labels:
			label_names.append(entry.name)
			var bounds: Rect2 = entry.bounds
			map_labels_valid = map_labels_valid and frame.encloses(bounds)
			for other in label_bounds:
				map_labels_valid = map_labels_valid and not bounds.intersects(other)
			for destination in session_world.PUBLIC_DESTINATIONS.values():
				var p: Vector3 = destination.point
				var at: Vector2 = session.public_map._project_to_rect(Vector2(p.x,p.z),frame)
				map_labels_valid = map_labels_valid and not bounds.intersects(Rect2(at-Vector2(12,12),Vector2(24,24)))
			label_bounds.append(bounds)
		label_names.sort()
		map_labels_valid = map_labels_valid and label_names==["Alder Avenue","Cedar Road","Main Street","North Street","Pine Avenue","South Street"]
	_check(map_labels_valid, "Six graph-backed street names fit minimum and expanded maps without covering destination pins")
	var map_north: Vector2 = session.public_map.map_point(Vector2(0,-40))
	var map_south: Vector2 = session.public_map.map_point(Vector2(0,100))
	_check(map_north.y<map_south.y and not session.public_map.contains_world(Vector3(0,0,300)), "Map is north up and excludes distant areas")
	_check(session.public_map.contains_world(Vector3(0,0,164)) and session.public_map.contains_world(session_world.country.RACE_POINTS[3]) and not session.public_map.contains_world(Vector3(0,0,166)), "Map covers complete rural race and authored road end")
	var south_race_route: PackedVector2Array = session_world.road_router.shortest_path(Vector2(0,58),Vector2(0,153))
	_check(south_race_route.size()>=2 and south_race_route[south_race_route.size()-1]==Vector2(0,153), "Public road router reaches rural finish")
	_check(session.public_map.destination_at(session.public_map.map_point(Vector2(2,58)))=="race_pineway" and session.public_map.destination_at(session.public_map.map_point(Vector2(2,25)))=="race_city", "Both race starts are selectable map destinations")
	var map_market: Vector3 = session_world.PUBLIC_DESTINATIONS.market.point
	var market_pixel: Vector2 = session.public_map.map_point(Vector2(map_market.x,map_market.z))
	_check(session.public_map.destination_at(market_pixel)=="market" and session.public_map.destination_at(Vector2(-100,-100)).is_empty(), "Map hit test selects actual public marker and rejects outside clicks")
	_check(not session.select_map_destination("invalid") and session_world.tracked_vehicle_id=="sport", "Invalid map selection leaves existing tracking intact")
	session.public_map.destination_pressed.emit("market")
	_check(session.menu_state=="public_map" and session_world.tracked_place_id=="market" and session_world.tracked_vehicle_id.is_empty() and session.detail.text.contains(session_world.tracked_place_navigation()), "Map selection sets real target and updates selected destination")
	_check(session.select_map_destination("market") and session.menu_state=="public_map", "Repeated map selection is harmless")
	var custom_point := Vector2(-60,10)
	var custom_pixel: Vector2 = session.public_map.map_point(custom_point)
	_check(session.public_map.world_point(custom_pixel).is_equal_approx(custom_point), "Map projection converts screen point to world coordinate")
	_check(not session.select_map_waypoint(Vector2(999,999)) and session_world.tracked_place_id=="market", "Out of bounds waypoint rejected without clearing destination")
	session.public_map.waypoint_pressed.emit(custom_point)
	_check(session_world.custom_waypoint_active and session_world.custom_waypoint.is_equal_approx(custom_point) and session_world.tracked_place_id.is_empty(), "Custom waypoint replaces public destination")
	_check(session_world.minimap.tracked_point().get("point")==custom_point, "Minimap shares custom navigation target")
	_check(session.detail.text.contains(session_world.tracked_place_navigation()) and session_world.tracked_place_navigation().contains(" m"), "Custom waypoint displays relative distance and direction")
	_check(session.select_map_destination("market") and not session_world.custom_waypoint_active, "Named destination replaces custom waypoint")
	_check(session.select_map_waypoint(custom_point) and session_world.track_vehicle("sport") and not session_world.custom_waypoint_active, "Vehicle tracking replaces custom waypoint")
	_check(session_world.track_vehicle("sport"), "Restore car tracking for destination menu test")
	session._go_back()
	_check(session.menu_state=="navigation" and not session.public_map.visible, "Map back returns to destination selection")
	_check(session.select_destination("fuel") and session.menu_state=="playing" and session_world.tracked_place_id=="fuel" and session_world.tracked_vehicle_id.is_empty(), "Destination selection replaces vehicle tracking")
	session_world.refresh_hud()
	_check(session_world.navigation_panel.visible and session_world.navigation_label.text==session_world.tracked_place_navigation() and session_world.tracked_place_navigation().contains(" m"), "Public destination direction and distance appear in HUD")
	_check(session_world.track_vehicle("sport") and session_world.tracked_place_id.is_empty(), "Vehicle tracking replaces public destination")
	_check(session_world.track_place("farm"), "Farm destination can be tracked")
	var marker_origin: Vector3 = touch_player.global_position
	var farm_marker_point: Vector3 = country.FARM_BOARD
	touch_player.global_position = farm_marker_point+Vector3(0,0.05,10)
	session_world.refresh_hud()
	_check(session_world.navigation_marker.visible and session_world.navigation_marker.global_position.is_equal_approx(farm_marker_point+Vector3.UP*3.0), "Nearby public target has a world marker at its actual position")
	_check(not session_world.navigation_marker.no_depth_test and session_world.navigation_marker.billboard==BaseMaterial3D.BILLBOARD_ENABLED, "World marker faces camera and respects occlusion")
	touch_player.global_position = farm_marker_point+Vector3(0,0.05,80)
	session_world.refresh_hud()
	_check(not session_world.navigation_marker.visible and session_world.navigation_panel.visible, "Distant target uses HUD without world marker")
	_check(session_world.minimap.visible, "Minimap remains visible within expanded southern district")
	touch_player.global_position = Vector3(0,0.05,166)
	session_world.refresh_hud()
	_check(not session_world.minimap.visible, "Minimap hides outside mapped district")
	touch_player.global_position = marker_origin
	_check(session_world.track_vehicle("sport"), "Vehicle target selected for world marker")
	touch_player.global_position = sport_car.global_position+Vector3(0,0.05,5)
	session_world.refresh_hud()
	_check(session_world.navigation_marker.visible and session_world.navigation_marker.global_position.is_equal_approx(sport_car.global_position+Vector3.UP*2.8), "Owned vehicle marker follows actual car")
	touch_player.global_position = marker_origin
	_check(session_world.track_place("farm"), "Public target selected again")
	session.pause_game()
	session.show_inventory()
	session.show_navigation()
	session.clear_destination()
	_check(session_world.tracked_place_id.is_empty() and session.menu_state=="navigation", "Destination cleared manually")
	session_world.refresh_hud()
	_check(not session_world.navigation_panel.visible and not session_world.navigation_marker.visible, "Navigation panel and world marker hidden without a manual destination")
	var nav_view := Vector2(960,540)
	var nav_desktop: Rect2 = session_world.navigation_panel_rect(nav_view,false)
	var nav_mobile: Rect2 = session_world.navigation_panel_rect(nav_view,true)
	_check(nav_desktop.position.y>nav_mobile.position.y and nav_desktop.end.y<=nav_view.y and nav_mobile.position.x>=0.0, "Navigation panel moves above mobile controls")
	var nav_controls_clear := true
	for nav_rect in mobile.button_rects(nav_view,false).values():
		nav_controls_clear = nav_controls_clear and not nav_mobile.intersects(nav_rect)
	_check(nav_controls_clear and session_world.navigation_panel.mouse_filter==Control.MOUSE_FILTER_IGNORE and session_world.navigation_label.mouse_filter==Control.MOUSE_FILTER_IGNORE, "Navigation panel does not overlap action buttons or intercept input")
	var dialogue_layout_clear := true
	for viewport_size in [Vector2(640,360),Vector2(960,540),Vector2(1280,720),Vector2(1600,720),Vector2(720,1280)]:
		for is_mobile in [false,true]:
			var subtitle_rect: Rect2 = session_world.dialogue_panel_rect(viewport_size,is_mobile)
			dialogue_layout_clear = dialogue_layout_clear and Rect2(Vector2.ZERO,viewport_size).encloses(subtitle_rect) and not subtitle_rect.intersects(session_world.navigation_panel_rect(viewport_size,is_mobile))
			if is_mobile:
				for button_rect in mobile.button_rects(viewport_size,false).values():
					dialogue_layout_clear = dialogue_layout_clear and not subtitle_rect.intersects(button_rect)
	_check(dialogue_layout_clear and session_world.dialogue_panel.mouse_filter==Control.MOUSE_FILTER_IGNORE and session_world.dialogue_label.mouse_filter==Control.MOUSE_FILTER_IGNORE, "Subtitle avoids navigation and touch buttons across five viewport sizes")
	session._go_back()
	_check(session.menu_state=="inventory", "Navigation back returns to inventory")
	session.resume_game()
	session_world.suggested_place_id = "workshop"
	_check(session_world.track_place("market") and slot.load_world(session_world) and session_world.tracked_place_id.is_empty(), "Load resets transient destination")
	_check(session_world.suggested_place_id.is_empty(), "Load clears transient NPC recommendation")
	_check(session_world.track_custom_waypoint(Vector2(0,10)) and slot.load_world(session_world) and not session_world.custom_waypoint_active, "Load clears transient custom waypoint")
	var arrival_origin: Vector3 = touch_player.global_position
	var arrival_point := Vector2(arrival_origin.x,arrival_origin.z)
	_check(session_world.track_custom_waypoint(arrival_point), "Custom arrival fixture selects current map point")
	session_world.update_destination_arrival(0.5)
	_check(session_world.custom_waypoint_active and session_world.arrival_notice_remaining==0.0, "Arrival requires dwell time")
	touch_player.global_position = arrival_origin+Vector3(10,0,0)
	session_world.update_destination_arrival(0.5)
	_check(session_world.destination_dwell==0.0 and session_world.custom_waypoint_active, "Leaving target radius resets arrival timer")
	touch_player.global_position = arrival_origin
	session_world.update_destination_arrival(1.0)
	session_world.refresh_hud()
	_check(not session_world.custom_waypoint_active and session_world.navigation_panel.visible and session_world.navigation_label.text==session_world.language.label("Destination reached"), "Arrival clears target and displays confirmation")
	session_world.update_destination_arrival(3.0)
	session_world.refresh_hud()
	_check(not session_world.navigation_panel.visible, "Arrival notice expires")
	_check(session_world.track_place("farm"), "Named arrival fixture selected")
	touch_player.global_position = country.FARM_BOARD+Vector3(0,4,0)
	session_world.update_destination_arrival(1.0)
	_check(session_world.tracked_place_id=="farm", "Named destination cannot be reached on a different elevation")
	touch_player.global_position = country.FARM_BOARD+Vector3(0,0.05,0)
	session_world.update_destination_arrival(1.0)
	_check(session_world.tracked_place_id.is_empty() and session_world.arrival_notice_remaining>0.0, "Named arrival completes at actual destination")
	_check(session_world.track_vehicle("sport") and session_world.arrival_notice_remaining==0.0, "New target clears previous arrival confirmation")
	session_world.tracked_vehicle_id = ""
	touch_player.global_position = arrival_origin
	var legacy_fleet: Dictionary = fleet_data.duplicate(true)
	legacy_fleet.erase("active_vehicle")
	legacy_fleet.erase("parked_vehicles")
	legacy_fleet.erase("owned_vehicles")
	_check(slot.validate(legacy_fleet,session_world), "Legacy single-car format accepted")
	# Fresh sale fixture, retaining the already validated fleet positions.
	session_world.owned_vehicles.sport = false
	touch_player.global_position = sport_car.to_global(Vector3(-1.65,0.05,0))
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(session_world.wanted_level==0 and session_world.nearby_sale_vehicle_id()=="sport", "Unowned car offers crime choice")
	_check(not session_world.take_unowned_vehicle("sport"), "Unauthorized theft call requires confirmation menu")
	_check(session_world.open_theft_confirmation() and session.menu_state=="confirm_theft", "Theft confirmation opens near sale car")
	session._go_back()
	_check(session.menu_state=="playing" and session_world.wanted_level==0 and not touch_player.driving, "Cancel theft has no consequence")
	var crime_cash: int = session_world.economy.cash
	_check(session_world.open_theft_confirmation() and session.confirm_theft("sport") and touch_player.driving and session_world.car==sport_car and not session_world.owned_vehicles.sport and session_world.stolen_vehicles.sport and session_world.wanted_level==1 and session_world.economy.cash==crime_cash, "Confirmed theft permits driving but does not confer ownership")
	var wanted_before: float = session_world.wanted_remaining
	session_world.advance_wanted(10.0)
	_check(is_equal_approx(session_world.wanted_remaining,wanted_before) and not session_world.can_refuel(), "Stolen driving retains wanted level and blocks service")
	sport_car.speed = 0.0
	_check(session_world.interact_vehicle(), "Exit stolen vehicle")
	session_world.advance_wanted(10.0)
	_check(is_equal_approx(session_world.wanted_remaining,wanted_before-10.0), "Wanted cooldown starts outside stolen car")
	touch_player.global_position = Vector3(26.0,0.05,68.0)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	var crime_saved: bool = slot.save_world(session_world)
	var crime_data: Dictionary = slot.capture(session_world)
	var crime_invalid: Dictionary = crime_data.duplicate(true)
	crime_invalid.crime.stolen.sport = false
	_check(not slot.validate(crime_invalid,session_world), "Unowned active car requires stolen flag")
	crime_invalid = crime_data.duplicate(true)
	crime_invalid.crime.wanted_level = 4
	_check(not slot.validate(crime_invalid,session_world), "Invalid wanted level rejected")
	session_world.stolen_vehicles.sport = false
	session_world.wanted_level = 0
	session_world.wanted_remaining = 0.0
	_check(crime_saved and slot.load_world(session_world) and session_world.stolen_vehicles.sport and not session_world.owned_vehicles.sport and session_world.wanted_level==1, "Wanted and stolen state persist")
	session_world.advance_wanted(200.0)
	_check(session_world.wanted_level==0 and is_zero_approx(session_world.wanted_remaining) and session_world.stolen_vehicles.sport, "Cooldown clears wanted status without granting ownership")
	var patrol = session_world.police
	session_world.update_police(0.0)
	_check(not patrol.pursuit_active and not patrol.visible and patrol.collision_layer==0, "Police unit inactive without wanted status")
	_check(patrol.route.get_baked_length()>190.0 and patrol.route.get_point_count()>20, "Police has closed authored main-road route")
	session_world.wanted_level = 1
	session_world.wanted_remaining = 45.0
	touch_player.global_position = Vector3(20,0.05,70)
	touch_player.velocity = Vector3.ZERO
	session_world.update_police(0.0)
	_check(patrol.pursuit_active and patrol.visible and patrol.collision_layer==1 and patrol.traffic_active, "Wanted status dispatches police without adding civilian traffic")
	_check(patrol.siren.stream is AudioStreamWAV and patrol.siren.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD, "Police uses looped spatial siren")
	patrol.beacon_phase = 0.0
	patrol.update_beacons(0.1)
	_check(patrol.red_beacon.emission_energy_multiplier>patrol.blue_beacon.emission_energy_multiplier, "Red police beacon illuminates")
	patrol.update_beacons(0.4)
	_check(patrol.blue_beacon.emission_energy_multiplier>patrol.red_beacon.emission_energy_multiplier, "Blue police beacon alternates")
	patrol.follow_target(Vector3(2,0.02,135),1)
	_check(patrol.target_near_road and patrol.cruise_speed>10.0, "Patrol pursues target projected to road")
	var patrol_start: Vector3 = patrol.global_position
	touch_player.global_position = Vector3(2,0.05,135)
	touch_player.velocity = Vector3.ZERO
	await _frames(45)
	_check(patrol.global_position.distance_to(patrol_start)>0.3, "Dispatched police physically advances")
	patrol.follow_target(patrol.global_position,1)
	_check(is_zero_approx(patrol.cruise_speed), "Police stops short of projected target")
	session_world.wanted_level = 0
	session_world.wanted_remaining = 0.0
	session_world.update_police(0.0)
	_check(not patrol.pursuit_active and not patrol.visible and not patrol.siren.playing and patrol.collision_layer==0, "Cleared wanted status retires police and siren")
	_check(not session_world.open_surrender(), "Cannot surrender without active wanted status")
	session_world.wanted_level = 2
	session_world.wanted_remaining = 90.0
	session_world.update_police(0.0)
	_check(patrol.pursuit_active and not session_world.can_surrender(), "Distant police cannot receive surrender")
	touch_player.global_position = patrol.global_position+Vector3(0,0.05,7.0)
	touch_player.velocity = Vector3.ZERO
	patrol.speed = 4.0
	_check(not session_world.can_surrender(), "Moving police cannot receive surrender")
	patrol.speed = 0.0
	_check(session_world.open_surrender() and session.menu_state=="confirm_surrender", "Nearby stopped police opens surrender")
	var cash_before_surrender: int = session_world.economy.cash
	session._go_back()
	_check(session_world.wanted_level==2 and session_world.economy.cash==cash_before_surrender and session.menu_state=="playing", "Cancel surrender preserves state")
	session_world.economy.cash = 75
	_check(session_world.surrender_fine()==75 and not session_world.surrender_to_police(), "Fine capped at available balance; confirmation required")
	_check(session_world.open_surrender() and session.confirm_surrender(), "Confirmed surrender processes arrest")
	_check(session_world.economy.cash==0 and session_world.wanted_level==0 and is_zero_approx(session_world.wanted_remaining), "Surrender charges fine and clears wanted")
	_check(not session_world.stolen_vehicles.sport and not session_world.owned_vehicles.sport and session_world.active_vehicle_id=="starter" and session_world.car==touch_car, "Stolen access revoked and active car restored to owned starter")
	_check(session_world.owned_vehicles.trail and not patrol.pursuit_active and not patrol.siren.playing, "Owned vehicles remain and police response ends")
	_check(not session.confirm_surrender() and session_world.economy.cash==0, "Surrender cannot charge twice")
	touch_player.global_position = Vector3(26.0,0.05,68.0)
	touch_player.velocity = Vector3.ZERO
	await _frames(12)
	_check(slot.save_world(session_world) and slot.load_world(session_world) and session_world.wanted_level==0 and not session_world.stolen_vehicles.sport and session_world.economy.cash==0, "Arrest aftermath persists")
	# New pursuit fixture: no actual crime needed to exercise state transitions.
	session_world.wanted_level = 1
	session_world.wanted_remaining = 45.0
	touch_player.global_position = Vector3(20,0.05,70)
	touch_player.velocity = Vector3.ZERO
	session_world.update_police(0.0)
	_check(patrol.pursuit_active and patrol.response_state=="search" and not patrol.has_contact, "Dispatched police searches reported position outside sight")
	var known: Vector3 = patrol.last_seen
	patrol.observe_target(Vector3(70,0.05,130),false,1,1.0)
	_check(patrol.last_seen==known and patrol.response_state=="search" and patrol.cruise_speed<=8.0, "Hidden target does not update last known position")
	var observed: Vector3 = patrol.global_position+Vector3(0,0.05,16.0)
	patrol.observe_target(observed,true,1,0.1)
	_check(patrol.has_contact and patrol.response_state=="pursuit" and patrol.last_seen==observed, "Visible target reacquires pursuit")
	session_world.advance_wanted(10.0)
	_check(is_equal_approx(session_world.wanted_remaining,45.0), "Police contact prevents wanted cooldown")
	patrol.observe_target(Vector3(70,0.05,130),false,1,0.1)
	session_world.advance_wanted(5.0)
	_check(is_equal_approx(session_world.wanted_remaining,40.0) and patrol.last_seen==observed, "Lost contact resumes cooldown and retains last known point")
	touch_player.global_position = patrol.global_position+Vector3(0,0.05,7.0)
	touch_player.velocity = Vector3.ZERO
	patrol.speed = 0.0
	patrol.observe_target(touch_player.global_position,true,1,0.0)
	session_world.economy.cash = 100
	session_world.advance_arrest(2.0)
	_check(is_equal_approx(session_world.arrest_progress,2.0) and session_world.wanted_level==1, "Stationary suspect receives arrest countdown")
	touch_player.velocity = Vector3(3.0,0.0,0.0)
	session_world.advance_arrest(1.0)
	_check(is_zero_approx(session_world.arrest_progress) and session_world.economy.cash==100, "Movement interrupts automatic arrest")
	touch_player.velocity = Vector3.ZERO
	session_world.advance_arrest(4.0)
	_check(session_world.wanted_level==0 and session_world.economy.cash==50 and not patrol.pursuit_active and is_zero_approx(session_world.arrest_progress), "Completed detention applies fine once and ends pursuit")
	session_world.advance_arrest(10.0)
	_check(session_world.economy.cash==50 and session_world.wanted_level==0, "Inactive pursuit cannot repeat automatic arrest")
	var city_patrol = session_world.city_police
	_check(session_world.police_units.size()==2 and city_patrol!=patrol and city_patrol.route.get_baked_length()>200.0, "Two independent police districts use separate road routes")
	_check(session_world.active_police_count()==0 and not city_patrol.visible, "Both police units inactive when not wanted")
	session_world.wanted_level = 1
	session_world.wanted_remaining = 45.0
	touch_player.global_position = Vector3(2,0.05,12.0)
	touch_player.velocity = Vector3.ZERO
	session_world.update_police(0.0)
	_check(city_patrol.pursuit_active and not patrol.pursuit_active, "City response dispatches only city unit")
	session_world.wanted_level = 2
	session_world.wanted_remaining = 90.0
	touch_player.global_position = Vector3(2,0.05,55.0)
	session_world.update_police(0.0)
	_check(session_world.active_police_count()==2, "Higher wanted level dispatches neighboring district reinforcement")
	city_patrol.observe_target(touch_player.global_position,true,2,0.0)
	patrol.observe_target(touch_player.global_position,false,2,0.0)
	_check(session_world.any_police_contact(), "Contact by either patrol pauses wanted cooldown")
	session_world.retire_police()
	_check(session_world.active_police_count()==0 and not city_patrol.siren.playing and not patrol.siren.playing, "Retiring police stops all responding units")
	session_world.wanted_level = 0
	session_world.wanted_remaining = 0.0
	var foot = session_world.officers[0]
	_check(session_world.officers.size()==2 and not foot.deployed and foot.collision_layer==0, "One inactive officer per patrol")
	session_world.wanted_level = 1
	session_world.wanted_remaining = 45.0
	touch_player.global_position = Vector3(20,0.05,70)
	touch_player.velocity = Vector3.ZERO
	session_world.update_police(0.0)
	patrol.speed = 0.0
	var foot_target: Vector3 = patrol.global_position+Vector3(0,0.05,7.0)
	touch_player.global_position = foot_target
	_check(session_world.deploy_officer(foot,foot_target) and foot.deployed and foot.visible and foot.collision_layer==2, "Officer exits at clear side of stopped police vehicle")
	_check(foot.avatar.jacket_color==Color("#283c55") and foot.avatar.head.get_child_count()>0, "Officer has uniformed animated avatar")
	foot.observe(foot_target,true,false)
	_check(foot.has_contact and foot.destination==foot_target and session_world.any_police_contact(), "Officer pursues visible target and shares wanted contact")
	var old_foot_target: Vector3 = foot.last_seen
	foot.observe(Vector3(70,0.05,130),false,false)
	_check(not foot.has_contact and foot.destination==old_foot_target, "Officer searches last visible position")
	foot.observe(foot_target,true,false)
	var foot_start: Vector3 = foot.global_position
	await _frames(24)
	_check(foot.global_position.distance_to(foot_start)>0.15, "Officer physically walks toward target")
	foot.observe(foot_target,false,true)
	_check(foot.returning and not foot.has_contact and foot.destination==patrol.global_position, "Officer returns to patrol instead of chasing a moving car")
	session_world.retire_police()
	_check(session_world.active_officer_count()==0 and not foot.visible and foot.collision_layer==0, "Ending response retires officers and disables collision")
	session_world.wanted_level = 0
	session_world.wanted_remaining = 0.0
	# Isolated navigation fixture on the clear southern main road.
	var nav_npc = load("res://scripts/pedestrian.gd").new()
	nav_npc.name = "NavigationFixture"
	nav_npc.position = Vector3(0,0.05,110)
	nav_npc.walking_speed = 2.0
	nav_npc.route.assign([Vector3(0,0.05,110),Vector3(0,0.05,118)])
	session_world.add_child(nav_npc)
	nav_npc.set_physics_process(false)
	var nav_wall := StaticBody3D.new()
	nav_wall.collision_layer = 1
	nav_wall.position = Vector3(0,0.8,112.0)
	var nav_shape := BoxShape3D.new()
	nav_shape.size = Vector3(1.0,1.6,0.6)
	var nav_collider := CollisionShape3D.new()
	nav_collider.shape = nav_shape
	nav_wall.add_child(nav_collider)
	session_world.add_child(nav_wall)
	await _frames(3)
	var nav_goal := Vector3(0,0.05,118)
	_check(not nav_npc._navigation_clear(Vector3(0,0,1),2.0), "Navigation detects solid obstacle in straight route")
	var detour: Vector3 = nav_npc.navigate_toward(nav_goal,3.8,0.35,0.16)
	_check(nav_npc.navigation_avoiding and absf(detour.x)>0.3 and detour.length()>0.1, "Shared navigation selects a free side instead of walking into obstacle")
	var retained: Vector3 = nav_npc.navigate_toward(nav_goal,3.8,0.35,0.02)
	_check(retained.is_equal_approx(detour), "Cached direction prevents steering jitter between probes")
	nav_npc.reset_navigation()
	_check(not nav_npc.navigation_avoiding and is_zero_approx(nav_npc.navigation_detour), "Reset clears cached detour")
	nav_npc.navigation_avoiding = true
	nav_npc.navigation_side = 1.0
	nav_npc.update_navigation_progress(1.1,Vector3.ZERO,Vector3.ZERO)
	_check(nav_npc.navigation_side==-1.0 and is_zero_approx(nav_npc.navigation_stuck), "Blocked NPC retries opposite direction")
	nav_npc.reset_navigation()
	nav_npc.set_physics_process(true)
	await _frames(210)
	_check(nav_npc.global_position.z>113.0, "Pedestrian advances beyond the physical obstacle")
	nav_wall.queue_free()
	await _frames(2)
	nav_npc.reset_navigation()
	var straight: Vector3 = nav_npc.navigate_toward(nav_npc.global_position+Vector3(0,0,4),2.0,0.35,0.16)
	_check(not nav_npc.navigation_avoiding and straight.z>1.9, "NPC resumes direct movement when path clears")
	nav_npc.queue_free()
	_check(foot.has_method("navigate_toward"), "Police officer inherits the same navigation logic")
	var outer_resident = session_world.pedestrians[7]
	var jogger = session_world.pedestrians[11]
	_check(session_world.pedestrians.size()==15 and outer_resident.has_daily_schedule and not outer_resident.rural_resident, "Additional urban residents use independent schedules")
	_check(outer_resident.accessory_style==1 and jogger.accessory_style==2 and jogger.walking_speed>outer_resident.walking_speed, "Population varies clothing accessories and pace")
	outer_resident.global_position = outer_resident.home_point+Vector3(0,0.05,2.0)
	outer_resident.velocity = Vector3.ZERO
	outer_resident.update_daily_routine(23.0)
	_check(outer_resident.routine_state=="return", "Urban resident returns to home area at night")
	outer_resident.global_position = outer_resident.home_point+Vector3.UP*0.05
	outer_resident.update_daily_routine(23.0)
	_check(outer_resident.routine_state=="home", "Urban resident rests near home")
	outer_resident.update_daily_routine(10.0)
	_check(outer_resident.routine_state=="walk", "Urban resident resumes daytime schedule")
	outer_resident.pause_remaining = 0.0
	_check(outer_resident.greet(outer_resident.global_position+Vector3.RIGHT).contains("Lovely day"), "New civilian role has distinct greeting")
	# Test pose cadence independently of movement and collision.
	outer_resident.set_detail_distance(5.0,0)
	_check(outer_resident.detail_tier==0 and is_zero_approx(outer_resident.pose_interval), "Nearby civilian retains full animation cadence")
	outer_resident.set_detail_distance(30.0,0)
	_check(outer_resident.detail_tier==1 and is_equal_approx(outer_resident.pose_interval,0.08), "Medium-distance civilian uses reduced animation cadence")
	outer_resident.set_detail_distance(100.0,0)
	var pose_count: int = outer_resident.visual_update_count
	outer_resident.update_visual_pose(0.10,Vector3.ZERO)
	_check(outer_resident.visual_update_count==pose_count and outer_resident.detail_tier==2, "Distant civilian skips unnecessary pose updates")
	outer_resident.update_visual_pose(0.16,Vector3.ZERO)
	_check(outer_resident.visual_update_count==pose_count+1 and outer_resident.is_physics_processing() and outer_resident.collision_layer==2, "Distant pose refresh retains physics and collision")
	outer_resident.set_detail_distance(30.0,2)
	_check(outer_resident.detail_tier==0 and is_zero_approx(outer_resident.pose_interval), "High quality increases full animation radius")
	session_world.set_npc_detail_quality(0)
	touch_player.global_position = outer_resident.global_position+Vector3(0,0.05,3)
	session_world.update_npc_detail(0.25)
	_check(outer_resident.detail_tier==0 and foot.pose_interval==0.0, "World detail follows player and leaves police animation unchanged")
	session_world.set_npc_detail_quality(2)
	# Portable transfer works against the last committed safe snapshot.
	var portable_original: Dictionary = slot._read(slot.path,session_world)
	var portable_code: String = slot.export_portable(session_world)
	_check(portable_code.begins_with(slot.PORTABLE_PREFIX) and not portable_original.is_empty(), "Last saved snapshot exports as portable code")
	var portable_decoded: Dictionary = slot.decode_portable(portable_code,session_world)
	_check(portable_decoded==portable_original, "Portable code round-trips complete saved data")
	var corrupt_code := portable_code.substr(0,portable_code.length()-8)
	_check(slot.decode_portable(corrupt_code,session_world).is_empty() and not slot.import_portable(corrupt_code,session_world), "Truncated transfer rejected before replacement")
	_check(slot._read(slot.path,session_world)==portable_original, "Invalid import leaves original save intact")
	_check(slot.decode_portable("A".repeat(slot.MAX_PORTABLE_CHARS+1),session_world).is_empty(), "Oversized portable code rejected")
	var portable_changed := portable_original.duplicate(true)
	portable_changed.economy.cash = 321
	var replacement: String = slot.encode_portable(portable_changed,session_world)
	_check(not replacement.is_empty() and slot.decode_portable(replacement.replace("\n","\r\n"),session_world).economy.cash==321, "Transfer accepts Windows line endings")
	# Reset to an open area before validation; use existing safe saved coordinates.
	touch_player.global_position = Vector3(26,0.05,68)
	touch_player.velocity = Vector3.ZERO
	await _frames(3)
	_check(slot.import_portable(replacement,session_world) and slot._read(slot.path,session_world).economy.cash==321, "Valid import replaces disk snapshot")
	_check(slot._read(slot.path+".bak",session_world)==portable_original, "Previous save retained as backup")
	_check(session_world.economy.cash!=321 and slot.load_world(session_world) and session_world.economy.cash==321, "Import does not alter live world until load")
	session.show_title()
	session.show_save_transfer("title")
	session.show_import_code()
	_check(session.menu_state=="save_import" and not session.confirm_import_code("invalid"), "Title transfer rejects invalid input")
	_check(session.confirm_import_code(portable_code) and session.menu_state=="confirm_import", "Valid code requires explicit confirmation")
	session._go_back()
	_check(session.menu_state=="save_transfer" and slot._read(slot.path,session_world).economy.cash==321, "Cancel import keeps current saved snapshot")
	session._go_back()
	_check(session.menu_state=="title", "Transfer menu returns to title")
	session.resume_game()
	# Pineway service interior and separate on-foot purchases.
	var service_space: PhysicsDirectSpaceState3D = session_world.get_world_3d().direct_space_state
	var service_entry := PhysicsRayQueryParameters3D.create(Vector3(27,1.3,76.8),Vector3(27,1.3,80.5),1)
	var service_wall := PhysicsRayQueryParameters3D.create(Vector3(24,1.3,76.8),Vector3(24,1.3,80.5),1)
	_check(service_space.intersect_ray(service_entry).is_empty() and not service_space.intersect_ray(service_wall).is_empty(), "Pineway shop entrance open while facade retains collision")
	_check(not session_world.open_service_shop() and not session_world.purchase_service_coffee(), "Service shop refuses remote purchases")
	touch_player.global_position = Vector3(27,0.05,83)
	touch_player.velocity = Vector3.ZERO
	session_world.economy.cash = 30
	session_world.economy.sprint_bonus_remaining = 0.0
	session_world.economy.inventory.clear()
	await _frames(3)
	_check(session_world.open_service_shop() and session.menu_state=="service_shop", "On-foot service counter opens shop")
	_check(session.buy_service_item("water") and session_world.economy.cash==27 and session_world.economy.inventory.get("water",0)==1, "Service store sells shared supplies")
	_check(not session_world.accept_market_delivery() and not session.buy_service_item("invalid"), "Service store cannot accept Cedar delivery or invalid item")
	_check(session.buy_service_coffee() and session_world.economy.cash==23 and is_equal_approx(session_world.economy.sprint_bonus_remaining,20.0) and touch_player.supply_sprint_bonus, "Coffee gives immediate bounded sprint bonus")
	_check(not session.buy_service_coffee() and session_world.economy.cash==23, "Active coffee bonus cannot be stacked")
	session_world.economy.advance(21.0)
	session_world.economy.cash = 3
	_check(not session.buy_service_coffee() and session_world.economy.cash==3, "Insufficient balance prevents coffee purchase")
	session._go_back()
	_check(session.menu_state=="playing" and not paused, "Service store back resumes world")
	touch_player.global_position = Vector3(27,0.05,79.5)
	_check(not session_world.can_trade_at_service_shop(), "Shop interaction requires counter proximity")
	var service_clerk = session_world.pedestrians[13]
	_check(service_clerk.stationary_clerk and service_clerk.identity_id=="p014" and service_clerk.greet(Vector3(27,0.05,83)).contains("Pineway Service"), "Service clerk has separate identity and greeting")
	var garage_entry := PhysicsRayQueryParameters3D.create(Vector3(44,1.2,84),Vector3(44,1.2,90),1)
	var garage_wall := PhysicsRayQueryParameters3D.create(Vector3(40,1.2,84),Vector3(40,1.2,90),1)
	_check(service_space.intersect_ray(garage_entry).is_empty() and not service_space.intersect_ray(garage_wall).is_empty(), "Workshop has open vehicle entrance and solid facade")
	_check(not session_world.open_workshop() and not session_world.buy_vehicle_paint("red"), "Workshop rejects remote paint purchase")
	var painting_car = session_world.car
	painting_car.global_position = Vector3(44,0.02,90.5)
	painting_car.rotation.y = 0.0
	painting_car.speed = 0.0
	touch_player.set_driving(true)
	painting_car.set_occupied(true)
	session_world.economy.cash = 60
	_check(session_world.open_workshop() and session.menu_state=="workshop", "Stopped owned car opens workshop")
	_check(not session.buy_paint("red"), "Paint requires dedicated paint menu")
	session.show_workshop_paint()
	_check(session.menu_state=="workshop_paint" and not session_world.buy_vehicle_repair(), "Paint menu cannot purchase repair")
	var previous_condition: float = painting_car.condition
	var previous_fuel: float = painting_car.fuel
	_check(session.buy_paint("red") and painting_car.paint_id=="red" and session_world.economy.cash==35, "Paint purchase applies selected color and charges once")
	_check(not session.buy_paint("red") and not session.buy_paint("invalid") and session_world.economy.cash==35, "Repeated and invalid paint rejected")
	_check(painting_car.condition==previous_condition and painting_car.fuel==previous_fuel, "Paint preserves fuel and condition")
	var painted_snapshot: Dictionary = slot.capture(session_world)
	_check(painted_snapshot.car.paint=="red" and slot.validate(painted_snapshot,session_world), "Paint stored in active vehicle save")
	painted_snapshot.car.paint = "invalid"
	_check(not slot.validate(painted_snapshot,session_world), "Unknown saved paint rejected")
	session._go_back()
	_check(session.menu_state=="workshop", "Paint menu returns to workshop")
	painting_car.condition = 50.0
	session_world.economy.cash = 29
	_check(session_world.repair_quote()==30 and not session.repair_at_workshop() and painting_car.condition==50.0 and session_world.economy.cash==29, "Workshop repair rejects insufficient funds")
	session_world.economy.cash = 30
	_check(session.repair_at_workshop() and painting_car.condition==100.0 and session_world.economy.cash==0, "Workshop repair restores condition and charges correct price")
	_check(not session.repair_at_workshop() and painting_car.fuel==previous_fuel and painting_car.paint_id=="red", "Repair preserves fuel and paint and cannot charge twice")
	session._go_back()
	_check(session.menu_state=="playing", "Workshop back resumes game")
	_check(not session_world.buy_vehicle_repair(), "Repair rejected outside authorized menus")
	_check(not session_world.buy_engine_upgrade(), "Engine purchase requires tuning menu")
	_check(not session_world.restore_factory_engine(), "Engine restore requires tuning menu")
	_check(not session_world.toggle_vehicle_brakes(), "Brake upgrade requires tuning menu")
	_check(session_world.open_workshop(), "Workshop reopens for tuning")
	session.show_workshop_tuning()
	session_world.economy.cash = 200
	var stock_speed: float = painting_car.profile_max_speed()
	var stock_accel: float = painting_car.profile_acceleration()
	var stock_fuel_rate: float = painting_car.profile_fuel_rate()
	_check(session.buy_engine() and painting_car.engine_upgrade and session_world.economy.cash==110, "Engine upgrade charged once")
	_check(is_equal_approx(painting_car.profile_max_speed(),stock_speed*1.12) and is_equal_approx(painting_car.profile_acceleration(),stock_accel*1.20) and is_equal_approx(painting_car.profile_fuel_rate(),stock_fuel_rate*1.15), "Engine changes physical performance and consumption")
	_check(not session.buy_engine() and session_world.economy.cash==110, "Duplicate engine upgrade rejected")
	_check(session.buy_wheels("sport") and painting_car.wheel_style=="sport" and painting_car.wheel_style_parts[0].visible and session_world.economy.cash==75, "Sport wheels change visible rim spokes")
	var previous_gravel: float = painting_car.profile_surface_grip("gravel")
	_check(session.buy_wheels("trail") and painting_car.profile_surface_grip("gravel")>previous_gravel and painting_car.profile_surface_grip("asphalt")<1.0 and session_world.economy.cash==30, "Trail wheels improve gravel grip with paved tradeoff")
	_check(not session.buy_wheels("trail") and not session.buy_wheels("sport") and session_world.economy.cash==30, "Duplicate or unaffordable wheels refused")
	var tuned_snapshot: Dictionary = slot.capture(session_world)
	_check(tuned_snapshot.car.engine_upgrade and tuned_snapshot.car.wheel_style=="trail" and slot.validate(tuned_snapshot,session_world), "Per-car tuning serialized")
	tuned_snapshot.car.wheel_style = "invalid"
	_check(not slot.validate(tuned_snapshot,session_world), "Invalid wheel style rejected by save validation")
	_check(session.restore_engine() and not painting_car.engine_upgrade and session_world.economy.cash==30, "Factory engine restored free without refund")
	_check(is_equal_approx(painting_car.profile_max_speed(),stock_speed) and is_equal_approx(painting_car.profile_acceleration(),stock_accel) and is_equal_approx(painting_car.profile_fuel_rate(),stock_fuel_rate), "Restoration resets speed acceleration and fuel rate")
	_check(not session.restore_engine() and not session.buy_engine() and session_world.economy.cash==30, "Repeated restore and unaffordable reinstall refused")
	var restored_snapshot: Dictionary = slot.capture(session_world)
	_check(not restored_snapshot.car.engine_upgrade and restored_snapshot.car.wheel_style=="trail" and slot.validate(restored_snapshot,session_world), "Restored engine persists without changing wheels")
	_check(not session.change_brakes() and not painting_car.brake_upgrade and session_world.economy.cash==30, "Insufficient balance prevents sport brakes")
	session_world.economy.cash = 100
	var stock_braking: float = painting_car.braking_acceleration()
	_check(session.change_brakes() and painting_car.brake_upgrade and session_world.economy.cash==35, "Sport brake installation costs 65 dollars")
	_check(is_equal_approx(painting_car.braking_acceleration(),stock_braking*1.20), "Sport brakes multiply existing grip-limited braking")
	var brake_snapshot: Dictionary = slot.capture(session_world)
	_check(brake_snapshot.car.brake_upgrade and slot.validate(brake_snapshot,session_world), "Brake upgrade serialized per car")
	brake_snapshot.car.brake_upgrade = "invalid"
	_check(not slot.validate(brake_snapshot,session_world), "Invalid brake upgrade rejected")
	brake_snapshot.car.erase("brake_upgrade")
	_check(slot.validate(brake_snapshot,session_world), "Legacy save without brake upgrade accepted")
	_check(session.change_brakes() and not painting_car.brake_upgrade and session_world.economy.cash==35 and is_equal_approx(painting_car.braking_acceleration(),stock_braking), "Factory brakes restored without refund")
	session._go_back()
	_check(session.menu_state=="workshop", "Tuning submenu returns to workshop")
	session._go_back()
	var mechanic = session_world.pedestrians[14]
	_check(mechanic.identity_id=="p015" and mechanic.stationary_clerk and mechanic.greet(Vector3(46,0.05,89.8)).contains("custom part"), "Workshop mechanic has separate identity and greeting")
	_check(not session_world.toggle_vehicle_body_part("spoiler"), "Body purchase requires customization menu")
	_check(session_world.open_workshop(), "Workshop accessible for body upgrades")
	session.show_workshop_body()
	session_world.economy.cash = 100
	var original_top_speed: float = painting_car.profile_max_speed()
	_check(session.change_body_part("spoiler") and painting_car.body_part_nodes.spoiler.visible and session_world.economy.cash==70, "Spoiler fitted and charged")
	_check(session.change_body_part("bumper") and session.change_body_part("skirts") and session_world.economy.cash==5, "Bumper and side skirts fitted")
	_check(not session.change_body_part("invalid") and is_equal_approx(painting_car.profile_max_speed(),original_top_speed), "Invalid part rejected and cosmetic parts preserve speed")
	_check(session.change_body_part("spoiler") and not painting_car.body_part_nodes.spoiler.visible and session_world.economy.cash==5, "Removing part is free without refund")
	_check(not session.change_body_part("spoiler"), "Insufficient balance prevents reinstall")
	var custom_snapshot: Dictionary = slot.capture(session_world)
	_check(custom_snapshot.car.body_upgrades.bumper and custom_snapshot.car.body_upgrades.skirts and slot.validate(custom_snapshot,session_world), "Body parts persist per car")
	custom_snapshot.car.body_upgrades.bumper = "invalid"
	_check(not slot.validate(custom_snapshot,session_world), "Malformed body upgrade rejected")
	session._go_back()
	_check(session.menu_state=="workshop", "Body menu returns to workshop")
	session._go_back()
	session_world.economy.restore({"cash":100,"inventory":{}})
	session_world.wanted_level = 0
	painting_car.fuel = 100.0
	painting_car.speed = 0.0
	painting_car.global_position = session_world.country.CITY_RACE_START
	_check(not session_world.can_start_city_race() and not session_world.open_city_race(), "City circuit locked until rural solo completion")
	_check(session_world.public_destination_label("race_city").contains(session_world.language.label("Locked: complete Pineway time trial")), "Locked city race remains discoverable with unlock requirement")
	painting_car.global_position = session_world.country.RACE_START
	_check(session_world.open_race() and session_world.start_race(), "Pineway time trial starts at sign")
	session.resume_game()
	_check(session_world.race_active and session_world.country.race_markers[0].visible and not session_world.economy.can_start_taxi() and not session_world.economy.can_start_cleanup() and not session_world.economy.can_start_farm() and not session_world.economy.can_accept_delivery(), "Race locks competing jobs and displays gate")
	painting_car.global_position = session_world.country.RACE_POINTS[1]
	session_world.advance_race(0.016)
	_check(not session_world.race_active and session_world.economy.cash==100 and not session_world.economy.race_in_progress, "Teleport cancels race and releases job lock")
	painting_car.global_position = session_world.country.RACE_START
	_check(session_world.open_race() and session_world.start_race(), "Race restarts after cancellation")
	session.resume_game()
	for race_step in range(1,96):
		painting_car.global_position = session_world.country.RACE_START+Vector3(0,0,race_step)
		session_world.advance_race(0.1)
	_check(not session_world.race_active and session_world.economy.races_completed==1 and session_world.economy.cash==135 and session_world.economy.race_best_time>0.0 and not session_world.country.race_markers[3].visible, "Sequential checkpoint samples pay once and record time")
	session_world.finish_race(true)
	_check(session_world.economy.cash==135, "Inactive race cannot pay again")
	var race_snapshot: Dictionary = slot.capture(session_world)
	_check(slot.validate(race_snapshot,session_world) and race_snapshot.economy.races_completed==1, "Race result persists in valid save")
	race_snapshot.economy.race_best_time = 25.0
	_check(not slot.validate(race_snapshot,session_world), "Invalid race record rejected")
	race_snapshot.economy.erase("races_completed")
	race_snapshot.economy.erase("race_best_time")
	_check(slot.validate(race_snapshot,session_world), "Legacy save without race records accepted")
	painting_car.global_position = session_world.country.RACE_START
	_check(session_world.open_race() and session_world.start_race(), "Race remains repeatable")
	session.resume_game()
	session_world.advance_race(21.0)
	_check(not session_world.race_active and session_world.economy.cash==135 and session_world.race_result=="Time trial expired", "Expired race pays nothing")
	var solo_record: float = session_world.economy.race_best_time
	painting_car.global_position = session_world.country.RACE_START
	painting_car.rotation.y = PI
	_check(session_world.open_race() and session_world.start_race(true), "Duel starts with an AI rival")
	session.resume_game()
	_check(session_world.race_countdown==3.0 and painting_car.race_start_locked and session_world.race_rival.visible, "Duel countdown locks player and deploys rival")
	_check(session_world.duel_level=="normal" and session_world.race_rival.target_speed==12.0, "Default duel remains normal")
	session_world.advance_race(1.0)
	_check(session_world.race_elapsed==0.0 and session_world.race_rival.global_position.z==58.0 and painting_car.race_start_locked, "Countdown does not consume race time")
	session_world.advance_race(2.0)
	_check(not painting_car.race_start_locked and session_world.race_countdown==0.0, "Countdown releases player")
	var rival_start_z: float = session_world.race_rival.global_position.z
	session_world.advance_race(0.1)
	_check(session_world.race_rival.global_position.z>rival_start_z, "Rival advances physically along its lane")
	for z in range(59,154):
		painting_car.global_position = Vector3(2,0.02,z)
		session_world.advance_race(0.1)
	_check(not session_world.race_active and session.menu_state=="duel_results" and session_world.duel_result_won and session_world.economy.cash==185, "Winning duel grants reward and results menu")
	_check(session_world.economy.races_completed==1 and is_equal_approx(session_world.economy.race_best_time,solo_record), "Duel preserves solo records")
	_check(not session_world.race_rival.visible and session_world.race_rival.collision_layer==0 and not session_world.economy.race_in_progress, "Rival retires and releases job lock")
	session_world.finish_race(true)
	_check(session_world.economy.cash==185, "Duel reward cannot be repeated")
	session._go_back()
	_check(session.menu_state=="playing", "Duel results can resume world")
	painting_car.global_position = session_world.country.RACE_START
	_check(session_world.open_race() and session_world.start_race(true), "Duel can restart")
	session.resume_game()
	session_world.advance_race(3.0)
	session_world.race_rival.finish_time = 1.0
	session_world.race_rival.finished = true
	for z in range(59,154):
		painting_car.global_position = Vector3(2,0.02,z)
		session_world.advance_race(0.1)
	_check(not session_world.duel_result_won and session_world.race_result=="Duel lost" and session_world.economy.cash==185, "Finishing after rival gives no payout")
	session._go_back()
	painting_car.global_position = session_world.country.RACE_START
	_check(session_world.open_race() and not session_world.start_race(true,"invalid") and not session_world.race_active, "Invalid duel difficulty rejected")
	_check(session_world.start_race(true,"easy") and session_world.race_rival.target_speed==9.0, "Easy duel uses slower opponent")
	session.resume_game()
	session_world.advance_race(3.0)
	for z in range(59,154):
		painting_car.global_position = Vector3(2,0.02,z)
		session_world.advance_race(0.1)
	_check(session_world.duel_result_won and session_world.duel_result_reward==35 and session_world.economy.cash==220, "Easy duel pays selected reward")
	session._go_back()
	painting_car.global_position = session_world.country.RACE_START
	_check(session_world.open_race() and session_world.start_race(true,"hard") and session_world.race_rival.target_speed==16.0, "Hard duel uses faster opponent")
	session.resume_game()
	session_world.finish_race(false)
	_check(session_world.race_rival.target_speed==12.0 and session_world.duel_level=="normal" and session_world.economy.cash==220 and not session_world.economy.race_in_progress, "Cancelled duel resets difficulty and releases job lock")
	session._go_back()
	painting_car.global_position = session_world.country.CITY_RACE_START
	var city_on_road := true
	var city_previous: Vector3 = session_world.country.CITY_RACE_START
	for city_target in session_world.country.CITY_RACE_POINTS:
		var city_samples := ceili(city_previous.distance_to(city_target)*4.0)
		for sample in range(city_samples+1):
			var city_sample := city_previous.lerp(city_target,float(sample)/float(city_samples))
			city_on_road = city_on_road and session_world.road_network.is_road(Vector2(city_sample.x,city_sample.z))
		city_previous = city_target
	_check(city_on_road and session_world.country.city_race_markers.size()==9, "City circuit gates and sampled route are on current roads")
	_check(session_world.open_city_race() and not session_world.start_race(true,"normal",true) and session_world.start_race(false,"normal",true), "City circuit unlocks after rural solo and rejects duel")
	session.resume_game()
	_check(session_world.race_city and session_world.race_limit()==50.0 and session_world.country.city_race_markers[0].visible and not session_world.country.race_markers[0].visible and not session_world.economy.can_start_taxi(), "City circuit uses own gates and shared job lock")
	session_world.custom_waypoint_active = true
	session_world.custom_waypoint = Vector2(2,25)
	session_world.update_destination_arrival(10.0)
	var race_nav_target: Dictionary = session_world.race_navigation_target()
	var race_nav_route: PackedVector2Array = session_world.race_navigation_route()
	_check(session_world.custom_waypoint_active and session_world.active_navigation_target().point==session_world.country.CITY_RACE_POINTS[0] and race_nav_target.point==session_world.country.CITY_RACE_POINTS[0], "Race guidance overrides without consuming manual waypoint")
	_check(race_nav_route.size()==10 and race_nav_route[0]==Vector2(2,25) and race_nav_route[1]==Vector2(2,41) and race_nav_route[9]==Vector2(2,25), "Race guidance follows ordered remaining gates")
	session_world.refresh_navigation_panel()
	session_world.refresh_navigation_marker()
	_check(session_world.navigation_panel.visible and session_world.navigation_label.text==session_world.race_navigation_hint() and not session_world.navigation_marker.visible, "Race navigation panel shows next gate without duplicate world marker")
	_check(session_world.minimap.tracked_point().point==Vector2(2,41), "Minimap prioritizes next race gate")
	session.show_inventory()
	session.show_navigation()
	session.show_public_map()
	_check(session.public_map.displayed_route()==race_nav_route and session.detail.text.contains(session_world.race_navigation_hint()), "Public map displays ordered race route and next checkpoint")
	_check(not session.select_map_destination("fuel") and not session.select_map_waypoint(Vector2(0,0)) and session_world.custom_waypoint==Vector2(2,25), "Race map cannot replace pre-race waypoint")
	_check(session_world.can_track_vehicle("trail") and not session_world.track_vehicle("trail") and not session_world.track_place("fuel") and not session_world.track_custom_waypoint(Vector2.ZERO) and session_world.custom_waypoint_active and session_world.custom_waypoint==Vector2(2,25), "Race rejects direct navigation changes including a valid parked vehicle")
	session.show_inventory()
	session.show_my_vehicles()
	var race_tracking_disabled := true
	var race_tracking_buttons := 0
	for race_vehicle_button in session.buttons.get_children():
		if race_vehicle_button.text.begins_with(session.language.label("Track vehicle")+":"):
			race_tracking_buttons += 1
			race_tracking_disabled = race_tracking_disabled and race_vehicle_button.disabled
	_check(race_tracking_buttons>0 and race_tracking_disabled and not session.select_tracked_vehicle("trail") and session_world.custom_waypoint_active, "My vehicles cannot replace navigation during race")
	# Simulate a pre-existing tracked vehicle instead of a custom waypoint.
	session_world.custom_waypoint_active = false
	session_world.tracked_vehicle_id = "trail"
	session.show_my_vehicles()
	session.clear_vehicle_tracking()
	_check(session_world.tracked_vehicle_id=="trail", "My vehicles cannot clear pre-race vehicle tracking")
	session_world.tracked_vehicle_id = ""
	session_world.custom_waypoint_active = true
	session.resume_game()
	city_previous = session_world.country.CITY_RACE_START
	for city_target in session_world.country.CITY_RACE_POINTS:
		var city_steps := ceili(city_previous.distance_to(city_target))
		for step in range(1,city_steps+1):
			painting_car.global_position = city_previous.lerp(city_target,float(step)/float(city_steps))
			session_world.advance_race(0.1)
		city_previous = city_target
	_check(not session_world.race_active and session_world.economy.city_races_completed==1 and session_world.economy.cash==285 and session_world.economy.city_race_best_time>0.0, "City circuit awards 65 once and stores separate record")
	_check(session_world.race_navigation_route().is_empty() and session_world.race_navigation_target().is_empty() and session_world.custom_waypoint_active and session_world.minimap.tracked_point().point==Vector2(2,25), "Finishing race restores prior waypoint and removes race route")
	_check(session_world.track_vehicle("trail") and session_world.tracked_vehicle_id=="trail" and not session_world.custom_waypoint_active, "Vehicle tracking becomes available after race")
	session_world.tracked_vehicle_id = ""
	session_world.clear_place_navigation()
	_check(session_world.economy.races_completed==1 and is_equal_approx(session_world.economy.race_best_time,solo_record) and not session_world.country.city_race_markers[8].visible and not session_world.economy.race_in_progress, "City completion preserves rural record and resets gates")
	session_world.finish_race(true)
	_check(session_world.economy.cash==285, "City payout cannot repeat")
	var city_snapshot: Dictionary = slot.capture(session_world)
	_check(slot.validate(city_snapshot,session_world) and city_snapshot.economy.city_races_completed==1, "City record survives save validation")
	city_snapshot.economy.city_race_best_time = 51.0
	_check(not slot.validate(city_snapshot,session_world), "Invalid city record rejected")
	city_snapshot.economy.erase("city_races_completed")
	city_snapshot.economy.erase("city_race_best_time")
	_check(slot.validate(city_snapshot,session_world), "Legacy save without city record accepted")
	painting_car.global_position = session_world.country.CITY_RACE_START
	_check(session_world.open_city_race() and session_world.start_race(false,"normal",true), "City circuit repeatable")
	session.resume_game()
	session_world.advance_race(51.0)
	_check(not session_world.race_active and session_world.economy.cash==285 and session_world.race_result=="Time trial expired", "City timeout pays nothing")
	var city_course: Curve3D = session_world.city_rival_route()
	var city_curve_on_road := true
	for sample in range(ceili(city_course.get_baked_length())+1):
		var course_point := city_course.sample_baked(minf(float(sample),city_course.get_baked_length()))
		city_curve_on_road = city_curve_on_road and session_world.road_network.is_road(Vector2(course_point.x,course_point.z))
	_check(city_course.get_baked_length()>232.0 and city_curve_on_road and city_course.sample_baked(0.0).distance_to(Vector3(-2,0.02,25))<0.2 and city_course.sample_baked(0.0).distance_to(city_course.sample_baked(city_course.get_baked_length()))<0.1, "City rival has a finite full lap on current roads")
	# Keep unrelated traffic out of the deterministic race fixture.
	for traffic_car in session_world.traffic:
		traffic_car.collision_layer = 0
	painting_car.global_position = session_world.country.CITY_RACE_START
	_check(session_world.open_city_race() and session.detail.text.contains(session_world.language.label("City duel time limit: %d s") % 85), "City menu announces separate duel time limit")
	_check(session_world.start_race(true,"easy",true), "City duel unlocks after city solo")
	session.resume_game()
	_check(session_world.race_city and session_world.race_duel and session_world.race_rival.race_route!=null and session_world.race_countdown==3.0, "City duel deploys curved route with locked start")
	_check(session_world.race_limit()==85.0, "City duel uses all-weather limit")
	session_world.advance_race(3.0)
	var first_city_yaw: float = session_world.race_rival.rotation.y
	var rival_turned := false
	for step in range(160):
		session_world.race_rival.advance_rival(0.1,float(step+1)*0.1)
		if absf(angle_difference(first_city_yaw,session_world.race_rival.rotation.y))>0.5:
			rival_turned = true
			break
	_check(rival_turned and session_world.race_rival.route_distance>10.0, "City rival physically turns along road")
	var city_record: float = session_world.economy.city_race_best_time
	session_world.race_rival.finished = true
	session_world.race_rival.finish_time = 49.0
	city_previous = session_world.country.CITY_RACE_START
	for city_target in session_world.country.CITY_RACE_POINTS:
		var city_steps := ceili(city_previous.distance_to(city_target))
		for step in range(1,city_steps+1):
			painting_car.global_position = city_previous.lerp(city_target,float(step)/float(city_steps))
			session_world.advance_race(0.1)
		city_previous = city_target
	_check(session_world.duel_result_city and session_world.duel_result_won and session_world.economy.cash==320 and session.menu_state=="duel_results", "City duel grants selected reward and result")
	_check(session_world.economy.city_races_completed==1 and is_equal_approx(city_record,session_world.economy.city_race_best_time) and session_world.race_rival.race_route==null and not session_world.economy.race_in_progress, "City duel preserves solo record and clears route")
	session._go_back()
	painting_car.global_position = session_world.country.CITY_RACE_START
	painting_car.force_update_transform()
	_check(session_world.open_city_race() and session_world.start_race(true,"normal",true), "City duel can restart for timeout validation")
	session.resume_game()
	session_world.advance_race(3.0)
	# Set the elapsed clock to boundary fixtures; do not simulate a fake lap.
	session_world.race_elapsed = 50.0
	session_world.advance_race(0.1)
	_check(session_world.race_active and session_world.race_elapsed>50.0 and session_world.race_hud().contains("34.9 s"), "City duel survives old deadline and HUD uses new limit")
	session_world.race_elapsed = 85.0
	session_world.advance_race(0.1)
	_check(not session_world.race_active and session_world.race_result=="Time trial expired" and session_world.duel_result_reward==0 and session_world.economy.cash==320 and is_equal_approx(city_record,session_world.economy.city_race_best_time) and session_world.race_limit()==20.0, "City duel timeout resets limit and preserves wallet and solo record")
	session._go_back()
	painting_car.set_occupied(false)
	touch_player.set_driving(false)
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(slot.path+suffix):
			DirAccess.remove_absolute(slot.path+suffix)
	session.queue_free()
	await process_frame
	print("Prototype smoke: ", failures.size(), " failures")
	quit(0 if failures.is_empty() else 1)
