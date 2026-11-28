extends Node3D
## Original procedural clothed character prototype; not a skinned production model.
var pelvis: Node3D
var torso: Node3D
var head: Node3D
var thighs: Array[Node3D] = []
var shins: Array[Node3D] = []
var feet: Array[Node3D] = []
var upper_arms: Array[Node3D] = []
var forearms: Array[Node3D] = []
var phase: float = 0.0
var blend: float = 0.0
var run_blend := 0.0
var strafe_blend := 0.0
var grounded_blend := 1.0
var was_grounded := true
var fall_speed := 0.0
var landing_weight := 0.0
const LANDING_RECOVERY := 4.0
var social_look := 0.0
var social_wave := 0.0
var social_nod := 0.0
var social_wave_phase := 0.0
var palette: Dictionary = {}
var profile_palette: Dictionary = {}
var clothing_detail_count := 0
var torso_profile: MeshInstance3D
var idle_time := 0.0
var jacket_color := Color("#41534e")
var trouser_color := Color("#343c49")
var skin_color := Color("#b18b70")
var hair_color := Color("#3d342d")
var face_style := 0
var hair_style := 0
var eye_color := Color("#39413e")
var face_profile: MeshInstance3D
var hair_profile: MeshInstance3D
var facial_detail_count := 0
var walk_reference := 4.2
var lightweight := false

func _ready() -> void:
	var jeans := trouser_color
	var jacket := jacket_color
	var dark := Color("#303e3a")
	var skin := skin_color
	var shoes := Color("#303235")
	pelvis = _joint(self, Vector3(0, 0.91, 0))
	_profile(pelvis, Vector3.ZERO, [Vector3(-0.15,0.12,0.10), Vector3(-0.08,0.185,0.13), Vector3(0.08,0.19,0.13), Vector3(0.15,0.16,0.12)], jeans)
	torso = _joint(pelvis, Vector3(0,0.10,0))
	torso_profile = _profile(torso, Vector3.ZERO, [Vector3(-0.035,0.17,0.12), Vector3(0.04,0.178,0.125), Vector3(0.20,0.185,0.13), Vector3(0.37,0.222,0.143), Vector3(0.45,0.202,0.116), Vector3(0.49,0.085,0.075)], jacket)
	_box(torso, Vector3(0,0.22,-0.139), Vector3(0.018,0.45,0.018), dark)
	for side in [-1.0,1.0]:
		_box(torso, Vector3(side * 0.11,0.10,-0.122), Vector3(0.105,0.025,0.018), dark)
	_profile(torso, Vector3.ZERO, [Vector3(0.45,0.09,0.08), Vector3(0.50,0.085,0.075), Vector3(0.55,0.065,0.065)], dark)
	_profile(torso, Vector3.ZERO, [Vector3(0.50,0.064,0.065),Vector3(0.62,0.063,0.062)], skin)
	head = _joint(torso, Vector3(0,0.66,0))
	var jaw_scale: float = [1.0,0.88,1.10][clampi(face_style,0,2)]
	face_profile = _profile(head, Vector3.ZERO, [Vector3(-0.095,0.049*jaw_scale,0.065),Vector3(-0.065,0.079*jaw_scale,0.085),Vector3(0.015,0.100,0.103),Vector3(0.080,0.095,0.097),Vector3(0.125,0.069,0.075),Vector3(0.145,0.025,0.035)], skin)
	var hair_rings: Array
	match clampi(hair_style,0,2):
		1: hair_rings = [Vector3(0.054,0.098,0.095),Vector3(0.095,0.098,0.099),Vector3(0.137,0.072,0.077),Vector3(0.149,0.018,0.025)]
		2: hair_rings = [Vector3(0.032,0.103,0.099),Vector3(0.095,0.105,0.104),Vector3(0.158,0.076,0.081),Vector3(0.172,0.024,0.029)]
		_: hair_rings = [Vector3(0.045,0.101,0.097),Vector3(0.095,0.098,0.099),Vector3(0.142,0.072,0.077),Vector3(0.155,0.018,0.025)]
	hair_profile = _profile(head, Vector3(0,0.005,0.012), hair_rings, hair_color)
	_ellipsoid(head, Vector3(0,-0.008,-0.102), Vector3(0.035,0.055,0.045), skin)
	_box(head, Vector3(0,-0.053,-0.081), Vector3(0.053,0.008,0.015), Color("#80594d"))
	for side in [-1.0,1.0]:
		_ellipsoid(head, Vector3(side * 0.098,-0.01,0.005), Vector3(0.036,0.068,0.038), skin)
		_ellipsoid(head, Vector3(side * 0.039,0.018,-0.091), Vector3(0.034,0.012,0.018), Color("#d6c9b9"))
		_ellipsoid(head, Vector3(side * 0.039,0.018,-0.101), Vector3(0.013,0.012,0.008), eye_color)
		if not lightweight:
			_ellipsoid(head,Vector3(side*0.039,0.037,-0.099),Vector3(0.037,0.008,0.012),hair_color.darkened(0.15))
			_ellipsoid(head,Vector3(side*0.102,-0.012,-0.007),Vector3(0.020,0.038,0.014),skin.darkened(0.16))
			facial_detail_count += 2
		var thigh := _joint(pelvis, Vector3(side * 0.104,-0.035,0))
		thighs.append(thigh)
		_profile(thigh, Vector3.ZERO, [Vector3(-0.445,0.071,0.072),Vector3(-0.33,0.078,0.083),Vector3(-0.16,0.093,0.105),Vector3(0.035,0.101,0.113)], jeans)
		var shin := _joint(thigh, Vector3(0,-0.41,0))
		shins.append(shin)
		_profile(shin, Vector3.ZERO, [Vector3(-0.385,0.059,0.063),Vector3(-0.26,0.065,0.070),Vector3(-0.12,0.079,0.082),Vector3(0.035,0.073,0.074)], jeans)
		var foot := _joint(shin, Vector3(0,-0.38,0))
		feet.append(foot)
		_ellipsoid(foot, Vector3(0,-0.023,-0.055), Vector3(0.145,0.125,0.29), shoes)
		_box(foot, Vector3(0,-0.070,-0.060), Vector3(0.143,0.024,0.26), Color("#50514f"))
		var upper := _joint(torso, Vector3(side * 0.218,0.39,0))
		upper_arms.append(upper)
		_profile(upper, Vector3.ZERO, [Vector3(-0.32,0.064,0.067),Vector3(-0.18,0.074,0.080),Vector3(-0.02,0.090,0.095),Vector3(0.045,0.065,0.075)], jacket)
		var lower := _joint(upper, Vector3(0,-0.29,0))
		forearms.append(lower)
		_profile(lower, Vector3.ZERO, [Vector3(-0.245,0.052,0.055),Vector3(-0.11,0.061,0.068),Vector3(0.025,0.066,0.068)], jacket)
		_box(lower, Vector3(0,-0.235,0), Vector3(0.109,0.038,0.112), dark)
		_ellipsoid(lower, Vector3(0,-0.296,0), Vector3(0.087,0.145,0.073), skin)
		_ellipsoid(lower, Vector3(-side * 0.042,-0.275,-0.014), Vector3(0.032,0.082,0.036), skin)
	if not lightweight:
		_build_clothing_details()

