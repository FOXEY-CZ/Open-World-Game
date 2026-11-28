extends CharacterBody3D
## Kinematic prototype with sampled gentle terrain; not a wheel/suspension simulation.
const MAX_SPEED := 15.0
const REVERSE_SPEED := 5.0
var body_color := Color("#315b68")
var traffic_visual := false
var occupied := false
var drive_axis := Vector2.ZERO
var brake := false
var handbrake := false
var headlights_on := false
var brake_lights_on := false
var reverse_lights_on := false
var impact_count := 0
var last_impact_speed := 0.0
var indicator_left: StandardMaterial3D
var indicator_right: StandardMaterial3D
var indicator_mode := 0
var indicator_phase := 0.0
var indicator_lit := false
var brake_material: StandardMaterial3D
var reverse_material: StandardMaterial3D
var headlamp_material: StandardMaterial3D
var headlamps: Array[SpotLight3D] = []
var lamp_housing_count := 0
var exterior_detail_count := 0
var exterior_detail_batches: Array[MultiMeshInstance3D] = []
var rim_detail_count := 0
var rim_spoke_mesh: ArrayMesh
var rim_ring_mesh: TorusMesh
var speed := 0.0
var road_wetness := 0.0
var road_snow := 0.0
var visibility_loss := 0.0
const SURFACE_GRIP := {"asphalt":1.0,"concrete":0.95,"gravel":0.78,"soil":0.72,"grass":0.64}
var driving_surface := "asphalt"
var surface_grip := 1.0
var grip := 1.0
var terrain_visual: Node3D
var terrain_pose := Vector3.ZERO
var paint_wetness := 0.0
var spray_strength := 0.0
var spray_quality := 2
var wheel_spray: Array[CPUParticles3D] = []
var spray_material: StandardMaterial3D
const WindshieldShader = preload("res://shaders/windshield_rain.gdshader")
var windshield_material: ShaderMaterial
var windshield_water := 0.0
var rain_phase := 0.0
var wiper_phase := 0.0
var wiper_angle := 0.0
var wipers_active := false
var wiper_pivots: Array[Node3D] = []

func set_road_conditions(wetness: float, fog: float, snow: float = 0.0, surface: String = "asphalt") -> void:
	driving_surface = surface if SURFACE_GRIP.has(surface) else "asphalt"
	surface_grip = float(SURFACE_GRIP[driving_surface])
	road_wetness = clampf(wetness,0.0,1.0)
	visibility_loss = clampf(fog,0.0,1.0)
	road_snow = clampf(snow,0.0,1.0)
	grip = surface_grip*minf(lerpf(1.0,0.58,road_wetness),lerpf(1.0,0.36,road_snow))

# Sample dedicated gentle terrain under the four wheel positions.
func sample_terrain_pose(at: Vector3,yaw: float) -> Vector3:
	var space := get_world_3d().direct_space_state
	var heading := Basis(Vector3.UP,yaw)
	var samples: Array[float] = []
	for z in [-1.30,1.30]:
		for x in [-0.87,0.87]:
			var p := at+heading*Vector3(x,0,z)
			var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x,24.0 if p.z>=320.0 or (p.x< -78.0 and p.z>=-240.0) else 5.0,p.z),Vector3(p.x,-0.5,p.z),4)
			var hit := space.intersect_ray(ray)
			samples.append(0.0 if hit.is_empty() else float(hit.position.y))
	var front := (samples[0]+samples[1])*0.5
	var rear := (samples[2]+samples[3])*0.5
	var left := (samples[0]+samples[2])*0.5
	var right := (samples[1]+samples[3])*0.5
	return Vector3((front+rear)*0.5,atan2(front-rear,2.60),atan2(right-left,1.74))

