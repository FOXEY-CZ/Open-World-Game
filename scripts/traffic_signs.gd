extends Node3D
var sign_count := 0
var yield_count := 0
var speed_limit_count := 0
var street_post_count := 0
var street_board_count := 0
var crossing_count := 0
const DISTRICT_SPEED_LIMIT_KMH := 30

func _ready() -> void:
	_sign(Vector3(-8.0,0,-37.4),-PI*0.5,true)
	_sign(Vector3(8.0,0,37.4),PI*0.5,true)
	_sign(Vector3(5.5,0,-31.0),0.0,false)
	_sign(Vector3(-5.5,0,31.0),PI,false)
	for z in [-43.0,43.0]:
		for x in [-38.0,0.0,38.0]:
			var side := -1.0 if z>0.0 else 1.0
			var at := Vector3(float(x)+6.8,0,float(z)+side*6.8)
			var vertical := "Alder Avenue" if x<0.0 else ("Pine Avenue" if x>0.0 else "Main Street")
			_street_pair(at,vertical,"South Street" if z>0.0 else "North Street")
	for at in [Vector3(-6.8,0,-28),Vector3(6.8,0,-33),Vector3(6.8,0,28),Vector3(-6.8,0,33)]:
		_crossing(at,0.0 if at.x>0.0 else PI)

func _new_post(at: Vector3,yaw: float,height: float,post_name: String) -> Node3D:
	var root := Node3D.new()
	root.name = post_name
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.035
	pole.bottom_radius = 0.035
	pole.height = height
	pole.radial_segments = 8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#858b8e")
	pole.material = material
	var mesh := MeshInstance3D.new()
	mesh.mesh = pole
	mesh.position.y = height*0.5
	root.add_child(mesh)
	return root

func _street_pair(at: Vector3,vertical: String,horizontal: String) -> void:
	var root := _new_post(at,0.0,3.0,"StreetPost_%d" % street_post_count)
	for i in range(2):
		var board := Node3D.new()
		board.position.y = 0.46+float(i)*0.34
		board.rotation.y = PI*0.5*float(i)
		root.add_child(board)
		var message := vertical if i==0 else horizontal
		for side in [0,1]:
			var face := Node3D.new()
			face.rotation.y = float(side)*PI
			board.add_child(face)
			_face(face,[Vector2(-0.74,0.15),Vector2(0.74,0.15),Vector2(0.74,-0.15),Vector2(-0.74,-0.15)],Color("#eee9df"),0.018)
			_face(face,[Vector2(-0.72,0.13),Vector2(0.72,0.13),Vector2(0.72,-0.13),Vector2(-0.72,-0.13)],Color("#36594e"),0.024)
			_text(face,message,0.031,0.0,0.0026,Color("#eee9df"),48)
		street_board_count += 1
	street_post_count += 1

func _crossing(at: Vector3,yaw: float) -> void:
	var root := _new_post(at,yaw,2.45,"Crossing_%d" % crossing_count)
	_face(root,[Vector2(0,0.46),Vector2(0.46,0),Vector2(0,-0.46),Vector2(-0.46,0)],Color("#242729"),0.0)
	_face(root,[Vector2(0,0.43),Vector2(0.43,0),Vector2(0,-0.43),Vector2(-0.43,0)],Color("#e8bf57"),0.006)
	_text(root,"PED",0.018,0.10,0.0025,Color("#242729"),48)
	_text(root,"XING",0.018,-0.08,0.0023,Color("#242729"),48)
	crossing_count += 1
	sign_count += 1

func _sign(at: Vector3, yaw: float, yield_sign: bool) -> void:
	var root := Node3D.new()
	root.name = "Yield_%d" % sign_count if yield_sign else "SpeedLimit_%d" % sign_count
	root.position = at
	root.rotation.y = yaw
	add_child(root)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.035
	pole.bottom_radius = 0.035
	pole.height = 2.45
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("#858b8e")
	pole.material = metal
	var post := MeshInstance3D.new()
	post.mesh = pole
	post.position.y = 1.225
	root.add_child(post)
	if yield_sign:
		_face(root,[Vector2(-0.43,0.28),Vector2(0.43,0.28),Vector2(0,-0.48)],Color("#eee9df"),0.0)
		_face(root,[Vector2(-0.405,0.26),Vector2(0.405,0.26),Vector2(0,-0.445)],Color("#b92428"),0.006)
		_face(root,[Vector2(-0.29,0.155),Vector2(0.29,0.155),Vector2(0,-0.32)],Color("#eee9df"),0.012)
		_text(root,"YIELD",0.018,0.0,0.0022,Color("#b92428"),44)
		yield_count += 1
	else:
		# Fictional metric sign using US-inspired rectangular typography.
		_face(root,[Vector2(-0.32,0.43),Vector2(0.32,0.43),Vector2(0.32,-0.43),Vector2(-0.32,-0.43)],Color("#eee9df"),0.0)
		_face(root,[Vector2(-0.30,0.41),Vector2(0.30,0.41),Vector2(0.30,-0.41),Vector2(-0.30,-0.41)],Color("#242729"),0.006)
		_face(root,[Vector2(-0.28,0.39),Vector2(0.28,0.39),Vector2(0.28,-0.39),Vector2(-0.28,-0.39)],Color("#eee9df"),0.012)
		_text(root,"SPEED",0.018,0.28,0.0024,Color("#242729"),48)
		_text(root,"LIMIT",0.018,0.15,0.0024,Color("#242729"),48)
		_text(root,str(DISTRICT_SPEED_LIMIT_KMH),0.018,-0.045,0.0040,Color("#242729"),76)
		_text(root,"km/h",0.018,-0.29,0.0020,Color("#242729"),44)
		speed_limit_count += 1
	sign_count += 1

func _face(parent: Node3D, points: Array, color: Color, depth: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.8
	surface.set_material(mat)
	for i in range(1,points.size()-1):
		for index in [0,i,i+1]:
			var p: Vector2 = points[index]
			surface.add_vertex(Vector3(p.x,p.y,depth))
	surface.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	node.position.y = 2.45
	parent.add_child(node)

func _text(parent: Node3D, message: String, depth: float, height_offset: float, pixel: float, color: Color, font_px: int) -> void:
	var label := Label3D.new()
	label.text = message
	label.font_size = font_px
	label.pixel_size = pixel
	label.modulate = color
	label.outline_size = 0
	label.no_depth_test = false
	label.double_sided = false
	label.position = Vector3(0,2.45+height_offset,depth)
	parent.add_child(label)
