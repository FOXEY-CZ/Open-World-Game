extends Node3D
## Temporary articulated mesh. Visual only; gameplay collision remains on Player.

var pelvis: Node3D
var torso: Node3D
var head: Node3D
var thighs: Array[Node3D] = []
var shins: Array[Node3D] = []
var upper_arms: Array[Node3D] = []
var forearms: Array[Node3D] = []
var phase: float = 0.0
var blend: float = 0.0
var palette: Dictionary = {}

func _ready() -> void:
	pelvis = _joint(self, Vector3(0, 0.88, 0))
	_ellipsoid(pelvis, Vector3.ZERO, Vector3(0.39, 0.23, 0.26), Color("#323a43"))
	torso = _joint(pelvis, Vector3(0, 0.12, 0))
	_ellipsoid(torso, Vector3(0, 0.25, 0), Vector3(0.48, 0.58, 0.29), Color("#3d535e"))
	_ellipsoid(torso, Vector3(0, 0.51, 0), Vector3(0.14, 0.16, 0.14), Color("#a68068"))
	head = _joint(torso, Vector3(0, 0.65, 0))
	_ellipsoid(head, Vector3(0, 0.02, 0), Vector3(0.24, 0.29, 0.23), Color("#b9987d"))
	_ellipsoid(head, Vector3(0, 0.095, 0.025), Vector3(0.245, 0.15, 0.23), Color("#382e29"))
	for side in [-1.0, 1.0]:
		var thigh := _joint(pelvis, Vector3(side * 0.12, -0.035, 0))
		thighs.append(thigh)
		_ellipsoid(thigh, Vector3(0, -0.20, 0), Vector3(0.195, 0.46, 0.21), Color("#353d48"))
		var shin := _joint(thigh, Vector3(0, -0.41, 0))
		shins.append(shin)
		_ellipsoid(shin, Vector3(0, -0.18, 0), Vector3(0.15, 0.42, 0.16), Color("#353d48"))
		_ellipsoid(shin, Vector3(0, -0.38, -0.065), Vector3(0.16, 0.12, 0.31), Color("#25282c"))
		var upper := _joint(torso, Vector3(side * 0.245, 0.43, 0))
		upper_arms.append(upper)
		_ellipsoid(upper, Vector3(0, -0.13, 0), Vector3(0.17, 0.34, 0.18), Color("#3d535e"))
		var lower := _joint(upper, Vector3(0, -0.29, 0))
		forearms.append(lower)
		_ellipsoid(lower, Vector3(0, -0.11, 0), Vector3(0.135, 0.29, 0.145), Color("#3d535e"))
		_ellipsoid(lower, Vector3(0, -0.28, 0), Vector3(0.10, 0.15, 0.11), Color("#b9987d"))

func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint

func _ellipsoid(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 6
	if not palette.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.85
		palette[color] = material
	mesh.material = palette[color]
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	instance.scale = dimensions
	parent.add_child(instance)

func update_pose(delta: float, local_velocity: Vector3, grounded: bool) -> void:
	var speed := Vector2(local_velocity.x, local_velocity.z).length()
	var moving := clampf(speed / 4.2, 0.0, 1.0)
	var running := clampf((speed - 4.2) / 2.8, 0.0, 1.0)
	var smoothing := 1.0 - exp(-12.0 * delta)
	blend = lerpf(blend, moving, smoothing)
	var reverse := -1.0 if local_velocity.z > 0.2 else 1.0
	phase = fposmod(phase + delta * lerpf(8.0, 12.0, running) * moving * reverse, TAU)
	var target_bob := absf(sin(phase)) * 0.035 * blend if grounded else 0.0
	pelvis.position.y = lerpf(pelvis.position.y, 0.88 + target_bob, smoothing)
	var lean := -0.12 * running if grounded else -0.10
	torso.rotation.x = lerpf(torso.rotation.x, lean, smoothing)
	for i in range(2):
		var stride := sin(phase + float(i) * PI) * blend
		var leg_target := stride * lerpf(0.48, 0.78, running) if grounded else -0.30
		var knee_target := maxf(0.0, -stride) * 0.65 if grounded else 0.55
		var arm_target := -stride * lerpf(0.42, 0.72, running) if grounded else -0.35
		thighs[i].rotation.x = lerpf(thighs[i].rotation.x, leg_target, smoothing)
		shins[i].rotation.x = lerpf(shins[i].rotation.x, knee_target, smoothing)
		upper_arms[i].rotation.x = lerpf(upper_arms[i].rotation.x, arm_target, smoothing)
		upper_arms[i].rotation.z = 0.10 if i == 0 else -0.10
		forearms[i].rotation.x = lerpf(forearms[i].rotation.x, -0.12 - 0.65 * running, smoothing)