func set_rain_visuals(liquid: float, delta: float) -> void:
	var target := clampf(liquid,0.0,1.0)
	paint_wetness = move_toward(paint_wetness,target,maxf(delta,0.0)/(8.0 if target>paint_wetness else 90.0))
	var paint := _material(body_color)
	paint.roughness = lerpf(0.48,0.21,paint_wetness)
	paint.clearcoat_roughness = lerpf(0.32,0.12,paint_wetness)
	paint.albedo_color = body_color.darkened(paint_wetness*0.12)
	# Surface wetness survives the rain; snow and unpaved terrain do not
	# use this paved-road spray approximation.
	spray_strength = smoothstep(0.15,0.75,road_wetness)*smoothstep(2.0,12.0,absf(speed))*(1.0-road_snow) if driving_surface in ["asphalt","concrete"] else 0.0
	if traffic_visual:
		return
	_update_windshield(target,delta)
	spray_material.albedo_color = Color(0.74,0.80,0.85,spray_strength*0.50)
	for emitter in wheel_spray:
		emitter.emitting = spray_quality>0 and spray_strength>0.02
		emitter.direction = (global_transform.basis*Vector3(0,0.35,signf(speed))).normalized()
		emitter.initial_velocity_min = 1.0+spray_strength*1.5
		emitter.initial_velocity_max = 2.0+spray_strength*3.0

func set_spray_quality(quality: int) -> void:
	spray_quality = clampi(quality,0,2)
	for emitter in wheel_spray:
		emitter.amount = [8,24,48][spray_quality]
		if spray_quality==0:
			emitter.emitting = false

func _build_wipers() -> void:
	# Two pivot assemblies lie in the windshield plane, outside the glass.
	for x in [-0.365,0.365]:
		var mount := Node3D.new()
		mount.position = Vector3(x,0.947,-0.809)
		mount.rotation.x = PI*0.25
		add_child(mount)
		var pivot := Node3D.new()
		mount.add_child(pivot)
		_box(pivot,Vector3(0.15,0,0),Vector3(0.30,0.018,0.018),Color("#25292d"))
		_box(pivot,Vector3(0.32,0,0),Vector3(0.16,0.027,0.021),Color("#17191c"))
		wiper_pivots.append(pivot)

func _update_windshield(liquid: float, delta: float) -> void:
	var dt := maxf(delta,0.0)
	wipers_active = liquid>0.12 or windshield_water>0.12
	windshield_water = move_toward(windshield_water,liquid,dt/(5.0 if liquid>windshield_water else 18.0))
	rain_phase = fposmod(rain_phase+dt*(0.6+absf(speed)*0.03),100.0)
	if wipers_active:
		wiper_phase = fposmod(wiper_phase+dt*lerpf(0.38,1.25,liquid),1.0)
	else:
		wiper_phase = 0.0
	wiper_angle = 0.12+sin(wiper_phase*PI)*1.32
	for pivot in wiper_pivots:
		pivot.rotation.z = wiper_angle
	windshield_material.set_shader_parameter("water_amount",windshield_water)
	windshield_material.set_shader_parameter("rain_phase",rain_phase)
	windshield_material.set_shader_parameter("wiping",wipers_active)
	windshield_material.set_shader_parameter("wiper_angle",wiper_angle)

func _build_wheel_spray() -> void:
	spray_material = StandardMaterial3D.new()
	spray_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spray_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spray_material.albedo_color = Color(0.74,0.80,0.85,0.0)
	var droplet := SphereMesh.new()
	droplet.radius = 0.026
	droplet.height = 0.052
	droplet.radial_segments = 5
	droplet.rings = 2
	droplet.material = spray_material
	for side in [-1.0,1.0]:
		var emitter := CPUParticles3D.new()
		emitter.name = "RearWheelSprayLeft" if side<0.0 else "RearWheelSprayRight"
		emitter.position = Vector3(side*0.87,0.12,1.30)
		emitter.amount = 48
		emitter.lifetime = 0.55
		emitter.local_coords = false
		emitter.emitting = false
		emitter.spread = 32.0
		emitter.gravity = Vector3(0,-5,0)
		emitter.mesh = droplet
		emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(emitter)
		wheel_spray.append(emitter)

func braking_acceleration() -> float:
	return 15.0*grip

func steering_grip() -> float:
	return sqrt(surface_grip)*minf(lerpf(1.0,0.72,road_wetness),lerpf(1.0,0.52,road_snow))

