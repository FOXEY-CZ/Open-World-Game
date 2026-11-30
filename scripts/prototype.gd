extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const SurfaceDetail = preload("res://shaders/surface_detail.gdshader")
const LandscapeScript = preload("res://scripts/landscape.gd")
const CountryScript = preload("res://scripts/country_district.gd")
var country: CountryScript
const VehicleScript = preload("res://scripts/test_vehicle.gd")
const PedestrianScript = preload("res://scripts/pedestrian.gd")
const TrafficScript = preload("res://scripts/traffic_vehicle.gd")
const PoliceScript = preload("res://scripts/police_vehicle.gd")
var police: PoliceScript
var city_police: PoliceScript
var police_units: Array[PoliceScript] = []
const OfficerScript = preload("res://scripts/police_officer.gd")
var officers: Array[OfficerScript] = []
const RoadNetworkScript = preload("res://scripts/road_network.gd")
const JunctionControlScript = preload("res://scripts/junction_control.gd")
const TrafficSignsScript = preload("res://scripts/traffic_signs.gd")
const WorldClockScript = preload("res://scripts/world_clock.gd")
const WeatherScript = preload("res://scripts/weather.gd")
const ClimateScript = preload("res://scripts/climate.gd")
const LocalSaveScript = preload("res://scripts/local_save.gd")
var local_save := LocalSaveScript.new()
const EconomyScript = preload("res://scripts/local_economy.gd")
var economy := EconomyScript.new()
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
var garden_shrub_meshes: Dictionary = {}
var main_garden_batches: Node3D
var world_clock: WorldClockScript
var junction_control: JunctionControlScript
var traffic_signs: TrafficSignsScript
var road_network: RoadNetworkScript
var traffic: Array[TrafficScript] = []
var pedestrians: Array[PedestrianScript] = []
var npc_detail_quality := 2
var npc_detail_elapsed := 0.25
var greeting_message := ""
var greeting_remaining := 0.0
var greeting_requested := false
var nearby_name := ""
var car: VehicleScript
const FLEET_SPAWNS := {"starter":Vector3(7.25,0.02,18.0),"sport":Vector3(20.0,0.02,70.0),"trail":Vector3(32.4,0.02,70.0)}
const FLEET_PROFILES := {"starter":"standard","sport":"sport","trail":"trail"}
var fleet: Dictionary = {}
var active_vehicle_id := "starter"
var tracked_vehicle_id := ""
var tracked_place_id := ""
var suggested_place_id := ""
const RACE_LIMIT := 20.0
const CITY_RACE_LIMIT := 50.0
const CITY_DUEL_LIMIT := 85.0 # All-weather cap; solo records remain at 50 s.
var race_city := false
const DUEL_REWARD := 50
const DUEL_LEVELS := {"easy":{"speed":9.0,"reward":35},"normal":{"speed":12.0,"reward":50},"hard":{"speed":16.0,"reward":75}}
var duel_level := "normal"
const RivalScript = preload("res://scripts/race_rival.gd")
var race_rival: RivalScript
var race_duel := false
var race_countdown := 0.0
var duel_result_time := 0.0
var duel_result_rival_time := 0.0
var duel_result_reward := 0
var duel_result_won := false
var duel_result_city := false
var race_active := false
var race_index := 0
var race_elapsed := 0.0
var race_vehicle := ""
var race_previous_position := Vector3.ZERO
var race_result := ""
var race_feedback := 0.0
const PublicMapScript = preload("res://scripts/public_map.gd")
var custom_waypoint_active := false
var custom_waypoint := Vector2.ZERO
const TAXI_PICKUP := Vector3(12,0,120)
const TAXI_DROPOFF := Vector3(-64,0,43)
const TAXI_SERVICE := Vector3(8,0,69)
const TAXI_POINTS := {"rest_town":[TAXI_PICKUP,TAXI_DROPOFF],"town_service":[TAXI_DROPOFF,TAXI_SERVICE],"service_rest":[TAXI_SERVICE,TAXI_PICKUP]}
const TAXI_WAIT_POINTS := {"rest_town":Vector3(14.5,0,120),"town_service":Vector3(-64,0,39.5),"service_rest":Vector3(8,0,71.5)}
var taxi_passenger: Node3D
var taxi_passenger_style := ""
const TAXI_ANIMATION_DURATION := 1.4
var taxi_animation_kind := 0 # 1 boarding, 2 exiting
var taxi_animation_elapsed := 0.0
var taxi_animation_origin := Vector3.ZERO
var taxi_animation_side := Vector3.ZERO
var taxi_animation_seat := Vector3.ZERO
var taxi_animation_car_origin := Vector3.ZERO
var taxi_animation_yaw := 0.0
const TAXI_COLORS := {"rest_town":["#496e7a","#cba48b"],"town_service":["#875b42","#8a624b"],"service_rest":["#687950","#e0b59b"]}
var destination_dwell := 0.0
var arrival_notice_remaining := 0.0
const ARRIVAL_RADIUS := 3.0
const ARRIVAL_DWELL := 1.0
const PUBLIC_DESTINATIONS := {
	"fuel":{"label":"Pineway Service","point":Vector3(10.4,0,80)},
	"dealer":{"label":"Pineway Auto Sales","point":CountryScript.DEALER_POINT},
	"workshop":{"label":"Pineway Workshop","point":Vector3(44,0,90.5)},
	"farm":{"label":"Alder Farm","point":CountryScript.FARM_BOARD},
	"market":{"label":"Cedar Glen Market","point":Vector3(-99,2.4,26)},
	"race_pineway":{"label":"Pineway Time Trial","point":CountryScript.RACE_START},
	"race_city":{"label":"City Circuit","point":CountryScript.CITY_RACE_START}
}
const VEHICLE_PRICES := {"sport":180,"trail":240}
var owned_vehicles := {"starter":true,"sport":false,"trail":false}
var stolen_vehicles := {"sport":false,"trail":false}
var wanted_level := 0
var wanted_remaining := 0.0
const ARREST_SECONDS := 4.0
var arrest_progress := 0.0
var interaction_message := ""
var interaction_requested := false
var player: PlayerScript
var hud: Label
var navigation_panel: Panel
var navigation_label: Label
var dialogue_panel: Panel
var dialogue_label: Label
const MinimapScript = preload("res://scripts/minimap.gd")
const PublicRoadRouter = preload("res://scripts/public_road_router.gd")
var road_router := PublicRoadRouter.new()
const ROAD_APPROACHES := {"fuel":Vector2(0,69),"dealer":Vector2(0,69),"workshop":Vector2(0,91),"farm":Vector2(0,68),"market":Vector2(-104,26),"race_pineway":Vector2(0,58),"race_city":Vector2(0,25)}
var minimap: MinimapScript
var minimap_enabled := true
var navigation_marker: Label3D
const MARKER_RANGE := 65.0
var hud_layer: CanvasLayer
var move_finger := -1
var look_finger := -1
var move_origin := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var materials: Dictionary = {}
var box_meshes: Dictionary = {}
var infill_homes: Array[Dictionary] = []
var infill_garden_root: Node3D
var gable_meshes: Dictionary = {}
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
	for key in FLEET_SPAWNS:
		var id: String = key
		var owned := VehicleScript.new()
		owned.name = "TestCar" if id=="starter" else "Owned_"+id
		owned.position = FLEET_SPAWNS[id]
		owned.vehicle_profile = FLEET_PROFILES[id]
		add_child(owned)
		fleet[id] = owned
	car = fleet[active_vehicle_id]
	race_rival = RivalScript.new()
	race_rival.name = "PinewayRival"
	add_child(race_rival)
	_spawn_pedestrians()
	_spawn_traffic()
	_spawn_police()
	junction_control = JunctionControlScript.new()
	junction_control.name = "JunctionControl"
	junction_control.configure(road_network.junctions)
	add_child(junction_control)
	traffic_signs = TrafficSignsScript.new()
	traffic_signs.name = "TrafficSigns"
	add_child(traffic_signs)
	traffic_signs.build_street_posts(road_network)
	road_router.configure(self)
	_build_taxi_passenger()
	_build_hud()
	startup_check = "--verify-startup" in OS.get_cmdline_user_args()
	if startup_check:
		print("RYU_STARTUP_READY")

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
			elif color in [Color("#b4b2a1"), Color("#a18b78"), Color("#d0c8b7"), Color("#779090"), Color("#8eaaa0"), Color("#c0ab91")]:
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
			materials[color] = mat
	return materials[color]

func _shared_box_mesh(s: Vector3, color: Color) -> BoxMesh:
	var key := "%s|%s" % [str(s), color.to_html()]
	if not box_meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = s
		mesh.material = _material(color)
		box_meshes[key] = mesh
	return box_meshes[key]

func _box(p: Vector3, s: Vector3, color: Color, solid: bool = false, rotation_y: float = 0.0) -> MeshInstance3D:
	var root := Node3D.new()
	root.position = p
	root.rotation.y = rotation_y
	add_child(root)
	var instance := MeshInstance3D.new()
	# Reuse identical mesh resources; collision shapes remain per solid object.
	instance.mesh = _shared_box_mesh(s,color)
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
	road_network.build(_box)
	for i in range(4):
		var z: float = -31.0 + i * 19.0
		_house(Vector3(-15, 0, z), Color("#b4b2a1") if i % 2 == 0 else Color("#a18b78"), 1, i % 3)
		_house(Vector3(15, 0, z + 4), Color("#d0c8b7") if i % 2 == 0 else Color("#779090"), -1, (i + 1) % 3)
	# New outer residential blocks front onto the parallel side streets.
	for side in [-1,1]:
		for i in range(3):
			var z: float = -24.0+24.0*i
			_house(Vector3(side*51.0,0,z),Color("#d0c8b7") if i==1 else Color("#a18b78"),-side,(i+1)%3)
	# Four compact infill homes face the side streets, not the existing back gardens.
	for side in [-1,1]:
		for z in [-20.0,20.0]:
			var center := Vector3(float(side)*26.5,0,float(z))
			var first_child := get_child_count()
			var first_window: int = world_clock.window_count
			_house(center,Color("#8eaaa0") if side<0 else Color("#c0ab91"),side,2 if z<0.0 else 0,1.5,true)
			var mesh_count := 0
			var static_count := 0
			for child_index in range(first_child,get_child_count()):
				var child := get_child(child_index)
				if child is MeshInstance3D:
					mesh_count += 1
				mesh_count += child.find_children("*","MeshInstance3D",true,false).size()
				if child is StaticBody3D:
					static_count += 1
				static_count += child.find_children("*","StaticBody3D",true,false).size()
			infill_homes[-1]["meshes"] = mesh_count
			infill_homes[-1]["static_bodies"] = static_count
			infill_homes[-1]["windows"] = world_clock.window_count-first_window
	landscape = LandscapeScript.new()
	landscape.name = "Landscape"
	add_child(landscape)
	_build_street_details()
	_build_infill_gardens()
	# Preserve the north boundary; south opens into the next district.
	_box(Vector3(0,0.8,-49.5),Vector3(160,1.7,0.25),Color("#70746a"),true)
	for side in [-1,1]:
		_box(Vector3(side*43.0,0.8,49.5),Vector3(74,1.7,0.25),Color("#70746a"),true)
	country = CountryScript.new()
	country.name = "CountryDistrict"
	add_child(country)
	country.build(self)
	_box(Vector3(79.5,0.8,0),Vector3(0.25,1.7,100),Color("#70746a"),true)
	_box(Vector3(-79.5,0.8,-5.5),Vector3(0.25,1.7,89),Color("#70746a"),true)
	_box(Vector3(-79.5,0.8,48.5),Vector3(0.25,1.7,3),Color("#70746a"),true)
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
	var main_shrub_transforms: Array[Array] = [[],[],[],[]]
	for i in range(4):
		var z: float = -31.0 + i * 19.0
		_front_garden(Vector3(-8.1, 0, z), 1,main_shrub_transforms)
		_front_garden(Vector3(8.1, 0, z + 4), -1,main_shrub_transforms)
	main_garden_batches = Node3D.new()
	main_garden_batches.name = "MainGardenShrubs"
	add_child(main_garden_batches)
	for batch_index in range(4):
		var color := Color("#536944") if batch_index%2==0 else Color("#40563d")
		_add_garden_shrub_batch(main_garden_batches,"Shrubs_%d" % batch_index,color,main_shrub_transforms[batch_index])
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

