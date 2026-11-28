extends CharacterBody3D

const AvatarScript = preload("res://scripts/player_avatar.gd")
const ThermalScript = preload("res://scripts/thermal_condition.gd")
var thermal := ThermalScript.new()

const WALK := 4.2
const RUN := 7.0
const JUMP := 4.6
var pitch := -0.12
var look_sensitivity := 1.0
var first_person := false
var touch_move := Vector2.ZERO
var touch_sprint := false
var jump_requested := false
var pivot: Node3D
var arm: SpringArm3D
var first_camera: Camera3D
var third_camera: Camera3D
var avatar: AvatarScript
var jump_held := false
var driving := false
var water_depth := 0.0
var flashlight: SpotLight3D
var flashlight_on := false
var supply_sprint_bonus := false
var parcel_carried := false
var parcel_third: Node3D
var parcel_first: Node3D
var saved_collision_layer := 1
var saved_collision_mask := 1

func _ready() -> void:
	collision_mask |= 4
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.8
	collider.shape = shape
	collider.position.y = 0.9
	add_child(collider)
	avatar = AvatarScript.new()
	avatar.name = "Avatar"
	add_child(avatar)
	pivot = Node3D.new()
	pivot.position.y = 1.63
	add_child(pivot)
	flashlight = SpotLight3D.new()
	flashlight.name = "Flashlight"
	flashlight.position = Vector3(0.18,-0.08,-0.12)
	flashlight.spot_range = 18.0
	flashlight.spot_angle = 29.0
	flashlight.spot_attenuation = 1.4
	flashlight.light_color = Color("#fff2d7")
	flashlight.light_energy = 2.4
	flashlight.shadow_enabled = true
	flashlight.visible = false
	pivot.add_child(flashlight)
	arm = SpringArm3D.new()
	arm.spring_length = 4.1
	arm.margin = 0.15
	var camera_shape := SphereShape3D.new()
	camera_shape.radius = 0.20
	arm.shape = camera_shape
	arm.collision_mask |= 4
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	third_camera = Camera3D.new()
	third_camera.fov = 72.0
	arm.add_child(third_camera)
	first_camera = Camera3D.new()
	first_camera.fov = 80.0
	pivot.add_child(first_camera)
	parcel_third = _make_parcel(avatar.torso,Vector3(0,0.12,-0.39))
	parcel_first = _make_parcel(pivot,Vector3(0,-0.49,-0.72))
	_apply_camera()
	if DisplayServer.get_name() != "headless" and not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_V:
			toggle_camera()
		elif event.physical_keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func look(delta: Vector2) -> void:
	if driving:
		return
	rotate_y(-delta.x * 0.003 * look_sensitivity)
	pitch = clampf(pitch - delta.y * 0.003 * look_sensitivity, -1.25, 1.1)
	pivot.rotation.x = pitch

func toggle_camera() -> void:
	if driving:
		return
	first_person = not first_person
	_apply_camera()

func _make_parcel(parent: Node3D,at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "DeliveryParcel"
	parent.add_child(root)
	root.position = at
	for spec in [[Vector3.ZERO,Vector3(0.39,0.25,0.31),Color("#a78155")],[Vector3(0,0.127,0),Vector3(0.075,0.005,0.31),Color("#d3b88a")],[Vector3(0,-0.02,-0.157),Vector3(0.16,0.08,0.005),Color("#e8e2d2")]]:
		var mesh := BoxMesh.new()
		mesh.size = spec[1]
		var material := StandardMaterial3D.new()
		material.albedo_color = spec[2]
		material.roughness = 0.9
		mesh.material = material
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.position = spec[0]
		root.add_child(node)
	root.hide()
	return root

func set_parcel_carried(value: bool) -> void:
	parcel_carried = value
	if is_instance_valid(avatar):
		avatar.carrying_parcel = value and not driving
	if is_instance_valid(parcel_third):
		parcel_third.visible = value and not driving and not first_person
	if is_instance_valid(parcel_first):
		parcel_first.visible = value and not driving and first_person

func _apply_camera() -> void:
	avatar.visible = not first_person
	set_parcel_carried(parcel_carried)
	pivot.rotation.x = pitch
	if first_person:
		first_camera.make_current()
	else:
		third_camera.make_current()

func toggle_flashlight() -> void:
	if not driving:
		flashlight_on = not flashlight_on
		flashlight.visible = flashlight_on

func set_driving(active: bool) -> void:
	if driving == active:
		return
	driving = active
	set_parcel_carried(parcel_carried)
	flashlight.visible = flashlight_on and not driving
	velocity = Vector3.ZERO
	touch_move = Vector2.ZERO
	touch_sprint = false
	jump_requested = false
	if active:
		saved_collision_layer = collision_layer
		saved_collision_mask = collision_mask
		collision_layer = 0
		collision_mask = 0
		avatar.hide()
	else:
		collision_layer = saved_collision_layer
		collision_mask = saved_collision_mask
		_apply_camera()

func _physics_process(delta: float) -> void:
	if driving:
		return
	var axis := touch_move
	if Input.is_physical_key_pressed(KEY_W): axis.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S): axis.y += 1.0
	if Input.is_physical_key_pressed(KEY_A): axis.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D): axis.x += 1.0
	axis = axis.limit_length()
	var direction := global_transform.basis * Vector3(axis.x, 0, axis.y)
	var sprinting := Input.is_physical_key_pressed(KEY_SHIFT) or touch_sprint
	var speed := RUN if sprinting else WALK
	if sprinting and supply_sprint_bonus:
		speed *= 1.15
	speed *= thermal.movement_factor*lerpf(1.0,0.50,smoothstep(0.04,0.65,water_depth))
	velocity.x = move_toward(velocity.x, direction.x * speed, delta * 24.0)
	velocity.z = move_toward(velocity.z, direction.z * speed, delta * 24.0)
	var space_down := Input.is_physical_key_pressed(KEY_SPACE)
	var wants_jump := jump_requested or (space_down and not jump_held)
	jump_held = space_down
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	elif wants_jump:
		velocity.y = JUMP
	jump_requested = false
	move_and_slide()
	avatar.update_pose(delta, global_transform.basis.inverse() * get_real_velocity(), is_on_floor())
	if position.y < -10.0:
		position = Vector3(0, 1, 16)
		velocity = Vector3.ZERO
