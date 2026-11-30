# Residential infill (applied in 0.6.10)

Applied on feature/residential-infill-0610 after verified merge #237. Retained for provenance; do not apply again. Source base #236 68e2276af6038cbfbd195adba03d8bf1ac14cb7a. Apply after map-label candidate is verified and merged, checking contexts against then-current source. Assign a unique version and update development handoff. Selectively adapt #166: four single-storey houses at x=±26.5, z=±20, existing styles 0/2, outward-facing entrances. Existing 10×12 m solid walls leave 1.5 m between wall footprints of adjacent inner block and infill. Outer canopy edge is 32.68 m; canopy is decorative at 2.42 m height. Shorten infill walkway to 1.5 m (starts |x|31.525, ends 33.025, joins sidewalk 32–34, never asphalt); existing 3.9 m walkways unchanged. Current outer pedestrian routes x=±32.95 and ±43.05; no solid house object beyond |x|31.5. Existing nearby trunks/grass are |x|≥58. No changes to NPC routes, road graph, economy or saves. Geometry review at #237: roof horizontal half-span 2.64 + 2.775*cos(0.31) + 0.09*sin(0.31) ≈ 5.31 m; gutter outer edge 5.43 m. Adjacent centers differ by 11.5 m, leaving at least 0.64 m between their widest roof/gutter envelopes. New facade colors must be included in the existing masonry shader palette so they receive the same detail as existing houses. Replace the centerline sidewalk ray with a 0.7×1.75×13.2 m static overlap query centered at the actual pedestrian lane, bottom 0.05 m above ground; this covers a 0.25 m radius capsule with lateral margin. Transient character bodies excluded, real static walls remain. Resource audit: the four homes add 272 MeshInstance3D nodes (66 per style 0, 70 per style 2), 36 window glass surfaces and four solid walls. To avoid redundant geometry resources, reuse existing dimension/color BoxMesh cache for all 36 city roof panels (two roof colors) and add a gable cache keyed by signed z and wall color (12 resources for 36 gables across six colors). Existing vertex positions, rotations, normals, materials and collisions are unchanged. Add assertion for actual roof instance/resource counts and gable cache count. This reduces duplicate mesh resources, not the number of draw calls; device FPS still needs measurement. Count constructed meshes, static bodies and window delta per infill home during creation, and assert the 272/4/36 aggregate budget. Existing window light selection is coordinate-based; added windows do not change other windows. These counts do not measure FPS. The actual engine, visual appearance, physics queries and mobile performance remain unverified. Five additional smoke checks (including actual constructed geometry/collision budget) and two new required PNG captures (260/261 if still unused); add both filenames to Windows workflow after current map capture 259. Preserve all prior assertions and dedicated rival checks. Review any visual geometry interference and do not weaken clearance tests to pass. If a sidewalk ray hits a moving character, isolate only transient actor bodies from that static geometry fixture, never remove production collision.

### scripts/prototype.gd

Replace exactly once:
```gdscript
			elif color in [Color("#b4b2a1"), Color("#a18b78"), Color("#d0c8b7"), Color("#779090")]:
```
with:
```gdscript
			elif color in [Color("#b4b2a1"), Color("#a18b78"), Color("#d0c8b7"), Color("#779090"), Color("#8eaaa0"), Color("#c0ab91")]:
```

Replace exactly once:
```gdscript
var box_meshes: Dictionary = {}
```
with:
```gdscript
var box_meshes: Dictionary = {}
var infill_homes: Array[Dictionary] = []
var gable_meshes: Dictionary = {}
```

