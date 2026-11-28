extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const SurfaceDetail = preload("res://shaders/surface_detail.gdshader")
const LandscapeScript = preload("res://scripts/landscape.gd")
const CountryScript = preload("res://scripts/country_district.gd")
var country: CountryScript
const VehicleScript = preload("res://scripts/test_vehicle.gd")
const PedestrianScript = preload("res://scripts/pedestrian.gd")
const TrafficScript = preload("res://scripts/traffic_vehicle.gd")
const RoadNetworkScript = preload("res://scripts/road_network.gd")
const JunctionControlScript = preload("res://scripts/junction_control.gd")
const TrafficSignsScript = preload("res://scripts/traffic_signs.gd")
const WorldClockScript = preload("res://scripts/world_clock.gd")
const WeatherScript = preload("res://scripts/weather.gd")
const AmbientAudioScript = preload("res://scripts/ambient_audio.gd")
const NatureAudioScript = preload("res://scripts/nature_audio.gd")
var nature_audio: NatureAudioScript
const VehicleAudioScript = preload("res://scripts/vehicle_audio.gd")
var vehicle_audio: VehicleAudioScript
var ambient_audio: AmbientAudioScript
const ClimateScript = preload("res://scripts/climate.gd")
const LocalSaveScript = preload("res://scripts/local_save.gd")
var local_save := LocalSaveScript.new()
var session
const LanguageScript = preload("res://scripts/interface_language.gd")
var language := LanguageScript.new()
const TouchControlsScript = preload("res://scripts/touch_controls.gd")
var touch_controls: TouchControlsScript
var save_request := 0
var save_feedback := 0.0
var climate: ClimateScript
var weather: WeatherScript
var landscape: LandscapeScript
var shrub_materials: Dictionary = {}
var world_clock: WorldClockScript
var junction_control: JunctionControlScript
var traffic_signs: TrafficSignsScript
var road_network: RoadNetworkScript
var traffic: Array[TrafficScript] = []
var pedestrians: Array[PedestrianScript] = []
var valley_pedestrians: Array[PedestrianScript] = []
var valley_traffic: Array[TrafficScript] = []
var valley_parked: Array[TrafficScript] = []
var greeting_message := ""
var greeting_remaining := 0.0
var greeting_requested := false
var nearby_name := ""
var car: VehicleScript
var interaction_message := ""
var interaction_feedback_remaining := 0.0
var interaction_requested := false
var player: PlayerScript
var hud: Label
const HUD_TEXT_INTERVAL := 0.1
var hud_text_elapsed := HUD_TEXT_INTERVAL
const WorldMapScript = preload("res://scripts/world_map.gd")
const RoadNavigationScript = preload("res://scripts/road_navigation.gd")
var road_navigation := RoadNavigationScript.new()
var navigation_refresh := 0.0
const MapExplorationScript = preload("res://scripts/map_exploration.gd")
var map_exploration := MapExplorationScript.new()
const PlayerStatisticsScript = preload("res://scripts/player_statistics.gd")
var player_statistics := PlayerStatisticsScript.new()
var minimap: WorldMapScript
var residential_footprints: Array[Rect2] = []
var waypoint_active := false
var waypoint_position := Vector2.ZERO
var speed_panel: PanelContainer
var speed_value: Label
var speed_meter: ProgressBar
var speed_signals: Label
var hud_background: StyleBoxFlat
var hud_layer: CanvasLayer
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var materials: Dictionary = {}
var box_meshes: Dictionary = {}
var architecture_detail_transforms: Dictionary = {}
var architecture_detail_count := 0
var headless_physics_frames := 0
var startup_check := false

func _ready() -> void:
	rng.seed = 27
	world_clock = WorldClockScript.new()
	world_clock.name = "WorldClock"
	add_child(world_clock)
	world_clock.configure($Sun,$WorldEnvironment.environment)
	_build_world()
	world_clock.set_hour(10.0)
	weather = WeatherScript.new()
	weather.name = "Weather"
	add_child(weather)
	weather.configure(world_clock,materials)
	climate = ClimateScript.new()
	climate.name = "Climate"
	add_child(climate)
	climate.configure(world_clock,weather,landscape,materials)
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 1, 16)
	add_child(player)
	ambient_audio = AmbientAudioScript.new()
	ambient_audio.name = "AmbientAudio"
	add_child(ambient_audio)
	nature_audio = NatureAudioScript.new()
	nature_audio.name = "NatureAudio"
	add_child(nature_audio)
	car = VehicleScript.new()
	car.name = "TestCar"
	car.position = Vector3(7.25, 0.02, 18.0)
	add_child(car)
	_spawn_pedestrians()
	_spawn_traffic()
	_spawn_valley_population()
	vehicle_audio = VehicleAudioScript.new()
	vehicle_audio.name = "VehicleAudio"
	add_child(vehicle_audio)
	vehicle_audio.register_vehicle(car,true)
	for npc_car in traffic+valley_traffic:
		vehicle_audio.register_vehicle(npc_car,false)
	junction_control = JunctionControlScript.new()
	junction_control.name = "JunctionControl"
	junction_control.configure(road_network.junctions)
	add_child(junction_control)
	traffic_signs = TrafficSignsScript.new()
	traffic_signs.name = "TrafficSigns"
	add_child(traffic_signs)
	_build_hud()
	startup_check = "--verify-startup" in OS.get_cmdline_user_args()
	if startup_check:
		print("RYU_STARTUP_READY")

var surface_quality := 2

func set_surface_quality(quality: int) -> void:
	surface_quality = clampi(quality,0,2)
	for material in materials.values():
		if material is ShaderMaterial and material.shader==SurfaceDetail:
			material.set_shader_parameter("surface_quality",surface_quality)

func terrain_surface_material() -> ShaderMaterial:
	var key := "vertex_terrain"
	if not materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = SurfaceDetail
		mat.set_shader_parameter("base_color",Color.WHITE)
		mat.set_shader_parameter("surface_kind",9)
		mat.set_shader_parameter("surface_roughness",0.98)
		mat.set_shader_parameter("detail_strength",0.30)
		mat.set_shader_parameter("detail_frequency",22.0)
		mat.set_shader_parameter("surface_quality",surface_quality)
		materials[key] = mat
	return materials[key] as ShaderMaterial

func _material(color: Color) -> Material:
	if not materials.has(color):
		if color == Color("#43555f"):
			var glass := StandardMaterial3D.new()
			glass.albedo_color = color
			glass.roughness = 0.22
			glass.metallic = 0.12
			materials[color] = glass
		else:
			var mat := ShaderMaterial.new()
			mat.shader = SurfaceDetail
			var strength := 0.16
			var frequency := 18.0
			var kind := 0
			var tint := color
			if color == Color("#59644b"):
				kind = 1
				strength = 0.36
				frequency = 10.0
			elif color == Color("#414348") or color == Color("#626360"):
				kind = 2
				strength = 0.26
				frequency = 32.0
			elif color == Color("#a5a29a") or color == Color("#77746d") or color == Color("#87877a") or color == Color("#70746a"):
				kind = 3
				strength = 0.20
				tint = color.darkened(0.13)
			elif color in [Color("#b4b2a1"), Color("#a18b78"), Color("#d0c8b7"), Color("#779090")]:
				kind = 4
				tint = color.darkened(0.15)
				strength = 0.12
			elif color in [Color("#655645"), Color("#87715a")]:
				kind = 7
				strength = 0.35
				frequency = 22.0
			elif color in [Color("#8c8370"), Color("#a49a85")]:
				kind = 8
				strength = 0.28
				frequency = 38.0
			elif color == Color("#3d4247") or color == Color("#56514e"):
				kind = 5
				strength = 0.12
			elif color in [Color("#e5d7a4"), Color("#c2c1b6"), Color("#e0ded1")]:
				kind = 6
				strength = 0.06
			mat.set_shader_parameter("base_color", tint)
			mat.set_shader_parameter("surface_kind", kind)
			mat.set_shader_parameter("detail_strength", strength)
			mat.set_shader_parameter("detail_frequency", frequency)
			mat.set_shader_parameter("surface_quality",surface_quality)
			materials[color] = mat
	return materials[color]

