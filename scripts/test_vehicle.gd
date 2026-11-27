extends CharacterBody3D
## Flat-road kinematic prototype, not a wheel/suspension simulation.
const MAX_SPEED := 15.0
const REVERSE_SPEED := 5.0
var occupied := false
var drive_axis := Vector2.ZERO
var brake := false
var speed := 0.0
var camera: Camera3D
var arm: SpringArm3D
var wheels: Array[Node3D] = []
var front_wheels: Array[Node3D] = []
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
	var glass := Color("#27353f")
	var trim := Color("#262b30")
	_box(self, Vector3(0,0.65,0), Vector3(1.78,0.66,4.22), paint)
	_box(self, Vector3(0,0.93,-1.34), Vector3(1.72,0.19,1.30), paint)
	_box(self, Vector3(0,0.95,1.49), Vector3(1.74,0.23,1.02), paint)
	_box(self, Vector3(0,1.16,0.12), Vector3(1.48,0.48,1.91), glass)
	_box(self, Vector3(0,1.43,0.12), Vector3(1.45,0.10,1.57), paint)
	for side in [-1.0,1.0]:
		_box(self, Vector3(side*0.75,1.17,0.08), Vector3(0.055,0.46,0.10), paint)
		_box(self, Vector3(side*0.90,0.88,0.54), Vector3(0.045,0.045,0.18), trim)
		_box(self, Vector3(side*0.98,1.10,-0.65), Vector3(0.22,0.12,0.24), paint)
		_box(self, Vector3(side*0.62,0.85,-2.12), Vector3(0.38,0.18,0.08), Color("#e8e5ce"))
		_box(self, Vector3(side*0.64,0.86,2.12), Vector3(0.36,0.18,0.08), Color("#a92b32"))
		for z in [-1.30,1.30]:
			var hub := Node3D.new()
			hub.position = Vector3(side*0.87,0.34,z)
			add_child(hub)
			wheels.append(hub)
			if z < 0:
				front_wheels.append(hub)
			_wheel(hub,side)
	_box(self,Vector3(0,0.54,-2.14),Vector3(1.78,0.19,0.17),trim)
	_box(self,Vector3(0,0.54,2.14),Vector3(1.78,0.19,0.17),trim)
	_box(self,Vector3(0,0.80,-2.16),Vector3(0.65,0.22,0.05),trim)
	_box(self,Vector3(0,0.79,2.17),Vector3(0.49,0.15,0.035),Color("#d4d7cf"))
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
	for wheel in wheels:
		wheel.rotation.x = wheel_spin
	for wheel in front_wheels:
		wheel.rotation.y = -axis.x*0.40