var camera: Camera3D
var driver_camera: Camera3D
var cockpit_view := false
var camera_look_target := Vector2.ZERO
var camera_look_offset := Vector2.ZERO
const CHASE_PITCH := -0.18
const DRIVER_PITCH := -0.10
var steering_wheel: Node3D
var speed_display: Label3D
var cockpit_backlight: StandardMaterial3D
var cockpit_detail_count := 0
var cockpit_detail_batches: Array[MultiMeshInstance3D] = []
var glass_material: StandardMaterial3D
var arm: SpringArm3D
var wheels: Array[Node3D] = []
var front_wheels: Array[Node3D] = []
var wheel_rotors: Array[Node3D] = []
var wheel_spin := 0.0
var palette: Dictionary = {}

func _ready() -> void:
	collision_mask |= 8
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.82,1.35,4.35)
	collider.shape = shape
	collider.position.y = 0.70
	add_child(collider)
	var paint := body_color
	var paint_material := _material(paint)
	paint_material.metallic = 0.32
	paint_material.roughness = 0.48
	paint_material.clearcoat_enabled = true
	paint_material.clearcoat = 0.45
	paint_material.clearcoat_roughness = 0.32
	var trim := Color("#262b30")
	indicator_left = _lamp_material(Color("#c77b18"))
	indicator_right = _lamp_material(Color("#c77b18"))
	brake_material = _lamp_material(Color("#8f222a"))
	reverse_material = _lamp_material(Color("#d4d7cf"))
	headlamp_material = _lamp_material(Color("#e8e5ce"))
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
	glass_material.albedo_color = Color(0.22,0.30,0.34,1.0) if traffic_visual else Color(0.38,0.53,0.61,0.13)
	glass_material.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED if traffic_visual else BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass_material.roughness = 0.18
	if traffic_visual:
		_panel(fl,fr,tr,tl,glass_material)
	else:
		windshield_material = ShaderMaterial.new()
		windshield_material.shader = WindshieldShader
		_panel(fl,fr,tr,tl,windshield_material)
		_build_wipers()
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
		# Dark housings behind the lenses, with the original emission materials.
		for end in [-1.0,1.0]:
			_box(self,Vector3(side*0.62,0.75,end*2.12),Vector3(0.39,0.21,0.08),trim)
			lamp_housing_count += 1
		_lamp(Vector3(side*0.62,0.75,-2.17),Vector3(0.33,0.16,0.06),headlamp_material)
		_lamp(Vector3(side*0.62,0.75,2.17),Vector3(0.33,0.16,0.06),brake_material)
		# Subtle panel separation on the otherwise continuous body shell.
		_box(self,Vector3(side*0.895,0.65,0.34),Vector3(0.012,0.43,0.018),trim)
		_lamp(Vector3(side*0.38,0.75,2.145),Vector3(0.13,0.10,0.04),reverse_material)
		var indicator: StandardMaterial3D = indicator_left if side < 0.0 else indicator_right
		_lamp(Vector3(side*0.81,0.75,-1.98),Vector3(0.13,0.12,0.12),indicator)
		_lamp(Vector3(side*0.81,0.75,1.98),Vector3(0.13,0.12,0.12),indicator)
		if not traffic_visual:
			_add_headlamp(side)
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
	for y in [0.665,0.71,0.755]:
		_box(self,Vector3(0,y,-2.193),Vector3(0.55,0.013,0.016),Color("#70777a"))
	_box(self,Vector3(0,0.70,2.18),Vector3(0.49,0.14,0.025),Color("#d4d7cf"))
	_build_exterior_details()
	if traffic_visual:
		return
	_build_cockpit()
	_build_wheel_spray()
	arm = SpringArm3D.new()
	arm.position = Vector3(0,1.85,0)
	arm.rotation.x = CHASE_PITCH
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
	driver_camera.position = Vector3(-0.37,1.27,-0.01)
	driver_camera.rotation.x = DRIVER_PITCH
	driver_camera.fov = 76.0
	driver_camera.near = 0.035
	add_child(driver_camera)
	arm.collision_mask |= 4
	terrain_visual = Node3D.new()
	terrain_visual.name = "TerrainVisual"
	add_child(terrain_visual)
	for child in get_children():
		if child is Node3D and child != collider and child != terrain_visual:
			child.reparent(terrain_visual,true)

