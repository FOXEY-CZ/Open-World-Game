extends Node3D
## Deterministic scenery; terrain backdrop outside the extended playable rectangle.
var rng := RandomNumberGenerator.new()
var batches: Dictionary = {}
var meshes: Dictionary = {}
const FoliageShader = preload("res://shaders/foliage.gdshader")
const BarkShader = preload("res://shaders/tree_bark.gdshader")
var foliage_materials: Array[ShaderMaterial] = []
var foliage_kinds: Dictionary = {}
var foliage_quality := 2
var snow_cover := 0.0
var grass_count := 0
var horizon_tree_count := 0
var woodland_detail_count := 0
var canopy_detail_count := 0
var canopy_light_level := 0.0
var foliage_wind := Vector3.ZERO
var foliage_phase := 0.0
var seasonal_tint := Color.WHITE

func _ready() -> void:
	rng.seed = 831
	_make_hills()
	for i in range(48):
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := Vector3(side * rng.randf_range(63, 75), 0, rng.randf_range(-45, 45))
		_tree(p, rng.randf_range(4.5, 8.0), i % 3, true)
	for i in range(112):
		var a := rng.randf_range(0, TAU)
		var d := rng.randf_range(78, 155)
		var p := Vector3(cos(a) * d, 0, sin(a) * d)
		# Keep distant trees outside the playable boundary.
		if absf(p.x) < 84.0 and p.z > -54.0 and p.z < 405.0:
			continue
		p.y = _hill_height(p.x, p.z)
		_tree(p, rng.randf_range(5.5, 10.0), i % 3, false)
	_flush()
	_build_horizon_forest()
	_build_grass()
	_build_woodland_floor()
	_build_woodland_ground_details()
	_build_canopy_details()

func _hill_height(x: float, z: float) -> float:
	var outside := Vector2(maxf(absf(x)-85.0,0.0),maxf(maxf(-z-55.0,z-405.0),0.0)).length()
	var west_outside := Vector2(maxf(maxf(-x-145.0,x+75.0),0.0),maxf(maxf(-325.0-z,z-405.0),0.0)).length()
	outside = minf(outside,west_outside)
	var edge := smoothstep(5.0, 55.0, outside)
	var distant := smoothstep(25.0,95.0,outside)
	var ridges := 3.2*sin(x*0.052+z*0.019)+2.0*cos(z*0.073-x*0.027)
	return -0.07 + edge * (13.0 + 6.0 * sin(x * 0.021 + z * 0.014) + 4.0 * cos(z * 0.032 - x * 0.012) + 2.0 * sin(x*0.047-z*0.036)) + distant*ridges

func _make_hills() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#56684a")
	mat.roughness = 1.0
	mat.vertex_color_use_as_albedo = true
	surface.set_material(mat)
	for x in range(-340, 340, 10):
		for z in range(-340, 500, 10):
			# Leave the shallow pond basin unobstructed by backdrop triangles.
			if Rect2(x,z,10,10).intersects(Rect2(-140,-320,60,560)) or Rect2(x,z,10,10).intersects(Rect2(44,119,14,14)) or Rect2(x,z,10,10).intersects(Rect2(-16,176,10,18)) or Rect2(x,z,10,10).intersects(Rect2(-6,186,16,8)) or Rect2(x,z,10,10).intersects(Rect2(44,294,10,20)) or Rect2(x,z,10,10).intersects(Rect2(54,304,16,10)) or Rect2(x,z,10,10).intersects(Rect2(62,294,8,10)) or Rect2(x,z,10,10).intersects(Rect2(60,282,10,12)):
				continue
			var a := Vector3(x, _hill_height(x, z), z)
			var b := Vector3(x + 10, _hill_height(x + 10, z), z)
			var c := Vector3(x, _hill_height(x, z + 10), z + 10)
			var d := Vector3(x + 10, _hill_height(x + 10, z + 10), z + 10)
			for vertex in [a, b, c, b, d, c]:
				var tint := 0.81 + 0.10*sin(vertex.x*0.043+vertex.z*0.028) + 0.09*cos(vertex.z*0.069-vertex.x*0.032)
				surface.set_color(Color(tint,tint,tint))
				surface.add_vertex(vertex)
	surface.generate_normals()
	var hills := MeshInstance3D.new()
	hills.name = "DistantHills"
	hills.mesh = surface.commit()
	hills.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hills)

