# Infill gardens (applied in 0.6.11)

Applied on feature/residential-gardens-0611 after verified merge #238; retained for provenance, do not apply again. Exact source base #238 ea3e25d75ec411d79327b87b1b9caf23cd3f955a. Apply only after verified #238 merge and recheck all exact contexts, unique version, current capture numbering. Eight side planting beds at |x|29.6, house z±8, extent x 28.4–30.8, z separation 7.175 m beyond center; existing roof envelope z±6.35, sidewalk starts |x|32. No front entrance obstruction, no colliders, no new NPC paths. Each bed contains three shrubs: 24 shrubs total in two MultiMeshInstance3D batches, using the existing foliage shader materials and their weather/season update path; no extra foliage material registrations. Eight soil mesh instances share one resource. This limits new scenery geometry to ten scene mesh nodes (not a measured draw-call count or FPS improvement). Three new smoke checks and frame 262; preserve all prior tests and capture settling. Preflight uses authored positions, not actual Godot rendering; check actual appearance and physical-device performance. Existing garden beds and shrubs untouched. Do not apply until verified baseline.

### scripts/prototype.gd

Replace exactly once:
```gdscript
var infill_homes: Array[Dictionary] = []
```
with:
```gdscript
var infill_homes: Array[Dictionary] = []
var infill_garden_root: Node3D
```

Replace exactly once:
```gdscript
	_build_street_details()
	# Preserve the north boundary; south opens into the next district.
```
with:
```gdscript
	_build_street_details()
	_build_infill_gardens()
	# Preserve the north boundary; south opens into the next district.
```

Replace exactly once:
```gdscript
func _front_garden(p: Vector3, facing: int) -> void:
```
with:
```gdscript
# Eight side planting beds on private plots; leave the narrow front strip and
# the NPC sidewalk unobstructed. Reuse existing seasonal shrub materials.
func _build_infill_gardens() -> void:
	infill_garden_root = Node3D.new()
	infill_garden_root.name = "InfillGardens"
	add_child(infill_garden_root)
	var shrubs: Array[Array] = [[],[]]
	var soil := _shared_box_mesh(Vector3(2.4,0.04,1.65),Color("#655645"))
	for home in infill_homes:
		var center: Vector3 = home.center
		var side: float = float(home.facing)
		for offset in [-8.0,8.0]:
			var bed_center := Vector3(side*29.6,0.02,center.z+float(offset))
			var bed := MeshInstance3D.new()
			bed.name = "Bed_%d" % infill_garden_root.get_child_count()
			bed.mesh = soil
			bed.position = bed_center
			infill_garden_root.add_child(bed)
			for i in range(3):
				var scale := 0.88+0.12*float((i+int(center.z>0.0))%3)
				var at := bed_center+Vector3(-0.74+0.74*i,0.02+0.28*scale,0)
				var variant := (i+int(offset>0.0))%2
				shrubs[variant].append(Transform3D(Basis(Vector3.UP,0.3*float(i)).scaled(Vector3.ONE*scale),at))
	for variant in range(2):
		var color := Color("#536944") if variant==0 else Color("#40563d")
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

### tests/prototype_smoke.gd

Replace exactly once:
```gdscript
	var car = world.get_node_or_null("TestCar")
```
with:
```gdscript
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
	var car = world.get_node_or_null("TestCar")
```

### tests/visual_capture.gd

Replace exactly once:
```gdscript
	# Capture an actual AI-driven turn, using a deterministic initial placement.
```
with:
```gdscript
	camera.global_position = Vector3(34,2.4,30)
	camera.look_at(Vector3(29.6,0.55,28))
	camera.fov = 58.0
	camera.make_current()
	if not await _save_frame(folder.path_join("262-residential-garden.png")):
		quit(1)
		return
	# Capture an actual AI-driven turn, using a deterministic initial placement.
```

### .github/workflows/windows-build.yml

Replace exactly once:
```gdscript
          test -s visual-capture/261-west-residential-infill.png
```
with:
```gdscript
          test -s visual-capture/261-west-residential-infill.png
          test -s visual-capture/262-residential-garden.png
```