# Decorative trim reuses two unit-box batches per vehicle. No new
# collision shapes, active lights, controls or transparent surfaces.
func _build_exterior_details() -> void:
	var rubber: Array[Transform3D] = []
	var bright: Array[Transform3D] = []
	for side in [-1.0,1.0]:
		# Side rubbing strips and bright inserts in the two door handles.
		_cockpit_piece(rubber,Vector3(side*0.888,0.59,-0.36),Vector3(0.025,0.055,0.66))
		_cockpit_piece(rubber,Vector3(side*0.888,0.59,0.72),Vector3(0.025,0.055,0.61))
		_cockpit_piece(bright,Vector3(side*0.917,0.87,0.47),Vector3(0.012,0.021,0.11))
		# Front lower intake and rear plate surround, within bumper width.
		_cockpit_piece(rubber,Vector3(side*0.41,0.52,-2.205),Vector3(0.30,0.075,0.028))
		_cockpit_piece(bright,Vector3(side*0.27,0.70,2.193),Vector3(0.025,0.14,0.018))
	for y in [0.625,0.775]:
		_cockpit_piece(bright,Vector3(0,y,2.193),Vector3(0.565,0.018,0.018))
	_exterior_batch("VehicleRubberTrim",_material(Color("#202428")),rubber)
	_exterior_batch("VehicleBrightTrim",_material(Color("#a5aaad")),bright)

func _exterior_batch(batch_name: String, mat: Material, transforms: Array[Transform3D]) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	mesh.material = mat
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = batch_name
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	exterior_detail_batches.append(node)
	exterior_detail_count += transforms.size()

func _add_headlamp(side: float) -> void:
	var beam := SpotLight3D.new()
	beam.position = Vector3(side*0.62,0.75,-2.18)
	beam.rotation.x = -0.07
	beam.spot_range = 30.0
	beam.spot_angle = 33.0
	beam.light_color = Color("#fff1d4")
	beam.light_energy = 2.0
	beam.shadow_enabled = false
	beam.visible = false
	add_child(beam)
	headlamps.append(beam)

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
	var points := [a,b,c,a,c,d]
	var uv := [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]
	for i in range(points.size()):
		surface.set_uv(uv[i])
		surface.add_vertex(points[i])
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
	_box(self,Vector3(0,1.085,-0.61),Vector3(1.40,0.035,0.37),Color("#383c40"))
	_box(self,Vector3(0,0.966,0.20),Vector3(1.46,0.035,1.53),dark)
	_box(self,Vector3(0,1.413,0.29),Vector3(1.30,0.018,1.18),Color("#55575a"))
	for x in [-0.62,-0.15,0.15,0.62]:
		_box(self,Vector3(x,1.103,-0.51),Vector3(0.13,0.012,0.08),Color("#181b1e"))
		for j in range(3):
			_box(self,Vector3(x,1.111,-0.54+float(j)*0.024),Vector3(0.11,0.006,0.008),fabric)
	for side in [-1.0,1.0]:
		_box(self,Vector3(side*0.685,1.035,0.23),Vector3(0.06,0.22,1.03),dark)
		_box(self,Vector3(side*0.64,1.065,0.30),Vector3(0.11,0.055,0.44),fabric)
		_box(self,Vector3(side*0.645,1.13,-0.12),Vector3(0.035,0.025,0.12),Color("#92979a"))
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
	_build_cockpit_details()

func _cockpit_batch(parent: Node3D, batch_name: String, mat: Material, transforms: Array[Transform3D]) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	mesh.material = mat
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = batch_name
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	cockpit_detail_batches.append(node)
	cockpit_detail_count += transforms.size()

