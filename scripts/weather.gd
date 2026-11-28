extends Node3D
## Prototype weather uses active simulation seconds, not the machine's wall clock.
const PROFILES := {
	"Clear": Vector3(0.0,0.0,0.0),
	"Overcast": Vector3(0.85,0.0,0.18),
	"Rain": Vector3(1.0,0.9,0.35),
	"Storm": Vector3(1.0,1.0,0.55),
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
const SNOW_BUDGET := 180
var air_temperature := 20.0
var snow_cover := 0.0
var snow: CPUParticles3D
var snow_material: StandardMaterial3D
var storm_flash: DirectionalLight3D
var thunder: AudioStreamPlayer3D
var storm_elapsed := 0.0
var storm_flash_remaining := 0.0
var thunder_remaining := -1.0
var lightning_count := 0
var lightning_bolt: MeshInstance3D
var bolt_material: StandardMaterial3D
var bolt_segments := 0
var thunder_count := 0

func snow_fraction() -> float:
	return 1.0-smoothstep(-1.0,2.0,air_temperature)

func snow_intensity() -> float:
	return state.y*snow_fraction()

func rain_intensity() -> float:
	return state.y*(1.0-snow_fraction())

func set_air_temperature(value: float) -> void:
	air_temperature = value

func _build_snow() -> void:
	snow_material = StandardMaterial3D.new()
	snow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	snow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	snow_material.albedo_color = Color(0.94,0.97,1.0,0.0)
	var flake := SphereMesh.new()
	flake.radius = 0.035
	flake.height = 0.07
	flake.radial_segments = 5
	flake.rings = 2
	flake.material = snow_material
	snow = CPUParticles3D.new()
	snow.name = "LocalSnow"
	snow.amount = SNOW_BUDGET
	snow.lifetime = 4.0
	snow.emitting = false
	snow.local_coords = false
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(9,0.25,9)
	snow.direction = Vector3.DOWN
	snow.spread = 22.0
	snow.gravity = Vector3(0,-0.25,0)
	snow.initial_velocity_min = 1.8
	snow.initial_velocity_max = 3.2
	snow.mesh = flake
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(snow)


func configure(world_clock, materials: Dictionary) -> void:
	clock = world_clock
	surface_materials = materials
	clock.atmosphere_surfaces = materials
	random.seed = 21021
	_build_rain()
	_build_snow()
	_build_storm()
	_apply()

func _build_storm() -> void:
	storm_flash = DirectionalLight3D.new()
	storm_flash.name = "StormFlash"
	storm_flash.rotation_degrees = Vector3(-38,65,0)
	storm_flash.light_color = Color("#c5d5ff")
	storm_flash.light_energy = 0.0
	storm_flash.shadow_enabled = false
	storm_flash.visible = false
	add_child(storm_flash)
	bolt_material = StandardMaterial3D.new()
	bolt_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bolt_material.disable_fog = true
	bolt_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bolt_material.albedo_color = Color(0.75,0.84,1.0,0.0)
	lightning_bolt = MeshInstance3D.new()
	lightning_bolt.name = "DistantLightningBolt"
	lightning_bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lightning_bolt.visible = false
	add_child(lightning_bolt)
	thunder = AudioStreamPlayer3D.new()
	thunder.name = "DistantThunder"
	thunder.max_distance = 250.0
	thunder.unit_size = 30.0
	thunder.volume_db = -12.0
	thunder.stream = _thunder_sound()
	add_child(thunder)

func _thunder_sound() -> AudioStreamWAV:
	# Original low-pass noise rumble; no recorded or licensed assets.
	var noise_rng := RandomNumberGenerator.new()
	noise_rng.seed = 44044
	var data := PackedByteArray()
	data.resize(22050*3*2)
	var low := 0.0
	var bass := 0.0
	for i in range(22050*3):
		var t := float(i)/22050.0
		low = lerpf(low,noise_rng.randf_range(-1.0,1.0),0.065)
		bass = lerpf(bass,low,0.018)
		var envelope := minf(1.0,t*12.0)*exp(-t*1.5)*(0.72+0.28*sin(t*16.0))
		data.encode_s16(i*2,roundi(clampf((low*0.9+bass*2.7)*envelope,-1.0,1.0)*29000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.data = data
	return stream

func _bolt_segment(surface: SurfaceTool,a: Vector3,b: Vector3,width: float) -> void:
	var direction := (b-a).normalized()
	var side := direction.cross(Vector3.FORWARD).normalized()*width
	var cross := direction.cross(Vector3.RIGHT).normalized()*width
	for edge in [side,cross]:
		for vertex in [a-edge,b-edge,a+edge,a+edge,b-edge,b+edge]:
			surface.add_vertex(vertex)
	bolt_segments += 1

func _make_bolt(origin: Vector3) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(bolt_material)
	bolt_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	bolt_segments = 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 44045+lightning_count
	var previous := Vector3(0,85,0)
	for i in range(10):
		var next := Vector3(rng.randf_range(-6,6),85.0-float(i+1)*6.5,rng.randf_range(-4,4))
		_bolt_segment(surface,previous,next,0.16)
		if i in [2,5,7]:
			var fork := next
			for j in range(3):
				var end := fork+Vector3((4.0 if i%2==0 else -4.0)+rng.randf_range(-1,1),-4.0,rng.randf_range(-2,2))
				_bolt_segment(surface,fork,end,0.075)
				fork = end
		previous = next
	lightning_bolt.mesh = surface.commit()
	lightning_bolt.global_position = origin

func _advance_storm(dt: float) -> void:
	# No rapid strobing: one subdued, decaying flash every 14–22 seconds.
	storm_flash_remaining = maxf(0.0,storm_flash_remaining-dt)
	if thunder_remaining>=0.0:
		thunder_remaining -= dt
		if thunder_remaining<=0.0:
			thunder.play()
			thunder_count += 1
			thunder_remaining = -1.0
	if target_name=="Storm" and rain_intensity()>0.85 and state.x>0.85:
		storm_elapsed += dt
		var interval := 18.0+4.0*sin(float(lightning_count)*2.39996)
		if storm_elapsed>=interval:
			storm_elapsed = 0.0
			lightning_count += 1
			storm_flash_remaining = 0.65
			thunder_remaining = 2.0+float(lightning_count%3)*0.7
			var camera := get_viewport().get_camera_3d()
			var origin := camera.global_position if camera!=null else Vector3.ZERO
			var direction := -camera.global_transform.basis.z if camera!=null else Vector3.FORWARD
			direction.y = 0.0
			if direction.length()<0.01:
				direction = Vector3.FORWARD
			var strike := origin+direction.normalized()*125.0
			_make_bolt(strike)
			thunder.global_position = strike+Vector3.UP*30.0
	else:
		storm_elapsed = 0.0
	storm_flash.light_energy = 0.35*pow(storm_flash_remaining/0.65,2.0)
	storm_flash.visible = storm_flash_remaining>0.0
	lightning_bolt.visible = storm_flash_remaining>0.0
	bolt_material.albedo_color.a = 0.80*pow(storm_flash_remaining/0.65,2.0)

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
			var options := ["Clear","Overcast","Rain","Fog","Storm"]
			options.erase(target_name)
			set_weather(options[random.randi_range(0,options.size()-1)])
			remaining = random.randf_range(180.0,360.0)
	var target: Vector3 = PROFILES[target_name]
	state = Vector3(move_toward(state.x,target.x,dt/TRANSITION_SECONDS),move_toward(state.y,target.y,dt/TRANSITION_SECONDS),move_toward(state.z,target.z,dt/TRANSITION_SECONDS))
	# Rain wets surfaces faster than clear weather dries them.
	var liquid := rain_intensity()
	wetness = move_toward(wetness,liquid,dt/(35.0 if liquid>wetness else 120.0))
	# Cover is a normalized surface coverage value, not physical depth.
	var snowfall := snow_intensity()
	if air_temperature<0.5 and snowfall>0.01:
		snow_cover = minf(1.0,snow_cover+dt*snowfall/160.0)
	elif air_temperature>0.5:
		var old_cover := snow_cover
		snow_cover = maxf(0.0,snow_cover-dt*clampf(air_temperature/8.0,0.0,2.0)/240.0)
		wetness = minf(1.0,wetness+(old_cover-snow_cover)*0.8)
	_update_wind()
	_advance_storm(dt)

func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		rain.global_position = camera.global_position+Vector3(0,10,0)
		snow.global_position = camera.global_position+Vector3(0,7,0)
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
	clock.cloud_wind = Vector2(wind.x,wind.z)
	clock.cloud_cover = state.x
	clock.weather_fog = state.z
	clock.precipitation = state.y
	clock._apply()
	for material in surface_materials.values():
		if material is ShaderMaterial:
			material.set_shader_parameter("weather_wetness",wetness)
			material.set_shader_parameter("snow_cover",snow_cover)
	var liquid := rain_intensity()
	var frozen := snow_intensity()
	rain.emitting = liquid>0.02
	rain_material.albedo_color = Color(0.65,0.76,0.86,0.58*liquid)
	snow.direction = (Vector3(0,-3.0,0)+wind*0.25).normalized()
	snow.emitting = frozen>0.02
	snow_material.albedo_color = Color(0.94,0.97,1.0,0.9*frozen)

func _update_wind() -> void:
	var strength := lerpf(0.6,6.0,state.y)+state.x*0.8
	if target_name=="Storm":
		strength += 4.0*smoothstep(0.6,1.0,state.y)
	var angle := 0.7+sin(wind_time*0.045)*0.45
	var gust := 1.0+0.24*sin(wind_time*0.7)
	if target_name=="Storm":
		gust += 0.18*sin(wind_time*1.13)
	wind = Vector3(cos(angle),0,sin(angle))*strength*gust

func display_text() -> String:
	if state.y>0.02 and snow_fraction()>0.9:
		return "Snow"
	if state.y>0.02 and snow_fraction()>0.1:
		return "Sleet"
	return target_name