# Sample the same diagonal and 10 m grid as the rendered backdrop mesh.
func _backdrop_ground_height(x: float,z: float) -> float:
	var gx := floorf(x/10.0)*10.0
	var gz := floorf(z/10.0)*10.0
	var u := (x-gx)/10.0
	var v := (z-gz)/10.0
	var b := _hill_height(gx+10.0,gz)
	var c := _hill_height(gx,gz+10.0)
	if u+v<=1.0:
		return _hill_height(gx,gz)*(1.0-u-v)+b*u+c*v
	return b*(1.0-v)+c*(1.0-u)+_hill_height(gx+10.0,gz+10.0)*(u+v-1.0)

func _build_horizon_forest() -> void:
	# Two inexpensive silhouette batches, outside all playable areas.
	# Each quality prefix samples all four edges and all three forest rows.
	var random := RandomNumberGenerator.new()
	random.seed = 35035
	for kind in range(2):
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = _horizon_tree_mesh(kind)
		group.instance_count = 120
		for i in range(120):
			var side := i%4
			var row := floori(float(i)/4.0)%3
			var column := (floori(float(i)/12.0)*7)%10
			var jitter := random.randf_range(-4.0,4.0)+kind*5.0+5.0*sin(float(column)*2.1+float(row)*0.8+kind)
			var across := -140.0+column*24.0+jitter
			var distance := 19.0+float(row)*17.0+random.randf_range(0.0,9.0)+5.0*sin(float(column)*1.3+float(side))
			var p := Vector3.ZERO
			# The world is now L-shaped, with a much longer western arm.
			match side:
				0: p = Vector3(85.0+distance,0,-50.0+column*49.0+jitter)
				1: p = Vector3(-145.0-distance,0,-320.0+column*78.0+jitter)
				2: p = Vector3(across,0,405.0+distance)
				3:
					var edge := -325.0 if across< -66.0 else -55.0
					p = Vector3(across,0,edge-distance)
			p.y = _backdrop_ground_height(p.x,p.z)-0.06
			var h := random.randf_range(7.0,12.0)*(0.86+0.20*sin(float(column)*1.8+row))
			var width := h*(0.46 if kind==0 else 0.65)
			var basis := Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(width,h,width))
			group.set_instance_transform(i,Transform3D(basis,p+Vector3.UP*h*0.5))
		var node := MultiMeshInstance3D.new()
		node.name = "HorizonPines" if kind==0 else "HorizonBroadleaf"
		node.multimesh = group
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		horizon_tree_count += group.instance_count

func _horizon_tree_mesh(kind: int) -> ArrayMesh:
	# Single low-poly crown per instance, with layered conifer silhouettes
	# and asymmetric broadleaf outlines. Reuse seasonal foliage materials.
	var profile: Array[Vector2]
	if kind==0:
		profile = [Vector2(-0.50,0.04),Vector2(-0.36,0.06),Vector2(-0.33,0.47),Vector2(-0.14,0.23),Vector2(-0.12,0.36),Vector2(0.09,0.12),Vector2(0.11,0.25),Vector2(0.30,0.10),Vector2(0.32,0.14),Vector2(0.50,0.004)]
	else:
		profile = [Vector2(-0.50,0.055),Vector2(-0.22,0.07),Vector2(-0.17,0.29),Vector2(-0.02,0.46),Vector2(0.16,0.50),Vector2(0.30,0.38),Vector2(0.43,0.23),Vector2(0.50,0.004)]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_mesh("pine" if kind==0 else "leaf_dark").material)
	var rings: Array = []
	for row in range(profile.size()):
		var ring: Array[Vector3] = []
		for side in range(10):
			var angle := float(side)*TAU/10.0
			var radius := profile[row].y*(1.0+0.12*sin(angle*3.0+float(row)*1.7))
			ring.append(Vector3(cos(angle)*radius,profile[row].x,sin(angle)*radius))
		rings.append(ring)
	for row in range(rings.size()-1):
		for side in range(10):
			var next := (side+1)%10
			for vertex in [rings[row][side],rings[row][next],rings[row+1][side],rings[row][next],rings[row+1][next],rings[row+1][side]]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	surface.index()
	return surface.commit()