func _cockpit_piece(transforms: Array[Transform3D], at: Vector3, size: Vector3) -> void:
	transforms.append(Transform3D(Basis.IDENTITY.scaled(size),at))

func _build_cockpit_details() -> void:
	# Shallow relief on existing surfaces, not new simulated controls.
	var trim: Array[Transform3D] = []
	var buttons: Array[Transform3D] = []
	var wheel: Array[Transform3D] = []
	var lamps: Array[Transform3D] = []
	for x in [-0.12,0.12]:
		_cockpit_piece(trim,Vector3(x,1.075,-0.417),Vector3(0.15,0.075,0.018))
		for j in range(4):
			_cockpit_piece(buttons,Vector3(x,1.05+float(j)*0.015,-0.403),Vector3(0.12,0.007,0.009))
	for j in range(5):
		_cockpit_piece(buttons,Vector3(-0.09+float(j)*0.045,1.025,-0.374),Vector3(0.034,0.023,0.012))
		_cockpit_piece(lamps,Vector3(-0.09+float(j)*0.045,1.025,-0.366),Vector3(0.012,0.004,0.004))
	# Slim cluster surround outside the digital speed readout.
	for x in [-0.535,-0.205]:
		_cockpit_piece(trim,Vector3(x,1.14,-0.587),Vector3(0.016,0.12,0.022))
	for y in [1.078,1.203]:
		_cockpit_piece(trim,Vector3(-0.37,y,-0.587),Vector3(0.34,0.016,0.022))
	for side in [-1.0,1.0]:
		_cockpit_piece(trim,Vector3(side*0.644,1.073,0.30),Vector3(0.025,0.016,0.36))
		for j in range(2):
			_cockpit_piece(buttons,Vector3(side*0.644,1.089,0.20+float(j)*0.07),Vector3(0.026,0.012,0.05))
		for j in range(2):
			_cockpit_piece(wheel,Vector3(side*(0.092+float(j)*0.031),0,0.023),Vector3(0.024,0.025,0.012))
	_cockpit_piece(wheel,Vector3(0,-0.075,0.025),Vector3(0.024,0.085,0.01))
	cockpit_backlight = _lamp_material(Color("#79b5a7"))
	_cockpit_batch(self,"CockpitTrim",_material(Color("#686e70")),trim)
	_cockpit_batch(self,"CockpitButtons",_material(Color("#171a1c")),buttons)
	_cockpit_batch(steering_wheel,"SteeringWheelDetails",_material(Color("#686e70")),wheel)
	_cockpit_batch(self,"CockpitBacklight",cockpit_backlight,lamps)
	_update_cockpit_lighting()

func _update_cockpit_lighting() -> void:
	if cockpit_backlight == null:
		return
	cockpit_backlight.emission_energy_multiplier = 0.8 if headlights_on else 0.0
	speed_display.modulate = Color("#d0eee3") if not headlights_on else Color("#a5e8d9")

func _lamp_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.24
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.0
	return mat

func _lamp(at: Vector3, dimensions: Vector3, mat: StandardMaterial3D) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh.material = mat
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	add_child(instance)

func toggle_headlights() -> void:
	if not occupied:
		return
	set_headlights(not headlights_on)

func set_headlights(enabled: bool) -> void:
	headlights_on = enabled
	headlamp_material.emission_energy_multiplier = 2.0 if headlights_on else 0.0
	# Tail lamps follow the headlight switch immediately, without changing
	# the current braking/reversing state or waiting for the next tick.
	brake_material.emission_energy_multiplier = 3.0 if brake_lights_on else (0.45 if headlights_on else 0.0)
	_update_cockpit_lighting()
	for lamp in headlamps:
		lamp.visible = headlights_on

# -1 left, 1 right, 2 hazards, 0 off.
func set_indicator(mode: int) -> void:
	if mode == indicator_mode:
		return
	indicator_mode = clampi(mode,-1,2)
	indicator_phase = 0.0
	_update_indicators(0.0)

func toggle_indicator(mode: int) -> void:
	set_indicator(0 if mode == indicator_mode else mode)