Replace exactly once:
```gdscript
	landscape = LandscapeScript.new()
	landscape.name = "Landscape"
```
with:
```gdscript
	# Four compact infill homes face the side streets, not the existing back gardens.
	for side in [-1,1]:
		for z in [-20.0,20.0]:
			var center := Vector3(float(side)*26.5,0,float(z))
			var first_child := get_child_count()
			var first_window: int = world_clock.window_count
			_house(center,Color("#8eaaa0") if side<0 else Color("#c0ab91"),side,2 if z<0.0 else 0,1.5,true)
			var mesh_count := 0
			var static_count := 0
			for child_index in range(first_child,get_child_count()):
				var child := get_child(child_index)
				if child is MeshInstance3D:
					mesh_count += 1
				mesh_count += child.find_children("*","MeshInstance3D",true,false).size()
				if child is StaticBody3D:
					static_count += 1
				static_count += child.find_children("*","StaticBody3D",true,false).size()
			infill_homes[-1]["meshes"] = mesh_count
			infill_homes[-1]["static_bodies"] = static_count
			infill_homes[-1]["windows"] = world_clock.window_count-first_window
	landscape = LandscapeScript.new()
	landscape.name = "Landscape"
```

Replace exactly once:
```gdscript
func _house(p: Vector3, wall: Color, facing: int, style: int) -> void:
```
with:
```gdscript
func _house(p: Vector3, wall: Color, facing: int, style: int, walkway_length: float = 3.9, infill: bool = false) -> void:
```

Replace exactly once:
```gdscript
	_box(p + Vector3(0, height * 0.5, 0), Vector3(10, height, 12), wall, true)
```
with:
```gdscript
	var wall_mesh := _box(p + Vector3(0, height * 0.5, 0), Vector3(10, height, 12), wall, true)
```

Replace exactly once:
```gdscript
	_box(Vector3(front + facing * 1.95, p.y + 0.009, p.z), Vector3(3.9, 0.018, 1.65), Color("#a5a29a"))
```
with:
```gdscript
	var walkway := _box(Vector3(front + facing * walkway_length*0.5, p.y + 0.009, p.z), Vector3(walkway_length, 0.018, 1.65), Color("#a5a29a"))
	if infill:
		infill_homes.append({"center":p,"facing":facing,"wall":wall_mesh,"walkway":walkway})
```

Replace exactly once:
```gdscript
func _box(p: Vector3, s: Vector3, color: Color, solid: bool = false, rotation_y: float = 0.0) -> MeshInstance3D:
	var root := Node3D.new()
	root.position = p
	root.rotation.y = rotation_y
	add_child(root)
	var instance := MeshInstance3D.new()
	# Reuse identical mesh resources; collision shapes remain per solid object.
	var key := "%s|%s" % [str(s), color.to_html()]
	if not box_meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = s
		mesh.material = _material(color)
		box_meshes[key] = mesh
	instance.mesh = box_meshes[key]
```
with:
```gdscript
func _shared_box_mesh(s: Vector3, color: Color) -> BoxMesh:
	var key := "%s|%s" % [str(s), color.to_html()]
	if not box_meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = s
		mesh.material = _material(color)
		box_meshes[key] = mesh
	return box_meshes[key]

func _box(p: Vector3, s: Vector3, color: Color, solid: bool = false, rotation_y: float = 0.0) -> MeshInstance3D:
	var root := Node3D.new()
	root.position = p
	root.rotation.y = rotation_y
	add_child(root)
	var instance := MeshInstance3D.new()
	# Reuse identical mesh resources; collision shapes remain per solid object.
	instance.mesh = _shared_box_mesh(s,color)
```

Replace exactly once:
```gdscript
		var mesh := BoxMesh.new()
		mesh.size = Vector3(5.55, 0.18, 12.6)
		mesh.material = _material(roof_color)
		roof.mesh = mesh
```
with:
```gdscript
		roof.mesh = _shared_box_mesh(Vector3(5.55,0.18,12.6),roof_color)
```