# Eight side planting beds on private plots; leave the narrow front strip and
# the NPC sidewalk unobstructed. Reuse existing seasonal shrub materials.
func _build_infill_gardens() -> void:
	infill_garden_root = Node3D.new()
	infill_garden_root.name = "InfillGardens"
	add_child(infill_garden_root)
	var shrubs: Array[Array] = [[],[]]
	var soil := _shared_box_mesh(Vector3(2.4,0.04,1.65),Color("#655645"))
	for home in infill_homes:
		var center: Vector3 = home.center
		var side: float = float(home.facing)
		for offset in [-8.0,8.0]:
			var bed_center := Vector3(side*29.6,0.02,center.z+float(offset))
			var bed := MeshInstance3D.new()
			bed.name = "Bed_%d" % infill_garden_root.get_child_count()
			bed.mesh = soil
			bed.position = bed_center
			infill_garden_root.add_child(bed)
			for i in range(3):
				var scale := 0.88+0.12*float((i+int(center.z>0.0))%3)
				var at := bed_center+Vector3(-0.74+0.74*i,0.02+0.28*scale,0)
				var variant := (i+int(offset>0.0))%2
				shrubs[variant].append(Transform3D(Basis(Vector3.UP,0.3*float(i)).scaled(Vector3.ONE*scale),at))
	for variant in range(2):
		var color := Color("#536944") if variant==0 else Color("#40563d")
		_add_garden_shrub_batch(infill_garden_root,"Shrubs_%d" % variant,color,shrubs[variant])

func _garden_shrub_mesh(color: Color) -> SphereMesh:
	if not garden_shrub_meshes.has(color):
		var mesh := SphereMesh.new()
		mesh.radius = 0.34
		mesh.height = 0.56
		mesh.radial_segments = 8
		mesh.rings = 4
		if not shrub_materials.has(color):
			shrub_materials[color] = landscape.foliage_material(color) if landscape != null else _material(color)
		mesh.material = shrub_materials[color]
		garden_shrub_meshes[color] = mesh
	return garden_shrub_meshes[color]

func _add_garden_shrub_batch(parent: Node3D, batch_name: String, color: Color, transforms: Array) -> void:
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = _garden_shrub_mesh(color)
	group.instance_count = transforms.size()
	for i in range(group.instance_count):
		group.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = batch_name
	node.multimesh = group
	parent.add_child(node)

func _front_garden(p: Vector3, facing: int, transforms: Array[Array]) -> void:
	# Paired planting beds flank the entrance; no fence blocks the path.
	for offset in [-3.4, 3.4]:
		var center: Vector3 = p + Vector3(-facing * 0.65, 0, offset)
		_box(center + Vector3(0, 0.02, 0), Vector3(1.0, 0.04, 2.8), Color("#655645"))
		for j in range(3):
			var batch_index := (0 if p.x<0.0 else 2)+j%2
			transforms[batch_index].append(Transform3D(Basis.IDENTITY,center+Vector3(0,0.28,-0.82+j*0.82)))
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

func _house(p: Vector3, wall: Color, facing: int, style: int, walkway_length: float = 3.9, infill: bool = false) -> void:
	# Three related fixed architectural types; retain the footprint for physics tests.
	var extra: float = 2.8 if style == 1 else 0.0
	var height := 3.4 + extra
	var roof_color := Color("#3d4247") if style == 2 else Color("#56514e")
	var trim := Color("#dedad1") if style != 2 else Color("#3c464a")
	var wall_mesh := _box(p + Vector3(0, height * 0.5, 0), Vector3(10, height, 12), wall, true)
	_box(p + Vector3(0, 0.18, 0), Vector3(10.2, 0.36, 12.2), Color("#77746d"))
	_box(p + Vector3(0, height + 0.10, 0), Vector3(10.5, 0.24, 12.5), roof_color)
	for j in [-1, 1]:
		var roof := MeshInstance3D.new()
		roof.mesh = _shared_box_mesh(Vector3(5.55,0.18,12.6),roof_color)
		roof.position = p + Vector3(j * 2.64, 4.35 + extra, 0)
		roof.rotation.z = -j * 0.31
		add_child(roof)
	_gable(p + Vector3(0, extra, 0), -6.03, wall)
	_gable(p + Vector3(0, extra, 0), 6.03, wall)
	_box(p + Vector3(0, 5.20 + extra, 0), Vector3(0.18, 0.16, 12.65), roof_color)
	for j in [-1, 1]:
		_box(p + Vector3(j * 5.36, 3.52 + extra, 0), Vector3(0.14, 0.15, 12.7), roof_color)
		# Gutters and downpipes.
		_box(p + Vector3(j * 5.12, height * 0.5, 5.65), Vector3(0.085, height, 0.085), roof_color)
		# Windows on both long facades, with a different layout on the rear.
		for offset in [-3.6, 3.6]:
			_window_x(p + Vector3(j * 5.025, 1.85, offset), j, trim)
			if style == 1:
				_window_x(p + Vector3(j * 5.025, 4.62, offset), j, trim)
		if j != facing:
			_window_x(p + Vector3(j * 5.025, 1.85, 0), j, trim)
	var front: float = p.x + facing * 5.025
	_box(Vector3(front, p.y + 1.12, p.z), Vector3(0.12, 2.24, 1.16), trim)
	_box(Vector3(front + facing * 0.075, p.y + 1.08, p.z), Vector3(0.09, 2.08, 0.96), Color("#493c32"))
	_box(Vector3(front + facing * 0.14, p.y + 1.05, p.z + 0.33), Vector3(0.045, 0.055, 0.16), Color("#b1a695"))
	# Small canopy over the front entrance.
	_box(Vector3(front + facing * 0.53, p.y + 2.42, p.z), Vector3(1.25, 0.16, 1.75), roof_color)
	_box(Vector3(front + facing * 0.38, p.y + 2.27, p.z - 0.67), Vector3(0.83, 0.11, 0.09), trim)
	_box(Vector3(front + facing * 0.38, p.y + 2.27, p.z + 0.67), Vector3(0.83, 0.11, 0.09), trim)
	# Connected walkway, staying flush with the ground for the current controller.
	var walkway := _box(Vector3(front + facing * walkway_length*0.5, p.y + 0.009, p.z), Vector3(walkway_length, 0.018, 1.65), Color("#a5a29a"))
	if infill:
		infill_homes.append({"center":p,"facing":facing,"wall":wall_mesh,"walkway":walkway})
	# Chimney on the roof, with contrasting cap.
	_box(p + Vector3(1.3, 5.05 + extra, -3.1), Vector3(0.65, 1.7, 0.64), Color("#87695b"))
	_box(p + Vector3(1.3, 5.94 + extra, -3.1), Vector3(0.82, 0.12, 0.81), roof_color)
	for offset in [-3.1, 3.1]:
		_window_z(p + Vector3(offset, 1.85, -6.025), -1, trim)
		_window_z(p + Vector3(offset, 1.85, 6.025), 1, trim)
	if style == 2:
		# Timber-style trim on the Scandinavian-inspired variant.
		for offset in [-5.7, -1.5, 1.5, 5.7]:
			_box(Vector3(front + facing * 0.035, p.y + 1.89, p.z + offset), Vector3(0.045, 2.93, 0.12), trim)

func _window_x(at: Vector3, facing: int, trim: Color) -> void:
	_box(at, Vector3(0.12, 1.44, 1.8), trim)
	_box(at + Vector3(facing * 0.08, 0, 0), Vector3(0.08, 1.22, 1.56), Color("#43555f")).material_override = world_clock.window_material_for(at)
	_box(at + Vector3(facing * 0.14, 0, 0), Vector3(0.07, 1.28, 0.075), trim)
	_box(at + Vector3(facing * 0.14, 0.16, 0), Vector3(0.07, 0.065, 1.59), trim)
	_box(at + Vector3(facing * 0.10, -0.75, 0), Vector3(0.30, 0.09, 1.95), trim)

func _window_z(at: Vector3, facing: int, trim: Color) -> void:
	_box(at, Vector3(1.8, 1.44, 0.12), trim)
	_box(at + Vector3(0, 0, facing * 0.08), Vector3(1.56, 1.22, 0.08), Color("#43555f")).material_override = world_clock.window_material_for(at)
	_box(at + Vector3(0, 0, facing * 0.14), Vector3(0.075, 1.28, 0.07), trim)
	_box(at + Vector3(0, 0.16, facing * 0.14), Vector3(1.59, 0.065, 0.07), trim)
	_box(at + Vector3(0, -0.75, facing * 0.10), Vector3(1.95, 0.09, 0.30), trim)

func _gable(p: Vector3, z: float, color: Color) -> void:
	var key := "%s|%s" % [str(z),color.to_html()]
	if not gable_meshes.has(key):
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var a := Vector3(-5.0, 3.60, z)
		var b := Vector3(5.0, 3.60, z)
		var c := Vector3(0, 5.10, z)
		for vertex in [a, b, c, c, b, a]:
			surface.add_vertex(vertex)
		surface.generate_normals()
		surface.set_material(_material(color))
		gable_meshes[key] = surface.commit()
	var instance := MeshInstance3D.new()
	instance.mesh = gable_meshes[key]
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
	var rural := TrafficScript.new()
	rural.name = "Traffic_2"
	rural.traffic_id = "t003"
	rural.body_color = Color("#54776d")
	rural.cruise_speed = 5.2
	rural.uses_city_junctions = false
	rural.follow_terrain_visual = true
	rural.route = country.cedar_traffic_route()
	rural.position = Vector3(-102.5,2.47,24)
	traffic_root.add_child(rural)
	traffic.append(rural)

func _spawn_police() -> void:
	# Two opposing lanes connected by rounded ends, inside the existing 8 m road.
	var route := Curve3D.new()
	route.bake_interval = 0.15
	route.add_point(Vector3(2,0.02,55))
	route.add_point(Vector3(2,0.02,153))
	for i in range(1,13):
		var a := float(i)*PI/12.0
		route.add_point(Vector3(2*cos(a),0.02,153+2*sin(a)))
	route.add_point(Vector3(-2,0.02,55))
	for i in range(1,13):
		var a := PI+float(i)*PI/12.0
		route.add_point(Vector3(2*cos(a),0.02,55+2*sin(a)))
	police = PoliceScript.new()
	police.name = "PinewayPolice"
	police.traffic_id = "police001"
	police.uses_city_junctions = false
	police.route = route
	police.position = Vector3(2,0.02,112)
	add_child(police)
	police_units.append(police)
	city_police = PoliceScript.new()
	city_police.name = "CityPolice"
	city_police.traffic_id = "police002"
	city_police.uses_city_junctions = false
	var ids: Array[String] = ["north_main","north_east","south_east","south_main"]
	city_police.route = road_network.lane_loop(ids)
	city_police.dispatch_points = [Vector3(36,0.02,-20),Vector3(-2,0.02,0),Vector3(18,0.02,41)]
	city_police.position = Vector3(36,0.02,-20)
	add_child(city_police)
	police_units.append(city_police)
	for unit in police_units:
		var officer := OfficerScript.new()
		officer.name = "Officer_"+unit.traffic_id
		officer.unit = unit
		add_child(officer)
		officers.append(officer)

func retire_police() -> void:
	for officer in officers:
		officer.retire()
	for unit in police_units:
		unit.deactivate()

func active_police_count() -> int:
	var count := 0
	for unit in police_units:
		if unit.pursuit_active:
			count += 1
	return count

func any_police_contact() -> bool:
	for officer in officers:
		if officer.deployed and officer.has_contact:
			return true
	for unit in police_units:
		if unit.pursuit_active and unit.has_contact:
			return true
	return false

func update_police(delta: float) -> void:
	if wanted_level==0:
		arrest_progress = 0.0
		if active_police_count()>0:
			retire_police()
		return
	var target: Vector3 = car.global_position if player.driving else player.global_position
	for unit in police_units:
		if not unit.pursuit_active:
			var coverage := absf(target.x)<=38.0 and target.z>=48.0 and target.z<=164.0 if unit==police else absf(target.x)<=43.0 and target.z>=-48.0 and target.z<=48.0
			# Reinforcements may respond from the neighboring district at level two.
			if wanted_level>=2 and absf(target.x)<=38.0 and target.z>=35.0 and target.z<=65.0:
				coverage = true
			if not coverage or not unit.deploy(target):
				continue
		unit.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover,"asphalt")
		unit.set_rain_visuals(weather.rain_intensity(),delta)
		unit.update_automatic_lights(maxf(world_clock.street_light_level,maxf(weather.state.y,weather.state.z)),world_clock.observer_position)
		unit.observe_target(target,police_can_see(target,unit),wanted_level,delta)
	update_officers(target,delta)
	advance_arrest(delta)

