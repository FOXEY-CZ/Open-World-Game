extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const SurfaceDetail = preload("res://shaders/surface_detail.gdshader")
var player: PlayerScript
var hud: Label
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var materials: Dictionary = {}
var box_meshes: Dictionary = {}

func _ready() -> void:
	rng.seed = 27
	_build_world()
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 1, 16)
	add_child(player)
	_build_hud()

func _material(color: Color) -> Material:
	if not materials.has(color):
		if color == Color("#43555f"):
			var glass := StandardMaterial3D.new()
			glass.albedo_color = color
			glass.roughness = 0.22
			glass.metallic = 0.12
			materials[color] = glass
		else:
			var mat := ShaderMaterial.new()
			mat.shader = SurfaceDetail
			mat.set_shader_parameter("base_color", color)
			var strength := 0.18
			var frequency := 16.0
			if color == Color("#59644b"):
				strength = 0.42
				frequency = 10.0
			elif color == Color("#414348"):
				strength = 0.26
				frequency = 32.0
			elif color == Color("#e5d7a4") or color == Color("#c2c1b6"):
				strength = 0.06
			mat.set_shader_parameter("detail_strength", strength)
			mat.set_shader_parameter("detail_frequency", frequency)
			materials[color] = mat
	return materials[color]

func _box(p: Vector3, s: Vector3, color: Color, solid: bool = false, rotation_y: float = 0.0) -> void:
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
	root.add_child(instance)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = s
		collision.shape = shape
		body.add_child(collision)
		root.add_child(body)

func _build_world() -> void:
	_box(Vector3(0, -0.5, 0), Vector3(120, 1, 100), Color("#59644b"), true)
	_box(Vector3(0, 0.005, 0), Vector3(8, 0.01, 98), Color("#414348"))
	for x in [-5.0, 5.0]:
		_box(Vector3(x, 0.005, 0), Vector3(2, 0.012, 98), Color("#a5a29a"))
	for z in range(-46, 48, 6):
		for x in [-5.0, 5.0]:
			_box(Vector3(x, 0.016, z), Vector3(1.95, 0.006, 0.035), Color("#787871"))
	for x in [-3.75, 3.75]:
		_box(Vector3(x, 0.016, 0), Vector3(0.10, 0.006, 97), Color("#c2c1b6"))
	for z in range(-46, 48, 6):
		_box(Vector3(0, 0.025, z), Vector3(0.11, 0.015, 2.8), Color("#e5d7a4"))
	for i in range(4):
		var z: float = -31.0 + i * 19.0
		_house(Vector3(-15, 0, z), Color("#b4b2a1") if i % 2 == 0 else Color("#a18b78"), 1, i % 3)
		_house(Vector3(15, 0, z + 4), Color("#d0c8b7") if i % 2 == 0 else Color("#779090"), -1, (i + 1) % 3)
	# Fences at the ends of the local test area.
	for z in [-49.5, 49.5]:
		_box(Vector3(0, 0.8, z), Vector3(120, 1.7, 0.25), Color("#70746a"), true)
	for x in [-59.5, 59.5]:
		_box(Vector3(x, 0.8, 0), Vector3(0.25, 1.7, 100), Color("#70746a"), true)
	for i in range(48):
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := Vector3(side * rng.randf_range(24, 55), 0, rng.randf_range(-45, 45))
		_tree(p, rng.randf_range(3.0, 6.0))
	for z in range(-40, 45, 14):
		_box(Vector3(-6.3, 2.2, z), Vector3(0.14, 4.4, 0.14), Color("#4c5051"), true)
		_box(Vector3(-5.65, 4.35, z), Vector3(1.4, 0.16, 0.22), Color("#727779"))
		_box(Vector3(-5.05, 4.22, z), Vector3(0.45, 0.12, 0.40), Color("#ded7c3"))