func architecture_material(color: Color, kind: int) -> ShaderMaterial:
	var key := "architecture|%s|%d" % [color.to_html(),kind]
	if not materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = SurfaceDetail
		mat.set_shader_parameter("base_color",color.darkened(0.10))
		mat.set_shader_parameter("surface_kind",kind)
		mat.set_shader_parameter("detail_strength",0.24)
		mat.set_shader_parameter("detail_frequency",24.0)
		mat.set_shader_parameter("surface_quality",surface_quality)
		materials[key] = mat
	return materials[key] as ShaderMaterial

func _box(p: Vector3, s: Vector3, color: Color, solid: bool = false, rotation_y: float = 0.0, architecture_kind: int = -1) -> MeshInstance3D:
	var root := Node3D.new()
	root.position = p
	root.rotation.y = rotation_y
	add_child(root)
	var instance := MeshInstance3D.new()
	# Reuse identical mesh resources; collision shapes remain per solid object.
	var key := "%s|%s|%d" % [str(s), color.to_html(),architecture_kind]
	if not box_meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = s
		mesh.material = architecture_material(color,architecture_kind) if architecture_kind>=0 else _material(color)
		box_meshes[key] = mesh
	instance.mesh = box_meshes[key]
	root.add_child(instance)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = s
		collision.shape = shape
		body.add_child(collision)
		root.add_child(body)

	return instance

func _build_world() -> void:
	_box(Vector3(0, -0.5, 0), Vector3(160, 1, 100), Color("#59644b"), true)
	road_network = RoadNetworkScript.new()
	road_network.name = "RoadNetwork"
	add_child(road_network)
	road_network.build(_box,architecture_material)
	for i in range(4):
		var z: float = -31.0 + i * 19.0
		_house(Vector3(-15, 0, z), Color("#b4b2a1") if i % 2 == 0 else Color("#a18b78"), 1, i % 3)
		_house(Vector3(15, 0, z + 4), Color("#d0c8b7") if i % 2 == 0 else Color("#779090"), -1, (i + 1) % 3)
	# New outer residential blocks front onto the parallel side streets.
	for side in [-1,1]:
		for i in range(3):
			var z: float = -24.0+24.0*i
			_house(Vector3(side*51.0,0,z),Color("#d0c8b7") if i==1 else Color("#a18b78"),-side,(i+1)%3)
	_flush_architecture_details()
	landscape = LandscapeScript.new()
	landscape.name = "Landscape"
	add_child(landscape)
	_build_street_details()
	# Preserve the north boundary; south opens into the next district.
	_box(Vector3(0,0.8,-49.5),Vector3(160,1.7,0.25),Color("#70746a"),true)
	for side in [-1,1]:
		_box(Vector3(side*43.0,0.8,49.5),Vector3(74,1.7,0.25),Color("#70746a"),true)
	country = CountryScript.new()
	country.name = "CountryDistrict"
	add_child(country)
	country.build(self)
	for x in [-79.5, 79.5]:
		_box(Vector3(x, 0.8, 0), Vector3(0.25, 1.7, 100), Color("#70746a"), true)
	for z in [-26, -12, 2, 16, 30]:
		_box(Vector3(-6.3, 2.2, z), Vector3(0.14, 4.4, 0.14), Color("#4c5051"), true)
		_box(Vector3(-5.65, 4.35, z), Vector3(1.4, 0.16, 0.22), Color("#727779"))
		_box(Vector3(-5.05, 4.22, z), Vector3(0.45, 0.12, 0.40), Color("#ded7c3"))
		world_clock.register_lamp(Vector3(-5.05,4.14,z))
	for side in [-1,1]:
		for z in [-32,-16,0,16,32]:
			var x: float = side*43.8
			_box(Vector3(x,2.2,z),Vector3(0.14,4.4,0.14),Color("#4c5051"),true)
			_box(Vector3(x-side*0.65,4.35,z),Vector3(1.4,0.16,0.22),Color("#727779"))
			_box(Vector3(x-side*1.25,4.22,z),Vector3(0.45,0.12,0.40),Color("#ded7c3"))
			world_clock.register_lamp(Vector3(x-side*1.25,4.14,z))

func _build_street_details() -> void:
	# Leave the road, entry paths and the existing house collision test lane clear.
	for i in range(4):
		var z: float = -31.0 + i * 19.0
		_front_garden(Vector3(-8.1, 0, z), 1)
		_front_garden(Vector3(8.1, 0, z + 4), -1)
	# Parallel parking bays in the verge, not in the driving lane.
	for side in [-1, 1]:
		var x: float = side * 7.25
		for z in [-20.0, -1.0, 18.0]:
			_parking_bay(Vector3(x, 0, z))
	# Street furniture clear of the main pedestrian route.
	for z in [-16.0, 22.0]:
		_bench(Vector3(-6.7, 0, z), 1)
		_bench(Vector3(6.7, 0, z + 4.0), -1)
	for z in [-34.0, 3.0, 34.0]:
		_bin(Vector3(-6.65, 0, z))
		_bin(Vector3(6.65, 0, z))
	# Crossings before each main-road junction, outside the intersection.
	for z in [-36.5,36.5]:
		for i in range(9):
			_box(Vector3(-3.2 + i * 0.8, 0.043, z), Vector3(0.39, 0.008, 2.7), Color("#e0ded1"))
		for side in [-1,1]:
			_box(Vector3(side * 4.05, 0.012, z), Vector3(0.34, 0.02, 2.7), Color("#b5a789"))

func _front_garden(p: Vector3, facing: int) -> void:
	# Paired planting beds flank the entrance; no fence blocks the path.
	for offset in [-3.4, 3.4]:
		var center: Vector3 = p + Vector3(-facing * 0.65, 0, offset)
		_box(center + Vector3(0, 0.02, 0), Vector3(1.0, 0.04, 2.8), Color("#655645"))
		for j in range(3):
			var shrub := MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = 0.34
			mesh.height = 0.56
			mesh.radial_segments = 8
			mesh.rings = 4
			var color := Color("#536944") if j%2==0 else Color("#40563d")
			if not shrub_materials.has(color):
				shrub_materials[color] = landscape.foliage_material(color) if landscape != null else _material(color)
			mesh.material = shrub_materials[color]
			shrub.mesh = mesh
			shrub.position = center + Vector3(0, 0.28, -0.82 + j * 0.82)
			add_child(shrub)
	# Short side dividers behind the parking verge, preserving entrance gaps.
	for offset in [-6.4, 6.4]:
		_box(p + Vector3(-facing * 0.9, 0.42, offset), Vector3(1.4, 0.84, 0.09), Color("#87877a"), true)
		_box(p + Vector3(-facing * 0.9, 0.86, offset), Vector3(1.5, 0.08, 0.15), Color("#aaa89b"))