Replace exactly once:
```gdscript
func _gable(p: Vector3, z: float, color: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(-5.0, 3.60, z)
	var b := Vector3(5.0, 3.60, z)
	var c := Vector3(0, 5.10, z)
	for vertex in [a, b, c, c, b, a]:
		surface.add_vertex(vertex)
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	surface.set_material(_material(color))
	instance.mesh = surface.commit()
	instance.position = p
	add_child(instance)
```
with:
```gdscript
func _gable(p: Vector3, z: float, color: Color) -> void:
	var key := "%s|%s" % [str(z),color.to_html()]
	if not gable_meshes.has(key):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var a := Vector3(-5.0, 3.60, z)
		var b := Vector3(5.0, 3.60, z)
		var c := Vector3(0, 5.10, z)
		for vertex in [a, b, c, c, b, a]:
			surface.add_vertex(vertex)
		surface.generate_normals()
		surface.set_material(_material(color))
		gable_meshes[key] = surface.commit()
	var instance := MeshInstance3D.new()
	instance.mesh = gable_meshes[key]
	instance.position = p
	add_child(instance)
```

### tests/prototype_smoke.gd

Replace exactly once:
```gdscript
	_check(player.position.x < 10.0, "House collision stops movement")
```
with:
```gdscript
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
		var walk_start := absf(walk.global_position.x)-walk_box.size.x*0.5
		infill_clear = infill_clear and absf(center.x)==26.5 and absf(center.z)==20.0 and signf(center.x)==float(facing) and absf(walk_box.size.x-1.5)<0.001 and walk_start<32.0 and walk_end>32.0 and walk_end<34.0
		# Actual static wall must be hit from the sidewalk; the lane and sidewalk remain clear.
		var wall_ray := PhysicsRayQueryParameters3D.create(Vector3(float(facing)*33.8,1.5,center.z),center+Vector3(0,1.5,0),1)
		wall_ray.collide_with_bodies = true
		wall_ray.exclude = infill_actor_exclusions
		var wall_hit := infill_space.intersect_ray(wall_ray)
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
	var roof_instances := 0
	var shared_roofs := true
	for mesh_node in world.get_children():
		if mesh_node is MeshInstance3D and mesh_node.mesh is BoxMesh and mesh_node.mesh.size.is_equal_approx(roof_size):
			roof_instances += 1
			shared_roofs = shared_roofs and mesh_node.mesh in world.box_meshes.values()
	_check(roof_resource_count==2 and roof_instances==36 and shared_roofs and world.gable_meshes.size()==12, "All 36 city roof panels share two mesh resources and 36 gables share twelve resources")
```

### tests/visual_capture.gd

Replace exactly once:
```gdscript
	# Capture an actual AI-driven turn, using a deterministic initial placement.
```
with:
```gdscript
	# Actual infill neighborhood from each side street.
	camera.global_position = Vector3(38,5.4,32)
	camera.look_at(Vector3(26.5,2.4,5))
	camera.fov = 70.0
	camera.make_current()
	if not await _save_frame(folder.path_join("260-east-residential-infill.png")):
		quit(1)
		return
	camera.global_position = Vector3(-38,5.4,-32)
	camera.look_at(Vector3(-26.5,2.4,-5))
	camera.make_current()
	if not await _save_frame(folder.path_join("261-west-residential-infill.png")):
		quit(1)
		return
	# Capture an actual AI-driven turn, using a deterministic initial placement.
```


### .github/workflows/windows-build.yml

Preserve all capture requirements, increase wall-clock budget because the verified 258-frame suite already used 537 s of the old 600 s limit. This changes neither game speed nor frame settling. Apply these exact replacements after map merge:

Replace exactly once:
```gdscript
    timeout-minutes: 25
```
with:
```gdscript
    timeout-minutes: 35
```

Replace exactly once:
```gdscript
          timeout 600s xvfb-run -a "$GODOT" --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/visual_capture.gd 2>&1 | tee /tmp/capture.log
```
with:
```gdscript
          timeout 900s xvfb-run -a "$GODOT" --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/visual_capture.gd 2>&1 | tee /tmp/capture.log
```

Replace exactly once:
```gdscript
          test -s visual-capture/259-map-street-names.png
```
with:
```gdscript
          test -s visual-capture/259-map-street-names.png
          test -s visual-capture/260-east-residential-infill.png
          test -s visual-capture/261-west-residential-infill.png
```

