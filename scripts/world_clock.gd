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
const MAX_ACTIVE_LAMPS := 8
var active_lamp_budget := MAX_ACTIVE_LAMPS
const LAMP_REFRESH_INTERVAL := 0.2
var lamp_refresh_elapsed := 0.0
var lamp_last_observer := Vector3.ZERO
var window_materials: Array[StandardMaterial3D] = []
var window_count := 0
var celestial: Node3D
var stars: MultiMeshInstance3D
var moon: MeshInstance3D
var star_material: StandardMaterial3D
var moon_material: ShaderMaterial
const MoonShader = preload("res://shaders/moon_surface.gdshader")
const LUNAR_CYCLE := 29.53
var moon_phase := 0.5
var moon_illumination := 1.0
var moon_light: DirectionalLight3D
var night_visibility := 0.0
var observer_position := Vector3.ZERO
var cloud_cover := 0.0
const CloudShader = preload("res://shaders/cloud_dome.gdshader")
var cloud_dome: MeshInstance3D
var cloud_material: ShaderMaterial
var cloud_drift := Vector2.ZERO
var cloud_wind := Vector2.ZERO
var cloud_quality := 2
var cloud_shadow_strength := 0.0
var morning_mist := 0.0
var atmosphere_surfaces: Dictionary = {}
var weather_fog := 0.0
var precipitation := 0.0
var daylight_hours := 12.0
var noon_altitude := 65.0
var atmosphere_quality := 2
var golden_hour_strength := 0.0
var atmospheric_haze := 0.0

func _apply_color_grade() -> void:
	# Bounded built-in scene color adjustments; no screen-space overlay or LUT asset.
	# Preserve the HUD and keep dark scenes legible, with a neutral fog palette.
	var day_weight := clampf(daylight,0.0,1.0)
	var weather_weight := maxf(clampf(cloud_cover,0.0,1.0)*0.65,clampf(weather_fog,0.0,1.0))
	var warmth := clampf(golden_hour_strength,0.0,1.0)
	var strength: float = [0.55,0.80,1.0][atmosphere_quality]
	var brightness := lerpf(1.055,0.985,day_weight)+weather_weight*0.025
	var contrast := lerpf(1.025,1.075,day_weight)+warmth*0.015
	contrast = lerpf(contrast,0.98,weather_weight)
	var saturation := lerpf(0.82,0.95,day_weight)+warmth*0.045
	saturation = lerpf(saturation,0.78,weather_weight)
	environment.adjustment_enabled = true
	environment.adjustment_brightness = lerpf(1.0,brightness,strength)
	environment.adjustment_contrast = lerpf(1.0,contrast,strength)
	environment.adjustment_saturation = lerpf(1.0,saturation,strength)

func set_atmosphere_quality(quality: int) -> void:
	atmosphere_quality = clampi(quality,0,2)
	_apply()

func sunrise_hour() -> float:
	return 12.0-daylight_hours*0.5

func sunset_hour() -> float:
	return 12.0+daylight_hours*0.5

func solar_elevation() -> float:
	var distance := absf(hour-12.0)
	var half_day := daylight_hours*0.5
	if distance<=half_day:
		return cos(distance/half_day*PI*0.5)
	return -sin((distance-half_day)/(12.0-half_day)*PI*0.5)

func set_seasonal_sun(hours: float, altitude: float) -> void:
	daylight_hours = clampf(hours,6.0,18.0)
	noon_altitude = clampf(altitude,15.0,80.0)
	_apply()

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
	for i in range(3):
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color("#43555f")
		glass.roughness = 0.22
		glass.emission_enabled = true
		glass.emission = Color("#ffd89d") if i==0 else Color("#fff1cc")
		glass.emission_energy_multiplier = 0.0
		window_materials.append(glass)
	_build_celestial()
	_build_cloud_dome()
	_apply()

func window_material_for(at: Vector3) -> StandardMaterial3D:
	window_count += 1
	var index := posmod(roundi(at.x*10.0+at.y*17.0+at.z*13.0),5)
	return window_materials[0 if index<2 else (1 if index==2 else 2)]

