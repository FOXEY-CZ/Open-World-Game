extends Node3D
var sign_count := 0
var yield_count := 0
var speed_limit_count := 0
var crossing_count := 0
var crossing_posts: Array[Node3D] = []
var street_post_count := 0
var street_board_count := 0
var street_posts: Dictionary = {}
const DISTRICT_SPEED_LIMIT_KMH := 30

func _ready() -> void:
	_sign(Vector3(-8.0,0,-37.4),-PI*0.5,true)
	_sign(Vector3(8.0,0,37.4),PI*0.5,true)
	_sign(Vector3(5.5,0,-31.0),0.0,false)
	_sign(Vector3(-5.5,0,31.0),PI,false)
	_crossing_warning(Vector3(5.4,0.016,-28.5),0.0)
	_crossing_warning(Vector3(-5.4,0.016,28.5),PI)

func _crossing_warning(at: Vector3, yaw: float) -> void:
	var post := Node3D.new()
	post.name = "CrossingWarning_%d" % crossing_count
	post.position = at
	post.rotation.y = yaw
	add_child(post)
	var pole := CylinderMesh.new()
	pole.top_radius = 0.035
	pole.bottom_radius = 0.035
	pole.height = 2.45
	pole.radial_segments = 8
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("#858b8e")
	pole.material = metal
	var shaft := MeshInstance3D.new()
	shaft.mesh = pole
	shaft.position.y = 1.225
	post.add_child(shaft)
	_face(post,[Vector2(0,0.46),Vector2(0.46,0),Vector2(0,-0.46),Vector2(-0.46,0)],Color("#242729"),0.0)
	_face(post,[Vector2(0,0.43),Vector2(0.43,0),Vector2(0,-0.43),Vector2(-0.43,0)],Color("#e8bf57"),0.006)
	_text(post,"PED",0.018,0.10,0.0025,Color("#242729"),48)
	_text(post,"XING",0.018,-0.08,0.0023,Color("#242729"),48)
	crossing_posts.append(post)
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

# Street signs use graph data; decorative verge furniture, never a road collider.
func build_street_posts(roads) -> void:
	if not street_posts.is_empty():
		return
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("#858b8e")
	var pole := CylinderMesh.new()
	pole.top_radius = 0.045
	pole.bottom_radius = 0.045
	pole.height = 3.15
	pole.radial_segments = 8
	pole.material = metal
	var green := StandardMaterial3D.new()
	green.albedo_color = Color("#285e48")
	green.roughness = 0.75
	var plate := BoxMesh.new()
	plate.size = Vector3(1.65,0.28,0.055)
	plate.material = green
	for id in roads.junctions:
		var center: Vector2 = roads.junctions[id]
		var names: Array[String] = roads.junction_street_names(id)
		var post := Node3D.new()
		post.name = "StreetPost_"+str(id)
		post.position = Vector3(center.x+5.25,0.016,center.y+(-5.25 if center.y>0.0 else 5.25))
		add_child(post)
		street_posts[id] = post
		var shaft := MeshInstance3D.new()
		shaft.mesh = pole
		shaft.position.y = pole.height*0.5
		post.add_child(shaft)
		for i in range(2):
			var board := MeshInstance3D.new()
			board.name = "VerticalStreet" if i==0 else "HorizontalStreet"
			board.mesh = plate
			board.position.y = 2.85+float(i)*0.34
			board.rotation.y = PI*0.5 if i==0 else 0.0
			post.add_child(board)
			for side in [0,1]:
				var label := Label3D.new()
				label.text = names[i]
				label.font_size = 48
				label.pixel_size = 0.003
				label.modulate = Color("#f3f4e9")
				label.outline_size = 0
				label.double_sided = false
				label.no_depth_test = false
				label.position.z = 0.032 if side==0 else -0.032
				label.rotation.y = 0.0 if side==0 else PI
				board.add_child(label)
			street_board_count += 1
		street_post_count += 1