func _clothing_piece(parent: Node3D, at: Vector3, size: Vector3, color: Color, tilt: float = 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color)
	var instance := _attach(parent,at,mesh)
	instance.rotation.z = tilt
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clothing_detail_count += 1

func _build_clothing_details() -> void:
	var seam := jacket_color.darkened(0.26)
	var stitching := jacket_color.lightened(0.15)
	_clothing_piece(torso,Vector3(0,0.31,-0.151),Vector3(0.025,0.035,0.012),Color("#8b8b82"))
	for side in [-1.0,1.0]:
		_clothing_piece(torso,Vector3(side*0.095,0.425,-0.105),Vector3(0.033,0.10,0.018),seam,side*0.42)
		_clothing_piece(torso,Vector3(side*0.105,0.16,-0.134),Vector3(0.087,0.012,0.012),stitching)
		_clothing_piece(torso,Vector3(side*0.105,0.112,-0.133),Vector3(0.012,0.075,0.012),seam)
	for i in range(2):
		var side := -1.0 if i==0 else 1.0
		_clothing_piece(thighs[i],Vector3(side*0.084,-0.18,0),Vector3(0.012,0.24,0.016),trouser_color.darkened(0.18),side*0.045)
		for j in range(2):
			_clothing_piece(feet[i],Vector3(0,0.022,-0.09+float(j)*0.024),Vector3(0.065,0.009,0.012),Color("#92918a"))

func _profile_material(color: Color) -> StandardMaterial3D:
	if not profile_palette.has(color):
		var mat := _material(color).duplicate() as StandardMaterial3D
		mat.vertex_color_use_as_albedo = true
		profile_palette[color] = mat
	return profile_palette[color] as StandardMaterial3D