func _house(p: Vector3, wall: Color, facing: int, style: int) -> void:
	# Three related fixed architectural types; retain the footprint for physics tests.
	var extra: float = 2.8 if style == 1 else 0.0
	var height := 3.4 + extra
	var roof_color := Color("#3d4247") if style == 2 else Color("#56514e")
	var trim := Color("#dedad1") if style != 2 else Color("#3c464a")
	_box(p + Vector3(0, height * 0.5, 0), Vector3(10, height, 12), wall, true)
	_box(p + Vector3(0, 0.18, 0), Vector3(10.2, 0.36, 12.2), Color("#77746d"))
	_box(p + Vector3(0, height + 0.10, 0), Vector3(10.5, 0.24, 12.5), roof_color)
	for j in [-1, 1]:
		var roof := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(5.55, 0.18, 12.6)
		mesh.material = _material(roof_color)
		roof.mesh = mesh
		roof.position = p + Vector3(j * 2.64, 4.35 + extra, 0)
		roof.rotation.z = -j * 0.31
		add_child(roof)
	_gable(p + Vector3(0, extra, 0), -6.03, wall)
	_gable(p + Vector3(0, extra, 0), 6.03, wall)
	_box(p + Vector3(0, 5.20 + extra, 0), Vector3(0.18, 0.16, 12.65), roof_color)
	for j in [-1, 1]:
		_box(p + Vector3(j * 5.36, 3.52 + extra, 0), Vector3(0.14, 0.15, 12.7), roof_color)
		# Gutters and downpipes.
		_box(p + Vector3(j * 5.12, height * 0.5, 5.65), Vector3(0.085, height, 0.085), roof_color)
		# Windows on both long facades, with a different layout on the rear.
		for offset in [-3.6, 3.6]:
			_window_x(p + Vector3(j * 5.025, 1.85, offset), j, trim)
			if style == 1:
				_window_x(p + Vector3(j * 5.025, 4.62, offset), j, trim)
		if j != facing:
			_window_x(p + Vector3(j * 5.025, 1.85, 0), j, trim)
	var front: float = p.x + facing * 5.025
	_box(Vector3(front, 1.12, p.z), Vector3(0.12, 2.24, 1.16), trim)
	_box(Vector3(front + facing * 0.075, 1.08, p.z), Vector3(0.09, 2.08, 0.96), Color("#493c32"))
	_box(Vector3(front + facing * 0.14, 1.05, p.z + 0.33), Vector3(0.045, 0.055, 0.16), Color("#b1a695"))
	# Small canopy over the front entrance.
	_box(Vector3(front + facing * 0.53, 2.42, p.z), Vector3(1.25, 0.16, 1.75), roof_color)
	_box(Vector3(front + facing * 0.38, 2.27, p.z - 0.67), Vector3(0.83, 0.11, 0.09), trim)
	_box(Vector3(front + facing * 0.38, 2.27, p.z + 0.67), Vector3(0.83, 0.11, 0.09), trim)
	# Connected walkway, staying flush with the ground for the current controller.
	_box(Vector3(front + facing * 1.95, 0.009, p.z), Vector3(3.9, 0.018, 1.65), Color("#a5a29a"))
	# Chimney on the roof, with contrasting cap.
	_box(p + Vector3(1.3, 5.05 + extra, -3.1), Vector3(0.65, 1.7, 0.64), Color("#87695b"))
	_box(p + Vector3(1.3, 5.94 + extra, -3.1), Vector3(0.82, 0.12, 0.81), roof_color)
	for offset in [-3.1, 3.1]:
		_window_z(p + Vector3(offset, 1.85, -6.025), -1, trim)
		_window_z(p + Vector3(offset, 1.85, 6.025), 1, trim)
	if style == 2:
		# Timber-style trim on the Scandinavian-inspired variant.
		for offset in [-5.7, -1.5, 1.5, 5.7]:
			_box(Vector3(front + facing * 0.035, 1.89, p.z + offset), Vector3(0.045, 2.93, 0.12), trim)

