extends CharacterBody3D
## Flat-road kinematic prototype, not a wheel/suspension simulation.
const MAX_SPEED := 15.0
const REVERSE_SPEED := 5.0
var occupied := false
var drive_axis := Vector2.ZERO
var brake := false
var speed := 0.0
var camera: Camera3D
var driver_camera: Camera3D
var cockpit_view := false
var steering_wheel: Node3D
var speed_display: Label3D
var glass_material: StandardMaterial3D
var arm: SpringArm3D
var wheels: Array[Node3D] = []
var front_wheels: Array[Node3D] = []
var wheel_rotors: Array[Node3D] = []
var wheel_spin := 0.0
var palette: Dictionary = {}

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.82,1.35,4.35)
	collider.shape = shape
	collider.position.y = 0.70
	add_child(collider)
	var paint := Color("#315b68")
	var trim := Color("#262b30")
	# Cross sections along Z: z, half width, lower edge, upper edge.
	_body_shell([Vector4(-2.16,0.70,0.42,0.74),Vector4(-1.95,0.84,0.33,0.88),Vector4(-1.35,0.89,0.34,0.93),Vector4(-0.65,0.89,0.36,0.95),Vector4(0.65,0.89,0.36,0.95),Vector4(1.40,0.88,0.34,0.94),Vector4(1.95,0.82,0.38,0.85),Vector4(2.15,0.72,0.45,0.74)],paint)
	# Cabin shell: separate transparent panels, not an opaque block.
	var fl := Vector3(-0.73,0.94,-0.79)
	var fr := Vector3(0.73,0.94,-0.79)
	var tl := Vector3(-0.64,1.44,-0.29)
	var tr := Vector3(0.64,1.44,-0.29)
	var bl := Vector3(-0.74,0.94,1.40)
	var br := Vector3(0.74,0.94,1.40)
	var rl := Vector3(-0.65,1.44,0.87)
	var rr := Vector3(0.65,1.44,0.87)
	glass_material = StandardMaterial3D.new()
	glass_material.albedo_color = Color(0.38,0.53,0.61,0.13)
	glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_material.roughness = 0.18
	_panel(fl,fr,tr,tl,glass_material)
	_panel(bl,rl,rr,br,glass_material)
	_panel(fl,tl,rl,bl,glass_material)
	_panel(fr,br,rr,tr,glass_material)
	_box(self,Vector3(0,1.46,0.29),Vector3(1.34,0.075,1.23),paint)
	for side in [-1.0,1.0]:
		_beam(Vector3(side*0.73,0.94,-0.79),Vector3(side*0.64,1.44,-0.29),0.065,paint)
		_beam(Vector3(side*0.74,0.94,1.40),Vector3(side*0.65,1.44,0.87),0.085,paint)
		_beam(Vector3(side*0.74,0.95,0.36),Vector3(side*0.65,1.44,0.36),0.065,paint)
		_beam(Vector3(side*0.64,1.44,-0.29),Vector3(side*0.65,1.44,0.87),0.055,paint)
		_box(self,Vector3(side*0.895,0.87,0.47),Vector3(0.035,0.045,0.17),trim)
		_box(self,Vector3(side*0.96,1.03,-0.61),Vector3(0.23,0.12,0.23),paint)
		_box(self,Vector3(side*0.62,0.75,-2.085),Vector3(0.33,0.16,0.11),Color("#e8e5ce"))
		_box(self,Vector3(side*0.62,0.75,2.085),Vector3(0.33,0.16,0.11),Color("#a92b32"))
		for z in [-1.30,1.30]:
			var hub := Node3D.new()
			hub.position = Vector3(side*0.87,0.34,z)
			add_child(hub)
			wheels.append(hub)
			if z < 0:
				front_wheels.append(hub)
			var rotor := Node3D.new()
			hub.add_child(rotor)
			wheel_rotors.append(rotor)
			_wheel(rotor,side)
	_box(self,Vector3(0,0.52,-2.12),Vector3(1.48,0.17,0.15),trim)
	_box(self,Vector3(0,0.52,2.12),Vector3(1.48,0.17,0.15),trim)
	_box(self,Vector3(0,0.71,-2.17),Vector3(0.65,0.17,0.035),trim)
	_box(self,Vector3(0,0.70,2.18),Vector3(0.49,0.14,0.025),Color("#d4d7cf"))
	_build_cockpit()
	arm = SpringArm3D.new()
	arm.position = Vector3(0,1.85,0)
	arm.rotation.x = -0.18
	arm.spring_length = 6.2
	arm.margin = 0.2
	var probe := SphereShape3D.new()
	probe.radius = 0.22
	arm.shape = probe
	arm.add_excluded_object(get_rid())
	add_child(arm)
	camera = Camera3D.new()
	camera.fov = 73.0
	arm.add_child(camera)
	driver_camera = Camera3D.new()
	driver_camera.position = Vector3(-0.37,1.32,0.18)
	driver_camera.rotation.x = -0.065
	driver_camera.fov = 83.0
	driver_camera.near = 0.035
	add_child(driver_camera)