func _parking_bay(p: Vector3) -> void:
	_box(p + Vector3(0, 0.012, 0), Vector3(2.35, 0.024, 5.1), Color("#626360"))
	for offset in [-2.49, 2.49]:
		_box(p + Vector3(0, 0.029, offset), Vector3(2.25, 0.009, 0.085), Color("#dedad1"))

func _bench(p: Vector3, facing: int) -> void:
	var wood := Color("#87715a")
	var metal := Color("#454b4d")
	_box(p + Vector3(0, 0.47, 0), Vector3(0.46, 0.09, 1.65), wood, true)
	for offset in [-0.62, 0.62]:
		_box(p + Vector3(0, 0.23, offset), Vector3(0.30, 0.46, 0.09), metal)
		_box(p + Vector3(-facing * 0.20, 0.70, offset), Vector3(0.09, 0.52, 0.09), metal)
	for y in [0.72, 0.88]:
		_box(p + Vector3(-facing * 0.24, y, 0), Vector3(0.07, 0.12, 1.65), wood)

func _bin(p: Vector3) -> void:
	_box(p + Vector3(0, 0.43, 0), Vector3(0.40, 0.86, 0.40), Color("#3d4b48"), true)
	_box(p + Vector3(0, 0.88, 0), Vector3(0.47, 0.08, 0.47), Color("#303737"))
	_box(p + Vector3(0, 0.82, -0.208), Vector3(0.27, 0.095, 0.015), Color("#222626"))

# Decorative unit boxes share one mesh per detail group. No collision nodes.
func _architecture_detail(group: String, at: Vector3, size: Vector3, rotation: Basis = Basis.IDENTITY) -> void:
	if not architecture_detail_transforms.has(group):
		architecture_detail_transforms[group] = []
	architecture_detail_transforms[group].append(Transform3D(Basis(rotation.x*size.x,rotation.y*size.y,rotation.z*size.z),at))

func _flush_architecture_details() -> void:
	var palette := {"ResidentialWindowSeals":Color("#303738"),"ResidentialDoorDetails":Color("#635044"),"ResidentialRoofEdges":Color("#45484a")}
	for group in palette:
		var transforms: Array = architecture_detail_transforms.get(group,[])
		if transforms.is_empty():
			continue
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE
		mesh.material = _material(palette[group])
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = transforms.size()
		for i in range(transforms.size()):
			batch.set_instance_transform(i,transforms[i])
		var node := MultiMeshInstance3D.new()
		node.name = group
		node.multimesh = batch
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		architecture_detail_count += batch.instance_count
	architecture_detail_transforms.clear()

func _house(p: Vector3, wall: Color, facing: int, style: int) -> void:
	residential_footprints.append(Rect2(Vector2(p.x-5.0,p.z-6.0),Vector2(10.0,12.0)))
	# Three related fixed architectural types; retain the footprint for physics tests.
	var extra: float = 2.8 if style == 1 else 0.0
	var height := 3.4 + extra
	var roof_color := Color("#3d4247") if style == 2 else Color("#56514e")
	var trim := Color("#dedad1") if style != 2 else Color("#3c464a")
	var wall_kind := 10 if style==2 else 4
	var facade := _box(p + Vector3(0, height * 0.5, 0), Vector3(10, height, 12), wall, true,0.0,wall_kind)
	facade.name = "ResidentialSidingWall" if style==2 else "ResidentialPlasterWall"
	_box(p + Vector3(0, 0.18, 0), Vector3(10.2, 0.36, 12.2), Color("#77746d"))
	_box(p + Vector3(0, height + 0.10, 0), Vector3(10.5, 0.24, 12.5), roof_color)
	for j in [-1, 1]:
		var roof := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(5.55, 0.18, 12.6)
		mesh.material = _material(roof_color)
		roof.mesh = mesh
		roof.position = p + Vector3(j * 2.64, 4.35 + extra, 0)
		roof.rotation.z = -j * 0.31
		add_child(roof)
		# Sloping fascia follows the existing roof plane at both gable ends.
		for end in [-1,1]:
			_architecture_detail("ResidentialRoofEdges",p+Vector3(j*2.64,4.35+extra,end*6.34),Vector3(5.55,0.22,0.10),Basis(Vector3.FORWARD,j*0.31))
	_gable(p + Vector3(0, extra, 0), -6.03, wall,wall_kind)
	_gable(p + Vector3(0, extra, 0), 6.03, wall,wall_kind)
	_box(p + Vector3(0, 5.20 + extra, 0), Vector3(0.18, 0.16, 12.65), roof_color)
	for j in [-1, 1]:
		_box(p + Vector3(j * 5.36, 3.52 + extra, 0), Vector3(0.14, 0.15, 12.7), roof_color)
		# Gutters and downpipes.
		_box(p + Vector3(j * 5.12, height * 0.5, 5.65), Vector3(0.085, height, 0.085), roof_color)
		_architecture_detail("ResidentialRoofEdges",p+Vector3(j*5.24,height+0.075,5.65),Vector3(0.30,0.15,0.11))
		# Windows on both long facades, with a different layout on the rear.
		for offset in [-3.6, 3.6]:
			_window_x(p + Vector3(j * 5.025, 1.85, offset), j, trim)
			if style == 1:
				_window_x(p + Vector3(j * 5.025, 4.62, offset), j, trim)
		if j != facing:
			_window_x(p + Vector3(j * 5.025, 1.85, 0), j, trim)
	var front: float = p.x + facing * 5.025
	_box(Vector3(front, 1.12, p.z), Vector3(0.12, 2.24, 1.16), trim)
	_box(Vector3(front + facing * 0.075, 1.08, p.z), Vector3(0.09, 2.08, 0.96), Color("#493c32"))
	_box(Vector3(front + facing * 0.14, 1.05, p.z + 0.33), Vector3(0.045, 0.055, 0.16), Color("#b1a695"))
	# Shallow raised panels leave the handle and entrance geometry untouched.
	for panel in [[0.56,0.62],[1.56,0.68]]:
		_architecture_detail("ResidentialDoorDetails",Vector3(front+facing*0.13,panel[0],p.z),Vector3(0.035,panel[1],0.70))
	_architecture_detail("ResidentialDoorDetails",Vector3(front+facing*0.15,1.10,p.z-0.10),Vector3(0.03,0.075,0.32))
	# Small canopy over the front entrance.
	_box(Vector3(front + facing * 0.53, 2.42, p.z), Vector3(1.25, 0.16, 1.75), roof_color)
	_box(Vector3(front + facing * 0.38, 2.27, p.z - 0.67), Vector3(0.83, 0.11, 0.09), trim)
	_box(Vector3(front + facing * 0.38, 2.27, p.z + 0.67), Vector3(0.83, 0.11, 0.09), trim)
	# Connected walkway, staying flush with the ground for the current controller.
	_box(Vector3(front + facing * 1.95, 0.009, p.z), Vector3(3.9, 0.018, 1.65), Color("#a5a29a"))
	# Chimney on the roof, with contrasting cap.
	var chimney := _box(p + Vector3(1.3, 5.05 + extra, -3.1), Vector3(0.65, 1.7, 0.64), Color("#87695b"),false,0.0,11)
	chimney.name = "ResidentialBrickChimney"
	_box(p + Vector3(1.3, 5.94 + extra, -3.1), Vector3(0.82, 0.12, 0.81), roof_color)
	for offset in [-3.1, 3.1]:
		_window_z(p + Vector3(offset, 1.85, -6.025), -1, trim)
		_window_z(p + Vector3(offset, 1.85, 6.025), 1, trim)
	if style == 2:
		# Timber-style trim on the Scandinavian-inspired variant.
		for offset in [-5.7, -1.5, 1.5, 5.7]:
			_box(Vector3(front + facing * 0.035, 1.89, p.z + offset), Vector3(0.045, 2.93, 0.12), trim)