func set_horizon_quality(quality: int) -> void:
	for node_name in ["HorizonPines","HorizonBroadleaf"]:
		var node := get_node_or_null(node_name) as MultiMeshInstance3D
		if node != null:
			node.multimesh.visible_instance_count = [40,80,120][clampi(quality,0,2)]

func _mesh(key: String) -> PrimitiveMesh:
	if key=="limb":
		return _mesh("bark")
	if not meshes.has(key):
		var mesh: PrimitiveMesh
		var color: Color
		if key == "bark" or key == "pine":
			var cylinder := CylinderMesh.new()
			cylinder.height = 1.0
			cylinder.bottom_radius = 0.5
			cylinder.top_radius = 0.04 if key == "pine" else 0.28
			cylinder.radial_segments = 8
			mesh = cylinder
			color = Color("#33482c") if key == "pine" else Color("#675343")
		else:
			var sphere := SphereMesh.new()
			sphere.radius = 0.5
			sphere.height = 1.0
			sphere.radial_segments = 10
			sphere.rings = 5
			mesh = sphere
			color = Color("#425836") if key == "leaf_dark" else Color("#617447")
		if key=="bark":
			var bark := ShaderMaterial.new()
			bark.shader = BarkShader
			bark.set_shader_parameter("bark_color",color)
			bark.set_shader_parameter("bark_quality",foliage_quality)
			mesh.material = bark
		else:
			mesh.material = foliage_material(color,false,"evergreen" if key=="pine" else "leaf")
		meshes[key] = mesh
	return meshes[key]

func _part(key: String, p: Vector3, size: Vector3, rotation: Basis = Basis.IDENTITY, distant: bool = false) -> void:
	var batch_key := key + ("_far" if distant else "_near")
	if not batches.has(batch_key):
		batches[batch_key] = []
	batches[batch_key].append(Transform3D(Basis(rotation.x * size.x, rotation.y * size.y, rotation.z * size.z), p))

func _tree(p: Vector3, h: float, style: int, solid: bool) -> void:
	var trunk_h := h * 0.85
	_part("bark", p + Vector3(0, trunk_h * 0.5, 0), Vector3(h * 0.065, trunk_h, h * 0.065), Basis.IDENTITY, not solid)
	if solid:
		var body := StaticBody3D.new()
		body.position = p + Vector3(0, trunk_h * 0.5, 0)
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = h * 0.033
		shape.height = trunk_h
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
	if style == 0:
		for i in range(4):
			var width := h * (0.50 - i * 0.095)
			var angle := p.x*0.19+p.z*0.12+float(i)*1.8
			var offset := Vector3(cos(angle),0,sin(angle))*h*0.018
			_part("pine", p + Vector3(0, h * (0.43 + i * 0.15), 0)+offset, Vector3(width, h * 0.40, width*0.86), Basis(Vector3.UP,angle), not solid)
	else:
		var narrow := 0.67 if style == 2 else 1.0
		var crown_fill := 0.82 if solid else 1.0
		_part("leaf_light", p + Vector3(0, h * 0.84, 0), Vector3(h * 0.48 * narrow, h * 0.39, h * 0.48 * narrow)*crown_fill, Basis.IDENTITY, not solid)
		for i in range(6):
			var angle := i * TAU / 6.0 + rng.randf_range(-0.3, 0.3)
			var radius := h * rng.randf_range(0.12, 0.23) * narrow
			var offset := Vector3(cos(angle) * radius, h * rng.randf_range(0.56, 0.77), sin(angle) * radius)
			var scale := h * rng.randf_range(0.24, 0.38)
			_part("leaf_dark" if i % 2 == 0 else "leaf_light", p + offset, Vector3(scale, scale * 1.25, scale)*crown_fill, Basis(Vector3.UP, angle), not solid)
			# Visible forked limbs on nearby deciduous trees, reusing bark mesh.
			# No new collision bodies, RNG calls or far-forest geometry.
			if solid and i%2==0:
				var start := p+Vector3.UP*h*0.39
				var end := p+offset*0.90
				var delta := end-start
				var length := delta.length()
				var rotation := Basis(Quaternion(Vector3.UP,delta.normalized()))
				_part("limb",(start+end)*0.5,Vector3(h*0.040,length,h*0.040),rotation,false)