func officer_can_see(officer: OfficerScript,target: Vector3) -> bool:
	if not officer.deployed or officer.global_position.distance_to(target)>22.0:
		return false
	var ray := PhysicsRayQueryParameters3D.create(officer.global_position+Vector3.UP,target+Vector3.UP,1)
	var excluded: Array[RID] = [player.get_rid(),officer.get_rid(),officer.unit.get_rid()]
	for key in fleet:
		excluded.append(fleet[key].get_rid())
	ray.exclude = excluded
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func deploy_officer(officer: OfficerScript,target: Vector3) -> bool:
	if officer.deployed or not officer.unit.pursuit_active or absf(officer.unit.speed)>0.8:
		return false
	var shape := CapsuleShape3D.new()
	shape.radius = 0.29
	shape.height = 1.8
	for side in [-1.0,1.0]:
		var point := local_save._player_ground_position(officer.unit.to_global(Vector3(side*1.65,0.04,0.0)),self)
		if absf(point.y-officer.unit.global_position.y)>0.6:
			continue
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = shape
		query.transform = Transform3D(Basis.IDENTITY,point+Vector3(0,0.93,0))
		query.collision_mask = 7
		query.exclude = [officer.get_rid()]
		if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			continue
		officer.deploy(point,target)
		return true
	return false

func update_officers(target: Vector3,delta: float) -> void:
	for officer in officers:
		var unit: PoliceScript = officer.unit
		if not unit.pursuit_active:
			officer.retire()
			continue
		if not officer.deployed:
			if not player.driving and unit.has_contact and absf(unit.speed)<=0.8 and target.distance_to(unit.global_position)<14.0:
				officer.exit_wait += maxf(delta,0.0)
				if officer.exit_wait>=0.8:
					deploy_officer(officer,target)
			else:
				officer.exit_wait = 0.0
		if officer.deployed:
			unit.cruise_speed = 0.0
			officer.observe(target,officer_can_see(officer,target),player.driving or target.distance_to(unit.global_position)>32.0)

func active_officer_count() -> int:
	var count := 0
	for officer in officers:
		if officer.deployed:
			count += 1
	return count

func nearby_detaining_officer(max_distance: float = 3.0, contact_required: bool = false) -> OfficerScript:
	if wanted_level<=0 or player.driving:
		return null
	for officer in officers:
		if officer.deployed and not officer.returning and (not contact_required or officer.has_contact) and officer.global_position.distance_to(player.global_position)<=max_distance and absf(officer.global_position.y-player.global_position.y)<1.2 and officer_can_see(officer,player.global_position):
			return officer
	return null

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
	# Residents share the lightweight avatar kit, but have local terrain and routines.
	var residents := [
		["p005","Casey Brooks","Resident",Color("#587568"),Color("#3c4651"),Color("#c59b7e"),Color("#493b32"),1.25,-113.5,8.0,36.0,10.0,7.0,19.0],
		["p006","Taylor Bennett","Resident",Color("#8b644e"),Color("#414449"),Color("#a77f65"),Color("#302c29"),1.35,-96.5,8.0,34.0,32.0,8.0,20.0]
	]
	for profile in residents:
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
		npc.rural_resident = true
		npc.day_start_hour = profile[12]
		npc.day_end_hour = profile[13]
		var x: float = profile[8]
		var low: float = profile[9]
		var high: float = profile[10]
		var home_z: float = profile[11]
		npc.route = [Vector3(x,country.cedar_glen_height(x,low),low),Vector3(x,country.cedar_glen_height(x,high),high)]
		npc.home_point = Vector3(x,country.cedar_glen_height(x,home_z),home_z)
		var spawn_z := lerpf(low,high,0.25)
		npc.position = Vector3(x,country.cedar_glen_height(x,spawn_z)+0.05,spawn_z)
		population.add_child(npc)
		pedestrians.append(npc)
	var clerk := PedestrianScript.new()
	clerk.name = "p007"
	clerk.identity_id = "p007"
	clerk.display_name = "Jordan Ellis"
	clerk.occupation = "Shopkeeper"
	clerk.jacket_color = Color("#526b85")
	clerk.trouser_color = Color("#44484b")
	clerk.skin_color = Color("#b58e71")
	clerk.hair_color = Color("#4b3b32")
	clerk.rural_resident = true
	clerk.stationary_clerk = true
	clerk.home_point = country.CEDAR_MARKET_KEEPER
	clerk.position = clerk.home_point
	clerk.rotation.y = PI/2.0
	clerk.route = [clerk.home_point,clerk.home_point]
	population.add_child(clerk)
	pedestrians.append(clerk)
	# Additional independent residents on the existing outer street sidewalks.
	var outer_profiles := [
		["p008","Drew Parker","Gardener","#67794e","#494d40","#a88165","#483c32",1.20,-43.05,-34.0,-7.0,-31.0,6.0,18.0,1],
		["p009","Avery Stone","Student","#a45c47","#384759","#d1aa8c","#825a3c",1.58,-32.95,7.0,34.0,30.0,8.0,21.0,2],
		["p010","Sam Carter","Postal worker","#4e6482","#303c4b","#93694f","#302b2a",1.48,43.05,-34.0,-7.0,-30.0,7.0,17.0,1],
		["p011","Riley Hayes","Resident","#897766","#4c5362","#b99579","#5b4435",1.10,32.95,7.0,34.0,29.0,9.0,20.0,0],
		["p012","Quinn Foster","Jogger","#be8144","#333d43","#d0a68a","#45362c",2.35,-43.05,7.0,34.0,11.0,6.0,19.0,2],
		["p013","Skyler Lane","Technician","#637d78","#41464e","#98765a","#342e2a",1.38,43.05,7.0,34.0,31.0,8.0,22.0,0]
	]
	for profile in outer_profiles:
		var resident := PedestrianScript.new()
		resident.name = profile[0]
		resident.identity_id = profile[0]
		resident.display_name = profile[1]
		resident.occupation = profile[2]
		resident.jacket_color = Color(profile[3])
		resident.trouser_color = Color(profile[4])
		resident.skin_color = Color(profile[5])
		resident.hair_color = Color(profile[6])
		resident.walking_speed = profile[7]
		resident.has_daily_schedule = true
		resident.day_start_hour = profile[12]
		resident.day_end_hour = profile[13]
		resident.accessory_style = profile[14]
		var x: float = profile[8]
		var low: float = profile[9]
		var high: float = profile[10]
		resident.route = [Vector3(x,0.02,low),Vector3(x,0.02,high)]
		resident.home_point = Vector3(x,0.02,float(profile[11]))
		resident.position = Vector3(x,0.05,lerpf(low,high,0.32))
		population.add_child(resident)
		pedestrians.append(resident)
	var service_clerk := PedestrianScript.new()
	service_clerk.name = "p014"
	service_clerk.identity_id = "p014"
	service_clerk.display_name = "Cameron Blake"
	service_clerk.occupation = "Service clerk"
	service_clerk.jacket_color = Color("#36594e")
	service_clerk.trouser_color = Color("#343c49")
	service_clerk.stationary_clerk = true
	service_clerk.home_point = country.SERVICE_SHOP_KEEPER
	service_clerk.position = service_clerk.home_point
	service_clerk.route = [service_clerk.home_point,service_clerk.home_point]
	population.add_child(service_clerk)
	pedestrians.append(service_clerk)
	var mechanic := PedestrianScript.new()
	mechanic.name = "p015"
	mechanic.identity_id = "p015"
	mechanic.display_name = "Logan Miller"
	mechanic.occupation = "Workshop mechanic"
	mechanic.jacket_color = Color("#354758")
	mechanic.trouser_color = Color("#333b41")
	mechanic.hair_color = Color("#44372e")
	mechanic.accessory_style = 1
	mechanic.stationary_clerk = true
	mechanic.home_point = country.WORKSHOP_MECHANIC
	mechanic.position = mechanic.home_point
	mechanic.rotation.y = -PI/2.0
	mechanic.route = [mechanic.home_point,mechanic.home_point]
	population.add_child(mechanic)
	pedestrians.append(mechanic)

func set_npc_detail_quality(value: int) -> void:
	npc_detail_quality = clampi(value,0,2)
	npc_detail_elapsed = 0.25

func update_npc_detail(delta: float) -> void:
	npc_detail_elapsed += maxf(delta,0.0)
	if npc_detail_elapsed<0.25:
		return
	npc_detail_elapsed = 0.0
	var observer: Vector3 = car.global_position if player.driving else player.global_position
	for resident in pedestrians:
		resident.set_detail_distance(resident.global_position.distance_to(observer),npc_detail_quality)

func nearby_pedestrian() -> PedestrianScript:
	if player.driving:
		return null
	var closest: PedestrianScript = null
	var best := 2.4
	for npc in pedestrians:
		var distance := player.global_position.distance_to(npc.global_position)
		if distance < best:
			var query := PhysicsRayQueryParameters3D.create(player.global_position+Vector3.UP*1.35,npc.global_position+Vector3.UP*1.35,1,[player.get_rid()])
			if get_world_3d().direct_space_state.intersect_ray(query).is_empty():
				closest = npc
				best = distance
	return closest

const PAINT_PRICE := 25
const ENGINE_PRICE := 90
const BRAKE_PRICE := 65
const WHEEL_PRICES := {"factory":15,"sport":35,"trail":45}
const BODY_PRICES := {"spoiler":30,"bumper":40,"skirts":25}

func toggle_vehicle_body_part(id: String) -> bool:
	if session==null or session.menu_state!="workshop_body" or not can_use_workshop() or not BODY_PRICES.has(id):
		return false
	var installing: bool = not car.body_upgrades[id]
	var price := int(BODY_PRICES[id]) if installing else 0
	if economy.cash<price or not car.set_body_part(id,installing):
		return false
	economy.cash -= price
	return true

func buy_engine_upgrade() -> bool:
	if session==null or session.menu_state!="workshop_tuning" or not can_use_workshop() or car.engine_upgrade or economy.cash<ENGINE_PRICE:
		return false
	if not car.set_engine_upgrade(true):
		return false
	economy.cash -= ENGINE_PRICE
	return true

func restore_factory_engine() -> bool:
	if session==null or session.menu_state!="workshop_tuning" or not can_use_workshop() or not car.engine_upgrade:
		return false
	return car.set_engine_upgrade(false)

func toggle_vehicle_brakes() -> bool:
	if session==null or session.menu_state!="workshop_tuning" or not can_use_workshop():
		return false
	var installing: bool = not car.brake_upgrade
	var price := BRAKE_PRICE if installing else 0
	if economy.cash<price or not car.set_brake_upgrade(installing):
		return false
	economy.cash -= price
	return true

func buy_vehicle_wheels(id: String) -> bool:
	if session==null or session.menu_state!="workshop_tuning" or not can_use_workshop() or not WHEEL_PRICES.has(id) or id==car.wheel_style:
		return false
	var price := int(WHEEL_PRICES[id])
	if economy.cash<price or not car.set_wheel_style(id):
		return false
	economy.cash -= price
	return true

func can_use_workshop() -> bool:
	var p: Vector3 = car.global_position
	return player.driving and bool(owned_vehicles.get(active_vehicle_id,false)) and absf(car.speed)<0.2 and absf(p.y)<0.6 and country.WORKSHOP_BAY.has_point(Vector2(p.x,p.z))

func open_workshop() -> bool:
	if session==null or session.menu_state!="playing" or not can_use_workshop():
		return false
	session.show_workshop()
	return true

func buy_vehicle_paint(id: String) -> bool:
	if session==null or session.menu_state!="workshop_paint" or not can_use_workshop() or not car.PAINT_COLORS.has(id) or id==car.paint_id or economy.cash<PAINT_PRICE:
		return false
	if not car.set_paint(id):
		return false
	economy.cash -= PAINT_PRICE
	return true

func can_refuel() -> bool:
	return player.driving and bool(owned_vehicles.get(active_vehicle_id,false)) and absf(car.speed)<0.2 and country.is_fuel_bay(car.global_position)

func fuel_quote(amount: float) -> int:
	if amount!=25.0 and amount!=100.0:
		return 0
	var added := minf(amount,maxf(0.0,100.0-car.fuel))
	return ceili(added*0.4) if added>0.001 else 0

func open_fuel_station() -> bool:
	if session==null or session.menu_state!="playing" or not can_refuel():
		return false
	session.show_fuel_station()
	return true

func buy_fuel(amount: float) -> bool:
	if session==null or session.menu_state!="fuel_station" or not can_refuel():
		return false
	var cost := fuel_quote(amount)
	if cost<=0 or economy.cash<cost:
		return false
	economy.cash -= cost
	car.fuel = minf(100.0,car.fuel+amount)
	return true

func repair_quote() -> int:
	return ceili(maxf(0.0,100.0-car.condition)*0.6) if car.condition<99.999 else 0

func buy_vehicle_repair() -> bool:
	if session==null:
		return false
	var at_service: bool = session.menu_state=="fuel_station" and can_refuel()
	var at_workshop: bool = session.menu_state=="workshop" and can_use_workshop()
	if not at_service and not at_workshop:
		return false
	var cost := repair_quote()
	if cost<=0 or economy.cash<cost:
		return false
	economy.cash -= cost
	car.condition = 100.0
	return true