func _update_indicators(delta: float) -> void:
	indicator_phase = fposmod(indicator_phase+delta,1.0)
	indicator_lit = indicator_mode != 0 and indicator_phase < 0.5
	indicator_left.emission_energy_multiplier = 3.0 if indicator_lit and indicator_mode in [-1,2] else 0.0
	indicator_right.emission_energy_multiplier = 3.0 if indicator_lit and indicator_mode in [1,2] else 0.0

func _update_signals(braking: bool) -> void:
	brake_lights_on = braking
	reverse_lights_on = speed < -0.15
	brake_material.emission_energy_multiplier = 3.0 if braking else (0.45 if headlights_on else 0.0)
	reverse_material.emission_energy_multiplier = 2.0 if reverse_lights_on else 0.0

func _material(color: Color) -> StandardMaterial3D:
	if not palette.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.66
		# Distinguish fabric, rubber, hard plastic and bright metal without
		# extra textures or materials beyond the existing colour cache.
		if color in [Color("#44484b"),Color("#222326")]:
			mat.roughness = 0.95
		elif color in [Color("#262b30"),Color("#202428"),Color("#292d31")]:
			mat.roughness = 0.82
		elif color in [Color("#92979a"),Color("#a5aaad"),Color("#686e70")]:
			mat.metallic = 0.42
			mat.roughness = 0.38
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
		mesh.material = _material(Color("#222326") if i == 0 else Color("#45494b"))
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		instance.rotation.z = PI*0.5
		instance.position.x = side*0.128 if i == 1 else 0.0
		parent.add_child(instance)
	# Reuse one five-spoke mesh and one rim ring across all four rotating wheels.
	if rim_spoke_mesh == null:
		var alloy := _material(Color("#a4a8aa"))
		alloy.metallic = 0.60
		alloy.roughness = 0.34
		var spoke := BoxMesh.new()
		spoke.size = Vector3(0.022,0.145,0.037)
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for index in range(5):
			var basis := Basis(Vector3.RIGHT,float(index)*TAU/5.0)
			surface.append_from(spoke,0,Transform3D(basis,basis*Vector3(0,0.093,0)))
		surface.set_material(alloy)
		rim_spoke_mesh = surface.commit()
		rim_ring_mesh = TorusMesh.new()
		rim_ring_mesh.inner_radius = 0.166
		rim_ring_mesh.outer_radius = 0.19
		rim_ring_mesh.rings = 24
		rim_ring_mesh.ring_segments = 6
		rim_ring_mesh.material = alloy
	var spokes := MeshInstance3D.new()
	spokes.name = "AlloySpokes"
	spokes.mesh = rim_spoke_mesh
	spokes.position.x = side*0.151
	spokes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(spokes)
	var ring := MeshInstance3D.new()
	ring.name = "AlloyRimRing"
	ring.mesh = rim_ring_mesh
	ring.rotation.z = PI*0.5
	ring.position.x = side*0.151
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ring)
	rim_detail_count += 2

func set_occupied(active: bool) -> void:
	occupied = active
	drive_axis = Vector2.ZERO
	brake = false
	handbrake = false
	reset_camera_look()
	if active:
		cockpit_view = false
		camera.make_current()

# Camera-only offsets: input never rotates the vehicle or changes steering.
func look_around(relative: Vector2,sensitivity: float = 1.0) -> void:
	if not occupied or traffic_visual:
		return
	var gain := 0.003*clampf(sensitivity,0.2,3.0)
	var yaw_limit := 1.15 if cockpit_view else 2.45
	var pitch_limit := 0.30 if cockpit_view else 0.45
	camera_look_target.x = clampf(camera_look_target.x-relative.x*gain,-yaw_limit,yaw_limit)
	camera_look_target.y = clampf(camera_look_target.y-relative.y*gain,-pitch_limit,pitch_limit)