func _window_x(at: Vector3, facing: int, trim: Color) -> void:
	_box(at, Vector3(0.12, 1.44, 1.8), trim)
	_box(at + Vector3(facing * 0.08, 0, 0), Vector3(0.08, 1.22, 1.56), Color("#43555f")).material_override = world_clock.window_material_for(at)
	_box(at + Vector3(facing * 0.14, 0, 0), Vector3(0.07, 1.28, 0.075), trim)
	_box(at + Vector3(facing * 0.14, 0.16, 0), Vector3(0.07, 0.065, 1.59), trim)
	_box(at + Vector3(facing * 0.10, -0.75, 0), Vector3(0.30, 0.09, 1.95), trim)
	for sign in [-1,1]:
		_architecture_detail("ResidentialWindowSeals",at+Vector3(facing*0.126,0,sign*0.765),Vector3(0.018,1.22,0.038))
		_architecture_detail("ResidentialWindowSeals",at+Vector3(facing*0.126,sign*0.596,0),Vector3(0.018,0.038,1.49))

func _window_z(at: Vector3, facing: int, trim: Color) -> void:
	_box(at, Vector3(1.8, 1.44, 0.12), trim)
	_box(at + Vector3(0, 0, facing * 0.08), Vector3(1.56, 1.22, 0.08), Color("#43555f")).material_override = world_clock.window_material_for(at)
	_box(at + Vector3(0, 0, facing * 0.14), Vector3(0.075, 1.28, 0.07), trim)
	_box(at + Vector3(0, 0.16, facing * 0.14), Vector3(1.59, 0.065, 0.07), trim)
	_box(at + Vector3(0, -0.75, facing * 0.10), Vector3(1.95, 0.09, 0.30), trim)
	for sign in [-1,1]:
		_architecture_detail("ResidentialWindowSeals",at+Vector3(sign*0.765,0,facing*0.126),Vector3(0.038,1.22,0.018))
		_architecture_detail("ResidentialWindowSeals",at+Vector3(0,sign*0.596,facing*0.126),Vector3(1.49,0.038,0.018))

func _gable(p: Vector3, z: float, color: Color, kind: int) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(-5.0, 3.60, z)
	var b := Vector3(5.0, 3.60, z)
	var c := Vector3(0, 5.10, z)
	for vertex in [a, b, c, c, b, a]:
		surface.add_vertex(vertex)
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	surface.set_material(architecture_material(color,kind))
	instance.mesh = surface.commit()
	instance.name = "ResidentialSidingGable" if kind==10 else "ResidentialPlasterGable"
	instance.position = p
	add_child(instance)

func _spawn_traffic() -> void:
	var traffic_root := Node3D.new()
	traffic_root.name = "Traffic"
	add_child(traffic_root)
	for index in range(2):
		var npc_car := TrafficScript.new()
		npc_car.name = "Traffic_%d" % index
		npc_car.traffic_id = "t%03d" % (index+1)
		npc_car.body_color = Color("#805344") if index == 0 else Color("#777d85")
		npc_car.lane_x = 2.0 if index == 0 else -2.0
		npc_car.direction = -1.0 if index == 0 else 1.0
		npc_car.cruise_speed = 6.0 if index == 0 else 7.0
		npc_car.position = Vector3(npc_car.lane_x,0.02,-12.0 if index == 0 else -34.0)
		var ids: Array[String] = []
		if index == 0:
			ids.assign(["north_main","north_east","south_east","south_main"])
		else:
			ids.assign(["south_main","south_west","north_west","north_main"])
		npc_car.route = road_network.lane_loop(ids)
		traffic_root.add_child(npc_car)
		traffic.append(npc_car)

func _spawn_pedestrians() -> void:
	var population := Node3D.new()
	population.name = "Pedestrians"
	add_child(population)
	var profiles := [
		["p001","Alex Mercer","Mechanic",Color("#875b42"),Color("#343c49"),Color("#c4a38c"),Color("#41352c"),1.35,-5.15,8.0,38.0],
		["p002","Jamie Hale","Shopkeeper",Color("#666c83"),Color("#464443"),Color("#926c51"),Color("#272825"),1.20,-5.15,-38.0,-7.0],
		["p003","Robin Vale","Courier",Color("#936c32"),Color("#384849"),Color("#d0ad90"),Color("#756044"),1.55,5.15,6.0,38.0],
		["p004","Morgan Reed","Resident",Color("#4e6653"),Color("#4b3b38"),Color("#ad8166"),Color("#332a25"),1.42,5.15,-38.0,-7.0]
	]
	for profile in profiles:
		var npc := PedestrianScript.new()
		npc.name = profile[0]
		npc.identity_id = profile[0]
		npc.display_name = profile[1]
		npc.occupation = profile[2]
		npc.jacket_color = profile[3]
		npc.trouser_color = profile[4]
		npc.skin_color = profile[5]
		npc.hair_color = profile[6]
		npc.walking_speed = profile[7]
		var x: float = profile[8]
		var low: float = profile[9]
		var high: float = profile[10]
		npc.route = [Vector3(x,0.02,low),Vector3(x,0.02,high)]
		npc.position = Vector3(x,0.05,lerpf(low,high,0.25))
		population.add_child(npc)
		pedestrians.append(npc)

func _valley_route_point(x: float,z: float) -> Vector3:
	return Vector3(x,country.north_valley_height(x,z)+0.05,z)