func owns_vehicle_profile(id: String) -> bool:
	if id=="standard":
		return true
	return bool(owned_vehicles.get(id,false))

func can_trade_at_dealership() -> bool:
	return not player.driving and player.global_position.distance_to(country.DEALER_POINT)<2.1

func open_dealership() -> bool:
	if session==null or session.menu_state!="playing" or not can_trade_at_dealership():
		return false
	session.show_dealership()
	return true

func can_purchase_vehicle(id: String) -> bool:
	return VEHICLE_PRICES.has(id) and not bool(owned_vehicles.get(id,false)) and economy.cash>=int(VEHICLE_PRICES[id])

func purchase_vehicle(id: String) -> bool:
	if session==null or session.menu_state!="dealership" or not can_trade_at_dealership() or not can_purchase_vehicle(id):
		return false
	economy.cash -= int(VEHICLE_PRICES[id])
	owned_vehicles[id] = true
	stolen_vehicles[id] = false
	return true

func resale_quote(id: String) -> int:
	if not VEHICLE_PRICES.has(id) or not bool(owned_vehicles.get(id,false)):
		return 0
	var offered: VehicleScript = fleet[id]
	return floori(float(VEHICLE_PRICES[id])*0.60*lerpf(0.5,1.0,clampf(offered.condition/100.0,0.0,1.0)))

func can_sell_vehicle(id: String) -> bool:
	if not can_trade_at_dealership() or economy.delivery_active or economy.farm_step>0 or economy.taxi_stage>0 or wanted_level>0:
		return false
	var quote := resale_quote(id)
	if quote<=0 or economy.cash>economy.MAX_CASH-quote:
		return false
	var offered: VehicleScript = fleet[id]
	var bay: Vector3 = FLEET_SPAWNS[id]
	return not offered.occupied and absf(offered.speed)<0.2 and offered.global_position.distance_to(bay)<0.75

func sell_vehicle(id: String) -> bool:
	if session==null or session.menu_state!="confirm_vehicle_sale" or session.pending_vehicle_sale!=id or not can_sell_vehicle(id):
		return false
	var quote := resale_quote(id)
	var offered: VehicleScript = fleet[id]
	offered.set_headlights(false)
	offered.set_indicator(0)
	owned_vehicles[id] = false
	stolen_vehicles[id] = false
	if tracked_vehicle_id==id:
		tracked_vehicle_id = ""
	economy.cash += quote
	if active_vehicle_id==id:
		active_vehicle_id = "starter"
		car = fleet.starter
	return true

func change_vehicle_profile(id: String) -> bool:
	if session==null or session.menu_state!="vehicle_profiles" or not can_refuel() or not owns_vehicle_profile(id):
		return false
	return car.set_vehicle_profile(id)

func _build_taxi_passenger() -> void:
	taxi_passenger = Node3D.new()
	taxi_passenger.name = "TaxiPassenger"
	add_child(taxi_passenger)
	for spec in [[Vector3(0,0.93,0),Vector3(0.42,0.55,0.24),"#496e7a"],[Vector3(0,1.39,0),Vector3(0.25,0.29,0.25),"#cba48b"],[Vector3(-0.115,0.35,0),Vector3(0.17,0.65,0.20),"#343a40"],[Vector3(0.115,0.35,0),Vector3(0.17,0.65,0.20),"#343a40"],[Vector3(-0.27,0.89,0),Vector3(0.12,0.49,0.15),"#496e7a"],[Vector3(0.27,0.89,0),Vector3(0.12,0.49,0.15),"#496e7a"]]:
		var part := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = spec[1]
		mesh.material = _material(Color(spec[2]))
		part.mesh = mesh
		part.position = spec[0]
		taxi_passenger.add_child(part)
	taxi_passenger.hide()

func reset_taxi_animation() -> void:
	taxi_animation_kind = 0
	taxi_animation_elapsed = 0.0

func begin_taxi_animation(boarding: bool) -> void:
	taxi_animation_kind = 1 if boarding else 2
	taxi_animation_elapsed = 0.0
	taxi_animation_origin = taxi_passenger.global_position
	taxi_animation_side = car.to_global(Vector3(1.65,0,0.88))
	taxi_animation_seat = car.to_global(Vector3(0.37,0.70,0.88))
	taxi_animation_car_origin = car.global_position
	taxi_animation_yaw = car.global_rotation.y
	refresh_taxi_passenger()

func advance_taxi_animation(delta: float) -> void:
	if taxi_animation_kind==0:
		return
	if not player.driving or absf(car.speed)>0.8 or car.global_position.distance_to(taxi_animation_car_origin)>0.5 or absf(wrapf(car.global_rotation.y-taxi_animation_yaw,-PI,PI))>0.15:
		reset_taxi_animation()
	else:
		taxi_animation_elapsed += maxf(delta,0.0)
		if taxi_animation_elapsed>=TAXI_ANIMATION_DURATION:
			reset_taxi_animation()
	refresh_taxi_passenger()

func pose_taxi_animation() -> void:
	var t := clampf(taxi_animation_elapsed/TAXI_ANIMATION_DURATION,0.0,1.0)
	var phase := t*2.0
	var f: float = smoothstep(0.0,1.0,fmod(phase,1.0))
	var seat_scale := Vector3.ONE*0.42
	taxi_passenger.show()
	if taxi_animation_kind==1:
		if t<0.5:
			taxi_passenger.global_position = taxi_animation_origin.lerp(taxi_animation_side,f)
			taxi_passenger.scale = Vector3.ONE
		else:
			taxi_passenger.global_position = taxi_animation_side.lerp(taxi_animation_seat,f)
			taxi_passenger.scale = Vector3.ONE.lerp(seat_scale,f)
	else:
		if t<0.5:
			taxi_passenger.global_position = taxi_animation_seat.lerp(taxi_animation_side,f)
			taxi_passenger.scale = seat_scale.lerp(Vector3.ONE,f)
		else:
			var away := taxi_animation_side+Vector3(cos(taxi_animation_yaw),0,-sin(taxi_animation_yaw))*1.5
			taxi_passenger.global_position = taxi_animation_side.lerp(away,f)
			taxi_passenger.scale = Vector3.ONE
	taxi_passenger.global_rotation = Vector3(0,taxi_animation_yaw,0)

func refresh_taxi_passenger() -> void:
	if not is_instance_valid(taxi_passenger):
		return
	if taxi_animation_kind!=0:
		pose_taxi_animation()
		return
	taxi_passenger.visible = economy.taxi_stage>0
	if economy.taxi_stage>0 and taxi_passenger_style!=economy.taxi_id:
		taxi_passenger_style = economy.taxi_id
		var palette: Array = TAXI_COLORS[taxi_passenger_style]
		for index in [0,1,4,5]:
			var part: MeshInstance3D = taxi_passenger.get_child(index)
			part.material_override = _material(Color(palette[1 if index==1 else 0]))
	if economy.taxi_stage==1:
		taxi_passenger.global_position = TAXI_WAIT_POINTS[economy.taxi_id]
		taxi_passenger.global_rotation = Vector3(0,-PI/2.0,0)
		taxi_passenger.scale = Vector3.ONE
	elif economy.taxi_stage==2:
		taxi_passenger.global_position = car.to_global(Vector3(0.37,0.70,0.88))
		taxi_passenger.global_rotation = car.global_rotation
		taxi_passenger.scale = Vector3.ONE*0.42

func taxi_target() -> Vector3:
	return TAXI_POINTS[economy.taxi_id][1 if economy.taxi_stage==2 else 0]

func can_start_race() -> bool:
	return not race_active and player.driving and bool(owned_vehicles.get(active_vehicle_id,false)) and wanted_level==0 and not economy.delivery_active and not economy.cleanup_active and economy.taxi_stage==0 and economy.farm_step==0 and economy.races_completed<economy.MAX_DELIVERIES and economy.cash<=economy.MAX_CASH-economy.RACE_REWARD and car.fuel>0.0 and absf(car.speed)<0.2 and car.global_position.distance_to(country.RACE_START)<2.0

func open_race() -> bool:
	if session==null or session.menu_state!="playing" or not can_start_race():
		return false
	session.show_race_start()
	return true

func race_points() -> Array:
	return country.CITY_RACE_POINTS if race_city else country.RACE_POINTS

func race_limit() -> float:
	if race_city and race_duel:
		return CITY_DUEL_LIMIT
	return CITY_RACE_LIMIT if race_city else RACE_LIMIT

func can_start_city_race() -> bool:
	return economy.races_completed>0 and not race_active and player.driving and bool(owned_vehicles.get(active_vehicle_id,false)) and wanted_level==0 and not economy.delivery_active and not economy.cleanup_active and economy.taxi_stage==0 and economy.farm_step==0 and economy.cash<=economy.MAX_CASH-economy.CITY_RACE_REWARD and economy.city_races_completed<economy.MAX_DELIVERIES and car.fuel>0.0 and absf(car.speed)<0.2 and car.global_position.distance_to(country.CITY_RACE_START)<2.0

func open_city_race() -> bool:
	if session==null or session.menu_state!="playing" or not can_start_city_race():
		return false
	session.show_city_race_start()
	return true

func city_rival_route() -> Curve3D:
	var ids: Array[String] = ["south_main","south_east","north_east","north_main"]
	var loop: Curve3D = road_network.lane_loop(ids)
	var length := loop.get_baked_length()
	var course := Curve3D.new()
	course.bake_interval = 0.15
	if length<=0.0:
		return course
	var start := loop.get_closest_offset(Vector3(-2,0.02,25))
	var samples := ceili(length/0.25)
	for i in range(samples+1):
		course.add_point(loop.sample_baked(fposmod(start+length*float(i)/float(samples),length)))
	return course

func city_duel_progress() -> float:
	var previous: Vector3 = country.CITY_RACE_START
	var total := 0.0
	var progressed := 0.0
	for i in range(country.CITY_RACE_POINTS.size()):
		var target: Vector3 = country.CITY_RACE_POINTS[i]
		var segment := target-previous
		var distance := segment.length()
		total += distance
		if i<race_index:
			progressed += distance
		elif i==race_index:
			progressed += clampf((car.global_position-previous).dot(segment)/segment.length_squared(),0.0,1.0)*distance
		previous = target
	return progressed/maxf(total,0.001)

func start_race(duel: bool = false, difficulty: String = "normal", city: bool = false) -> bool:
	if not DUEL_LEVELS.has(difficulty) or (not duel and difficulty!="normal") or (city and duel and economy.city_races_completed==0):
		return false
	if session==null:
		return false
	if city:
		if session.menu_state!="city_race_start" or not can_start_city_race():
			return false
	elif session.menu_state!="race_start" or not can_start_race():
		return false
	var course: Curve3D = city_rival_route() if city and duel else null
	if duel and (economy.cash>economy.MAX_CASH-int(DUEL_LEVELS[difficulty].reward) or (city and course.get_baked_length()<=0.0) or not race_rival.clear_start(course)):
		return false
	race_city = city
	race_active = true
	economy.race_in_progress = true
	race_duel = duel
	duel_level = difficulty
	race_countdown = 3.0 if duel else 0.0
	duel_result_time = 0.0
	duel_result_rival_time = 0.0
	duel_result_reward = 0
	duel_result_won = false
	duel_result_city = false
	if duel:
		race_rival.deploy(course)
		race_rival.target_speed = float(DUEL_LEVELS[duel_level].speed)
		car.race_start_locked = true
	race_index = 0
	race_elapsed = 0.0
	race_vehicle = active_vehicle_id
	race_previous_position = car.global_position
	race_result = ""
	race_feedback = 0.0
	country.show_race_checkpoint(race_index,race_city)
	return true

func reset_race() -> void:
	for key in fleet:
		fleet[key].race_start_locked = false
	if is_instance_valid(race_rival):
		race_rival.retire()
	race_duel = false
	race_city = false
	duel_level = "normal"
	race_countdown = 0.0
	duel_result_time = 0.0
	duel_result_rival_time = 0.0
	duel_result_reward = 0
	duel_result_won = false
	duel_result_city = false
	race_active = false
	economy.race_in_progress = false
	race_index = 0
	race_elapsed = 0.0
	race_vehicle = ""
	race_previous_position = Vector3.ZERO
	race_result = ""
	race_feedback = 0.0
	country.show_race_checkpoint(-1)

