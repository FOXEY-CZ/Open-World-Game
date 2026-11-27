extends Node3D
## Flat, continuous authored extension. World coordinates remain compatible with old saves.
const SOUTH_END := 140.0
const WIDTH := 160.0
const AREA := 14400.0
var world
var landmark_names := ["Pineway Service","Alder Farm","Pineway Rest Area"]
var tree_count := 0

func build(game_world) -> void:
	world = game_world
	var box: Callable = world._box
	box.call(Vector3(0,-0.5,95),Vector3(160,1,90),Color("#59644b"),true)
	# Seamless extension of the existing southern approach; no new NPC routes yet.
	world.road_network._segment(box,Vector2(0,49),Vector2(0,137),0.0,0.0)
	for x in [-79.5,79.5]:
		box.call(Vector3(x,0.8,95),Vector3(0.25,1.7,91),Color("#70746a"),true)
	box.call(Vector3(0,0.8,139.5),Vector3(160,1.7,0.25),Color("#70746a"),true)
	_service_stop()
	_farm()
	_delivery_marker(Vector3(27,0.05,75),"PARCEL PICKUP")
	_delivery_marker(Vector3(-29,0.05,76),"DELIVERY DROP")
	_rest_area()
	_build_trees()
	# Original, non-real-world direction sign.
	box.call(Vector3(7,1.1,56),Vector3(0.10,2.2,0.10),Color("#727779"),true)
	box.call(Vector3(7,2.25,56),Vector3(3.0,0.9,0.10),Color("#36594e"))
	_sign_text("PINEWAY  ↑",Vector3(7,2.25,55.94),PI,0.009)

func _box(p: Vector3,s: Vector3,c: String,solid: bool=false) -> MeshInstance3D:
	return world._box(p,s,Color(c),solid)

func _sign_text(value: String,p: Vector3,yaw: float,pixel: float=0.012) -> void:
	var label := Label3D.new()
	label.text = value
	label.position = p
	label.rotation.y = yaw
	label.font_size = 48
	label.pixel_size = pixel
	label.modulate = Color("#f3eee1")
	label.outline_size = 3
	label.double_sided = false
	add_child(label)

func _service_stop() -> void:
	# Two access lanes and paved forecourt, without curb steps.
	_box(Vector3(21,0.011,80),Vector3(32,0.022,28),"#626360")
	for z in [69.0,91.0]:
		_box(Vector3(4.5,0.011,z),Vector3(4,0.022,6),"#626360")
	_box(Vector3(27,1.85,82),Vector3(15,3.7,8),"#d0c8b7",true)
	_box(Vector3(27,3.85,82),Vector3(15.6,0.30,8.5),"#3d4247")
	_box(Vector3(27,3.05,77.92),Vector3(14.5,0.65,0.16),"#36594e")
	_sign_text("PINEWAY SERVICE",Vector3(27,3.05,77.81),PI,0.011)
	for x in [22.0,31.0]:
		world._window_z(Vector3(x,1.75,77.98),-1,Color("#dedad1"))
	_box(Vector3(27,1.04,77.91),Vector3(1.7,2.08,0.12),"#43555f")
	# Flat canopy with collision-bearing columns and pump bodies.
	_box(Vector3(12.5,3.75,80),Vector3(10,0.32,12),"#36594e")
	_box(Vector3(12.5,3.52,80),Vector3(9.8,0.15,11.8),"#dedad1")
	for x in [8.6,16.4]:
		for z in [75.0,85.0]:
			_box(Vector3(x,1.75,z),Vector3(0.24,3.5,0.24),"#77746d",true)
	for z in [77.0,83.0]:
		_box(Vector3(12.5,0.055,z),Vector3(1.5,0.11,2.2),"#a5a29a")
		_box(Vector3(12.5,0.88,z),Vector3(0.64,1.7,0.78),"#36594e",true)
		_box(Vector3(12.5,1.18,z-0.4),Vector3(0.46,0.30,0.04),"#242729")
		_box(Vector3(12.5,1.18,z+0.4),Vector3(0.46,0.30,0.04),"#242729")
	for x in [20.0,23.1,26.2,29.3,32.4]:
		_box(Vector3(x,0.025,72),Vector3(0.07,0.01,4.7),"#e0ded1")

