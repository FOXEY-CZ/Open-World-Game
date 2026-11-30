# Main Street garden batching (applied in 0.6.12)

Applied after #240 verified merge; do not apply again. Source reference verified #239 6d38901c50655c8b905c58c194cbaba52167c70e. Wait for #240 diagnostic completion and review metrics before applying a new focused performance increment. The existing eight Main Street front gardens contain 16 beds × 3 shrubs = 48 individual MeshInstance3D nodes and 48 separate SphereMesh resources. Preserve every original position, color, size, material, shadow behavior and non-solid status. Batch by side of street and color (four MultiMeshInstance3D nodes, counts 16/8/16/8); avoid a single citywide bounding box. Reuse exactly two SphereMesh resources across the original 48 and new 24 shrubs (50 prior shrub sphere resources total). This removes 44 original shrub mesh nodes and 48 duplicate sphere resources; draw calls, culling behavior, shader appearance and FPS are not yet measured. Existing soil beds, wall dividers, collisions, foliage shader/material registrations and quality settings unchanged. Two new smoke assertions check actual exact positions, material and resource identity; mandatory actual frame 263 if still available. Keep all existing tests/captures. Verify version uniqueness, check all exact contexts, and compare performance with same diagnostic matrix after engine verification. If batching culling or appearance regresses, partition more tightly or retain original layout; do not claim visual equivalence until inspected.

### scripts/prototype.gd

Replace exactly once:
```gdscript
var shrub_materials: Dictionary = {}
```
with:
```gdscript
var shrub_materials: Dictionary = {}
var garden_shrub_meshes: Dictionary = {}
var main_garden_batches: Node3D
```

Replace exactly once:
```gdscript
	# Leave the road, entry paths and the existing house collision test lane clear.
	for i in range(4):
```
with:
```gdscript
	# Leave the road, entry paths and the existing house collision test lane clear.
	var main_shrub_transforms: Array[Array] = [[],[],[],[]]
	for i in range(4):
```

Replace exactly once:
```gdscript
		_front_garden(Vector3(-8.1, 0, z), 1)
		_front_garden(Vector3(8.1, 0, z + 4), -1)
```
with:
```gdscript
		_front_garden(Vector3(-8.1, 0, z), 1,main_shrub_transforms)
		_front_garden(Vector3(8.1, 0, z + 4), -1,main_shrub_transforms)
	main_garden_batches = Node3D.new()
	main_garden_batches.name = "MainGardenShrubs"
	add_child(main_garden_batches)
	for batch_index in range(4):
		var color := Color("#536944") if batch_index%2==0 else Color("#40563d")
		_add_garden_shrub_batch(main_garden_batches,"Shrubs_%d" % batch_index,color,main_shrub_transforms[batch_index])
```

Replace exactly once:
```gdscript
		var mesh := SphereMesh.new()
		mesh.radius = 0.34
		mesh.height = 0.56
		mesh.radial_segments = 8
		mesh.rings = 4
		mesh.material = shrub_materials[color]
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = mesh
		group.instance_count = shrubs[variant].size()
		for i in range(group.instance_count):
			group.set_instance_transform(i,shrubs[variant][i])
		var node := MultiMeshInstance3D.new()
		node.name = "Shrubs_%d" % variant
		node.multimesh = group
		infill_garden_root.add_child(node)

func _front_garden(p: Vector3, facing: int) -> void:
```
with:
```gdscript
		_add_garden_shrub_batch(infill_garden_root,"Shrubs_%d" % variant,color,shrubs[variant])

func _garden_shrub_mesh(color: Color) -> SphereMesh:
	if not garden_shrub_meshes.has(color):
		var mesh := SphereMesh.new()
		mesh.radius = 0.34
		mesh.height = 0.56
		mesh.radial_segments = 8
		mesh.rings = 4
		if not shrub_materials.has(color):
			shrub_materials[color] = landscape.foliage_material(color) if landscape != null else _material(color)
		mesh.material = shrub_materials[color]
		garden_shrub_meshes[color] = mesh
	return garden_shrub_meshes[color]

func _add_garden_shrub_batch(parent: Node3D, batch_name: String, color: Color, transforms: Array) -> void:
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = _garden_shrub_mesh(color)
	group.instance_count = transforms.size()
	for i in range(group.instance_count):
		group.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = batch_name
	node.multimesh = group
	parent.add_child(node)

func _front_garden(p: Vector3, facing: int, transforms: Array[Array]) -> void:
```

Replace exactly once:
```gdscript
			var shrub := MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = 0.34
			mesh.height = 0.56
			mesh.radial_segments = 8
			mesh.rings = 4
			var color := Color("#536944") if j%2==0 else Color("#40563d")
			if not shrub_materials.has(color):
				shrub_materials[color] = landscape.foliage_material(color) if landscape != null else _material(color)
			mesh.material = shrub_materials[color]
			shrub.mesh = mesh
			shrub.position = center + Vector3(0, 0.28, -0.82 + j * 0.82)
			add_child(shrub)
```
with:
```gdscript
			var batch_index := (0 if p.x<0.0 else 2)+j%2
			transforms[batch_index].append(Transform3D(Basis.IDENTITY,center+Vector3(0,0.28,-0.82+j*0.82)))
```

### tests/prototype_smoke.gd

Replace exactly once:
```gdscript
	_check(garden_shared_ok, "Residential shrubs reuse existing seasonal foliage materials")
```
with:
```gdscript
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
	var main_shrub_ok := world.main_garden_batches.get_child_count()==4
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
	var main_shrub_resources_ok := world.garden_shrub_meshes.size()==2
	for main_shrub_variant in range(2):
		var main_shrub_infill := world.infill_garden_root.get_node_or_null("Shrubs_%d" % main_shrub_variant) as MultiMeshInstance3D
		var main_shrub_infill_color := Color("#536944") if main_shrub_variant==0 else Color("#40563d")
		main_shrub_resources_ok = main_shrub_resources_ok and main_shrub_infill!=null and main_shrub_infill.multimesh.mesh==world.garden_shrub_meshes[main_shrub_infill_color]
	_check(main_shrub_resources_ok, "Main Street and infill gardens share exactly two shrub meshes")
```

### tests/visual_capture.gd

Replace exactly once:
```gdscript
	# Capture an actual AI-driven turn, using a deterministic initial placement.
```
with:
```gdscript
	camera.global_position = Vector3(5.1,2.1,-22.0)
	camera.look_at(Vector3(8.75,0.6,-23.6))
	camera.fov = 58.0
	camera.make_current()
	if not await _save_frame(folder.path_join("263-main-street-gardens.png")):
		quit(1)
		return
	# Capture an actual AI-driven turn, using a deterministic initial placement.
```

### .github/workflows/windows-build.yml

Replace exactly once:
```gdscript
          test -s visual-capture/262-residential-garden.png
```
with:
```gdscript
          test -s visual-capture/262-residential-garden.png
          test -s visual-capture/263-main-street-gardens.png
```