func finish_race(success: bool, reason: String = "") -> void:
	if not race_active:
		return
	var elapsed := race_elapsed
	var duel := race_duel
	var city := race_city
	var reward := int(DUEL_LEVELS[duel_level].reward)
	var rival_time: float = race_rival.finish_time if duel else 0.0
	var won := success and duel and (rival_time<=0.0 or elapsed<rival_time)
	reset_race()
	if duel:
		duel_result_time = elapsed
		duel_result_rival_time = rival_time
		duel_result_won = won
		duel_result_city = city
		duel_result_reward = reward if won and economy.cash<=economy.MAX_CASH-reward else 0
		economy.cash += duel_result_reward
		race_result = "Duel won" if won else ("Duel lost" if success else (reason if not reason.is_empty() else "Time trial cancelled"))
		race_feedback = 6.0
		if session!=null and session.menu_state=="playing":
			session.show_duel_results()
		return
	if city:
		race_result = "City circuit complete: $65" if success and economy.complete_city_race(elapsed) else (reason if not reason.is_empty() else "Time trial cancelled")
		race_feedback = 6.0
		return
	if success and economy.complete_race(elapsed):
		race_result = "Time trial complete: $35"
	else:
		race_result = reason if not reason.is_empty() else "Time trial cancelled"
	race_feedback = 6.0

func advance_race(delta: float) -> void:
	race_feedback = maxf(0.0,race_feedback-delta)
	if not race_active:
		return
	if not player.driving or active_vehicle_id!=race_vehicle or wanted_level>0 or not bool(owned_vehicles.get(active_vehicle_id,false)) or economy.delivery_active or economy.cleanup_active or economy.taxi_stage>0 or economy.farm_step>0 or car.fuel<=0.0:
		finish_race(false)
		return
	if race_countdown>0.0:
		if car.global_position.distance_to(race_previous_position)>1.5:
			finish_race(false)
			return
		race_countdown = maxf(0.0,race_countdown-maxf(delta,0.0))
		if race_countdown<=0.0:
			car.race_start_locked = false
			race_previous_position = car.global_position
		return
	race_elapsed += maxf(0.0,delta)
	if race_elapsed>race_limit():
		finish_race(false,"Time trial expired")
		return
	# Reject discontinuous movement, e.g. teleport or an external position reset.
	var movement_limit := maxf(1.5,car.profile_max_speed()*maxf(delta,0.0)*2.0+0.5)
	if car.global_position.distance_to(race_previous_position)>movement_limit:
		finish_race(false)
		return
	race_previous_position = car.global_position
	if race_duel:
		race_rival.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover,"asphalt")
		race_rival.advance_rival(delta,race_elapsed)
	var target: Vector3 = race_points()[race_index]
	if car.global_position.distance_to(target)<2.6:
		race_index += 1
		if race_index>=race_points().size():
			finish_race(true)
		else:
			country.show_race_checkpoint(race_index,race_city)

func race_navigation_target() -> Dictionary:
	if not race_active or not player.driving or race_index<0 or race_index>=race_points().size():
		return {}
	var point: Vector3 = race_points()[race_index]
	return {"point":point,"label":"%s %d/%d" % [language.label("Next checkpoint"),race_index+1,race_points().size()],"height":3.0}

func race_navigation_route() -> PackedVector2Array:
	var route := PackedVector2Array()
	if race_navigation_target().is_empty():
		return route
	route.append(Vector2(car.global_position.x,car.global_position.z))
	for i in range(race_index,race_points().size()):
		var point: Vector3 = race_points()[i]
		route.append(Vector2(point.x,point.z))
	return route

func race_navigation_hint() -> String:
	var target := race_navigation_target()
	if target.is_empty():
		return ""
	return "%s | %s" % [target.label,navigation_to(target.point)]

func race_hud() -> String:
	if not race_active:
		return language.label(race_result) if race_feedback>0.0 else ""
	var target: Vector3 = race_points()[race_index]
	if race_countdown>0.0:
		return "%s %d" % [language.label("Race starts in"),ceili(race_countdown)]
	var status := "%s %d/%d | %.1f s | %d m" % [language.label(("City Duel" if race_duel else "City Circuit") if race_city else ("Pineway Duel" if race_duel else "Time trial")),race_index+1,race_points().size(),maxf(0.0,race_limit()-race_elapsed),roundi(car.global_position.distance_to(target))]
	if race_duel:
		var behind := race_rival.global_position.z>car.global_position.z
		if race_city and race_rival.race_route!=null:
			behind = race_rival.route_distance/maxf(0.001,race_rival.race_route.get_baked_length())>city_duel_progress()
		status += " | "+language.label("Duel "+duel_level)+" | "+language.label("Behind" if behind else "Leading")
	return status

func can_start_taxi(id: String = "rest_town") -> bool:
	return economy.can_start_taxi(id) and bool(owned_vehicles.get(active_vehicle_id,false)) and wanted_level==0

func can_interact_taxi() -> bool:
	if taxi_animation_kind!=0 or economy.taxi_stage==0 or session==null or session.menu_state!="playing" or not player.driving or not bool(owned_vehicles.get(active_vehicle_id,false)) or wanted_level>0 or absf(car.speed)>0.8:
		return false
	return car.global_position.distance_to(taxi_target())<3.0

func interact_taxi() -> bool:
	if not can_interact_taxi():
		return false
	var boarding := economy.taxi_stage==1
	economy.sample_taxi_condition(car.condition)
	var stars := economy.taxi_stars()
	var reward := economy.taxi_reward()+economy.taxi_bonus()
	var success := economy.board_taxi(car.condition) if boarding else economy.finish_taxi()
	if success:
		interaction_message = language.label("Passenger boarded") if boarding else "%s: $%d" % [language.label("Taxi trip complete"),reward]
		if not boarding and stars>0:
			interaction_message += " | %d/5 ★" % stars
		begin_taxi_animation(boarding)
	return success

func taxi_progress_text() -> String:
	if economy.taxi_stage==0:
		return ""
	var job: Dictionary = economy.TAXI_JOBS[economy.taxi_id]
	return "%s: %s | %s" % [language.label("Pick up passenger" if economy.taxi_stage==1 else "Drop off passenger"),language.label(job.dropoff if economy.taxi_stage==2 else job.pickup),navigation_to(taxi_target())]

func cleanup_action() -> int:
	if player.driving or session==null or session.menu_state!="playing":
		return -2
	var p := player.global_position
	if p.distance_to(country.CLEANUP_BOARD)<1.8 and absf(p.y-country.CLEANUP_BOARD.y)<0.6:
		if economy.can_start_cleanup() or (economy.cleanup_active and economy.cleanup_mask==economy.CLEANUP_ALL):
			return -1
	if economy.cleanup_active:
		for index in range(country.CLEANUP_POINTS.size()):
			var target: Vector3 = country.CLEANUP_POINTS[index]
			if (economy.cleanup_mask & (1<<index))==0 and p.distance_to(target)<1.8 and absf(p.y-target.y)<0.6:
				return index
	return -2

func interact_cleanup() -> bool:
	var action := cleanup_action()
	if action==-2:
		return false
	var success := false
	if action==-1:
		if economy.cleanup_active:
			success = economy.finish_cleanup()
			if success:
				interaction_message = "Cleanup complete: $30"
		else:
			success = economy.start_cleanup()
			if success:
				interaction_message = "Cleanup started"
	else:
		success = economy.collect_litter(action)
		if success:
			interaction_message = "Litter collected"
	country.refresh_cleanup_props(economy.cleanup_active,economy.cleanup_mask)
	return success

func cleanup_progress_text() -> String:
	if not economy.cleanup_active:
		return ""
	if economy.cleanup_mask==economy.CLEANUP_ALL:
		return language.label("Return to cleanup board")+" | "+navigation_to(country.CLEANUP_BOARD)
	return "%s %d/3" % [language.label("Collect litter"),economy.cleanup_count()]

func can_work_at_farm() -> bool:
	if player.driving or session==null or session.menu_state!="playing":
		return false
	if economy.farm_step==0 and not economy.can_start_farm():
		return false
	var target: Vector3 = country.farm_target(economy.farm_step)
	var p := player.global_position
	return p.distance_to(target)<2.0 and absf(p.y-target.y)<0.6

func interact_farm_work() -> bool:
	if not can_work_at_farm():
		return false
	var step := economy.farm_step
	if not economy.advance_farm(step):
		return false
	match step:
		0: interaction_message = "Farm shift started"
		4: interaction_message = "Farm shift complete: $40"
		_: interaction_message = "Checkpoint inspected"
	return true

func farm_progress_text() -> String:
	if economy.farm_step==0:
		return ""
	var target: Vector3 = country.farm_target(economy.farm_step)
	var p: Vector3 = car.global_position if player.driving else player.global_position
	var distance := Vector2(target.x-p.x,target.z-p.z).length()
	var goal := language.label("Return to farm board") if economy.farm_step==4 else "%s %d/3" % [language.label("Inspect checkpoint"),economy.farm_step]
	return "%s | %s | %d m" % [language.label("Farm shift"),goal,roundi(distance)]

func can_trade_at_service_shop() -> bool:
	if player.driving:
		return false
	var p := player.global_position
	return country.SERVICE_SHOP_SITE.has_point(Vector2(p.x,p.z)) and absf(p.y)<0.6 and p.distance_to(country.SERVICE_SHOP_COUNTER)<1.45

func open_service_shop() -> bool:
	if session==null or session.menu_state!="playing" or not can_trade_at_service_shop():
		return false
	session.show_service_shop()
	return true

func purchase_service_item(id: String) -> bool:
	return session!=null and session.menu_state=="service_shop" and can_trade_at_service_shop() and economy.buy(id)

func purchase_service_coffee() -> bool:
	if session==null or session.menu_state!="service_shop" or not can_trade_at_service_shop() or not economy.buy_coffee():
		return false
	apply_supply_bonuses()
	return true

func can_trade_at_market() -> bool:
	if player.driving or not country.CEDAR_MARKET_SITE.has_point(Vector2(player.global_position.x,player.global_position.z)):
		return false
	var p := player.global_position
	return p.x<=-86.8 and absf(p.y-country.CEDAR_GLEN_LEVEL)<0.6 and p.distance_to(country.CEDAR_MARKET_KEEPER)<2.4

func open_market() -> bool:
	if session==null or session.menu_state!="playing" or not can_trade_at_market():
		return false
	session.show_market()
	return true

func purchase_market_item(id: String) -> bool:
	return session!=null and session.menu_state=="market" and can_trade_at_market() and economy.buy(id)

func use_inventory_item(id: String) -> bool:
	if session==null or session.menu_state!="inventory" or player.driving or not economy.use(id):
		return false
	apply_supply_bonuses()
	return true

func apply_supply_bonuses() -> void:
	player.supply_sprint_bonus = economy.sprint_bonus_remaining>0.0
	player.flashlight.spot_range = 25.0 if economy.light_bonus_remaining>0.0 else 18.0

func refresh_parcel_visual() -> void:
	player.set_parcel_carried(economy.delivery_active and not economy.parcel_in_trunk)

func accept_market_delivery(id: String = "meadows") -> bool:
	if session==null or not session.menu_state in ["market","delivery_jobs"] or not can_trade_at_market() or not economy.accept_delivery(id):
		return false
	refresh_parcel_visual()
	return true

func can_transfer_parcel() -> bool:
	if not economy.delivery_active or player.driving or not bool(owned_vehicles.get(active_vehicle_id,false)) or absf(car.speed)>0.8:
		return false
	var local := car.to_local(player.global_position)
	return absf(local.x)<1.55 and local.z>2.2 and local.z<3.8 and absf(local.y)<0.9

func transfer_parcel() -> bool:
	if not can_transfer_parcel() or not economy.transfer_parcel():
		return false
	refresh_parcel_visual()
	interaction_message = "Parcel stored in trunk" if economy.parcel_in_trunk else "Parcel retrieved"
	return true

func delivery_target() -> Vector3:
	return country.delivery_point(economy.delivery_id)

func delivery_navigation() -> String:
	return navigation_to(delivery_target())

func navigation_to(target: Vector3) -> String:
	var origin: Vector3 = car.global_position if player.driving else player.global_position
	var yaw: float = car.rotation.y if player.driving else player.rotation.y
	var offset := Vector2(target.x-origin.x,target.z-origin.z)
	var distance := offset.length()
	var arrow := "●"
	if distance>2.0:
		var forward := Vector2(-sin(yaw),-cos(yaw))
		var right := Vector2(cos(yaw),-sin(yaw))
		var angle := atan2(right.dot(offset),forward.dot(offset))
		var arrows := ["↑","↗","→","↘","↓","↙","←","↖"]
		arrow = arrows[posmod(roundi(angle/(PI/4.0)),8)]
	return "%s %d m" % [arrow,roundi(distance)]

func can_track_vehicle(id: String) -> bool:
	return fleet.has(id) and bool(owned_vehicles.get(id,false)) and not fleet[id].occupied

func track_vehicle(id: String) -> bool:
	if race_active or not can_track_vehicle(id):
		return false
	reset_arrival_notice()
	tracked_vehicle_id = id
	tracked_place_id = ""
	custom_waypoint_active = false
	return true