func _spawn_valley_population() -> void:
	var population := Node3D.new()
	population.name = "ValleyPopulation"
	add_child(population)
	# Opposite roadside walks, staying clear of shop entrance, poles and traffic.
	var profiles := [
		["p005","Casey Brooks","Resident",Color("#81705a"),-4.7,272.0,281.0],
		["p006","Drew Carter","Resident",Color("#536d78"),-4.7,286.0,300.0],
		["p007","Taylor Shaw","Shopkeeper",Color("#64724e"),4.0,273.0,280.0]
	]
	for profile in profiles:
		var npc := PedestrianScript.new()
		npc.name = profile[0]
		npc.identity_id = profile[0]
		npc.display_name = profile[1]
		npc.occupation = profile[2]
		npc.jacket_color = profile[3]
		var side: float = profile[4]
		var start: float = profile[5]
		var finish: float = profile[6]
		npc.walking_speed = 1.15
		for i in range(5):
			var z := lerpf(start,finish,float(i)/4.0)
			npc.route.append(_valley_route_point(country.north_valley_road_x(z)+side,z))
		for i in range(3,0,-1):
			npc.route.append(npc.route[i])
		npc.position = npc.route[0]+Vector3.UP*0.04
		population.add_child(npc)
		# Unlike the flat town, the new terrain is on dedicated ground layer 4.
		npc.collision_mask |= 4
		npc.floor_snap_length = 0.35
		valley_pedestrians.append(npc)
	# Closed low-speed local car loop: two lanes and rounded turnaround ends.
	var loop := Curve3D.new()
	loop.bake_interval = 0.20
	for z in range(272,297,2):
		loop.add_point(_valley_route_point(country.north_valley_road_x(z)+1.8,z))
	for i in range(1,9):
		var angle := PI*float(i)/8.0
		var z := 296.0+1.8*sin(angle)
		loop.add_point(_valley_route_point(country.north_valley_road_x(z)+1.8*cos(angle),z))
	for z in range(294,271,-2):
		loop.add_point(_valley_route_point(country.north_valley_road_x(z)-1.8,z))
	for i in range(1,9):
		var angle := PI*float(i)/8.0
		var z := 272.0-1.8*sin(angle)
		loop.add_point(_valley_route_point(country.north_valley_road_x(z)-1.8*cos(angle),z))
	var vehicle := TrafficScript.new()
	vehicle.name = "ValleyTraffic"
	vehicle.traffic_id = "t003"
	vehicle.body_color = Color("#576c61")
	vehicle.cruise_speed = 3.2
	vehicle.route = loop
	vehicle.position = loop.get_point_position(2)
	population.add_child(vehicle)
	valley_traffic.append(vehicle)
	# Existing lightweight vehicle model, fixed poses and physical body collision.
	for spec in [[Vector2(-112.7,271.5),Color("#8e7764"),0.0],[Vector2(-125.0,284.5),Color("#566677"),0.0]]:
		var parked := TrafficScript.new()
		var spot: Vector2 = spec[0]
		parked.name = "ValleyParked%d" % valley_parked.size()
		parked.body_color = spec[1]
		parked.traffic_active = false
		parked.position = _valley_route_point(spot.x,spot.y)
		parked.rotation.y = float(spec[2])
		population.add_child(parked)
		parked.set_physics_process(false)
		valley_parked.append(parked)

func nearby_pedestrian() -> PedestrianScript:
	if player.driving:
		return null
	var closest: PedestrianScript = null
	var best := 2.4
	for npc in pedestrians+valley_pedestrians:
		var distance := player.global_position.distance_to(npc.global_position)
		if distance < best:
			var query := PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*1.35,npc.global_position+Vector3.UP*1.35,1,[player.get_rid()])
			if get_world_3d().direct_space_state.intersect_ray(query).is_empty():
				closest = npc
				best = distance
	return closest

func greet_pedestrian() -> bool:
	var npc := nearby_pedestrian()
	if npc == null:
		return false
	var response := npc.greet(player.global_position)
	if response.is_empty():
		return false
	greeting_message = response
	greeting_remaining = 4.0
	return true

# Keep desktop and mobile hints aligned with the actual entry bounds.
func vehicle_in_reach(point: Vector3) -> bool:
	if not is_instance_valid(car):
		return false
	var local := car.to_local(point)
	return absf(local.x)<=2.4 and absf(local.z)<=3.0 and absf(local.y)<=1.0

func vehicle_interaction_key(point: Vector3,on_foot: bool) -> String:
	if not on_foot:
		return "Stop car" if absf(car.speed)>0.8 else "Exit car"
	if not vehicle_in_reach(point):
		return "Interact"
	return "Car moving" if absf(car.speed)>0.8 else "Enter car"

func show_interaction_feedback(message: String) -> void:
	interaction_message = message
	interaction_feedback_remaining = 3.0 if not message.is_empty() else 0.0

func _advance_interaction_feedback(delta: float) -> void:
	interaction_feedback_remaining = maxf(0.0,interaction_feedback_remaining-maxf(delta,0.0))
	if interaction_feedback_remaining<=0.0:
		interaction_message = ""

func interact_vehicle() -> bool:
	if not is_instance_valid(car) or not is_instance_valid(player):
		return false
	if player.driving:
		if absf(car.speed) > 0.8:
			show_interaction_feedback("Stop the car before exiting / Nejdrive zastav")
			return false
		var shape := CapsuleShape3D.new()
		shape.radius = 0.32
		shape.height = 1.8
		for side in [-1.0, 1.0]:
			var candidate := local_save._player_ground_position(car.to_global(Vector3(side * 1.65, 0.04, 0.0)),self)
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = shape
			query.transform = Transform3D(Basis.IDENTITY, candidate + Vector3(0, 0.93, 0))
			query.exclude = [player.get_rid()]
			query.collision_mask = 7
			if get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
				car.set_occupied(false)
				player.global_position = candidate
				player.rotation.y = car.rotation.y
				player.set_driving(false)
				show_interaction_feedback("")
				return true
		show_interaction_feedback("Exit blocked / Vystup blokovan")
		return false
	if not vehicle_in_reach(player.global_position):
		show_interaction_feedback("Nothing to interact with nearby")
		return false
	if absf(car.speed) > 0.8:
		show_interaction_feedback("Wait for the car to stop")
		return false
	player.set_driving(true)
	car.set_occupied(true)
	show_interaction_feedback("")
	return true

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	hud_layer = layer
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(18, 14)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_theme_font_size_override("font_size",16)
	hud.add_theme_color_override("font_color",Color("#e2ebe8"))
	hud_background = _hud_style(Color(0.055,0.10,0.14,0.76),Color(0.37,0.53,0.56,0.52))
	hud.add_theme_stylebox_override("normal",hud_background)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud)
	_build_speed_panel()
	road_navigation.build(self)
	minimap = WorldMapScript.new()
	minimap.name = "Minimap"
	minimap.configure(self,false)
	minimap.size = Vector2(160,136)
	hud_layer.add_child(minimap)
	if OS.has_feature("android") or DisplayServer.is_touchscreen_available():
		build_touch_overlay()

func _hud_style(background: Color, outline: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = outline
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,8)
	return style

func _build_speed_panel() -> void:
	speed_panel = PanelContainer.new()
	speed_panel.name = "VehicleSpeedHUD"
	speed_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_panel.custom_minimum_size = Vector2(150,0)
	speed_panel.add_theme_stylebox_override("panel",_hud_style(Color(0.055,0.10,0.14,0.83),Color("#55777c")))
	hud_layer.add_child(speed_panel)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation",4)
	speed_panel.add_child(content)
	speed_value = Label.new()
	speed_value.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speed_value.add_theme_font_size_override("font_size",29)
	speed_value.add_theme_color_override("font_color",Color("#dceee7"))
	content.add_child(speed_value)
	speed_meter = ProgressBar.new()
	speed_meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_meter.max_value = VehicleScript.MAX_SPEED*3.6
	speed_meter.show_percentage = false
	speed_meter.custom_minimum_size = Vector2(0,7)
	speed_meter.add_theme_stylebox_override("background",_hud_style(Color("#233943"),Color("#233943")))
	speed_meter.add_theme_stylebox_override("fill",_hud_style(Color("#75b5ac"),Color("#75b5ac")))
	content.add_child(speed_meter)
	speed_signals = Label.new()
	speed_signals.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speed_signals.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speed_signals.add_theme_font_size_override("font_size",15)
	speed_signals.add_theme_color_override("font_color",Color("#a6cfc2"))
	content.add_child(speed_signals)
	speed_panel.hide()

func set_waypoint(point: Vector2) -> bool:
	if not point.is_finite():
		return false
	# Reject the blank northeastern portion of the L-shaped playable world.
	if not Rect2(-80,-49,160,449).has_point(point) and not Rect2(-140,-320,60,720).has_point(point):
		return false
	waypoint_position = point
	waypoint_active = true
	road_navigation.clear_route()
	refresh_navigation()
	return true