func _farm() -> void:
	_box(Vector3(-32,0.012,105),Vector3(44,0.024,49),"#655645")
	for i in range(10):
		_box(Vector3(-49+i*3.1,0.035,105),Vector3(1.6,0.07,39),"#87715a")
	# The barn is a solid exterior with a simple pitched roof.
	_box(Vector3(-29,2.4,68),Vector3(15,4.8,11),"#875b42",true)
	for side in [-1,1]:
		var roof := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(8.15,0.22,11.8)
		mesh.material = world._material(Color("#56514e"))
		roof.mesh = mesh
		roof.position = Vector3(-29+side*3.9,5.75,68)
		roof.rotation.z = -side*0.28
		add_child(roof)
	_box(Vector3(-29,1.8,73.58),Vector3(4.4,3.6,0.14),"#493c32")
	_box(Vector3(-29,3.95,73.65),Vector3(6,0.72,0.12),"#3d4247")
	_sign_text("ALDER FARM",Vector3(-29,3.95,73.73),0.0,0.011)
	for z in range(82,134,8):
		_box(Vector3(-9,0.60,z),Vector3(0.16,1.2,0.16),"#87715a",true)
	_box(Vector3(-9,0.83,108),Vector3(0.12,0.13,52),"#87715a",true)
	_box(Vector3(-9,0.43,108),Vector3(0.12,0.13,52),"#87715a",true)
	_box(Vector3(-13,0.014,68),Vector3(18,0.028,6),"#a5a29a")

func _rest_area() -> void:
	_box(Vector3(17,0.012,120),Vector3(24,0.024,22),"#626360")
	_box(Vector3(4.5,0.012,120),Vector3(4,0.024,6),"#626360")
	_box(Vector3(31,0.010,120),Vector3(12,0.020,22),"#a5a29a")
	for z in [114.0,126.0]:
		world._bench(Vector3(32,0,z),-1)
		world._bin(Vector3(34,0,z))
		_box(Vector3(29,0.78,z),Vector3(1.3,0.10,1.75),"#87715a",true)
		for offset in [-0.60,0.60]:
			_box(Vector3(29,0.39,z+offset),Vector3(0.12,0.78,0.12),"#454b4d")
	_box(Vector3(21,1.2,108.5),Vector3(0.12,2.4,0.12),"#727779",true)
	_box(Vector3(21,2.2,108.5),Vector3(3.8,0.8,0.12),"#36594e")
	_sign_text("PINEWAY REST AREA",Vector3(21,2.2,108.42),PI,0.0075)

func _build_trees() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 33033
	var trunk_mesh: Mesh = world.landscape._mesh("bark")
	var crown_mesh: Mesh = world.landscape._mesh("pine")
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	for mm in [trunks,crowns]:
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.instance_count = 24
	trunks.mesh = trunk_mesh
	crowns.mesh = crown_mesh
	for i in range(24):
		var side := -1.0 if i%2==0 else 1.0
		var p := Vector3(side*random.randf_range(61.0,74.0),0,random.randf_range(56.0,133.0))
		var h := random.randf_range(4.0,7.0)
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(h*0.07,h*0.85,h*0.07)),p+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(h*0.5,h*0.78,h*0.5)),p+Vector3.UP*h*0.68))
		var body := StaticBody3D.new()
		body.position = p+Vector3.UP*h*0.425
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = h*0.035
		shape.height = h*0.85
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
	for mm in [trunks,crowns]:
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = mm
		add_child(batch)
	tree_count = 24

func contains_position(p: Vector3) -> bool:
	return absf(p.x)<=78.0 and p.z>=49.0 and p.z<=138.0

# Each bay is on the outside of its pump island, with room for a stopped car.
func at_fuel_pump(position: Vector3) -> bool:
	for center in [Vector2(10.3,77),Vector2(14.7,77),Vector2(10.3,83),Vector2(14.7,83)]:
		if absf(position.x-center.x)<=0.95 and absf(position.z-center.y)<=2.0 and absf(position.y)<=0.5:
			return true
	return false

func _delivery_marker(p: Vector3,title: String) -> void:
	_box(p+Vector3(0,0.025,0),Vector3(1.7,0.035,1.7),"#e5d7a4")
	_box(p+Vector3(0,0.31,0),Vector3(0.65,0.55,0.52),"#87715a")
	_box(p+Vector3(0,0.59,0),Vector3(0.68,0.06,0.55),"#d0c8b7")
	var label := Label3D.new()
	label.text = title
	label.position = p+Vector3.UP*1.6
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 40
	label.pixel_size = 0.008
	label.modulate = Color("#f3eee1")
	label.outline_size = 6
	add_child(label)