func tracked_vehicle_navigation() -> String:
	if tracked_vehicle_id.is_empty():
		return ""
	if not can_track_vehicle(tracked_vehicle_id):
		tracked_vehicle_id = ""
		return ""
	var target: VehicleScript = fleet[tracked_vehicle_id]
	return "%s: %s | %s" % [language.label("Tracked vehicle"),target.profile_label(),navigation_to(target.global_position)]

func public_destination_label(id: String) -> String:
	if not PUBLIC_DESTINATIONS.has(id):
		return ""
	var result := language.label(PUBLIC_DESTINATIONS[id].label)
	if id=="race_city" and economy.races_completed==0:
		result += " ("+language.label("Locked: complete Pineway time trial")+")"
	return result

func track_place(id: String) -> bool:
	if race_active or not PUBLIC_DESTINATIONS.has(id):
		return false
	reset_arrival_notice()
	tracked_place_id = id
	tracked_vehicle_id = ""
	custom_waypoint_active = false
	return true

func track_custom_waypoint(point: Vector2) -> bool:
	if race_active or not point.is_finite() or not PublicMapScript.BOUNDS.has_point(point):
		return false
	reset_arrival_notice()
	custom_waypoint = point
	custom_waypoint_active = true
	tracked_place_id = ""
	tracked_vehicle_id = ""
	return true

func reset_arrival_notice() -> void:
	destination_dwell = 0.0
	arrival_notice_remaining = 0.0

func clear_place_navigation() -> void:
	reset_arrival_notice()
	tracked_place_id = ""
	custom_waypoint_active = false
	custom_waypoint = Vector2.ZERO

func update_destination_arrival(delta: float) -> void:
	arrival_notice_remaining = maxf(0.0,arrival_notice_remaining-delta)
	if race_active:
		destination_dwell = 0.0
		return
	var target := Vector3.ZERO
	if custom_waypoint_active:
		target = Vector3(custom_waypoint.x,0,custom_waypoint.y)
	elif PUBLIC_DESTINATIONS.has(tracked_place_id):
		target = PUBLIC_DESTINATIONS[tracked_place_id].point
	else:
		destination_dwell = 0.0
		return
	var origin: Vector3 = car.global_position if player.driving else player.global_position
	var horizontal := Vector2(origin.x-target.x,origin.z-target.z).length()
	if horizontal>ARRIVAL_RADIUS or (not custom_waypoint_active and absf(origin.y-target.y)>2.0) or (player.driving and absf(car.speed)>2.0):
		destination_dwell = 0.0
		return
	destination_dwell += delta
	if destination_dwell>=ARRIVAL_DWELL:
		clear_place_navigation()
		arrival_notice_remaining = 3.0

func tracked_place_navigation() -> String:
	if custom_waypoint_active:
		return "%s | %s" % [language.label("Custom waypoint"),navigation_to(Vector3(custom_waypoint.x,0,custom_waypoint.y))]
	if not PUBLIC_DESTINATIONS.has(tracked_place_id):
		return ""
	var destination: Dictionary = PUBLIC_DESTINATIONS[tracked_place_id]
	return "%s: %s | %s" % [language.label("Destination"),language.label(destination.label),navigation_to(destination.point)]

func can_deliver_market_package() -> bool:
	if not economy.delivery_active or economy.parcel_in_trunk or player.driving:
		return false
	var target := delivery_target()
	return player.global_position.distance_to(target)<2.0 and absf(player.global_position.y-target.y)<0.6

func deliver_market_package() -> bool:
	var reward := economy.delivery_reward()
	if not can_deliver_market_package() or not economy.complete_delivery():
		return false
	refresh_parcel_visual()
	interaction_message = "Delivery complete: $%d" % reward
	return true

func greet_pedestrian() -> bool:
	var npc := nearby_pedestrian()
	if npc == null:
		return false
	var response := npc.greet(player.global_position)
	if response.is_empty():
		return false
	if npc.greeting_count==1:
		var parts := response.split(" / ",false,1)
		greeting_message = npc.display_name+": "+parts[1] if language.locale=="cs" and parts.size()==2 else parts[0]
	else:
		var topic := npc.conversation_topic(world_clock.hour,weather.rain_intensity()>0.15)
		greeting_message = "%s: %s" % [npc.display_name,language.label(topic)]
		if topic==npc.local_tip():
			var suggestion := npc.local_tip_destination()
			if PUBLIC_DESTINATIONS.has(suggestion):
				suggested_place_id = suggestion
				greeting_message += "\n"+language.label("NPC recommendation")+": "+navigation_to(PUBLIC_DESTINATIONS[suggestion].point)
	greeting_remaining = 4.0
	refresh_dialogue_panel()
	return true

func nearby_sale_vehicle_id() -> String:
	if economy.delivery_active or economy.farm_step>0 or economy.taxi_stage>0:
		return ""
	var candidate := nearby_owned_vehicle()
	if candidate==null:
		return ""
	for key in VEHICLE_PRICES:
		if fleet[key]==candidate and not owned_vehicles[key]:
			return str(key)
	return ""

func open_theft_confirmation() -> bool:
	if session==null or session.menu_state!="playing":
		return false
	var id := nearby_sale_vehicle_id()
	if id.is_empty():
		return false
	session.show_theft_confirmation(id)
	return true

func take_unowned_vehicle(id: String) -> bool:
	if session==null or session.menu_state!="confirm_theft" or id.is_empty() or nearby_sale_vehicle_id()!=id:
		return false
	stolen_vehicles[id] = true
	wanted_level = mini(3,wanted_level+1)
	wanted_remaining = float(wanted_level)*45.0
	active_vehicle_id = id
	car = fleet[id]
	player.set_driving(true)
	car.set_occupied(true)
	interaction_message = "Vehicle stolen"
	return true

func surrender_fine() -> int:
	return mini(economy.cash,wanted_level*50)

func police_can_see(p: Vector3, unit: PoliceScript = null) -> bool:
	if unit==null:
		unit = police
	if not unit.pursuit_active or p.distance_to(unit.global_position)>32.0:
		return false
	var ray := PhysicsRayQueryParameters3D.create(p+Vector3.UP,unit.global_position+Vector3.UP,1)
	var excluded: Array[RID] = [player.get_rid(),unit.get_rid()]
	for key in fleet:
		excluded.append(fleet[key].get_rid())
	ray.exclude = excluded
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()

func nearby_detaining_unit(max_distance: float = 10.0, contact_required: bool = false) -> PoliceScript:
	if wanted_level<=0 or (player.driving and absf(car.speed)>0.2):
		return null
	var p: Vector3 = car.global_position if player.driving else player.global_position
	var best: PoliceScript = null
	var nearest := max_distance
	for unit in police_units:
		var distance := p.distance_to(unit.global_position)
		if not unit.pursuit_active or absf(unit.speed)>0.8 or (contact_required and not unit.has_contact):
			continue
		if distance<=nearest and absf(p.y-unit.global_position.y)<=1.2 and police_can_see(p,unit):
			best = unit
			nearest = distance
	return best

func can_surrender() -> bool:
	return nearby_detaining_unit()!=null or nearby_detaining_officer()!=null

func open_surrender() -> bool:
	if session==null or session.menu_state!="playing" or not can_surrender():
		return false
	session.show_surrender()
	return true

func _impound_stolen() -> void:
	for key in stolen_vehicles:
		if not stolen_vehicles[key]:
			continue
		var confiscated: VehicleScript = fleet[key]
		var home: Vector3 = FLEET_SPAWNS[key]
		var query := PhysicsShapeQueryParameters3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.86,1.4,4.40)
		query.shape = shape
		query.collision_mask = 11
		query.exclude = [confiscated.get_rid()]
		query.transform = Transform3D(Basis.IDENTITY,home+Vector3(0,0.70,0))
		var player_offset := player.global_position-home
		var player_clear := absf(player_offset.x)>1.35 or absf(player_offset.z)>2.6 or absf(player_offset.y)>2.0
		# Never teleport into a blocked sales bay or onto the player.
		if player_clear and get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
			confiscated.global_position = home
			confiscated.rotation.y = 0.0
		confiscated.speed = 0.0
		confiscated.velocity = Vector3.ZERO
		confiscated.set_headlights(false)
		confiscated.set_indicator(0)
		stolen_vehicles[key] = false

func surrender_to_police() -> bool:
	if session==null or session.menu_state!="confirm_surrender" or not can_surrender():
		return false
	return _resolve_arrest(false)

func advance_arrest(delta: float) -> void:
	if session==null or session.menu_state!="playing" or (nearby_detaining_unit(8.0,true)==null and nearby_detaining_officer(2.6,true)==null):
		arrest_progress = 0.0
		return
	if not player.driving and Vector2(player.velocity.x,player.velocity.z).length()>0.8:
		arrest_progress = 0.0
		return
	arrest_progress = minf(ARREST_SECONDS,arrest_progress+maxf(delta,0.0))
	if arrest_progress>=ARREST_SECONDS:
		_resolve_arrest(true)

func _resolve_arrest(automatic: bool) -> bool:
	# Keep the existing safe-exit check; no charges if exit is blocked.
	if not can_surrender() or (player.driving and not interact_vehicle()):
		return false
	var fine := surrender_fine()
	economy.cash -= fine
	_impound_stolen()
	if not bool(owned_vehicles.get(active_vehicle_id,false)):
		active_vehicle_id = "starter"
		car = fleet.starter
	wanted_level = 0
	wanted_remaining = 0.0
	arrest_progress = 0.0
	retire_police()
	interaction_message = language.label("Arrested" if automatic else "Fine paid")+": $%d" % fine
	return true

func advance_wanted(delta: float) -> void:
	if wanted_level==0 or (player.driving and bool(stolen_vehicles.get(active_vehicle_id,false))) or any_police_contact():
		return
	wanted_remaining = maxf(0.0,wanted_remaining-maxf(0.0,delta))
	if wanted_remaining<=0.0:
		wanted_level = 0
		interaction_message = "Wanted level cleared"

func nearby_owned_vehicle() -> VehicleScript:
	if player.driving:
		return null
	var best: VehicleScript = null
	var distance := INF
	for key in fleet:
		var candidate: VehicleScript = fleet[key]
		var local := candidate.to_local(player.global_position)
		if absf(local.x)>2.4 or absf(local.z)>3.0 or absf(local.y)>1.0 or absf(candidate.speed)>0.8:
			continue
		var candidate_distance := local.length_squared()
		if candidate_distance<distance:
			distance = candidate_distance
			best = candidate
	return best

func interact_vehicle() -> bool:
	if not is_instance_valid(car) or not is_instance_valid(player):
		return false
	if player.driving:
		if absf(car.speed) > 0.8:
			interaction_message = "Stop the car before exiting / Nejdrive zastav"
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
				interaction_message = ""
				return true
		interaction_message = "Exit blocked / Vystup blokovan"
		return false
	var candidate := nearby_owned_vehicle()
	if candidate==null:
		return false
	var candidate_id := ""
	for key in fleet:
		if fleet[key]==candidate:
			candidate_id = str(key)
			break
	if not bool(owned_vehicles.get(candidate_id,false)):
		interaction_message = "Vehicle for sale at Pineway"
		return false
	if candidate!=car and economy.taxi_stage==2:
		interaction_message = "Finish passenger trip before switching cars"
		return false
	if candidate!=car and economy.parcel_in_trunk:
		interaction_message = "Retrieve parcel before switching cars"
		return false
	if candidate!=car:
		for key in fleet:
			if fleet[key]==candidate:
				active_vehicle_id = str(key)
				break
		car = candidate
	if economy.delivery_active and not economy.parcel_in_trunk:
		economy.transfer_parcel()
		refresh_parcel_visual()
	player.set_driving(true)
	car.set_occupied(true)
	interaction_message = ""
	return true

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	hud_layer = layer
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(18, 14)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud)
	navigation_panel = Panel.new()
	navigation_panel.name = "NavigationPanel"
	navigation_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var nav_style := StyleBoxFlat.new()
	nav_style.bg_color = Color(0.035,0.07,0.095,0.90)
	nav_style.border_color = Color("#82c8bc")
	nav_style.set_border_width_all(1)
	nav_style.set_corner_radius_all(8)
	navigation_panel.add_theme_stylebox_override("panel",nav_style)
	layer.add_child(navigation_panel)
	navigation_label = Label.new()
	navigation_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	navigation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	navigation_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	navigation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	navigation_label.add_theme_color_override("font_color",Color("#d9fff6"))
	navigation_panel.add_child(navigation_label)
	navigation_panel.hide()
	dialogue_panel = Panel.new()
	dialogue_panel.name = "DialoguePanel"
	dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dialogue_style := StyleBoxFlat.new()
	dialogue_style.bg_color = Color(0.035,0.055,0.075,0.92)
	dialogue_style.border_color = Color("#d0b680")
	dialogue_style.set_border_width_all(1)
	dialogue_style.set_corner_radius_all(8)
	dialogue_panel.add_theme_stylebox_override("panel",dialogue_style)
	layer.add_child(dialogue_panel)
	dialogue_label = Label.new()
	dialogue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_color_override("font_color",Color("#fff4d8"))
	dialogue_panel.add_child(dialogue_label)
	dialogue_panel.hide()
	navigation_marker = Label3D.new()
	navigation_marker.name = "NavigationWorldMarker"
	navigation_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	navigation_marker.font_size = 64
	navigation_marker.outline_size = 14
	navigation_marker.pixel_size = 0.006
	navigation_marker.modulate = Color("#a1ffe3")
	navigation_marker.outline_modulate = Color("#142a31")
	navigation_marker.no_depth_test = false
	add_child(navigation_marker)
	navigation_marker.hide()
	minimap = MinimapScript.new()
	minimap.name = "Minimap"
	layer.add_child(minimap)
	minimap.configure(self)
	minimap.hide()
	if OS.has_feature("android") or DisplayServer.is_touchscreen_available():
		build_touch_overlay()