func _profile_tint(point: Vector3, color: Color) -> Color:
	var horizontal := Vector2(point.x,point.z)
	var front := 0.5
	if horizontal.length_squared()>0.000001:
		front = -horizontal.normalized().y*0.5+0.5
	var fabric := color==jacket_color or color==trouser_color
	var folds := sin(point.y*43.0+point.x*19.0)*0.045 if fabric else 0.0
	var hair_tone := sin(atan2(point.z,point.x)*6.0+point.y*21.0)*0.035 if color==hair_color and horizontal.length_squared()>0.000001 else 0.0
	var shade := clampf(0.82+front*0.14+folds+hair_tone,0.72,1.0)
	return Color(shade,shade,shade,1.0)

func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint

func _material(color: Color) -> StandardMaterial3D:
	if not palette.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.93
		# Distinct finishes on existing cached materials; no new textures.
		if color==skin_color:
			mat.roughness = 0.76
		elif color==hair_color:
			mat.roughness = 0.84
		elif color==Color("#8b8b82"):
			mat.roughness = 0.48
			mat.metallic = 0.30
		palette[color] = mat
	return palette[color]

func _attach(parent: Node3D, at: Vector3, mesh: Mesh) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	parent.add_child(instance)
	return instance

func _profile(parent: Node3D, at: Vector3, rings: Array, color: Color) -> MeshInstance3D:
	# Each ring describes height, horizontal radius and depth radius.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_profile_material(color))
	var segments := 8 if lightweight else 16
	for j in range(rings.size() - 1):
		var low: Vector3 = rings[j]
		var high: Vector3 = rings[j + 1]
		for i in range(segments):
			var a := TAU * float(i) / float(segments)
			var b := TAU * float(i + 1) / float(segments)
			var v0 := Vector3(cos(a)*low.y,low.x,sin(a)*low.z)
			var v1 := Vector3(cos(b)*low.y,low.x,sin(b)*low.z)
			var v2 := Vector3(cos(a)*high.y,high.x,sin(a)*high.z)
			var v3 := Vector3(cos(b)*high.y,high.x,sin(b)*high.z)
			for vertex in [v0,v1,v2,v1,v3,v2]:
				surface.set_color(_profile_tint(vertex,color))
				surface.add_vertex(vertex)
	for end in [0,rings.size()-1]:
		var ring: Vector3 = rings[end]
		for i in range(segments):
			var a := TAU * float(i) / float(segments)
			var b := TAU * float(i + 1) / float(segments)
			var v0 := Vector3(cos(a)*ring.y,ring.x,sin(a)*ring.z)
			var v1 := Vector3(cos(b)*ring.y,ring.x,sin(b)*ring.z)
			var center := Vector3(0,ring.x,0)
			for vertex in ([center,v1,v0] if end == 0 else [center,v0,v1]):
				surface.set_color(_profile_tint(vertex,color))
				surface.add_vertex(vertex)
	surface.generate_normals()
	surface.index()
	return _attach(parent, at, surface.commit())