func _window_x(at: Vector3, facing: int, trim: Color) -> void:
	_box(at, Vector3(0.12, 1.44, 1.8), trim)
	_box(at + Vector3(facing * 0.08, 0, 0), Vector3(0.08, 1.22, 1.56), Color("#43555f"))
	_box(at + Vector3(facing * 0.14, 0, 0), Vector3(0.07, 1.28, 0.075), trim)
	_box(at + Vector3(facing * 0.14, 0.16, 0), Vector3(0.07, 0.065, 1.59), trim)
	_box(at + Vector3(facing * 0.10, -0.75, 0), Vector3(0.30, 0.09, 1.95), trim)

func _window_z(at: Vector3, facing: int, trim: Color) -> void:
	_box(at, Vector3(1.8, 1.44, 0.12), trim)
	_box(at + Vector3(0, 0, facing * 0.08), Vector3(1.56, 1.22, 0.08), Color("#43555f"))
	_box(at + Vector3(0, 0, facing * 0.14), Vector3(0.075, 1.28, 0.07), trim)
	_box(at + Vector3(0, 0.16, facing * 0.14), Vector3(1.59, 0.065, 0.07), trim)
	_box(at + Vector3(0, -0.75, facing * 0.10), Vector3(1.95, 0.09, 0.30), trim)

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
	instance.mesh = surface.commit()
	instance.material_override = _material(color)
	instance.position = p
	add_child(instance)

func _tree(p: Vector3, h: float) -> void:
	var trunk := MeshInstance3D.new()
	var bark := CylinderMesh.new()
	bark.top_radius = 0.075
	bark.bottom_radius = 0.19
	bark.height = h * 0.72
	bark.radial_segments = 8
	bark.material = _material(Color("#665243"))
	trunk.mesh = bark
	trunk.position = p + Vector3(0, bark.height * 0.5, 0)
	add_child(trunk)
	var body := StaticBody3D.new()
	body.position = trunk.position
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.18
	shape.height = bark.height
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	for i in range(5):
		var instance := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = h * (0.25 if i == 0 else 0.19)
		mesh.height = mesh.radius * 2.35
		mesh.radial_segments = 12
		mesh.rings = 6
		mesh.material = _material(Color("#3e583e") if (i % 2 == 0) else Color("#4f6342"))
		instance.mesh = mesh
		var angle := float(i) * TAU / 4.0
		var offset := 0.0 if i == 0 else h * 0.17
		instance.position = p + Vector3(cos(angle) * offset, h * (0.83 if i == 0 else 0.67), sin(angle) * offset)
		add_child(instance)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(18, 14)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud)
	if DisplayServer.is_touchscreen_available():
		var jump := Button.new()
		jump.text = "Jump / Skok"
		jump.position = Vector2(20, 70)
		jump.pressed.connect(func(): player.jump_requested = true)
		layer.add_child(jump)
		var view := Button.new()
		view.text = "FPS / TPS"
		view.position = Vector2(155, 70)
		view.pressed.connect(func(): player.toggle_camera())
		layer.add_child(view)
		var run := CheckButton.new()
		run.text = "Run / Běh"
		run.position = Vector2(280, 70)
		run.toggled.connect(func(on: bool): player.touch_sprint = on)
		layer.add_child(run)

func _process(_delta: float) -> void:
	if is_instance_valid(hud):
		var hint := "Left drag: move | Right drag: look" if DisplayServer.is_touchscreen_available() else "WASD | Shift | Space | V: FPS/TPS | Esc: mouse"
		hud.text = "ROADS YET UNKNOWN  |  0.0.6  |  %s  |  %d FPS\n%s" % ["FPS" if player.first_person else "TPS", Engine.get_frames_per_second(), hint]

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(player):
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.5 and move_finger == -1:
				move_finger = event.index
				move_origin = event.position
			elif look_finger == -1:
				look_finger = event.index
		else:
			if event.index == move_finger:
				move_finger = -1
				player.touch_move = Vector2.ZERO
			if event.index == look_finger:
				look_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			player.touch_move = ((event.position - move_origin) / 85.0).limit_length()
		elif event.index == look_finger:
			player.look(event.relative)