func _apply_camera_look() -> void:
	if not is_instance_valid(arm) or not is_instance_valid(driver_camera):
		return
	arm.rotation = Vector3(CHASE_PITCH+camera_look_offset.y, camera_look_offset.x,0.0) if not cockpit_view else Vector3(CHASE_PITCH,0.0,0.0)
	driver_camera.rotation = Vector3(DRIVER_PITCH+camera_look_offset.y,camera_look_offset.x,0.0) if cockpit_view else Vector3(DRIVER_PITCH,0.0,0.0)

func reset_camera_look() -> void:
	camera_look_target = Vector2.ZERO
	camera_look_offset = Vector2.ZERO
	_apply_camera_look()

func _update_camera_look(delta: float) -> void:
	camera_look_offset = camera_look_offset.lerp(camera_look_target,1.0-exp(-14.0*maxf(delta,0.0)))
	_apply_camera_look()

func toggle_view() -> void:
	if not occupied:
		return
	cockpit_view = not cockpit_view
	reset_camera_look()
	if cockpit_view:
		driver_camera.make_current()
	else:
		camera.make_current()

func _physics_process(delta: float) -> void:
	if occupied:
		_update_camera_look(delta)
	var axis := drive_axis if occupied else Vector2.ZERO
	var stopping := brake if occupied else true
	var parking := handbrake and occupied
	if occupied:
		if Input.is_physical_key_pressed(KEY_W): axis.y -= 1.0
		if Input.is_physical_key_pressed(KEY_S): axis.y += 1.0
		if Input.is_physical_key_pressed(KEY_A): axis.x -= 1.0
		if Input.is_physical_key_pressed(KEY_D): axis.x += 1.0
		stopping = stopping or Input.is_physical_key_pressed(KEY_SPACE)
		parking = parking or Input.is_physical_key_pressed(KEY_SHIFT)
	axis = axis.limit_length()
	var throttle := -axis.y
	var target := throttle * (MAX_SPEED if throttle >= 0.0 else REVERSE_SPEED)
	var accel := 5.0 if absf(throttle) > 0.01 else 3.2
	if parking:
		target = 0.0
		accel = 22.0*grip
	elif stopping:
		target = 0.0
		accel = braking_acceleration()
	elif speed * target < 0.0:
		accel = 9.0*grip
	if not stopping and not parking and speed*target>=0.0 and absf(target)>absf(speed):
		accel *= grip
	speed = move_toward(speed,target,accel*delta)
	var steering := axis.x * clampf(absf(speed)/2.0,0.0,1.0) * lerpf(1.4,0.63,absf(speed)/MAX_SPEED)
	var old_rotation := rotation.y
	rotate_y(-steering*signf(speed)*steering_grip()*delta)
	# Do not rotate the body into an obstacle; translation remains swept.
	if test_move(global_transform, Vector3.ZERO):
		rotation.y = old_rotation
	var forward := -global_transform.basis.z
	velocity = forward*speed
	# Sweep the upright obstacle hull while following the sampled terrain height.
	# The dedicated gentle terrain is not an obstacle for the vehicle itself.
	var motion := velocity*delta
	var desired_pose := sample_terrain_pose(global_position+motion,rotation.y)
	motion.y = desired_pose.x+0.02-global_position.y
	var hit := move_and_collide(motion)
	if hit != null:
		if absf(speed) > 0.5:
			impact_count += 1
			last_impact_speed = absf(speed)
		speed = 0.0
		velocity = Vector3.ZERO
	terrain_pose = sample_terrain_pose(global_position,rotation.y)
	if is_instance_valid(terrain_visual):
		terrain_visual.rotation = Vector3(terrain_pose.y,0.0,terrain_pose.z)
	wheel_spin = fposmod(wheel_spin-speed*delta/0.34,TAU)
	for rotor in wheel_rotors:
		rotor.rotation.x = wheel_spin
	for wheel in front_wheels:
		wheel.rotation.y = -axis.x*0.40
	steering_wheel.rotation.z = lerpf(steering_wheel.rotation.z,-axis.x*1.65,minf(delta*10.0,1.0))
	speed_display.text = "%d km/h" % roundi(absf(speed)*3.6)
	_update_signals(occupied and (stopping or parking or (speed * target < 0.0)))
	_update_indicators(delta)