func build_touch_overlay() -> void:
	if is_instance_valid(touch_controls):
		return
	touch_controls = TouchControlsScript.new()
	touch_controls.name = "TouchControls"
	hud_layer.add_child(touch_controls)
	touch_controls.configure(self)
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func minimap_rect(view: Vector2, mobile: bool) -> Rect2:
	var ui_scale := clampf(minf(view.x/960.0,view.y/540.0),0.35,1.35)
	var extent := 144.0*ui_scale
	return Rect2(Vector2(view.x-16.0*ui_scale-extent,(76.0 if mobile else 14.0)*ui_scale),Vector2.ONE*extent)

func refresh_minimap() -> void:
	if not is_instance_valid(minimap):
		return
	minimap.visible = minimap_enabled and PublicMapScript.BOUNDS.has_point(minimap.origin())
	if not minimap.visible:
		return
	var rect := minimap_rect(get_viewport().get_visible_rect().size,touch_mode())
	minimap.position = rect.position
	minimap.size = rect.size

func navigation_panel_rect(view: Vector2, mobile: bool) -> Rect2:
	var scale := clampf(minf(view.x/960.0,view.y/540.0),0.35,1.35)
	var width := minf(440.0*scale,view.x-24.0*scale)
	var height := 56.0*scale
	var bottom := 158.0*scale if mobile else 22.0*scale
	return Rect2(Vector2((view.x-width)*0.5,view.y-bottom-height),Vector2(width,height))

func public_road_route() -> PackedVector2Array:
	var origin: Vector3 = car.global_position if player.driving else player.global_position
	var start := Vector2(origin.x,origin.z)
	if not PublicMapScript.BOUNDS.has_point(start):
		return PackedVector2Array()
	var goal := Vector2.ZERO
	if custom_waypoint_active:
		goal = custom_waypoint
	elif ROAD_APPROACHES.has(tracked_place_id):
		goal = ROAD_APPROACHES[tracked_place_id]
	elif can_track_vehicle(tracked_vehicle_id):
		var target: VehicleScript = fleet[tracked_vehicle_id]
		goal = Vector2(target.global_position.x,target.global_position.z)
	elif economy.taxi_stage>0:
		var target := taxi_target()
		if target==TAXI_DROPOFF:
			goal = Vector2(target.x,target.z)
		else:
			goal = Vector2(0,target.z)
	else:
		return PackedVector2Array()
	return road_router.route_for(start,goal)

func manual_navigation_target() -> Dictionary:
	if can_track_vehicle(tracked_vehicle_id):
		var target: VehicleScript = fleet[tracked_vehicle_id]
		return {"point":target.global_position,"label":target.profile_label(),"height":2.8}
	if PUBLIC_DESTINATIONS.has(tracked_place_id):
		var destination: Dictionary = PUBLIC_DESTINATIONS[tracked_place_id]
		return {"point":destination.point,"label":language.label(destination.label),"height":3.0}
	return {}

func active_navigation_target() -> Dictionary:
	if race_active:
		return race_navigation_target()
	if custom_waypoint_active:
		return {}
	var target := manual_navigation_target()
	if not target.is_empty() or economy.taxi_stage==0:
		return target
	return {"point":taxi_target(),"label":language.label("Pick up passenger" if economy.taxi_stage==1 else "Drop off passenger"),"height":3.0}

func refresh_navigation_marker() -> void:
	if not is_instance_valid(navigation_marker):
		return
	var target := active_navigation_target()
	if race_active or target.is_empty() or not hud_layer.visible:
		navigation_marker.hide()
		return
	var point: Vector3 = target.point
	var origin: Vector3 = car.global_position if player.driving else player.global_position
	var distance := Vector2(point.x-origin.x,point.z-origin.z).length()
	navigation_marker.visible = distance<=MARKER_RANGE
	if navigation_marker.visible:
		navigation_marker.global_position = point+Vector3.UP*float(target.height)
		navigation_marker.text = "%s\n▼" % str(target.label)

func driving_route_hint() -> String:
	if race_active or not player.driving:
		return ""
	var route := public_road_route()
	if route.size()<2 or road_router.remaining_distance(route)<4.0:
		return ""
	var yaw: float = car.global_rotation.y
	var forward := Vector2(-sin(yaw),-cos(yaw))
	var instruction := road_router.heading_instruction(route,forward)
	if instruction.is_empty():
		return ""
	var maneuver := language.label(instruction.label)
	if instruction.distance>0:
		maneuver += " %d m" % instruction.distance
	return "%s | %s %d m" % [maneuver,language.label("Road remaining"),instruction.remaining]

func dialogue_panel_rect(view: Vector2, mobile: bool) -> Rect2:
	var scale := clampf(minf(view.x/960.0,view.y/540.0),0.35,1.35)
	var navigation_rect := navigation_panel_rect(view,mobile)
	var width := minf(520.0*scale,view.x-24.0*scale)
	var height := 72.0*scale
	return Rect2(Vector2((view.x-width)*0.5,navigation_rect.position.y-height-8.0*scale),Vector2(width,height))

func clear_dialogue() -> void:
	greeting_remaining = 0.0
	greeting_message = ""
	refresh_dialogue_panel()

func refresh_dialogue_panel() -> void:
	if not is_instance_valid(dialogue_panel):
		return
	dialogue_panel.visible = greeting_remaining>0.0 and not greeting_message.is_empty() and not player.driving and hud_layer.visible
	if not dialogue_panel.visible:
		dialogue_label.text = ""
		return
	var view := get_viewport().get_visible_rect().size
	var scale := clampf(minf(view.x/960.0,view.y/540.0),0.35,1.35)
	var rect := dialogue_panel_rect(view,touch_mode())
	dialogue_panel.position = rect.position
	dialogue_panel.size = rect.size
	dialogue_label.position = Vector2(12,5)*scale
	dialogue_label.size = rect.size-Vector2(24,10)*scale
	dialogue_label.add_theme_font_size_override("font_size",maxi(12,roundi(20.0*scale)))
	dialogue_label.text = greeting_message

func refresh_navigation_panel() -> void:
	if not is_instance_valid(navigation_panel):
		return
	var hint := race_navigation_hint()
	if not race_active:
		hint = tracked_vehicle_navigation()
		if hint.is_empty():
			hint = tracked_place_navigation()
		if hint.is_empty() and economy.taxi_stage>0:
			hint = taxi_progress_text()
		if hint.is_empty() and arrival_notice_remaining>0.0:
			hint = language.label("Destination reached")
	navigation_panel.visible = not hint.is_empty()
	if hint.is_empty():
		return
	var view := get_viewport().get_visible_rect().size
	var scale := clampf(minf(view.x/960.0,view.y/540.0),0.35,1.35)
	var rect := navigation_panel_rect(view,touch_mode())
	navigation_panel.position = rect.position
	navigation_panel.size = rect.size
	navigation_label.position = Vector2(8,3)*scale
	navigation_label.size = rect.size-Vector2(16,6)*scale
	navigation_label.add_theme_font_size_override("font_size",maxi(12,roundi(19.0*scale)))
	var route_hint := driving_route_hint()
	navigation_label.text = hint+("\n"+route_hint if not route_hint.is_empty() else "")

func touch_mode() -> bool:
	return is_instance_valid(touch_controls)

func _input(event: InputEvent) -> void:
	if touch_mode() and touch_controls.handle(event):
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and touch_mode():
		touch_controls.reset()

func _physics_process(_delta: float) -> void:
	if save_request!=0:
		if save_request==1:
			if session==null or session.can_save():
				local_save.save_world(self)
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
	economy.advance(_delta)
	advance_race(_delta)
	economy.sample_taxi_condition(car.condition)
	update_destination_arrival(_delta)
	advance_wanted(_delta)
	update_police(_delta)
	apply_supply_bonuses()
	junction_control.update_traffic(traffic)
	player.water_depth = 0.0 if player.driving else maxf(maxf(country.pond_depth_at(player.global_position),country.creek_depth_at(player.global_position)),country.pump_depth_at(player.global_position))
	country.update_pond_ripples(_delta,player.global_position,not player.driving and player.is_on_floor())
	country.update_discovery(_delta,player.global_position,not player.driving)
	player.thermal.advance(_delta,climate.temperature_c,weather.wind.length(),weather.rain_intensity(),player.driving)
	for key in fleet:
		var owned: VehicleScript = fleet[key]
		var car_point := Vector2(owned.global_position.x,owned.global_position.z)
		owned.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover,country.driving_surface_at(car_point))
		owned.set_rain_visuals(weather.rain_intensity(),_delta)
	for npc_car in traffic:
		var npc_point := Vector2(npc_car.global_position.x,npc_car.global_position.z)
		npc_car.set_road_conditions(weather.wetness,weather.state.z,weather.snow_cover,country.driving_surface_at(npc_point))
		npc_car.set_rain_visuals(weather.rain_intensity(),_delta)
		npc_car.update_automatic_lights(maxf(world_clock.street_light_level,maxf(weather.state.y,weather.state.z)),world_clock.observer_position)
	update_npc_detail(_delta)
	for resident in pedestrians:
		if resident.rural_resident or resident.has_daily_schedule:
			resident.update_daily_routine(world_clock.hour)
	var npc := nearby_pedestrian()
	nearby_name = npc.display_name if npc != null else ""
	if greeting_requested:
		greeting_requested = false
		greet_pedestrian()
	greeting_remaining = maxf(0.0,greeting_remaining-_delta)
	if greeting_remaining <= 0.0:
		greeting_message = ""
	if interaction_requested:
		interaction_requested = false
		if not open_surrender() and not open_dealership() and not open_fuel_station() and not open_workshop() and not open_race() and not open_city_race() and not deliver_market_package() and not transfer_parcel() and not open_market() and not open_service_shop() and not interact_farm_work() and not interact_cleanup() and not interact_taxi() and not country.start_research_analysis(player.global_position,not player.driving) and not country.open_dam_access(player.global_position,not player.driving) and not country.inspect_dam_access(player.global_position,not player.driving) and not country.inspect_reservoir(player.global_position,not player.driving) and not country.inspect_waterworks(player.global_position,not player.driving) and not country.read_valley_camp(player.global_position,not player.driving) and not country.inspect_west_relay(player.global_position,not player.driving) and not country.analyze_observatory(player.global_position,not player.driving) and not country.activate_signal(player.global_position,not player.driving) and not country.open_signal_door(player.global_position,not player.driving) and not country.open_archive_panel(player.global_position,not player.driving) and not country.open_cellar_door(player.global_position,not player.driving) and not country.read_ranger_note(player.global_position,not player.driving) and not country.read_relay(player.global_position,not player.driving) and not country.read_post(player.global_position,not player.driving) and not country.read_cellar(player.global_position,not player.driving) and not country.read_archive(player.global_position,not player.driving) and not country.read_rock_cave(player.global_position,not player.driving) and not country.read_quarry_report(player.global_position,not player.driving) and not country.read_pump_receiver(player.global_position,not player.driving) and not country.read_mine_report(player.global_position,not player.driving) and not country.read_signal_record(player.global_position,not player.driving):
			if not open_theft_confirmation():
				interact_vehicle()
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
	advance_taxi_animation(_delta)
	if is_instance_valid(landscape) and is_instance_valid(weather):
		landscape.update_foliage(weather.wind,weather.wind_time)
		landscape.set_snow_cover(weather.snow_cover)
		landscape.set_canopy_light(clampf(world_clock.sun.light_energy,0.0,1.0))
	refresh_hud()