func clear_waypoint() -> void:
	waypoint_active = false
	waypoint_position = Vector2.ZERO
	road_navigation.clear_route()

func refresh_navigation() -> void:
	if waypoint_active:
		road_navigation.update_route(minimap.player_point(),waypoint_position)

func navigation_instruction() -> String:
	if not waypoint_active:
		return ""
	var maneuver := road_navigation.next_maneuver(minimap.player_point(),minimap.player_heading(),waypoint_position)
	var distance := roundi(float(maneuver.distance))
	match str(maneuver.kind):
		"arrived": return language.label("Destination reached")
		"left": return "←  "+(language.label("Turn left in %d m") % distance)
		"right": return "→  "+(language.label("Turn right in %d m") % distance)
		"uturn": return language.label("Turn around")
		"straight": return "↑  "+(language.label("Continue for %d m") % distance)
	return language.label("Follow the destination marker")

func waypoint_distance() -> float:
	return minimap.player_point().distance_to(waypoint_position) if waypoint_active else 0.0

func refresh_minimap() -> void:
	var view := get_viewport().get_visible_rect().size
	minimap.visible = view.x>=720.0 and view.y>=500.0
	var top := 14.0
	if touch_mode():
		top = 16.0+72.0*touch_controls.layout_scale(view)
	if player.driving:
		top += speed_panel.size.y+10.0
	minimap.position = Vector2(view.x-minimap.size.x-18.0,top)
	if minimap.visible:
		minimap.queue_redraw()

func refresh_speed_panel() -> void:
	var view := get_viewport().get_visible_rect().size
	speed_panel.visible = player.driving
	var top := 14.0
	if touch_mode():
		top = 16.0+72.0*touch_controls.layout_scale(view)
	speed_panel.position = Vector2(maxf(18.0,view.x-speed_panel.size.x-18.0),top)
	if not player.driving:
		return
	var kmh := roundi(absf(car.speed)*3.6)
	speed_value.text = "%d km/h" % kmh
	speed_meter.value = kmh
	var left := "◀" if car.indicator_lit and car.indicator_mode in [-1,2] else "·"
	var right := "▶" if car.indicator_lit and car.indicator_mode in [1,2] else "·"
	var lights := language.label("Lights") if car.headlights_on else "—"
	speed_signals.text = "%s  %s  %s" % [left,lights,right]

func build_touch_overlay() -> void:
	if is_instance_valid(touch_controls):
		return
	touch_controls = TouchControlsScript.new()
	touch_controls.name = "TouchControls"
	hud_layer.add_child(touch_controls)
	touch_controls.configure(self)
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func touch_mode() -> bool:
	return is_instance_valid(touch_controls)

func _input(event: InputEvent) -> void:
	if touch_mode() and touch_controls.handle(event):
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and touch_mode():
		touch_controls.reset()

func footstep_surface_at(point: Vector2) -> String:
	if road_network.is_road(point):
		return "asphalt"
	if road_network.is_sidewalk(point):
		return "concrete"
	# Town driving fallback is asphalt for legacy vehicle grip; footsteps use grass off-road.
	if absf(point.x)<=80.0 and absf(point.y)<49.0:
		return "grass"
	return country.driving_surface_at(point)

func _physics_process(_delta: float) -> void:
	if save_request!=0:
		if save_request==1:
			if session==null or session.can_save():
				if local_save.save_world(self) and session!=null:
					session.autosave_elapsed = 0.0
			else:
				local_save.message = "Existing save protected; confirm replacement in menu"
		else:
			if local_save.load_world(self) and session!=null:
				session.save_authorized = true
				session.autosave_elapsed = 0.0
		save_request = 0
		save_feedback = 5.0
	else:
		save_feedback = maxf(0.0,save_feedback-_delta)
	if session==null or session.menu_state=="playing":
		player_statistics.advance(_delta,minimap.player_point(),player.driving)
	else:
		player_statistics.reset_sample()
	navigation_refresh += _delta
	if navigation_refresh>=0.5:
		navigation_refresh = 0.0
		refresh_navigation()
		if session==null or session.menu_state=="playing":
			map_exploration.reveal(minimap.player_point())
	junction_control.update_traffic(traffic)
	player.water_depth = 0.0 if player.driving else maxf(maxf(country.pond_depth_at(player.global_position),country.creek_depth_at(player.global_position)),country.pump_depth_at(player.global_position))
	country.update_pond_ripples(_delta,player.global_position,not player.driving and player.is_on_floor())
	var foot_point := Vector2(player.global_position.x,player.global_position.z)
	var foot_velocity := player.get_real_velocity()
	ambient_audio.update_steps(_delta,Vector2(foot_velocity.x,foot_velocity.z).length(),player.is_on_floor(),player.driving,footstep_surface_at(foot_point),player.water_depth,weather.snow_cover)
	ambient_audio.update_rain(_delta,weather.rain_intensity(),player.driving)
	nature_audio.update_ambience(_delta,player.global_position,world_clock.daylight,weather.wind.length(),weather.rain_intensity(),climate.temperature_c,not player.driving)
	country.update_discovery(_delta,player.global_position,not player.driving)
	player.thermal.advance(_delta,climate.temperature_c,weather.wind.length(),weather.rain_intensity(),player.driving)
	var car_point := Vector2(car.global_position.x,car.global_position.z)
	car.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover,country.driving_surface_at(car_point))
	car.set_rain_visuals(weather.rain_intensity(),_delta)
	var audio_listener := car.global_position if player.driving else player.global_position
	vehicle_audio.update_vehicle(car,_delta,car.speed,car.occupied,car.brake_lights_on,car.driving_surface,weather.wetness,audio_listener)
	for npc_car in traffic+valley_traffic:
		var surface := country.driving_surface_at(Vector2(npc_car.global_position.x,npc_car.global_position.z))
		npc_car.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover,surface)
		npc_car.set_rain_visuals(weather.rain_intensity(),_delta)
		vehicle_audio.update_vehicle(npc_car,_delta,npc_car.speed,npc_car.traffic_active,npc_car.brake_lights_on,surface,weather.wetness,audio_listener)
		npc_car.update_automatic_lights(maxf(world_clock.street_light_level,maxf(weather.state.y,weather.state.z)),world_clock.observer_position)
	var npc := nearby_pedestrian()
	nearby_name = npc.display_name if npc != null else ""
	if greeting_requested:
		greeting_requested = false
		greet_pedestrian()
	greeting_remaining = maxf(0.0,greeting_remaining-_delta)
	if greeting_remaining <= 0.0:
		greeting_message = ""
	_advance_interaction_feedback(_delta)
	if interaction_requested:
		interaction_requested = false
		if not country.activate_meridian(player.global_position,not player.driving) and not country.activate_emberwatch(player.global_position,not player.driving) and not country.read_cinder_cargo(player.global_position,not player.driving) and not country.open_cinder_gate(player.global_position,not player.driving) and not country.read_ashfall_archive(player.global_position,not player.driving) and not country.inspect_blackpine(player.global_position,not player.driving) and not country.inspect_greywater(player.global_position,not player.driving) and not country.inspect_north_station(player.global_position,not player.driving) and not country.read_west_archive(player.global_position,not player.driving) and not country.inspect_west_relay(player.global_position,not player.driving) and not country.analyze_observatory(player.global_position,not player.driving) and not country.activate_signal(player.global_position,not player.driving) and not country.open_signal_door(player.global_position,not player.driving) and not country.open_archive_panel(player.global_position,not player.driving) and not country.open_cellar_door(player.global_position,not player.driving) and not country.read_ranger_note(player.global_position,not player.driving) and not country.read_relay(player.global_position,not player.driving) and not country.read_post(player.global_position,not player.driving) and not country.read_cellar(player.global_position,not player.driving) and not country.read_archive(player.global_position,not player.driving) and not country.read_rock_cave(player.global_position,not player.driving) and not country.read_quarry_report(player.global_position,not player.driving) and not country.read_pump_receiver(player.global_position,not player.driving) and not country.read_mine_report(player.global_position,not player.driving) and not country.read_signal_record(player.global_position,not player.driving):
			interact_vehicle()
		else:
			show_interaction_feedback("")
	if not startup_check:
		return
	headless_physics_frames += 1
	if headless_physics_frames == 90:
		if not is_instance_valid(player) or not player.is_on_floor():
			push_error("RYU startup: player failed to settle")
			get_tree().quit(1)
			return
		print("RYU_STARTUP_PHYSICS_OK")
		get_tree().quit(0)