func _body_shell(sections: Array, color: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_material(color))
	var rings: Array = []
	for section in sections:
		var s: Vector4 = section
		var z := s.x
		var w := s.y
		var low := s.z
		var high := s.w
		rings.append([Vector3(-w*0.88,low,z),Vector3(-w,low+0.12,z),Vector3(-w,high-0.09,z),Vector3(-w*0.88,high,z),Vector3(w*0.88,high,z),Vector3(w,high-0.09,z),Vector3(w,low+0.12,z),Vector3(w*0.88,low,z)])
	for j in range(rings.size()-1):
		for i in range(8):
			var n := (i+1)%8
			for vertex in [rings[j][i],rings[j][n],rings[j+1][i],rings[j][n],rings[j+1][n],rings[j+1][i]]:
				surface.add_vertex(vertex)
	for end in [0,rings.size()-1]:
		var ring: Array = rings[end]
		for i in range(1,7):
			for vertex in ([ring[0],ring[i+1],ring[i]] if end==0 else [ring[0],ring[i],ring[i+1]]):
				surface.add_vertex(vertex)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	add_child(mesh)

func _panel(a: Vector3,b: Vector3,c: Vector3,d: Vector3,mat: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(mat)
	for vertex in [a,b,c,a,c,d]:
		surface.add_vertex(vertex)
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	instance.mesh = surface.commit()
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

func _beam(a: Vector3,b: Vector3,width: float,color: Color) -> void:
	var pivot := Node3D.new()
	pivot.position = (a+b)*0.5
	add_child(pivot)
	pivot.look_at(b,Vector3.UP)
	_box(pivot,Vector3.ZERO,Vector3(width,width,a.distance_to(b)),color)

func _build_cockpit() -> void:
	var dark := Color("#292d31")
	var fabric := Color("#44484b")
	_box(self,Vector3(0,1.00,-0.62),Vector3(1.37,0.20,0.36),dark)
	_box(self,Vector3(0,0.99,-0.18),Vector3(0.24,0.17,0.48),dark)
	for side in [-1.0,1.0]:
		_box(self,Vector3(side*0.37,0.99,0.20),Vector3(0.45,0.09,0.43),fabric)
		_box(self,Vector3(side*0.37,1.15,0.44),Vector3(0.43,0.41,0.11),fabric)
		_box(self,Vector3(side*0.37,1.40,0.46),Vector3(0.23,0.13,0.11),fabric)
		_box(self,Vector3(side*0.73,1.00,0.27),Vector3(0.09,0.17,0.90),dark)
	_box(self,Vector3(0,1.00,0.98),Vector3(1.32,0.12,0.44),fabric)
	_box(self,Vector3(0,1.16,1.20),Vector3(1.32,0.37,0.12),fabric)
	steering_wheel = Node3D.new()
	steering_wheel.position = Vector3(-0.37,1.11,-0.36)
	add_child(steering_wheel)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.135
	ring.outer_radius = 0.174
	ring.rings = 24
	ring.ring_segments = 12
	ring.material = _material(dark)
	var rim := MeshInstance3D.new()
	rim.mesh = ring
	rim.rotation.x = PI*0.5
	steering_wheel.add_child(rim)
	_box(steering_wheel,Vector3.ZERO,Vector3(0.28,0.045,0.036),dark)
	_box(steering_wheel,Vector3(0,-0.07,0),Vector3(0.045,0.15,0.036),dark)
	_box(steering_wheel,Vector3.ZERO,Vector3(0.115,0.09,0.05),fabric)
	_box(self,Vector3(-0.37,1.14,-0.64),Vector3(0.34,0.13,0.075),dark)
	speed_display = Label3D.new()
	speed_display.position = Vector3(-0.37,1.155,-0.592)
	speed_display.font_size = 48
	speed_display.pixel_size = 0.0014
	speed_display.modulate = Color("#d0eee3")
	speed_display.outline_size = 0
	speed_display.text = "0 km/h"
	add_child(speed_display)
	_box(self,Vector3(0.0,1.08,-0.45),Vector3(0.21,0.09,0.025),Color("#172526"))
	_box(self,Vector3(0.0,1.41,-0.52),Vector3(0.24,0.07,0.035),dark)

func _material(color: Color) -> StandardMaterial3D:
	if not palette.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.66
		palette[color] = mat
	return palette[color]

func _box(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh.material = _material(color)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	parent.add_child(instance)

func _wheel(parent: Node3D, side: float) -> void:
	for i in range(2):
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.34 if i == 0 else 0.19
		mesh.bottom_radius = mesh.top_radius
		mesh.height = 0.24 if i == 0 else 0.025
		mesh.radial_segments = 24
		mesh.material = _material(Color("#222326") if i == 0 else Color("#a4a8aa"))
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		instance.rotation.z = PI*0.5
		instance.position.x = side*0.128 if i == 1 else 0.0
		parent.add_child(instance)

func set_occupied(active: bool) -> void:
	occupied = active
	drive_axis = Vector2.ZERO
	brake = false
	if active:
		cockpit_view = false
		camera.make_current()

func toggle_view() -> void:
	if not occupied:
		return
	cockpit_view = not cockpit_view
	if cockpit_view:
		driver_camera.make_current()
	else:
		camera.make_current()

func _physics_process(delta: float) -> void:
	var axis := drive_axis if occupied else Vector2.ZERO
	var stopping := brake if occupied else true
	if occupied:
		if Input.is_physical_key_pressed(KEY_W): axis.y -= 1.0
		if Input.is_physical_key_pressed(KEY_S): axis.y += 1.0
		if Input.is_physical_key_pressed(KEY_A): axis.x -= 1.0
		if Input.is_physical_key_pressed(KEY_D): axis.x += 1.0
		stopping = stopping or Input.is_physical_key_pressed(KEY_SPACE)
	axis = axis.limit_length()
	var throttle := -axis.y
	var target := throttle * (MAX_SPEED if throttle >= 0.0 else REVERSE_SPEED)
	var accel := 5.0 if absf(throttle) > 0.01 else 3.2
	if stopping:
		target = 0.0
		accel = 15.0
	elif speed * target < 0.0:
		accel = 9.0
	speed = move_toward(speed,target,accel*delta)
	var steering := axis.x * clampf(absf(speed)/2.0,0.0,1.0) * lerpf(1.4,0.63,absf(speed)/MAX_SPEED)
	rotate_y(-steering*signf(speed)*delta)
	var forward := -global_transform.basis.z
	velocity = forward*speed
	# Ground is flat in this prototype; horizontal swept collision avoids tunneling.
	var hit := move_and_collide(velocity*delta)
	if hit != null:
		speed = 0.0
		velocity = Vector3.ZERO
	wheel_spin = fposmod(wheel_spin-speed*delta/0.34,TAU)
	for rotor in wheel_rotors:
		rotor.rotation.x = wheel_spin
	for wheel in front_wheels:
		wheel.rotation.y = -axis.x*0.40
	steering_wheel.rotation.z = lerpf(steering_wheel.rotation.z,-axis.x*1.65,minf(delta*10.0,1.0))
	speed_display.text = "%d km/h" % roundi(absf(speed)*3.6)
