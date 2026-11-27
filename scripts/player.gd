extends CharacterBody3D

const WALK := 4.2
const RUN := 7.0
const JUMP := 4.6
var pitch := -0.12
var first_person := false
var touch_move := Vector2.ZERO
var touch_sprint := false
var jump_requested := false
var pivot: Node3D
var arm: SpringArm3D
var first_camera: Camera3D
var third_camera: Camera3D
var avatar: Node3D

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.8
	collider.shape = shape
	collider.position.y = 0.9
	add_child(collider)
	avatar = Node3D.new()
	add_child(avatar)
	_part(Vector3(0, 1.17, 0), Vector3(0.52, 0.65, 0.30), Color("#324953"))
	_part(Vector3(0, 1.65, 0), Vector3(0.27, 0.29, 0.27), Color("#b9987d"))
	_part(Vector3(-0.15, 0.42, 0), Vector3(0.21, 0.83, 0.24), Color("#353a40"))
	_part(Vector3(0.15, 0.42, 0), Vector3(0.21, 0.83, 0.24), Color("#353a40"))
	_part(Vector3(-0.35, 1.13, 0), Vector3(0.15, 0.62, 0.19), Color("#324953"))
	_part(Vector3(0.35, 1.13, 0), Vector3(0.15, 0.62, 0.19), Color("#324953"))
	pivot = Node3D.new()
	pivot.position.y = 1.63
	add_child(pivot)
	arm = SpringArm3D.new()
	arm.spring_length = 4.1
	arm.margin = 0.15
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	third_camera = Camera3D.new()
	third_camera.fov = 72.0
	arm.add_child(third_camera)
	first_camera = Camera3D.new()
	first_camera.fov = 80.0
	pivot.add_child(first_camera)
	_apply_camera()
	if DisplayServer.get_name() != "headless" and not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _part(p: Vector3, size: Vector3, color: Color) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	instance.mesh = mesh
	instance.position = p
	avatar.add_child(instance)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_V:
			toggle_camera()
		elif event.physical_keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func look(delta: Vector2) -> void:
	rotate_y(-delta.x * 0.003)
	pitch = clampf(pitch - delta.y * 0.003, -1.25, 1.1)
	pivot.rotation.x = pitch

func toggle_camera() -> void:
	first_person = not first_person
	_apply_camera()

func _apply_camera() -> void:
	avatar.visible = not first_person
	pivot.rotation.x = pitch
	if first_person:
		first_camera.make_current()
	else:
		third_camera.make_current()

func _physics_process(delta: float) -> void:
	var axis := touch_move
	if Input.is_physical_key_pressed(KEY_W): axis.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): axis.y += 1.0
	if Input.is_physical_key_pressed(KEY_A): axis.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): axis.x += 1.0
	axis = axis.limit_length()
	var direction := global_transform.basis * Vector3(axis.x, 0, axis.y)
	var speed := RUN if Input.is_physical_key_pressed(KEY_SHIFT) or touch_sprint else WALK
	velocity.x = move_toward(velocity.x, direction.x * speed, delta * 24.0)
	velocity.z = move_toward(velocity.z, direction.z * speed, delta * 24.0)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	elif jump_requested or Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = JUMP
	jump_requested = false
	move_and_slide()
	if position.y < -10.0:
		position = Vector3(0, 1, 16)
		velocity = Vector3.ZERO