func _build_celestial() -> void:
	celestial = Node3D.new()
	celestial.name = "NightSky"
	add_child(celestial)
	star_material = StandardMaterial3D.new()
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_material.disable_fog = true
	star_material.albedo_color = Color("#cbd8ef")
	var point := SphereMesh.new()
	point.radius = 0.5
	point.height = 1.0
	point.radial_segments = 6
	point.rings = 3
	point.material = star_material
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = point
	group.instance_count = 180
	var random := RandomNumberGenerator.new()
	random.seed = 19020
	for i in range(group.instance_count):
		var y := random.randf_range(0.10,1.0)
		var a := random.randf_range(0.0,TAU)
		var r := sqrt(1.0-y*y)
		var p := Vector3(cos(a)*r,y,sin(a)*r)*300.0
		var size := random.randf_range(0.16,0.42)
		group.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),p))
	stars = MultiMeshInstance3D.new()
	stars.multimesh = group
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	celestial.add_child(stars)
	moon_material = ShaderMaterial.new()
	moon_material.shader = MoonShader
	var disk := SphereMesh.new()
	disk.radius = 2.4
	disk.height = 4.8
	disk.material = moon_material
	moon = MeshInstance3D.new()
	moon.mesh = disk
	moon.position = Vector3(0.22,0.45,-0.87).normalized()*295.0
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	celestial.add_child(moon)
	moon_light = DirectionalLight3D.new()
	moon_light.name = "MoonLight"
	moon_light.light_color = Color("#9eb8ea")
	moon_light.light_energy = 0.0
	moon_light.shadow_enabled = false
	add_child(moon_light)

func _build_cloud_dome() -> void:
	cloud_material = ShaderMaterial.new()
	cloud_material.shader = CloudShader
	var sphere := SphereMesh.new()
	sphere.radius = 250.0
	sphere.height = 500.0
	sphere.radial_segments = 48
	sphere.rings = 24
	sphere.material = cloud_material
	cloud_dome = MeshInstance3D.new()
	cloud_dome.name = "CloudDome"
	cloud_dome.mesh = sphere
	cloud_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud_dome)

func set_cloud_quality(quality: int) -> void:
	cloud_quality = clampi(quality,0,2)
	cloud_dome.visible = cloud_quality>0
	cloud_material.set_shader_parameter("fine_detail",cloud_quality==2)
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
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		observer_position = camera.global_position
		celestial.global_position = observer_position
		cloud_dome.global_position = observer_position
	_refresh_lamp_budget_if_needed(delta)
	if not running:
		return
	advance(delta)
	cloud_drift += cloud_wind*delta*0.0015
	cloud_material.set_shader_parameter("drift",cloud_drift)
	# Avoid rebuilding the procedural sky every rendered frame.
	update_timer += delta
	if update_timer >= 0.5:
		update_timer = 0.0
		_apply()