func _ellipsoid(parent: Node3D, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 8 if lightweight else 16
	mesh.rings = 4 if lightweight else 8
	mesh.material = _material(color)
	var instance := _attach(parent, at, mesh)
	instance.scale = dimensions

func _box(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color)
	_attach(parent, at, mesh)

func set_social_pose(look_yaw: float, wave_weight: float, nod_angle: float, wave_phase: float) -> void:
	social_look = clampf(look_yaw,-0.38,0.38)
	social_wave = clampf(wave_weight,0.0,1.0)
	social_nod = clampf(nod_angle,-0.12,0.12)
	social_wave_phase = wave_phase

# Landing compression is visual only, derived from the observed downward
# velocity. It never changes the capsule, movement speed or jump mechanics.
func _update_landing(delta: float, vertical_speed: float, grounded: bool) -> void:
	if not grounded:
		fall_speed = maxf(fall_speed,maxf(0.0,-vertical_speed))
		landing_weight = 0.0
	elif not was_grounded:
		landing_weight = smoothstep(1.0,5.5,fall_speed)
		fall_speed = 0.0
	else:
		landing_weight = move_toward(landing_weight,0.0,maxf(delta,0.0)*LANDING_RECOVERY)
	was_grounded = grounded

func update_pose(delta: float, local_velocity: Vector3, grounded: bool) -> void:
	_update_landing(delta,local_velocity.y,grounded)
	var speed := Vector2(local_velocity.x, local_velocity.z).length()
	var moving := clampf(speed / walk_reference, 0.0, 1.0)
	var running := clampf((speed - 4.2) / 2.8, 0.0, 1.0)
	var smoothing := 1.0 - exp(-12.0 * delta)
	var transition := 1.0-exp(-8.0*delta)
	idle_time += delta
	blend = lerpf(blend,moving,smoothing)
	run_blend = lerpf(run_blend,running,transition)
	strafe_blend = lerpf(strafe_blend,clampf(local_velocity.x/maxf(walk_reference,0.1),-1.0,1.0),transition)
	grounded_blend = lerpf(grounded_blend,1.0 if grounded else 0.0,smoothing)
	var reverse := -1.0 if local_velocity.z > 0.2 else 1.0
	# Do not advance the walking cycle in mid-air.
	if grounded:
		phase = fposmod(phase + delta * lerpf(8.0 if not lightweight else 5.8,12.0,run_blend)*moving*reverse,TAU)
	var idle_weight := (1.0-blend)*grounded_blend
	var bob := lerpf(-0.035,absf(sin(phase))*lerpf(0.021,0.034,run_blend)*blend,grounded_blend)
	var breathing := sin(idle_time*1.7)
	var weight_shift := sin(idle_time*0.72)*idle_weight
	pelvis.position.y = lerpf(pelvis.position.y,0.91+bob+breathing*0.004*idle_weight-0.065*landing_weight,smoothing)
	pelvis.position.x = lerpf(pelvis.position.x,0.012*weight_shift,smoothing)
	pelvis.rotation.y = lerpf(pelvis.rotation.y,sin(phase)*0.07*blend*grounded_blend,smoothing)
	torso.rotation.y = lerpf(torso.rotation.y,-sin(phase)*0.12*blend*grounded_blend+strafe_blend*0.12,smoothing)
	torso.rotation.x = lerpf(torso.rotation.x,lerpf(-0.12,-0.14*run_blend,grounded_blend)+breathing*0.008*idle_weight-0.10*landing_weight,smoothing)
	torso.rotation.z = lerpf(torso.rotation.z,-strafe_blend*0.075+weight_shift*0.018,smoothing)
	head.rotation.y = lerpf(head.rotation.y,-pelvis.rotation.y-torso.rotation.y+social_look*grounded_blend,smoothing)
	head.rotation.x = lerpf(head.rotation.x,0.05*run_blend*grounded_blend+social_nod,smoothing)
	for i in range(2):
		var side := -1.0 if i==0 else 1.0
		var cycle := phase+float(i)*PI
		var stride := sin(cycle)*blend
		var lift := maxf(0.0,cos(cycle))*blend
		var leg_target := lerpf(0.35,stride*lerpf(0.42,0.68,run_blend)*(1.0-0.42*absf(strafe_blend)),grounded_blend)
		var knee_target := lerpf(-0.75,-lift*lerpf(0.72,1.1,run_blend),grounded_blend)-0.25*landing_weight
		var arm_target := lerpf(0.32,-sin(cycle+0.12)*blend*lerpf(0.34,0.62,run_blend),grounded_blend)
		thighs[i].rotation.x = lerpf(thighs[i].rotation.x,leg_target,smoothing)
		thighs[i].rotation.z = lerpf(thighs[i].rotation.z,strafe_blend*0.12*grounded_blend+side*0.018*idle_weight,smoothing)
		shins[i].rotation.x = lerpf(shins[i].rotation.x,knee_target,smoothing)
		feet[i].rotation.x = lerpf(feet[i].rotation.x,-0.55*(leg_target+knee_target),smoothing)
		var wave := social_wave*grounded_blend*(1.0-blend) if i==1 else 0.0
		upper_arms[i].rotation.x = lerpf(upper_arms[i].rotation.x,lerpf(arm_target,0.35,wave),smoothing)
		upper_arms[i].rotation.z = lerpf(upper_arms[i].rotation.z,lerpf(-side*(0.10+absf(strafe_blend)*0.035),1.18,wave),smoothing)
		forearms[i].rotation.x = lerpf(forearms[i].rotation.x,lerpf(0.14+0.78*run_blend+0.04*lift*grounded_blend,0.85,wave),smoothing)
		forearms[i].rotation.z = lerpf(forearms[i].rotation.z,wave*(0.48+0.23*sin(social_wave_phase)),smoothing)