func _crown_vertex_tint(point: Vector3) -> Color:
	# Shaded crown interior and lighter tips; stable across shared vertices.
	var radial := Vector2(point.x,point.z).length()
	var exposed := smoothstep(0.06,0.46,radial)
	var upper := smoothstep(-0.45,0.48,point.y)
	var mottling := 0.035*sin(point.x*29.0+point.z*21.0+point.y*13.0)
	var tone := clampf(0.73+0.14*exposed+0.10*upper+mottling,0.65,1.0)
	return Color(tone,tone,tone,1.0)

func _near_crown_mesh(key: String) -> ArrayMesh:
	# Irregular branch clusters instead of smooth spheres or simple cones.
	# Keep the existing unit bounds and foliage materials.
	var profile: Array[Vector2]
	if key=="pine":
		profile = [Vector2(-0.50,0.05),Vector2(-0.43,0.38),Vector2(-0.37,0.50),Vector2(-0.22,0.25),Vector2(-0.17,0.37),Vector2(-0.01,0.18),Vector2(0.04,0.27),Vector2(0.19,0.11),Vector2(0.24,0.17),Vector2(0.50,0.0)]
	else:
		profile = [Vector2(-0.50,0.0),Vector2(-0.38,0.29),Vector2(-0.22,0.44),Vector2(-0.05,0.50),Vector2(0.13,0.45),Vector2(0.31,0.33),Vector2(0.44,0.17),Vector2(0.50,0.0)]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_mesh(key).material)
	var rings: Array = []
	for row in range(profile.size()):
		var ring: Array[Vector3] = []
		for side in range(14):
			var angle := float(side)*TAU/14.0
			var variation := 0.87+0.12*sin(angle*5.0+row*1.1)+0.08*cos(angle*3.0-row*0.8)
			if key=="pine":
				variation *= 0.86+0.19*cos(angle*7.0+float(row)*0.6)
			var radius := minf(0.50,profile[row].y*variation)
			var y := profile[row].x
			if row>0 and row<profile.size()-1:
				y += 0.035*sin(angle*4.0+row*0.7)
			ring.append(Vector3(cos(angle)*radius,y,sin(angle)*radius))
		rings.append(ring)
	for row in range(rings.size()-1):
		for side in range(14):
			var next := (side+1)%14
			if profile[row].y>0.0:
				for vertex in [rings[row][side],rings[row][next],rings[row+1][side]]:
					surface.set_color(_crown_vertex_tint(vertex))
					surface.add_vertex(vertex)
			if profile[row+1].y>0.0:
				for vertex in [rings[row][next],rings[row+1][next],rings[row+1][side]]:
					surface.set_color(_crown_vertex_tint(vertex))
					surface.add_vertex(vertex)
	surface.generate_normals()
	surface.index()
	return surface.commit()

func _flush() -> void:
	for key in batches:
		var transforms: Array = batches[key]
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		var mesh_key: String = key.trim_suffix("_far").trim_suffix("_near")
		group.mesh = _near_crown_mesh(mesh_key) if key.ends_with("_near") and mesh_key in ["pine","leaf_dark","leaf_light"] else _mesh(mesh_key)
		group.instance_count = transforms.size()
		for i in range(transforms.size()):
			group.set_instance_transform(i, transforms[i])
		var node := MultiMeshInstance3D.new()
		node.name = key
		node.multimesh = group
		if key.ends_with("_far"):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)

func foliage_material(color: Color, grass: bool = false, kind: String = "leaf") -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = FoliageShader
	mat.set_shader_parameter("foliage_color",color)
	mat.set_shader_parameter("foliage_quality",foliage_quality)
	mat.set_shader_parameter("rooted_grass",grass)
	mat.set_shader_parameter("instance_variation",0.14 if grass else (0.06 if kind=="evergreen" else 0.10))
	mat.set_shader_parameter("needle_foliage",kind=="evergreen")
	mat.set_shader_parameter("seasonal_tint",seasonal_tint)
	mat.set_shader_parameter("wind_vector",foliage_wind)
	mat.set_shader_parameter("wind_phase",foliage_phase)
	foliage_materials.append(mat)
	foliage_kinds[mat] = "grass" if grass else kind
	return mat