func _process(_delta: float) -> void:
	if is_instance_valid(landscape) and is_instance_valid(weather):
		landscape.update_foliage(weather.wind,weather.wind_time)
		landscape.set_snow_cover(weather.snow_cover)
		landscape.set_canopy_light(clampf(world_clock.sun.light_energy,0.0,1.0))
	_update_hud(_delta)

# Speed and map remain frame-responsive. Expensive localized text and story
# prompt composition run at most 10 Hz during ordinary gameplay.
func _update_hud(delta: float) -> void:
	if not is_instance_valid(hud) or not hud_layer.visible:
		return
	refresh_speed_panel()
	refresh_minimap()
	hud_text_elapsed += maxf(delta,0.0)
	if hud_text_elapsed>=HUD_TEXT_INTERVAL:
		hud_text_elapsed = 0.0
		_refresh_hud_text()

# Explicit refresh remains immediate, including language changes and resume.
func refresh_hud() -> void:
	if not is_instance_valid(hud):
		return
	refresh_speed_panel()
	refresh_minimap()
	hud_text_elapsed = 0.0
	_refresh_hud_text()

func _refresh_hud_text() -> void:
	if is_instance_valid(hud):
		var view_width := get_viewport().get_visible_rect().size.x
		var reserved := 180.0 if player.driving or minimap.visible else 0.0
		if touch_mode():
			reserved = maxf(reserved,160.0*touch_controls.layout_scale(get_viewport().get_visible_rect().size))
		var hud_width := maxf(120.0,minf(840.0,view_width-reserved-36.0))
		var hint := language.label("Left drag: move | Right drag: look") if touch_mode() else language.label("WASD | Shift | Space | V: FPS/TPS | Esc: menu")
		var mode := "FPS" if player.first_person else "TPS"
		if player.driving:
			mode = language.label("COCKPIT" if car.cockpit_view else "DRIVE")
			if car.road_snow>0.2:
				mode += " | "+language.label("SNOW")
			elif car.road_wetness>0.3:
				mode += " | "+language.label("WET ROAD")
			hint = language.label("WASD: drive | Space: brake | Shift: handbrake | L: lights | Q/R: indicators | H: hazards | V: view | E: exit") if not touch_mode() else language.label("Left drag: steer/drive | Right drag: look")
		else:
			if not touch_mode():
				hint += " | E: "+language.label(vehicle_interaction_key(player.global_position,true))+" | "+language.label("L: flashlight")
			if not nearby_name.is_empty() and not touch_mode():
				hint += " | "+language.label("F: greet %s") % nearby_name
		var next_text :=  "ROADS YET UNKNOWN  |  %s  |  %s  |  %s  |  %s  |  %s  |  %d FPS\n%s\n%s" % [str(ProjectSettings.get_setting("application/config/version")),world_clock.time_text(), ("%s %d | %d °C" % [language.label(climate.season),climate.season_day,roundi(climate.temperature_c)]), language.label(weather.display_text()), mode, Engine.get_frames_per_second(), hint, greeting_message if not greeting_message.is_empty() else language.label(interaction_message)]
		next_text += "\n" + ("%s | %s" % [language.label("Winter outfit" if player.thermal.outfit==2 else player.thermal.OUTFITS[player.thermal.outfit]),language.label(player.thermal.status_text())]) + " | " + language.label("Outfit" if touch_mode() else "O: outfit | F5: save | F9: load")
		if save_feedback>0.0:
			next_text += " | " + language.label(local_save.message)
		if country.can_read_ranger_note(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read ranger log" if touch_mode() else "E: read ranger log")
		if country.can_read_relay(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect relay" if touch_mode() else "E: inspect relay")
		if country.can_read_post(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect receiver" if touch_mode() else "E: inspect receiver")
		if country.can_open_cellar_door(player.global_position,not player.driving):
			next_text += "\n"+language.label("Open security door" if touch_mode() else "E: open security door")
		if country.can_read_cellar(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect transmitter" if touch_mode() else "E: inspect transmitter")
		if country.can_open_archive_panel(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect wall mechanism" if touch_mode() else "E: inspect wall mechanism")
		if country.can_read_archive(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read archive file" if touch_mode() else "E: read archive file")
		if country.can_read_rock_cave(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read field report" if touch_mode() else "E: read field report")
		if country.can_read_quarry_report(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read supervisor log" if touch_mode() else "E: read supervisor log")
		if country.can_read_pump_receiver(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect station receiver" if touch_mode() else "E: inspect station receiver")
		if country.can_open_signal_door(player.global_position,not player.driving):
			next_text += "\n"+language.label("Open signal chamber" if touch_mode() else "E: open signal chamber")
		elif not country.signal_door_open and not country.mine_report_found and not player.driving and player.global_position.distance_to(Vector3(66,-1.95,294.15))<1.8:
			next_text += "\n"+language.label("Read the inspection log first")
		if country.can_activate_meridian(player.global_position,not player.driving):
			if country.meridian_activated:
				next_text += "\n"+language.label("Read Meridian return signal" if touch_mode() else "E: read Meridian return signal")
			else:
				next_text += "\n"+language.label("Activate Meridian array" if touch_mode() else "E: activate Meridian array")
		elif not country.emberwatch_transmission_found and not player.driving and player.global_position.distance_to(country.MERIDIAN_TERMINAL)<2.3:
			next_text += "\n"+language.label("Decode the Emberwatch transmission first")
		if country.meridian_activation_running:
			next_text += "\n"+language.label("Aligning Meridian array...")+" %d%%" % roundi(100.0*country.meridian_activation_elapsed/country.MERIDIAN_ACTIVATION_DURATION)
		if country.meridian_return_remaining>0.0:
			next_text += "\n"+language.label(country.MERIDIAN_RETURN_TEXT)
		if country.can_activate_emberwatch(player.global_position,not player.driving):
			if country.emberwatch_transmission_found:
				next_text += "\n"+language.label("Read Emberwatch transmission" if touch_mode() else "E: read Emberwatch transmission")
			else:
				next_text += "\n"+language.label("Activate Emberwatch relay" if touch_mode() else "E: activate Emberwatch relay")
		elif not country.cinder_cargo_found and not player.driving and player.global_position.distance_to(country.EMBERWATCH_CONSOLE)<2.2:
			next_text += "\n"+language.label("Read the Cinder cargo record first")
		if country.emberwatch_sequence_running:
			next_text += "\n"+language.label("Decoding Emberwatch transmission...")+" %d%%" % roundi(100.0*country.emberwatch_sequence_elapsed/country.EMBERWATCH_SEQUENCE_DURATION)
		if country.emberwatch_transmission_remaining>0.0:
			next_text += "\n"+language.label(country.EMBERWATCH_TRANSMISSION_TEXT)
		if country.can_read_cinder_cargo(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read Cinder cargo record" if touch_mode() else "E: read Cinder cargo record")
		if country.cinder_cargo_remaining>0.0:
			next_text += "\n"+language.label(country.CINDER_CARGO_TEXT)
		if country.can_open_cinder_gate(player.global_position,not player.driving):
			next_text += "\n"+language.label("Open Cinder gate" if touch_mode() else "E: open Cinder gate")
		elif not country.ashfall_archive_found and not player.driving and player.global_position.distance_to(country.CINDER_GATE_CENTER)<3.4:
			next_text += "\n"+language.label("Read the Ashfall archive first")
		if country.can_read_ashfall_archive(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read Ashfall archive" if touch_mode() else "E: read Ashfall archive")
		elif not country.blackpine_transmission_found and not player.driving and player.global_position.distance_to(country.ASHFALL_ARCHIVE)<2.0:
			next_text += "\n"+language.label("Inspect the Blackpine receiver first")
		if country.ashfall_archive_remaining>0.0:
			next_text += "\n"+language.label(country.ASHFALL_ARCHIVE_TEXT)
		if country.can_inspect_blackpine(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect Blackpine receiver" if touch_mode() else "E: inspect Blackpine receiver")
		elif not country.greywater_signal_found and not player.driving and player.global_position.distance_to(country.BLACKPINE_RECEIVER)<2.0:
			next_text += "\n"+language.label("Inspect the reservoir console first")
		if country.blackpine_transmission_remaining>0.0:
			next_text += "\n"+language.label(country.BLACKPINE_TRANSMISSION_TEXT)
		if country.can_inspect_greywater(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect reservoir console" if touch_mode() else "E: inspect reservoir console")
		elif not country.north_station_found and not player.driving and player.global_position.distance_to(country.GREYWATER_CONSOLE)<2.0:
			next_text += "\n"+language.label("Inspect the forwarding station first")
		if country.greywater_signal_remaining>0.0:
			next_text += "\n"+language.label(country.GREYWATER_SIGNAL_TEXT)
		if country.can_inspect_north_station(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect forwarding station" if touch_mode() else "E: inspect forwarding station")
		if country.north_station_remaining>0.0:
			next_text += "\n"+language.label(country.NORTH_STATION_TEXT)
		if country.can_read_west_archive(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read relay archive" if touch_mode() else "E: read relay archive")
		if country.west_archive_remaining>0.0:
			next_text += "\n"+language.label(country.WEST_ARCHIVE_TEXT)
		if country.can_inspect_west_relay(player.global_position,not player.driving):
			next_text += "\n"+language.label("Inspect western relay" if touch_mode() else "E: inspect western relay")
		if country.west_relay_remaining>0.0:
			next_text += "\n"+language.label(country.WEST_RELAY_TEXT)
		if country.can_analyze_observatory(player.global_position,not player.driving):
			next_text += "\n"+language.label("Analyze signal" if touch_mode() else "E: analyze signal")
		elif not country.signal_event_done and not player.driving and player.global_position.distance_to(country.OBSERVATORY_TERMINAL)<1.9:
			next_text += "\n"+language.label("Decode the quarry signal first")
		if country.observatory_record_remaining>0.0:
			next_text += "\n"+language.label(country.OBSERVATORY_RECORD_TEXT)
		if country.can_activate_signal(player.global_position,not player.driving):
			next_text += "\n"+language.label("Activate signal console" if touch_mode() else "E: activate signal console")
		if country.signal_event_running:
			next_text += "\n"+language.label("Decoding signal...")
		if country.signal_event_remaining>0.0:
			next_text += "\n"+language.label(country.SIGNAL_EVENT_TEXT)
		if country.can_read_signal_record(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read signal record" if touch_mode() else "E: read signal record")
		if country.signal_record_remaining>0.0:
			next_text += "\n"+language.label(country.SIGNAL_RECORD_TEXT)
		if country.can_read_mine_report(player.global_position,not player.driving):
			next_text += "\n"+language.label("Read inspection log" if touch_mode() else "E: read inspection log")
		if country.mine_report_remaining>0.0:
			next_text += "\n"+language.label(country.MINE_REPORT_TEXT)
		if country.pump_receiver_remaining>0.0:
			next_text += "\n"+language.label(country.PUMP_RECEIVER_TEXT)
		if country.quarry_report_remaining>0.0:
			next_text += "\n"+language.label(country.QUARRY_REPORT_TEXT)
		if country.cave_remaining>0.0:
			next_text += "\n"+language.label(country.ROCK_CAVE_TEXT)
		if country.archive_remaining>0.0:
			next_text += "\n"+language.label(country.ARCHIVE_TEXT)
		if country.cellar_remaining>0.0:
			next_text += "\n"+language.label(country.CELLAR_TEXT)
		if country.post_remaining>0.0:
			next_text += "\n"+language.label(country.POST_TEXT)
		if country.relay_remaining>0.0:
			next_text += "\n"+language.label(country.RELAY_TEXT)
		if country.note_remaining>0.0:
			next_text += "\n"+language.label(country.RANGER_NOTE_TEXT)
		if country.discovery_remaining>0.0:
			next_text += "\n"+language.label("Location discovered")+": "+language.label(country.discovery_name)
		if waypoint_active:
			var distance := waypoint_distance()
			var destination_text := language.label("Destination reached") if distance<=3.0 else language.label("Destination: %d m") % roundi(distance)
			next_text += "\n"+destination_text
			if distance>3.0 and road_navigation.route.size()>1:
				next_text += " | "+(language.label("Road route: %d m") % roundi(road_navigation.route_length))
			if distance>3.0:
				next_text += "\n"+navigation_instruction()
		var text_changed := hud.text!=next_text
		if text_changed:
			hud.text = next_text
		if text_changed or not is_equal_approx(hud.size.x,hud_width):
			hud.size = Vector2(hud_width,0.0)

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(player):
		return
	if event is InputEventMouseMotion and player.driving and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		car.look_around(event.relative,player.look_sensitivity)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_F5,KEY_F9]:
		if event.physical_keycode==KEY_F9 and session!=null:
			session.request_load_from_game()
		else:
			save_request = 1 if event.physical_keycode==KEY_F5 else 2
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_L and not player.driving:
		player.toggle_flashlight()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_O:
		player.thermal.cycle_outfit()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F and not player.driving:
		greeting_requested = true
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and player.driving:
		if event.physical_keycode in [KEY_Q,KEY_R,KEY_H]:
			car.toggle_indicator(-1 if event.physical_keycode==KEY_Q else (1 if event.physical_keycode==KEY_R else 2))
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_L and player.driving:
		car.toggle_headlights()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V and player.driving:
		car.toggle_view()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
		interaction_requested = true
		get_viewport().set_input_as_handled()
		return

func refresh_touch_labels() -> void:
	if touch_mode():
		touch_controls.refresh_visuals(true)