func _apply() -> void:
	var elevation := solar_elevation()
	daylight = smoothstep(-0.15,0.30,elevation)
	var twilight := smoothstep(-0.20,0.02,elevation)*(1.0-smoothstep(0.02,0.42,elevation))
	sun.rotation_degrees = Vector3(-maxf(elevation*noon_altitude,0.1),fposmod((hour-sunrise_hour())*180.0/daylight_hours-100.0,360.0),0)
	sun.light_energy = 0.82*smoothstep(-0.02,0.25,elevation)*lerpf(1.0,0.24,cloud_cover)
	# Warm low sun, neutral overcast direct light and cool diffuse sky fill.
	golden_hour_strength = smoothstep(-0.035,0.12,elevation)*(1.0-smoothstep(0.12,0.50,elevation))*(1.0-cloud_cover*0.85)
	var clear_sun := Color("#fff3e5").lerp(Color("#ffb176"),maxf(twilight*0.6,golden_hour_strength))
	sun.light_color = clear_sun.lerp(Color("#d4deeb"),cloud_cover*0.90)
	sun.visible = sun.light_energy > 0.002
	environment.ambient_light_energy = lerpf(0.12,0.30,daylight)*lerpf(1.0,0.78,cloud_cover)
	var fill := Color("#687ca7").lerp(Color("#c2d0df"),daylight).lerp(Color("#9baecb"),golden_hour_strength*0.65)
	environment.ambient_light_color = fill.lerp(Color("#b3bdc8"),cloud_cover*daylight*0.65)
	cloud_material.set_shader_parameter("coverage",cloud_cover)
	cloud_material.set_shader_parameter("precipitation",clampf(precipitation,0.0,1.0))
	cloud_material.set_shader_parameter("daylight",daylight)
	cloud_material.set_shader_parameter("twilight",twilight)
	cloud_material.set_shader_parameter("sun_direction",sun.transform.basis.z.normalized())
	cloud_material.set_shader_parameter("solar_glow",smoothstep(-0.02,0.12,elevation)*(1.0-cloud_cover*0.85))
	cloud_shadow_strength = 0.22*daylight*sin(clampf(cloud_cover,0.0,1.0)*PI) if cloud_quality>0 else 0.0
	for material in atmosphere_surfaces.values():
		if material is ShaderMaterial:
			material.set_shader_parameter("cloud_shadow_strength",cloud_shadow_strength)
			material.set_shader_parameter("cloud_shadow_offset",cloud_drift)
	var horizon := Color("#17213a").lerp(Color("#b4c6d1"),daylight).lerp(Color("#e9a47e"),maxf(twilight*0.82,golden_hour_strength*0.72))
	# Keep a vertical sky gradient even at full overcast. Wet clouds darken
	# smoothly with the existing precipitation transition, including on Low.
	var wet_sky := clampf(precipitation,0.0,1.0)
	var mist_weight := clampf(weather_fog,0.0,1.0)
	var cloud_color := Color("#17202d").lerp(Color("#a5b0b9"),daylight)
	cloud_color = cloud_color.lerp(Color("#101924").lerp(Color("#788692"),daylight),wet_sky)
	var cloud_top := Color("#101a2b").lerp(Color("#738392"),daylight)
	cloud_top = cloud_top.lerp(Color("#0c1421").lerp(Color("#465968"),daylight),wet_sky)
	horizon = horizon.lerp(cloud_color,cloud_cover*0.85)
	horizon = horizon.lerp(Color("#26303e").lerp(Color("#c0c8cc"),daylight),mist_weight*0.55*(1.0-wet_sky*0.7))
	sky_material.sky_top_color = Color("#080f24").lerp(Color("#365e88"),daylight).lerp(cloud_top,cloud_cover)
	sky_material.sky_horizon_color = horizon
	sky_material.ground_horizon_color = horizon.darkened(0.22)
	sky_material.ground_bottom_color = Color("#101722").lerp(Color("#424a3d"),daylight)
	var since_sunrise := hour-sunrise_hour()
	morning_mist = smoothstep(-0.7,0.05,since_sunrise)*(1.0-smoothstep(0.35,2.1,since_sunrise))*(1.0-weather_fog)*(1.0-cloud_cover*0.65)
	# Ordinary distance fog works without volumetric rendering; weather retains priority.
	atmospheric_haze = lerpf(0.0014,0.0021,daylight)+golden_hour_strength*0.0007
	environment.fog_density = lerpf(atmospheric_haze,0.055,weather_fog)+morning_mist*0.0045
	var haze_color := horizon.lerp(Color("#c5d0d6"),morning_mist*0.32*daylight)
	environment.fog_light_color = haze_color.lerp(cloud_color,weather_fog*0.55)
	# Directional sun scattering is a visual budget, not a change to weather state.
	environment.fog_sun_scatter = [0.0,0.15,0.32][atmosphere_quality]*daylight*(1.0-cloud_cover)*(1.0-weather_fog)
	_apply_color_grade()
	street_light_level = maxf(1.0-smoothstep(-0.10,0.18,elevation),cloud_cover*weather_fog*0.6)
	lamp_material.emission_energy_multiplier = 2.8*street_light_level
	night_visibility = (1.0-smoothstep(-0.25,-0.08,elevation))*(1.0-cloud_cover)
	celestial.visible = night_visibility>0.01
	star_material.albedo_color = Color("#10182a").lerp(Color("#cbd8ef"),night_visibility)
	# Stylized synodic cycle derived from the saved game day and hour.
	moon_phase = fposmod(0.5+(float(day-1)+hour/24.0)/LUNAR_CYCLE,1.0)
	var phase_angle := moon_phase*TAU
	moon_illumination = (1.0-cos(phase_angle))*0.5
	stars.rotation.y = fposmod(hour/24.0*TAU+float(day%365)*TAU/365.0,TAU)
	var orbit := (hour-0.0)*TAU/24.0+(moon_phase-0.5)*TAU
	var moon_dir := Vector3(sin(orbit)*0.82,0.44+0.22*cos(orbit),-cos(orbit)*0.82).normalized()
	moon.position = moon_dir*295.0
	moon_material.set_shader_parameter("phase_angle",phase_angle)
	moon_material.set_shader_parameter("visibility",night_visibility)
	moon_light.look_at(moon_light.global_position-moon_dir,Vector3.UP)
	moon_light.light_energy = 0.075*moon_illumination*night_visibility
	moon_light.visible = moon_light.light_energy>0.001
	_apply_window_appearance()
	_update_lamp_budget()