func update_foliage(wind: Vector3, phase: float) -> void:
	foliage_wind = wind
	foliage_phase = phase
	for mat in foliage_materials:
		mat.set_shader_parameter("wind_vector",wind)
		mat.set_shader_parameter("wind_phase",phase)

func set_seasonal_tint(tint: Color) -> void:
	seasonal_tint = tint
	for mat in foliage_materials:
		mat.set_shader_parameter("seasonal_tint",tint)

func _build_grass() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(foliage_material(Color("#647b42"),true))
	for i in range(3):
		var angle := float(i)*TAU/3.0
		var across := Vector3(cos(angle),0,sin(angle))
		var tip := Vector3(-sin(angle)*0.07,0.38,cos(angle)*0.07)
		surface.add_vertex(-across*0.055)
		surface.add_vertex(across*0.055)
		surface.add_vertex(tip)
	surface.generate_normals()
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = surface.commit()
	group.instance_count = 480
	var random := RandomNumberGenerator.new()
	random.seed = 23023
	for i in range(group.instance_count):
		var side := -1.0 if i%2==0 else 1.0
		var p := Vector3(side*random.randf_range(58.0,62.0),0.015,random.randf_range(-45.0,45.0))
		var scale := random.randf_range(0.65,1.35)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3.ONE*scale),p))
	var node := MultiMeshInstance3D.new()
	node.name = "VergeGrass"
	node.multimesh = group
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	grass_count = group.instance_count

func _fern_mesh() -> ArrayMesh:
	# Six curved fronds made of narrow paired leaflets, double-sided by the
	# existing foliage shader. One shared mesh for every fern.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_mesh("leaf_light").material)
	for frond in range(6):
		var angle := float(frond)*TAU/6.0
		var forward := Vector3(cos(angle),0,sin(angle))
		var across := Vector3(-sin(angle),0,cos(angle))
		for pair in range(1,7):
			var t := float(pair)/7.0
			var center := forward*t*0.52+Vector3.UP*(0.05+0.38*sin(t*PI*0.85))
			var width := 0.16*sin(PI*t)*0.85
			for side in [-1.0,1.0]:
				var tip := center+across*width*float(side)+forward*0.10
				var a := center-forward*0.035
				var b := center+forward*0.048
				for vertex in [a,tip,b]:
					surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()

func _woodland_batch(node_name: String,mesh: Mesh,transforms: Array[Transform3D]) -> void:
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = mesh
	group.instance_count = transforms.size()
	for i in range(transforms.size()):
		group.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = group
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	woodland_detail_count += group.instance_count

func _woodland_segment(a: Vector3,b: Vector3,width: float) -> Transform3D:
	var delta := b-a
	var rotation := Basis(Quaternion(Vector3.UP,delta.normalized()))
	var basis := Basis(rotation.x*width,rotation.y*delta.length(),rotation.z*width)
	return Transform3D(basis,(a+b)*0.5)

func _build_woodland_floor() -> void:
	# Only decorate existing local woodland; no additional collision bodies,
	# changes to tree locations, or random draws from the main world seed.
	var trunks := get_node("bark_near") as MultiMeshInstance3D
	var roots: Array[Transform3D] = []
	var deadwood: Array[Transform3D] = []
	var ferns: Array[Transform3D] = []
	var random := RandomNumberGenerator.new()
	random.seed = 39039
	for i in range(trunks.multimesh.instance_count):
		var trunk := trunks.multimesh.get_instance_transform(i)
		var base := Vector3(trunk.origin.x,0,trunk.origin.z)
		var phase := random.randf_range(0,TAU)
		for j in range(3):
			var angle := phase+float(j)*TAU/3.0
			var direction := Vector3(cos(angle),0,sin(angle))
			var end := base+direction*random.randf_range(0.55,0.95)+Vector3.UP*0.045
			roots.append(_woodland_segment(base+Vector3.UP*0.15,end,0.18))
			var p := base+direction*random.randf_range(1.25,2.1)
			p.x = clampf(p.x,-77.0,77.0)
			p.z = clampf(p.z,-47.0,47.0)
			var scale := random.randf_range(0.65,1.30)
			ferns.append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale),p))
		var log_dir := Vector3(cos(phase+0.6),0,sin(phase+0.6))
		var log_center := base+log_dir*1.35+Vector3.UP*0.08
		deadwood.append(_woodland_segment(log_center-log_dir*0.55,log_center+log_dir*0.55,0.16))
	_woodland_batch("WoodlandRoots",_mesh("bark"),roots)
	_woodland_batch("WoodlandDeadwood",_mesh("bark"),deadwood)
	_woodland_batch("WoodlandFerns",_fern_mesh(),ferns)

