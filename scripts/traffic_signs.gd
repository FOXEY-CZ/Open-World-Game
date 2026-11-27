extends Node3D
var sign_count := 0

func _ready() -> void:
	_sign(Vector3(-8.0,0,-37.4),-PI*0.5,true)
	_sign(Vector3(8.0,0,37.4),PI*0.5,true)
	_sign(Vector3(5.5,0,-31.0),0.0,false)
	_sign(Vector3(-5.5,0,31.0),PI,false)

func _sign(at: Vector3, yaw: float, yield_sign: bool) -> void:
	var root := Node3D.new()
	root.name = "Yield_%d" % sign_count if yield_sign else "Priority_%d" % sign_count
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
		_face(root,[Vector2(-0.43,0.24),Vector2(0.43,0.24),Vector2(0,-0.48)],Color("#b92428"),0.0)
		_face(root,[Vector2(-0.32,0.17),Vector2(0.32,0.17),Vector2(0,-0.35)],Color("#eee9df"),0.006)
	else:
		_face(root,[Vector2(0,0.37),Vector2(0.37,0),Vector2(0,-0.37),Vector2(-0.37,0)],Color("#343637"),0.0)
		_face(root,[Vector2(0,0.34),Vector2(0.34,0),Vector2(0,-0.34),Vector2(-0.34,0)],Color("#f4f1e8"),0.006)
		_face(root,[Vector2(0,0.26),Vector2(0.26,0),Vector2(0,-0.26),Vector2(-0.26,0)],Color("#efc441"),0.012)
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