func refresh_hud() -> void:
	if is_instance_valid(hud):
		refresh_minimap()
		var view := get_viewport().get_visible_rect().size
		if touch_mode() or minimap.visible:
			hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var reserved := minimap_rect(view,touch_mode()).size.x+32.0
			if touch_mode():
				reserved = maxf(reserved,160.0*touch_controls.layout_scale(view))
			hud.size.x = maxf(120.0,view.x-reserved-18.0)
		else:
			hud.autowrap_mode = TextServer.AUTOWRAP_OFF
		var hint := language.label("Left drag: move | Right drag: look") if touch_mode() else language.label("WASD | Shift | Space | V: FPS/TPS | Esc: menu")
		var mode := "FPS" if player.first_person else "TPS"
		if player.driving:
			mode = "%s  |  %d km/h" % [language.label("COCKPIT" if car.cockpit_view else "DRIVE"), roundi(absf(car.speed) * 3.6)]
			mode += " | "+car.profile_label()
			mode += " | "+language.label("Fuel")+" %d%%" % ceili(car.fuel)
			mode += " | "+language.label("Condition")+" %d%%" % ceili(car.condition)
			if car.condition<50.0:
				mode += " | "+language.label("Vehicle damaged")
			if car.fuel<=0.0:
				mode += " | "+language.label("Reserve speed")
			elif car.fuel<=15.0:
				mode += " | "+language.label("Low fuel")
			if car.road_snow>0.2:
				mode += " | "+language.label("SNOW")
			elif car.road_wetness>0.3:
				mode += " | "+language.label("WET ROAD")
			hint = language.label("WASD: drive | Space: brake | Shift: handbrake | L: lights | Q/R: indicators | H: hazards | V: view | E: exit") if not touch_mode() else language.label("Left drag: steer/drive")
		else:
			if not touch_mode():
				hint += " | "+language.label("E: enter car")+" | "+language.label("L: flashlight")
			if not nearby_name.is_empty() and not touch_mode():
				hint += " | "+language.label("F: greet %s") % nearby_name
		hud.text = "ROADS YET UNKNOWN  |  %s  |  %s  |  %s  |  %s  |  %s  |  %d FPS\n%s\n%s" % [str(ProjectSettings.get_setting("application/config/version")),world_clock.time_text(), ("%s %d | %d °C" % [language.label(climate.season),climate.season_day,roundi(climate.temperature_c)]), language.label(weather.display_text()), mode, Engine.get_frames_per_second(), hint, language.label(interaction_message)]
		hud.text += "\n" + ("%s | %s" % [language.label("Winter outfit" if player.thermal.outfit==2 else player.thermal.OUTFITS[player.thermal.outfit]),language.label(player.thermal.status_text())]) + " | " + language.label("Outfit" if touch_mode() else "O: outfit | F5: save | F9: load")
		hud.text += " | $%d" % economy.cash
		if wanted_level>0:
			hud.text += "\n"+language.label("Wanted")+" "+("★".repeat(wanted_level))+" | "+str(ceili(wanted_remaining))+"s"
			if active_police_count()>0:
				hud.text += " | "+language.label("Police pursuit" if any_police_contact() else "Police searching")+" | "+language.label("Police units")+": "+str(active_police_count())
				if active_officer_count()>0:
					hud.text += " | "+language.label("Officers on foot")+": "+str(active_officer_count())
				if arrest_progress>0.0:
					hud.text += " | "+language.label("Arrest imminent")+" "+str(ceili(ARREST_SECONDS-arrest_progress))+"s"
			if can_surrender():
				hud.text += "\n"+language.label("Surrender" if touch_mode() else "E: surrender")
			if player.driving and bool(stolen_vehicles.get(active_vehicle_id,false)):
				hud.text += " | "+language.label("Leave stolen vehicle to cool down")
		if player.driving and bool(stolen_vehicles.get(active_vehicle_id,false)):
			hud.text += "\n"+language.label("Stolen vehicle")
		refresh_navigation_panel()
		refresh_dialogue_panel()
		refresh_navigation_marker()
		if economy.delivery_active:
			hud.text += "\n"+language.label("Delivery")+": "+language.label(economy.delivery_label())+" | "+delivery_navigation()+" | "+language.label("Parcel in trunk" if economy.parcel_in_trunk else "Parcel carried")
			if can_transfer_parcel():
				hud.text += " | "+language.label(("Retrieve parcel" if economy.parcel_in_trunk else "Store parcel") if touch_mode() else ("E: retrieve parcel" if economy.parcel_in_trunk else "E: store parcel"))
			if can_deliver_market_package():
				hud.text += " | "+language.label("Deliver package" if touch_mode() else "E: deliver package")
		if not player.driving:
			var nearby_car := nearby_owned_vehicle()
			if nearby_car!=null:
				var owned_label := "Vehicle for sale"
				for key in fleet:
					if fleet[key]==nearby_car and bool(owned_vehicles.get(key,false)):
						owned_label = "Owned vehicle"
						break
				hud.text += "\n"+language.label(owned_label)+": "+nearby_car.profile_label()
		if can_trade_at_dealership():
			hud.text += "\n"+language.label("Vehicle dealership" if touch_mode() else "E: vehicle dealership")
		elif not nearby_sale_vehicle_id().is_empty():
			hud.text += "\n"+language.label("Take vehicle" if touch_mode() else "E: take vehicle")
		if can_refuel():
			hud.text += "\n"+language.label("Vehicle service" if touch_mode() else "E: vehicle service")
		if can_use_workshop():
			hud.text += "\n"+language.label("Workshop" if touch_mode() else "E: workshop")
		if can_start_race():
			hud.text += "\n"+language.label("Time trial" if touch_mode() else "E: time trial")
		if can_start_city_race():
			hud.text += "\n"+language.label("City Circuit" if touch_mode() else "E: city circuit")
		var race_text := race_hud()
		if not race_text.is_empty():
			hud.text += "\n"+race_text
		refresh_taxi_passenger()
		if economy.taxi_stage>0:
			hud.text += "\n"+taxi_progress_text()
		if can_interact_taxi():
			hud.text += "\n"+language.label(("Board passenger" if economy.taxi_stage==1 else "Finish taxi trip") if touch_mode() else ("E: board passenger" if economy.taxi_stage==1 else "E: finish taxi trip"))
		country.refresh_cleanup_props(economy.cleanup_active,economy.cleanup_mask)
		if economy.cleanup_active:
			hud.text += "\n"+cleanup_progress_text()
		if cleanup_action()!=-2:
			hud.text += "\n"+language.label("Cleanup work" if touch_mode() else "E: cleanup work")
		if economy.farm_step>0:
			hud.text += "\n"+farm_progress_text()
		if can_work_at_farm():
			hud.text += "\n"+language.label(("Farm work" if touch_mode() else "E: farm work") if economy.farm_step==0 else ("Inspect / finish" if touch_mode() else "E: inspect / finish"))
		if economy.sprint_bonus_remaining>0.0:
			hud.text += " | "+language.label("Sprint boost")+" "+str(ceili(economy.sprint_bonus_remaining))+"s"
		if economy.light_bonus_remaining>0.0:
			hud.text += " | "+language.label("Light boost")+" "+str(ceili(economy.light_bonus_remaining))+"s"
		if can_trade_at_market() or can_trade_at_service_shop():
			hud.text += "\n"+language.label("Shop" if touch_mode() else "E: shop")
		if save_feedback>0.0:
			hud.text += " | " + language.label(local_save.message)
		if country.can_read_ranger_note(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read ranger log" if touch_mode() else "E: read ranger log")
		if country.can_read_relay(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect relay" if touch_mode() else "E: inspect relay")
		if country.can_read_post(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect receiver" if touch_mode() else "E: inspect receiver")
		if country.can_open_cellar_door(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Open security door" if touch_mode() else "E: open security door")
		if country.can_read_cellar(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect transmitter" if touch_mode() else "E: inspect transmitter")
		if country.can_open_archive_panel(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect wall mechanism" if touch_mode() else "E: inspect wall mechanism")
		if country.can_read_archive(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read archive file" if touch_mode() else "E: read archive file")
		if country.can_read_rock_cave(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read field report" if touch_mode() else "E: read field report")
		if country.can_read_quarry_report(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read supervisor log" if touch_mode() else "E: read supervisor log")
		if country.can_read_pump_receiver(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect station receiver" if touch_mode() else "E: inspect station receiver")
		if country.can_open_signal_door(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Open signal chamber" if touch_mode() else "E: open signal chamber")
		elif not country.signal_door_open and not country.mine_report_found and not player.driving and player.global_position.distance_to(Vector3(66,-1.95,294.15))<1.8:
			hud.text += "\n"+language.label("Read the inspection log first")
		if country.can_start_research_analysis(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Start research analysis" if touch_mode() else "E: start research analysis")
		if country.research_analysis_time>0.0:
			hud.text += "\n"+language.label("Analyzing beacon...")+" "+str(ceili(country.research_analysis_time))+" s"
		if country.research_record_remaining>0.0:
			hud.text += "\n"+language.label(country.RESEARCH_RECORD_TEXT)
		if country.can_open_dam_access(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Open inspection gate" if touch_mode() else "E: open inspection gate")
		if country.can_inspect_dam_access(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect chamber archive" if touch_mode() else "E: inspect chamber archive")
		if country.dam_access_remaining>0.0:
			hud.text += "\n"+language.label(country.DAM_ACCESS_TEXT)
		if country.can_inspect_reservoir(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect reservoir archive" if touch_mode() else "E: inspect reservoir archive")
		if country.reservoir_record_remaining>0.0:
			hud.text += "\n"+language.label(country.RESERVOIR_RECORD_TEXT)
		if country.can_inspect_waterworks(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect waterworks receiver" if touch_mode() else "E: inspect waterworks receiver")
		if country.waterworks_record_remaining>0.0:
			hud.text += "\n"+language.label(country.WATERWORKS_TEXT)
		if country.can_read_valley_camp(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read camp log" if touch_mode() else "E: read camp log")
		if country.valley_camp_remaining>0.0:
			hud.text += "\n"+language.label(country.VALLEY_CAMP_TEXT)
		if country.can_inspect_west_relay(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Inspect western relay" if touch_mode() else "E: inspect western relay")
		if country.west_relay_remaining>0.0:
			hud.text += "\n"+language.label(country.WEST_RELAY_TEXT)
		if country.can_analyze_observatory(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Analyze signal" if touch_mode() else "E: analyze signal")
		elif not country.signal_event_done and not player.driving and player.global_position.distance_to(country.OBSERVATORY_TERMINAL)<1.9:
			hud.text += "\n"+language.label("Decode the quarry signal first")
		if country.observatory_record_remaining>0.0:
			hud.text += "\n"+language.label(country.OBSERVATORY_RECORD_TEXT)
		if country.can_activate_signal(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Activate signal console" if touch_mode() else "E: activate signal console")
		if country.signal_event_running:
			hud.text += "\n"+language.label("Decoding signal...")
		if country.signal_event_remaining>0.0:
			hud.text += "\n"+language.label(country.SIGNAL_EVENT_TEXT)
		if country.can_read_signal_record(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read signal record" if touch_mode() else "E: read signal record")
		if country.signal_record_remaining>0.0:
			hud.text += "\n"+language.label(country.SIGNAL_RECORD_TEXT)
		if country.can_read_mine_report(player.global_position,not player.driving):
			hud.text += "\n"+language.label("Read inspection log" if touch_mode() else "E: read inspection log")
		if country.mine_report_remaining>0.0:
			hud.text += "\n"+language.label(country.MINE_REPORT_TEXT)
		if country.pump_receiver_remaining>0.0:
			hud.text += "\n"+language.label(country.PUMP_RECEIVER_TEXT)
		if country.quarry_report_remaining>0.0:
			hud.text += "\n"+language.label(country.QUARRY_REPORT_TEXT)
		if country.cave_remaining>0.0:
			hud.text += "\n"+language.label(country.ROCK_CAVE_TEXT)
		if country.archive_remaining>0.0:
			hud.text += "\n"+language.label(country.ARCHIVE_TEXT)
		if country.cellar_remaining>0.0:
			hud.text += "\n"+language.label(country.CELLAR_TEXT)
		if country.post_remaining>0.0:
			hud.text += "\n"+language.label(country.POST_TEXT)
		if country.relay_remaining>0.0:
			hud.text += "\n"+language.label(country.RELAY_TEXT)
		if country.note_remaining>0.0:
			hud.text += "\n"+language.label(country.RANGER_NOTE_TEXT)
		if country.discovery_remaining>0.0:
			hud.text += "\n"+language.label("Location discovered")+": "+language.label(country.discovery_name)

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(player):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode in [KEY_F5,KEY_F9]:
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
		touch_controls.queue_redraw()