# Three shared opaque glass materials: approximate sky tint and reflection,
# not real interiors or screen-space reflections. Preserve the lighting schedule.
func _apply_window_appearance() -> void:
	var day_weight := clampf(daylight,0.0,1.0)
	var wet := clampf(precipitation,0.0,1.0)
	var overcast := clampf(cloud_cover,0.0,1.0)
	var base := Color("#192632").lerp(Color("#536e7e"),day_weight)
	base = base.lerp(Color("#68717a"),overcast*day_weight*0.55)
	base = base.lerp(Color("#354752"),wet*0.45)
	var dusk := clampf(golden_hour_strength,0.0,1.0)
	base = base.lerp(Color("#826e60"),dusk*0.22)
	var glass_roughness := lerpf(0.24,0.13,wet)
	for i in range(window_materials.size()):
		var glass := window_materials[i]
		glass.albedo_color = base.lerp(Color("#9aa5a9"),0.08 if i==0 else (0.04 if i==1 else 0.0))
		glass.roughness = glass_roughness
	window_materials[0].emission_energy_multiplier = 1.6*street_light_level
	window_materials[1].emission_energy_multiplier = 1.0*street_light_level*(1.0-smoothstep(22.0,23.5,hour)) if hour>=12.0 else 0.0
	window_materials[2].emission_energy_multiplier = 0.0

# _apply and settings changes still call the immediate update. Between
# them, refresh at 5 Hz while illuminated; large camera jumps refresh now.
func _refresh_lamp_budget_if_needed(delta: float) -> void:
	if street_light_level<=0.01:
		return
	lamp_refresh_elapsed += maxf(delta,0.0)
	if lamp_refresh_elapsed>=LAMP_REFRESH_INTERVAL or observer_position.distance_squared_to(lamp_last_observer)>=64.0:
		_update_lamp_budget()

func _update_lamp_budget() -> void:
	lamp_refresh_elapsed = 0.0
	lamp_last_observer = observer_position
	if street_light_level<=0.01:
		for light in street_lights:
			light.light_energy = 2.0*street_light_level
			light.visible = false
		return
	var ordered: Array[SpotLight3D] = []
	ordered.assign(street_lights)
	ordered.sort_custom(func(a: SpotLight3D,b: SpotLight3D): return a.global_position.distance_squared_to(observer_position)<b.global_position.distance_squared_to(observer_position))
	for i in range(ordered.size()):
		ordered[i].light_energy = 2.0*street_light_level
		ordered[i].visible = street_light_level>0.01 and i<active_lamp_budget

func active_lamp_count() -> int:
	var count := 0
	for light in street_lights:
		if light.visible:
			count += 1
	return count
