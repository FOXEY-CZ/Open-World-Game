extends Node3D
## A complete game day takes 7200 seconds of active simulation.
const DAY_SECONDS := 7200.0
var hour := 10.0
var day := 1
var running := true
var sun: DirectionalLight3D
var environment: Environment
var sky_material: ProceduralSkyMaterial
var lamp_material: StandardMaterial3D
var street_lights: Array[SpotLight3D] = []
var daylight := 1.0
var street_light_level := 0.0
var update_timer := 0.0

func configure(sun_node: DirectionalLight3D, env: Environment) -> void:
	sun = sun_node
	environment = env
	sky_material = env.sky.sky_material as ProceduralSkyMaterial
	lamp_material = StandardMaterial3D.new()
	lamp_material.albedo_color = Color("#d8d4c6")
	lamp_material.emission_enabled = true
	lamp_material.emission = Color("#ffd79a")
	lamp_material.emission_energy_multiplier = 0.0
	lamp_material.roughness = 0.4
	_apply()

func register_lamp(at: Vector3) -> void:
	var lens := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.39,0.035,0.32)
	mesh.material = lamp_material
	lens.mesh = mesh
	lens.position = at
	add_child(lens)
	var light := SpotLight3D.new()
	light.position = at+Vector3(0,-0.05,0)
	light.rotation.x = -PI*0.5
	light.light_color = Color("#ffe1b4")
	light.light_energy = 0.0
	light.spot_range = 11.0
	light.spot_angle = 65.0
	light.shadow_enabled = false
	light.visible = false
	add_child(light)
	street_lights.append(light)

func advance(seconds: float) -> void:
	var next := hour+maxf(seconds,0.0)*24.0/DAY_SECONDS
	day += floori(next/24.0)
	hour = fposmod(next,24.0)

func set_hour(value: float) -> void:
	hour = fposmod(value,24.0)
	_apply()

func time_text() -> String:
	var minutes := floori(hour*60.0)
	return "%02d:%02d" % [minutes/60,minutes%60]

func _process(delta: float) -> void:
	if not running:
		return
	advance(delta)
	# Avoid rebuilding the procedural sky every rendered frame.
	update_timer += delta
	if update_timer >= 0.5:
		update_timer = 0.0
		_apply()

func _apply() -> void:
	var elevation := sin((hour-6.0)*TAU/24.0)
	daylight = smoothstep(-0.15,0.30,elevation)
	var twilight := smoothstep(-0.20,0.02,elevation)*(1.0-smoothstep(0.02,0.42,elevation))
	sun.rotation_degrees = Vector3(-maxf(elevation*65.0,0.1),fposmod((hour-6.0)*15.0-100.0,360.0),0)
	sun.light_energy = 0.82*smoothstep(-0.02,0.25,elevation)
	sun.light_color = Color("#fff1da").lerp(Color("#ffad72"),twilight)
	sun.visible = sun.light_energy > 0.002
	environment.ambient_light_energy = lerpf(0.12,0.40,daylight)
	environment.ambient_light_color = Color("#687ca7").lerp(Color("#d6deeb"),daylight)
	var horizon := Color("#17213a").lerp(Color("#aebac2"),daylight).lerp(Color("#d58b69"),twilight*0.65)
	sky_material.sky_top_color = Color("#080f24").lerp(Color("#315782"),daylight)
	sky_material.sky_horizon_color = horizon
	sky_material.ground_horizon_color = horizon.darkened(0.35)
	sky_material.ground_bottom_color = Color("#101722").lerp(Color("#424a3d"),daylight)
	environment.fog_light_color = horizon
	street_light_level = 1.0-smoothstep(-0.10,0.18,elevation)
	lamp_material.emission_energy_multiplier = 2.8*street_light_level
	for light in street_lights:
		light.light_energy = 2.0*street_light_level
		light.visible = street_light_level > 0.01