func _woodland_mushroom_mesh() -> ArrayMesh:
	# Two simple connected surfaces, each with a shared standard material.
	var mesh := ArrayMesh.new()
	var stem := CylinderMesh.new()
	stem.top_radius = 0.018
	stem.bottom_radius = 0.026
	stem.height = 0.14
	stem.radial_segments = 6
	var stem_mat := StandardMaterial3D.new()
	stem_mat.albedo_color = Color("#c7bca0")
	var cap := SphereMesh.new()
	cap.radius = 0.085
	cap.height = 0.075
	cap.radial_segments = 8
	cap.rings = 4
	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_color = Color("#966d45")
	for part in [stem,cap]:
		var surface := SurfaceTool.new()
		surface.append_from(part,0,Transform3D(Basis.IDENTITY,Vector3.UP*(0.07 if part==stem else 0.15)))
		surface.set_material(stem_mat if part==stem else cap_mat)
		surface.commit(mesh)
	return mesh

func _build_woodland_ground_details() -> void:
	var trunks := get_node("bark_near") as MultiMeshInstance3D
	var stumps: Array[Transform3D] = []
	var fungi: Array[Transform3D] = []
	var random := RandomNumberGenerator.new()
	random.seed = 39040
	for i in range(trunks.multimesh.instance_count):
		var base := trunks.multimesh.get_instance_transform(i).origin
		base.y = 0.0
		var angle := random.randf_range(0,TAU)
		var offset := Vector3(cos(angle),0,sin(angle))
		if i%2==0:
			var p := base+offset*2.7
			p.x = clampf(p.x,-76.5,76.5)
			p.z = clampf(p.z,-46.5,46.5)
			stumps.append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3(0.38,0.32,0.38)),p+Vector3.UP*0.16))
		for j in range(3):
			var p := base+offset*1.7+Vector3(cos(angle+j*2.1),0,sin(angle+j*2.1))*0.28
			p.x = clampf(p.x,-77.0,77.0)
			p.z = clampf(p.z,-47.0,47.0)
			fungi.append(Transform3D(Basis(Vector3.UP,angle+j).scaled(Vector3.ONE*random.randf_range(0.65,1.30)),p))
	_woodland_batch("WoodlandStumps",_mesh("bark"),stumps)
	_woodland_batch("WoodlandMushrooms",_woodland_mushroom_mesh(),fungi)

func _leaf_spray_mesh() -> ArrayMesh:
	# A bent midrib and two folded faces per leaf, no alpha textures.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_mesh("leaf_light").material)
	for i in range(7):
		var angle := float(i)*2.39996
		var forward := Vector3(cos(angle),0,sin(angle))
		var across := Vector3(-sin(angle),0,cos(angle))
		var base := forward*(0.035+0.013*float(i))+Vector3.UP*(0.025*float(i%3))
		var tip := base+forward*0.19+Vector3.UP*0.055
		var mid := base+forward*0.095+Vector3.UP*0.075
		var left := base+forward*0.095-across*0.045
		var right := base+forward*0.095+across*0.045
		for vertex in [base,left,mid,left,tip,mid,base,mid,right,right,mid,tip]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()

func _canopy_batch(node_name: String, mesh: Mesh, transforms: Array[Transform3D]) -> void:
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = mesh
	group.instance_count = transforms.size()
	for i in range(transforms.size()):
		group.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = group
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	canopy_detail_count += group.instance_count

