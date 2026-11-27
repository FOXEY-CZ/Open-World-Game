extends Node3D
## Prototype weather uses active simulation seconds, not the machine's wall clock.
const PROFILES := {
	"Clear": Vector3(0.0,0.0,0.0),
	"Overcast": Vector3(0.85,0.0,0.18),
	"Rain": Vector3(1.0,0.9,0.35),
	"Fog": Vector3(0.55,0.0,1.0)
}
const TRANSITION_SECONDS := 20.0
const RAIN_BUDGET := 320
var clock
var surface_materials: Dictionary
var random := RandomNumberGenerator.new()
var target_name := "Clear"
var state := Vector3.ZERO
var wetness := 0.0
var automatic := true
var remaining := 180.0
var running := true
var rain: CPUParticles3D
var rain_material: StandardMaterial3D
var refresh_timer := 0.0
var wind := Vector3.ZERO
var wind_time := 0.0

func configure(world_clock, materials: Dictionary) -> void:
	clock = world_clock
	surface_materials = materials
	random.seed = 21021
	_build_rain()
	_apply()

func _build_rain() -> void:
	rain_material = StandardMaterial3D.new()
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.albedo_color = Color(0.65,0.76,0.86,0.0)
	var drop := BoxMesh.new()
	drop.size = Vector3(0.012,0.72,0.012)
	drop.material = rain_material
	rain = CPUParticles3D.new()
	rain.name = "LocalRain"
	rain.amount = RAIN_BUDGET
	rain.lifetime = 0.75
	rain.emitting = false
	rain.local_coords = false
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(9,0.2,9)
	rain.direction = Vector3(0,-1,0)
	rain.spread = 4.0
	rain.particle_flag_align_y = true
	rain.gravity = Vector3.ZERO
	rain.initial_velocity_min = 18.0
	rain.initial_velocity_max = 24.0
	rain.mesh = drop
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)

func set_weather(name: String, immediate: bool = false) -> bool:
	if not PROFILES.has(name):
		return false
	target_name = name
	if immediate:
		state = PROFILES[name]
		_apply()
	return true

func advance(seconds: float) -> void:
	var dt := maxf(seconds,0.0)
	wind_time += dt
	if automatic:
		remaining -= dt
		if remaining <= 0.0:
			var options := ["Clear","Overcast","Rain","Fog"]
			options.erase(target_name)
			set_weather(options[random.randi_range(0,options.size()-1)])
			remaining = random.randf_range(180.0,360.0)
	var target: Vector3 = PROFILES[target_name]
	state = Vector3(move_toward(state.x,target.x,dt/TRANSITION_SECONDS),move_toward(state.y,target.y,dt/TRANSITION_SECONDS),move_toward(state.z,target.z,dt/TRANSITION_SECONDS))
	# Rain wets surfaces faster than clear weather dries them.
	wetness = move_toward(wetness,state.y,dt/(35.0 if state.y>wetness else 120.0))
	_update_wind()

func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		rain.global_position = camera.global_position+Vector3(0,10,0)
	if not running:
		return
	advance(delta)
	refresh_timer += delta
	if refresh_timer >= 0.5:
		refresh_timer = 0.0
		_apply()

func _apply() -> void:
	_update_wind()
	rain.direction = (Vector3(0,-20,0)+wind).normalized()
	clock.cloud_cover = state.x
	clock.weather_fog = state.z
	clock._apply()
	for material in surface_materials.values():
		if material is ShaderMaterial:
			material.set_shader_parameter("weather_wetness",wetness)
	rain.emitting = state.y>0.02
	rain_material.albedo_color = Color(0.65,0.76,0.86,0.58*state.y)

func _update_wind() -> void:
	var strength := lerpf(0.6,6.0,state.y)+state.x*0.8
	var angle := 0.7+sin(wind_time*0.045)*0.45
	var gust := 1.0+0.24*sin(wind_time*0.7)
	wind = Vector3(cos(angle),0,sin(angle))*strength*gust

func display_text() -> String:
	return target_name