func _build_canopy_details() -> void:
	# Anchor new twigs and leaf sprays to the existing nearby branch ends.
	var limbs := get_node("limb_near") as MultiMeshInstance3D
	var twigs: Array[Transform3D] = []
	var sprays: Array[Transform3D] = []
	for i in range(limbs.multimesh.instance_count):
		var limb := limbs.multimesh.get_instance_transform(i)
		var tip := limb.origin+limb.basis.y*0.5
		var direction := limb.basis.y.normalized()
		for j in range(3):
			var angle := float(i)*2.39996+float(j)*TAU/3.0
			var offset := Vector3(cos(angle),0.45,sin(angle))
			var end := tip+(direction*0.90+offset*0.55)*0.95
			twigs.append(_woodland_segment(tip,end,0.035))
			var scale := 1.0+0.15*sin(float(i*3+j))
			sprays.append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale),end))
	_canopy_batch("CanopyTwigs",_mesh("bark"),twigs)
	_canopy_batch("CanopyLeafSprays",_leaf_spray_mesh(),sprays)

func set_canopy_light(daylight: float) -> void:
	canopy_light_level = clampf(daylight,0.0,1.0)
	for mat in foliage_materials:
		mat.set_shader_parameter("canopy_daylight",canopy_light_level)

func set_woodland_quality(quality: int) -> void:
	var q := clampi(quality,0,2)
	foliage_quality = q
	if meshes.has("bark"):
		var bark := meshes["bark"].material as ShaderMaterial
		bark.set_shader_parameter("bark_quality",q)
	for mat in foliage_materials:
		mat.set_shader_parameter("foliage_quality",q)
	var names := ["WoodlandRoots","WoodlandDeadwood","WoodlandFerns","WoodlandStumps","WoodlandMushrooms","CanopyTwigs","CanopyLeafSprays"]
	var budgets := [[48,96,144],[16,32,48],[48,96,144],[8,16,24],[48,96,144],[0,144,288],[0,144,288]]
	for i in range(names.size()):
		var node := get_node_or_null(names[i]) as MultiMeshInstance3D
		if node != null:
			node.multimesh.visible_instance_count = budgets[i][q]
			if names[i]=="CanopyLeafSprays":
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q==2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Local MultiMesh batches span both town edges (about 160 x 100 m).
# Use conservative centre-based distances, with hysteresis instead of
# alpha fading (also suitable for the Compatibility renderer).
# Keep the major tree silhouettes, terrain and all colliders untouched.
func set_local_detail_quality(quality: int) -> void:
	var q := clampi(quality,0,2)
	var names := ["VergeGrass","WoodlandRoots","WoodlandDeadwood","WoodlandFerns","WoodlandStumps","WoodlandMushrooms","CanopyTwigs","CanopyLeafSprays"]
	for node_name in names:
		var node := get_node_or_null(node_name) as MultiMeshInstance3D
		if node == null:
			continue
		var distances := [145.0,185.0,0.0]
		if node_name == "VergeGrass":
			distances = [135.0,175.0,0.0]
		elif node_name.begins_with("Canopy"):
			distances = [165.0,205.0,0.0]
		node.visibility_range_end = distances[q]
		node.visibility_range_end_margin = 12.0 if q<2 else 0.0
		node.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED

func set_climate_palette(leaf: Color, evergreen: Color, grass: Color) -> void:
	for mat in foliage_materials:
		var kind: String = foliage_kinds[mat]
		var color := evergreen if kind=="evergreen" else (grass if kind=="grass" else leaf)
		mat.set_shader_parameter("seasonal_color",color)
		mat.set_shader_parameter("seasonal_amount",0.30 if kind=="evergreen" else 0.72)

func set_snow_cover(value: float) -> void:
	if is_equal_approx(snow_cover,value):
		return
	snow_cover = value
	for mat in foliage_materials:
		mat.set_shader_parameter("snow_cover",value)
	var hills := get_node_or_null("DistantHills") as MeshInstance3D
	if hills != null:
		var mat := hills.mesh.surface_get_material(0) as StandardMaterial3D
		if mat != null:
			mat.albedo_color = Color("#56684a").lerp(Color("#d4dfe8"),value*0.85)
