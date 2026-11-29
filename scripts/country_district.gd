extends Node3D
## Flat, continuous authored extension. World coordinates remain compatible with old saves.
const SOUTH_END := 400.0
const WIDTH := 160.0
const AREA := 80000.0
const CEDAR_GLEN_LEVEL := 2.4
const CEDAR_MARKET_SITE := Rect2(-92,19,8,8)
const CEDAR_MARKET_PARKING := Rect2(-100.5,23.5,3,5)
const CEDAR_MARKET_KEEPER := Vector3(-85.0,2.45,23)
var cedar_market_wall_count := 0
var cedar_market_shelf_count := 0
var cedar_market_product_count := 0
const CEDAR_WEST_WALK := Rect2(-114.5,6,2,32)
const CEDAR_EAST_WALK := Rect2(-97.5,6,2,30)
var cedar_walk_count := 0
const CEDAR_TOWN_LINK := Rect2(-104,40,66,6)
const CEDAR_LINK_Z := 43.0
const CEDAR_TURN_PAD := Rect2(-111,2,14,12)
const CEDAR_JUNCTION_PAD := Rect2(-109,36,13,12)
const CEDAR_GLEN_SITE := Rect2(-140,0,60,50)
const CEDAR_GLEN_DRIVEWAYS := [Rect2(-120,10,13,4),Rect2(-101,10,8,4),Rect2(-120,32,13,4),Rect2(-101,32,8,4)]
var cedar_glen_house_count := 0
var cedar_glen_mailbox_count := 0
const NORTH_MEADOW_SITE := Rect2(-133,64,14,12)
const NORTH_MEADOW_LEVEL := 3.8
const MARKET_DELIVERY_POINT := Vector3(-120,3.8,70)
const DEALER_POINT := Vector3(26.0,0.0,66.8)
const SERVICE_SHOP_SITE := Rect2(19.5,78.0,15.0,8.0)
const SERVICE_SHOP_COUNTER := Vector3(27,0.0,83.0)
const SERVICE_SHOP_KEEPER := Vector3(27,0.05,85.38)
const WORKSHOP_BAY := Rect2(42.4,88.3,3.2,4.4)
const WORKSHOP_SITE := Rect2(39.0,86.0,10.0,9.0)
const WORKSHOP_MECHANIC := Vector3(47.0,0.05,89.8)
const FUEL_BAYS := [Rect2(9.7,76,1.4,8),Rect2(14.0,76,1.4,8)]
const FARM_BOARD := Vector3(-19,0.0,76)
const CLEANUP_BOARD := Vector3(22,0,110)
const CLEANUP_POINTS := [Vector3(26,0,113),Vector3(28,0,119),Vector3(26,0,128)]
var cleanup_props: Array[Node3D] = []
const RACE_START := Vector3(2,0.02,58)
const RACE_POINTS := [Vector3(2,0.02,80),Vector3(2,0.02,105),Vector3(2,0.02,130),Vector3(2,0.02,153)]
var race_markers: Array[Node3D] = []
const CITY_RACE_START := Vector3(2,0.02,25)
const CITY_RACE_POINTS := [Vector3(2,0.02,41),Vector3(20,0.02,41),Vector3(36,0.02,41),Vector3(36,0.02,0),Vector3(36,0.02,-41),Vector3(18,0.02,-41),Vector3(2,0.02,-41),Vector3(2,0.02,0),Vector3(2,0.02,25)]
var city_race_markers: Array[Node3D] = []
const FARM_CHECKPOINTS := [Vector3(-19,0.0,88),Vector3(-19,0.0,105),Vector3(-19,0.0,122)]
const NORTH_MEADOW_PATH := Rect2(-119,68,22,4)
var north_meadow_vegetation_count := 0
var north_meadow_rock_count := 0
const DAM_PASSAGE := Rect2(-126,112,4,22)
const DAM_PASSAGE_LEVEL := 2.3
const DAM_ACCESS_ROOM := Rect2(-128,102,8,10)
const RESEARCH_RAMP := Rect2(-120,104,12,6)
const RESEARCH_STATION := Rect2(-108,102,8,10)
const RESEARCH_LEVEL := -1.5
const RESEARCH_CONSOLE := Vector3(-101.65,-0.38,107)
const RESEARCH_ANALYSIS_SECONDS := 5.0
const RESEARCH_RECORD_TEXT := "Research analysis: The signal is a synchronized location beacon. A second array is active somewhere beyond the Northstar district."
var research_analysis_done := false
var research_analysis_time := 0.0
var research_record_remaining := 0.0
var research_display_material: StandardMaterial3D
var research_equipment_count := 0
var research_rack_count := 0
var research_light_count := 0
const DAM_ACCESS_GATE := Vector3(-124,3.5,112)
const DAM_ACCESS_TERMINAL := Vector3(-124,3.25,104.5)
const DAM_ACCESS_TEXT := "Inspection chamber: The sealed station is isolated from the reservoir. Its original access shaft is marked on the maintenance plan."
var dam_access_open := false
var dam_access_found := false
var dam_access_remaining := 0.0
var dam_gate_body: StaticBody3D
var dam_gate_mesh: MeshInstance3D
var dam_terminal_material: StandardMaterial3D
const DAM_PASSAGE_PATH := Rect2(-124,136,25,4)
var dam_passage_segment_count := 0
var dam_passage_lamp_count := 0
const RESERVOIR_WATER := Rect2(-136,150,24,30)
const RESERVOIR_FENCE := Rect2(-138,148,28,34)
const RESERVOIR_LEVEL := 1.2
const RESERVOIR_PIER := Rect2(-120,172,13,4)
const RESERVOIR_PIER_LEVEL := 2.50
const RESERVOIR_STATION := Rect2(-94,184,10,10)
const RESERVOIR_STATION_LEVEL := 2.3
const RESERVOIR_CONSOLE := Vector3(-86.6,3.2,189)
const RESERVOIR_RECORD_TEXT := "Reservoir archive: The submerged station is sealed. A dry inspection passage connects it to the old dam service platform."
var reservoir_record_found := false
var reservoir_record_remaining := 0.0
var reservoir_console_material: StandardMaterial3D
var reservoir_equipment_count := 0
var reservoir_pier_rail_count := 0
var reservoir_station_wall_count := 0
var reservoir_understory_count := 0
var reservoir_reed_count := 0
var reservoir_barrier_count := 0
const WATERWORKS_SITE := Rect2(-136,214,18,16)
const WATERWORKS_LEVEL := 2.4
const WATERWORKS_SPUR := Rect2(-120,220,12,4)
const WATERWORKS_RECEIVER := Vector3(-131,3.55,222)
const WATERWORKS_TEXT := "Waterworks receiver: The last transmission originated at a submerged station. A pipeline survey points to the reservoir."
var waterworks_record_found := false
var waterworks_record_remaining := 0.0
var waterworks_receiver_material: StandardMaterial3D
var waterworks_pump_count := 0
var waterworks_wall_count := 0
var waterworks_rock_count := 0
const NORTH_VALLEY_SITE := Rect2(-140,260,60,60)
var north_valley_tree_count := 0
const VALLEY_CAMP_SITE := Rect2(-100,268,12,12)
const VALLEY_CAMP_LEVEL := 3.2
const VALLEY_CAMP_PATH := Rect2(-110,272,12,4)
const VALLEY_CAMP_NOTE := Vector3(-94,4.0,276)
const VALLEY_CAMP_TEXT := "Camp log: The receiver was moved to the old waterworks. Follow the service road beyond the valley."
var valley_camp_found := false
var valley_camp_remaining := 0.0
var valley_camp_note_mesh: MeshInstance3D
const VALLEY_CABIN_SITE := Rect2(-131,281,10,10)
const VALLEY_CABIN_LEVEL := 4.0
const VALLEY_CABIN_PATH := Rect2(-122,284,22,4)
var valley_cabin_wall_count := 0
var valley_understory_count := 0
const VALLEY_LINK_Z := 314.0
const VALLEY_LINK := Rect2(-110,310,126,8)
var world
var landmark_names := ["Pineway Service","Alder Farm","Pineway Rest Area","Old Pine Ranger Station","Old Pine Relay","Southwood Listening Post","Southwood Shelter","Southwood Lookout","Southwood Rock Shelter","Abandoned Quarry","Old Pumping Station","Lower Quarry Access","Old Mine Gallery","Sealed Signal Chamber","Northstar Highlands","Northstar Observatory","Western Ridge Relay","Valley Forest Cabin","Valley Field Camp","Old Waterworks","Northstar Reservoir","Reservoir Service Station","Dam Inspection Passage","Dam Access Chamber","Northstar Research Station","Northstar Meadows","Cedar Glen","Cedar Glen Market"]
const RANGER_SITE := Rect2(43,58,13,12)
var ranger_discovered := false
var discovery_remaining := 0.0
var ranger_wall_count := 0
const RANGER_NOTE_POSITION := Vector3(46,0.86,61.1)
const RANGER_NOTE_TEXT := "Ranger log: The radio went silent last night. Check the old relay on the ridge."
var ranger_note_found := false
var ranger_note_mesh: MeshInstance3D
var note_remaining := 0.0
const RELAY_SITE := Rect2(46,78,8,8)
const RELAY_PANEL := Vector3(50,2.52,82)
const RELAY_TEXT := "Relay log: Signal received at 02:17. Origin unknown. Someone was here before us."
var relay_discovered := false
var relay_note_found := false
var relay_remaining := 0.0
var discovery_name := "Old Pine Ranger Station"
var relay_tower_legs := 0
var tree_count := 0
var southwood_tree_count := 0
var southwood_rock_count := 0
var ridge_forest_tree_count := 0
const LOOKOUT_SITE := Rect2(26,242,12,8)
const LOOKOUT_LEVEL := 1.65
var lookout_discovered := false
var lookout_wall_count := 0
var ridge_detail_count := 0
var ridge_understory_count := 0
var ridge_bird_audio: AudioStreamPlayer3D
var ridge_bird_timer := 4.0
var ridge_bird_random := RandomNumberGenerator.new()
const CreekShader = preload("res://shaders/creek_water.gdshader")
const CREEK_X := -26.0
const CREEK_START := 208.0
const CREEK_END := 252.0
var creek_audio: AudioStreamPlayer3D
var creek_bridge: MeshInstance3D
var creek_bank_rock_count := 0
const CASCADE_Z := 238.0
const CASCADE_DROP := 0.48
var cascade_rock_count := 0
var cascade_moss_count := 0
var creek_pool_mesh: MeshInstance3D
const ROCK_CAVE_SITE := Rect2(-48,242,12,8)
const ROCK_CAVE_LEVEL := 0.80
const ROCK_CAVE_NOTE := Vector3(-42,1.58,244.65)
const ROCK_CAVE_TEXT := "Field report: The signal was stronger near the old quarry. Follow the marked survey route before the next transmission."
var cave_note_found := false
var cave_remaining := 0.0
var rock_cave_mesh: MeshInstance3D
var rock_cave_body: StaticBody3D
const QUARRY_SITE := Rect2(-20,276,66,34)
var quarry_discovered := false
var quarry_rock_count := 0
var quarry_terrain: MeshInstance3D
const PROCESSING_HALL_SITE := Rect2(-4,292,12,16)
const PROCESSING_HALL_LEVEL := 0.10
var processing_wall_count := 0
var conveyor_roller_count := 0
var quarry_container_count := 0
const QUARRY_YARD_LEVEL := 0.18
var quarry_vehicle_count := 0
var quarry_pile_count := 0
var quarry_fence_sections := 0
var crew_cabin_wall_count := 0
const QUARRY_OFFICE_SITE := Rect2(-1,278,8,6)
const QUARRY_OFFICE_LEVEL := 0.18
const QUARRY_REPORT := Vector3(1,1.04,279.0)
const QUARRY_REPORT_TEXT := "Quarry supervisor log: The equipment was shut down after the last signal. The survey team moved a receiver into the old pumping station."
var quarry_report_found := false
var quarry_report_remaining := 0.0
var quarry_office_wall_count := 0
const PUMP_STATION_SITE := Rect2(-18,264,12,8)
const PUMP_STATION_LEVEL := 0.18
const PUMP_FLOODED_BAY := Rect2(-17.8,264.2,4.8,7.6)
const PUMP_WATER_LEVEL := 0.50
const PUMP_RECEIVER := Vector3(-9,1.10,265.25)
const PUMP_RECEIVER_TEXT := "Receiver log: The pulses repeat from beneath the quarry. The survey team sealed the lower access after the last inspection."
var pump_station_seen := false
var pump_receiver_found := false
var pump_receiver_remaining := 0.0
var pump_wall_count := 0
var pump_machine_count := 0
const QUARRY_TUNNEL_CUTOUT := Rect2(44,294,10,20)
const QUARRY_TUNNEL_ENTRY_LEVEL := 1.0
const QUARRY_TUNNEL_FLOOR_LEVEL := -2.0
var quarry_tunnel_ramp: MeshInstance3D
var quarry_tunnel_floor: MeshInstance3D
var quarry_tunnel_lights: Array[OmniLight3D] = []
const MINE_GALLERY_CUTOUT := Rect2(54,304,16,10)
const MINE_TECH_CUTOUT := Rect2(62,294,8,10)
const MINE_REPORT := Vector3(68.0,-1.10,296.5)
const MINE_REPORT_TEXT := "Mine inspection log: The receiver responds to an unknown installation below the old shaft. Access to the signal chamber was sealed."
var mine_report_found := false
var mine_report_remaining := 0.0
var mine_rail_tie_count := 0
var mine_cart_count := 0
var mine_support_count := 0
const SIGNAL_CHAMBER_CUTOUT := Rect2(60,282,10,12)
const SIGNAL_DOOR_CENTER := Vector3(66,-0.85,294.15)
const SIGNAL_RECORD := Vector3(62, -1.05, 285.0)
const SIGNAL_RECORD_TEXT := "Signal chamber record: The installation is not transmitting a distress call. It is receiving a repeating pattern from a second site. The next pulse is approaching."
var signal_door: Node3D
var signal_door_body: StaticBody3D
var signal_door_open := false
var signal_record_found := false
var signal_record_remaining := 0.0
var signal_audio: AudioStreamPlayer3D
var signal_light: OmniLight3D
var signal_phase := 0.0
const SIGNAL_DOOR_DURATION := 1.15
var signal_door_progress := 0.0
var signal_door_audio: AudioStreamPlayer3D
const SIGNAL_ACTIVATOR := Vector3(66.9,-1.02,289.0)
const SIGNAL_EVENT_DURATION := 6.0
const SIGNAL_EVENT_TEXT := "Decoded signal: Northstar Observatory. The repeated pulse contains a location identifier, not a distress message."
var signal_event_done := false
var signal_event_elapsed := 0.0
var signal_event_running := false
var signal_event_remaining := 0.0
var signal_glow: StandardMaterial3D
var signal_event_audio: AudioStreamPlayer3D
const HIGHLAND_START := 320.0
const OBSERVATORY_SITE := Rect2(20,382,16,14)
const OBSERVATORY_LEVEL := 8.4
var highland_terrain: MeshInstance3D
var highland_rock_count := 0
var highland_seen := false
const OBSERVATORY_BUILDING := Rect2(22,384,12,10)
const OBSERVATORY_PARKING := Rect2(10,376,10,8)
const OBSERVATORY_ACCESS := Rect2(0,378,22,4)
const DISH_SITE := Rect2(38,370,12,12)
var observatory_seen := false
var observatory_wall_count := 0
var observatory_dome: MeshInstance3D
var observatory_dish: MeshInstance3D
var highland_tree_count := 0
const OBSERVATORY_TERRACE := Rect2(36,386,8,8)
const OBSERVATORY_TERMINAL := Vector3(32.4,9.52,387.2)
const OBSERVATORY_RECORD_TEXT := "Northstar analysis: The quarry pattern matches an unregistered relay on the western ridge. The signal is being redirected, not generated here."
var observatory_record_found := false
var observatory_record_remaining := 0.0
var observatory_monitor_count := 0
var observatory_partition_count := 0
var observatory_terrace_rail_count := 0
var observatory_screen_material: StandardMaterial3D
const WEST_RIDGE_SITE := Rect2(-140,320,60,80)
const WEST_RELAY_SITE := Rect2(-134,370,12,12)
const WEST_RELAY_LEVEL := 11.5
const WEST_RELAY_CONSOLE := Vector3(-129.4,12.55,371.5)
const WEST_RELAY_TEXT := "Western relay: The signal has been redirected toward the northern valley. A maintenance route is marked in the relay archive."
var west_relay_found := false
var west_relay_remaining := 0.0
var west_relay_indicator: StandardMaterial3D
var west_tower_support_count := 0
var west_ridge_rock_count := 0
const POST_SITE := Rect2(25,175,10,10)
const POST_PANEL := Vector3(30,0.95,182.1)
const POST_TEXT := "Receiver log: The signal was a recorded distress call. The original transmitter is still missing."
var post_discovered := false
var post_note_found := false
var post_remaining := 0.0
var post_wall_count := 0
const SHELTER_SITE := Rect2(-31,172,14,16)
var shelter_wall_count := 0
const CELLAR_CUTOUT := Rect2(-16,176,10,18)
var cellar_floor: MeshInstance3D
var cellar_ramp: MeshInstance3D
const CELLAR_TRANSMITTER := Vector3(-9,-2.05,192)
const CELLAR_TEXT := "Transmitter log: The distress call was scheduled to repeat. Someone sealed the original recording below Shelter 07."
var cellar_note_found := false
var cellar_remaining := 0.0
const CELLAR_DOOR_CENTER := Vector3(-11,-1.85,189)
var cellar_door: Node3D
var cellar_door_body: StaticBody3D
var cellar_door_open := false
var cellar_door_progress := 0.0
const CELLAR_DOOR_DURATION := 1.15
var cellar_door_audio: AudioStreamPlayer3D
var cellar_emergency_lights: Array[OmniLight3D] = []
const ARCHIVE_CUTOUT := Rect2(-6,186,16,8)
const ARCHIVE_DOCUMENT := Vector3(7.5,-2.05,192)
const ARCHIVE_TEXT := "Archive file: Shelter 07 was not a rescue station. It was monitoring a signal from beyond the southern forest."
var archive_note_found := false
var archive_remaining := 0.0
const ARCHIVE_PANEL_CENTER := Vector3(-5.85,-1.55,191)
var archive_panel: Node3D
var archive_panel_body: StaticBody3D
var archive_panel_open := false
var crop_count := 0
var nature_detail_count := 0
var farm_track_count := 0
const PondShader = preload("res://shaders/pond_water.gdshader")
const POND_CENTER := Vector2(51.0,126.0)
const POND_LEVEL := 0.09
const POND_CUTOUT := Rect2(44,119,14,14)
var pond_bank_segments := 0
var pond_detail_count := 0
var pond_material: ShaderMaterial
var pond_ripple_count := 0
var splash_count := 0
var splash_drops: MultiMeshInstance3D
var splash_audio: AudioStreamPlayer3D
var drops_per_step := 12
var pond_ripples: Array[Vector4] = [Vector4(0,0,10,0),Vector4(0,0,10,0)]
var pond_step_distance := 0.0
var pond_last_position := Vector3.ZERO
var pond_was_wading := false
var driving_surfaces: Array[Dictionary] = []

func build(game_world) -> void:
	world = game_world
	var box: Callable = world._box
	# Preserve the original ground except a small rectangular terrain patch.
	for region in [Rect2(-80,50,160,69),Rect2(-80,133,160,7),Rect2(-80,119,124,14),Rect2(58,119,22,14)]:
		var mid: Vector2 = region.get_center()
		box.call(Vector3(mid.x,-0.5,mid.y),Vector3(region.size.x,1,region.size.y),Color("#59644b"),true)
	_build_pond_basin()
	# Seamless extension of the existing southern approach; no new NPC routes yet.
	world.road_network._segment(box,Vector2(0,49),Vector2(0,164),0.0,0.0)
	box.call(Vector3(79.5,1.8,185),Vector3(0.25,3.8,271),Color("#70746a"),true)
	# Open the western quarry edge between z=308 and z=320.
	box.call(Vector3(-79.5,1.8,178.75),Vector3(0.25,3.8,258.5),Color("#70746a"),true)
	_service_stop()
	_build_workshop()
	_farm()
	_rest_area()
	_build_police_station()
	_build_trees()
	_service_details()
	_farm_details()
	_build_farm_work_points()
	_build_race_markers()
	_build_farm_tracks()
	_rest_details()
	_build_ranger_station()
	_build_relay()
	_build_walkable_mound()
	_build_pond()
	_build_pond_shore()
	_build_pond_splash()
	_build_nature_details()
	_build_southwood()
	_build_ridge_forest()
	_build_ridge_lookout()
	_build_ridge_understory()
	_build_creek()
	_build_cascade_details()
	_build_rock_cave()
	_build_quarry()
	_build_processing_hall()
	_build_quarry_yard()
	_build_quarry_office()
	_build_pump_station()
	_build_quarry_tunnel()
	_build_mine_gallery()
	_build_signal_chamber()
	_build_highlands()
	_build_observatory()
	_build_observatory_interior()
	_build_highland_trees()
	_build_western_ridge()
	_build_northern_valley()
	_build_valley_link()
	_build_valley_cabin()
	_build_valley_camp()
	_build_waterworks_district()
	_build_reservoir_district()
	_build_reservoir_pier()
	_build_reservoir_station()
	_build_reservoir_understory()
	_build_dam_district()
	_build_north_meadows()
	_build_cedar_glen()
	_build_valley_understory()
	_build_listening_post()
	_build_shelter()
	_build_cellar()
	_build_archive()
	# Original, non-real-world direction sign.
	box.call(Vector3(7,1.1,56),Vector3(0.10,2.2,0.10),Color("#727779"),true)
	box.call(Vector3(7,2.25,56),Vector3(3.0,0.9,0.10),Color("#36594e"))
	_sign_text("PINEWAY  ↑",Vector3(7,2.25,55.94),PI,0.009)

func _box(p: Vector3,s: Vector3,c: String,solid: bool=false) -> MeshInstance3D:
	# Register only actual horizontal ground overlays, not walls or furniture.
	if s.y<=0.10:
		var surface := ""
		match c:
			"#626360": surface = "asphalt"
			"#a5a29a": surface = "concrete"
			"#8c8370", "#a49a85": surface = "gravel"
			"#655645", "#87715a": surface = "soil"
		if not surface.is_empty():
			driving_surfaces.append({"rect":Rect2(Vector2(p.x-s.x*0.5,p.z-s.z*0.5),Vector2(s.x,s.z)),"kind":surface})
	return world._box(p,s,Color(c),solid)

func driving_surface_at(point: Vector2) -> String:
	# Latest overlays take precedence; road network remains authoritative.
	if world.road_network.is_road(point):
		return "asphalt"
	if point.x>=-130.0 and point.x<=highland_road_x(360.0)+2.0 and absf(point.y-west_ridge_trail_z(point.x))<=3.0:
		return "gravel"
	if point.y>=260.0 and point.y<=west_ridge_trail_z(-110.0) and absf(point.x-north_valley_road_x(point.y))<=3.0:
		return "gravel"
	if CEDAR_TOWN_LINK.has_point(point) or CEDAR_TURN_PAD.has_point(point) or CEDAR_JUNCTION_PAD.has_point(point) or CEDAR_MARKET_PARKING.has_point(point):
		return "asphalt"
	if CEDAR_GLEN_SITE.has_point(point):
		if absf(point.x-cedar_glen_road_x(point.y))<=3.0:
			return "asphalt"
		for driveway in CEDAR_GLEN_DRIVEWAYS:
			if driveway.has_point(point):
				return "gravel"
	if NORTH_MEADOW_PATH.has_point(point) or (point.x< -80.0 and point.y>=50.0 and point.y<100.0 and absf(point.x-north_meadow_road_x(point.y))<=3.0):
		return "gravel"
	if DAM_PASSAGE_PATH.has_point(point) or (point.x< -80.0 and point.y>=100.0 and point.y<140.0 and absf(point.x-dam_road_x(point.y))<=3.0):
		return "gravel"
	if DAM_PASSAGE.has_point(point) or DAM_ACCESS_ROOM.has_point(point) or research_contains(point):
		return "concrete"
	if point.x< -80.0 and point.y>=140.0 and point.y<200.0 and absf(point.x-reservoir_road_x(point.y))<=3.0:
		return "gravel"
	if WATERWORKS_SPUR.has_point(point) or (point.x< -80.0 and point.y>=200.0 and point.y<260.0 and absf(point.x-waterworks_road_x(point.y))<=3.0):
		return "gravel"
	if VALLEY_CAMP_PATH.has_point(point):
		return "gravel"
	if VALLEY_CABIN_PATH.has_point(point):
		return "gravel"
	if VALLEY_LINK.has_point(point):
		return "gravel"
	if OBSERVATORY_PARKING.has_point(point):
		return "asphalt"
	if OBSERVATORY_ACCESS.has_point(point):
		return "gravel"
	if point.y>=HIGHLAND_START and point.y<=SOUTH_END and absf(point.x-highland_road_x(point.y))<=4.0:
		return "gravel"
	for i in range(driving_surfaces.size()-1,-1,-1):
		if driving_surfaces[i].rect.has_point(point):
			return driving_surfaces[i].kind
	return "grass" if point.y>=49.0 else "asphalt"

func _sign_text(value: String,p: Vector3,yaw: float,pixel: float=0.012) -> void:
	var label := Label3D.new()
	label.text = value
	label.position = p
	label.rotation.y = yaw
	label.font_size = 48
	label.pixel_size = pixel
	label.modulate = Color("#f3eee1")
	label.outline_size = 3
	label.double_sided = false
	add_child(label)

func is_fuel_bay(p: Vector3) -> bool:
	if absf(p.y)>0.6:
		return false
	for bay in FUEL_BAYS:
		if bay.has_point(Vector2(p.x,p.z)):
			return true
	return false

func _service_stop() -> void:
	# Two access lanes and paved forecourt, without curb steps.
	_box(Vector3(21,0.011,80),Vector3(32,0.022,28),"#626360")
	for z in [69.0,91.0]:
		_box(Vector3(4.5,0.011,z),Vector3(4,0.022,6),"#626360")
	_build_service_shop()
	# Flat canopy with collision-bearing columns and pump bodies.
	_box(Vector3(12.5,3.75,80),Vector3(10,0.32,12),"#36594e")
	_box(Vector3(12.5,3.52,80),Vector3(9.8,0.15,11.8),"#dedad1")
	for x in [8.6,16.4]:
		for z in [75.0,85.0]:
			_box(Vector3(x,1.75,z),Vector3(0.24,3.5,0.24),"#77746d",true)
	for z in [77.0,83.0]:
		_box(Vector3(12.5,0.055,z),Vector3(1.5,0.11,2.2),"#a5a29a")
		_box(Vector3(12.5,0.88,z),Vector3(0.64,1.7,0.78),"#36594e",true)
		_box(Vector3(12.5,1.18,z-0.4),Vector3(0.46,0.30,0.04),"#242729")
		_box(Vector3(12.5,1.18,z+0.4),Vector3(0.46,0.30,0.04),"#242729")
	for x in [20.0,23.1,26.2,29.3,32.4]:
		_box(Vector3(x,0.025,72),Vector3(0.07,0.01,4.7),"#e0ded1")

func _build_service_shop() -> void:
	# Open 1.7 m entrance, solid shell, original exterior footprint.
	_box(Vector3(27,0.024,82),Vector3(14.8,0.048,7.8),"#a5a29a")
	_box(Vector3(27,1.85,86),Vector3(15,3.7,0.24),"#d0c8b7",true)
	for x in [19.5,34.5]:
		_box(Vector3(x,1.85,82),Vector3(0.24,3.7,8),"#d0c8b7",true)
	for x in [22.825,31.175]:
		_box(Vector3(x,1.85,78),Vector3(6.65,3.7,0.24),"#d0c8b7",true)
	_box(Vector3(27,3.05,78),Vector3(1.7,1.3,0.24),"#d0c8b7",true)
	_box(Vector3(27,3.85,82),Vector3(15.6,0.30,8.5),"#3d4247",true)
	_box(Vector3(27,3.05,77.79),Vector3(14.5,0.65,0.16),"#36594e")
	_sign_text("PINEWAY SERVICE",Vector3(27,3.05,77.70),PI,0.011)
	for x in [22.0,31.0]:
		world._window_z(Vector3(x,1.75,77.85),-1,Color("#dedad1"))
	for x in [26.13,27.87]:
		_box(Vector3(x,1.17,77.83),Vector3(0.10,2.34,0.22),"#36594e")
	# Low shelf units on the side walls leave a wide central aisle.
	var palette := ["#875c45","#84906a","#d0c8b7","#a49a85","#54776d"]
	for x in [21.0,33.0]:
		var inward := 1.0 if x<27.0 else -1.0
		for z in [80.0,83.0]:
			_box(Vector3(x,0.95,z),Vector3(0.70,1.90,2.20),"#655645",true)
			for shelf in range(3):
				var h := 0.4+float(shelf)*0.46
				_box(Vector3(x+inward*0.4,h,z),Vector3(0.35,0.07,2.2),"#a49a85")
				for item in range(5):
					_box(Vector3(x+inward*0.42,h+0.15,z-0.8+float(item)*0.4),Vector3(0.22,0.24,0.22),palette[(item+shelf)%palette.size()])
	# Service counter, terminal and coffee machine.
	_box(Vector3(27,0.48,84.6),Vector3(4.0,0.96,0.80),"#87715a",true)
	_box(Vector3(27,1.0,84.6),Vector3(4.15,0.08,0.95),"#454b4d")
	_box(Vector3(26.2,1.16,84.6),Vector3(0.50,0.24,0.40),"#676d70")
	_box(Vector3(28.3,1.33,84.7),Vector3(0.56,0.62,0.54),"#292e31")
	_box(Vector3(28.3,1.40,84.41),Vector3(0.34,0.20,0.04),"#a5a29a")
	_box(Vector3(27,2.45,85.82),Vector3(4.8,0.58,0.12),"#36594e")
	_sign_text("SUPPLIES   /   COFFEE $4",Vector3(27,2.45,85.73),PI,0.005)
	for x in [23.5,30.5]:
		_box(Vector3(x,3.54,82),Vector3(1.7,0.10,0.36),"#dedad1")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x,3.25,82)
		lamp.light_color = Color("#e8dfc9")
		lamp.light_energy = 0.7
		lamp.omni_range = 6.0
		lamp.shadow_enabled = false
		add_child(lamp)

func _build_workshop() -> void:
	# Open vehicle entrance faces the approach north of this separate garage.
	_box(Vector3(44,0.014,84),Vector3(10,0.028,4),"#626360")
	_box(Vector3(39,0.014,83),Vector3(6,0.028,3),"#626360")
	_box(Vector3(44,0.025,90.5),Vector3(10,0.05,9),"#a5a29a")
	_box(Vector3(44,1.9,95),Vector3(10,3.8,0.24),"#a5a29a",true)
	for x in [39.0,49.0]:
		_box(Vector3(x,1.9,90.5),Vector3(0.24,3.8,9),"#a5a29a",true)
	for x in [40.3,47.7]:
		_box(Vector3(x,1.9,86),Vector3(2.6,3.8,0.24),"#a5a29a",true)
	_box(Vector3(44,3.4,86),Vector3(4.8,0.8,0.24),"#a5a29a",true)
	_box(Vector3(44,3.94,90.5),Vector3(10.5,0.28,9.5),"#454b4d",true)
	_box(Vector3(44,3.42,85.82),Vector3(4.6,0.62,0.14),"#36594e")
	_sign_text("PINEWAY WORKSHOP",Vector3(44,3.42,85.73),PI,0.006)
	for x in [42.4,45.6]:
		_box(Vector3(x,0.054,90.5),Vector3(0.08,0.012,4.4),"#d7ad49")
	_box(Vector3(44,0.054,92.7),Vector3(3.2,0.012,0.08),"#d7ad49")
	for z in [88.0,93.2]:
		_box(Vector3(39.8,0.48,z),Vector3(0.9,0.96,2.0),"#655645",true)
		_box(Vector3(39.8,1.0,z),Vector3(1.0,0.08,2.1),"#454b4d")
		for y in [0.35,0.65]:
			_box(Vector3(40.27,y,z),Vector3(0.06,0.05,1.4),"#a5a29a")
	_box(Vector3(47.7,0.7,93.2),Vector3(1.1,1.4,1.3),"#875b42",true)
	for x in [41.5,46.5]:
		_box(Vector3(x,3.7,90.5),Vector3(0.25,0.1,2.8),"#dedad1")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x,3.3,90.5)
		lamp.light_energy = 0.65
		lamp.omni_range = 6.0
		lamp.shadow_enabled = false
		add_child(lamp)

func _farm() -> void:
	_box(Vector3(-32,0.012,105),Vector3(44,0.024,49),"#655645")
	for i in range(10):
		_box(Vector3(-49+i*3.1,0.035,105),Vector3(1.6,0.07,39),"#87715a")
	# The barn is a solid exterior with a simple pitched roof.
	_box(Vector3(-29,2.4,68),Vector3(15,4.8,11),"#875b42",true)
	for side in [-1,1]:
		var roof := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(8.15,0.22,11.8)
		mesh.material = world._material(Color("#56514e"))
		roof.mesh = mesh
		roof.position = Vector3(-29+side*3.9,5.75,68)
		roof.rotation.z = -side*0.28
		add_child(roof)
	_box(Vector3(-29,1.8,73.58),Vector3(4.4,3.6,0.14),"#493c32")
	_box(Vector3(-29,3.95,73.65),Vector3(6,0.72,0.12),"#3d4247")
	_sign_text("ALDER FARM",Vector3(-29,3.95,73.73),0.0,0.011)
	for z in range(82,134,8):
		_box(Vector3(-9,0.60,z),Vector3(0.16,1.2,0.16),"#87715a",true)
	_box(Vector3(-9,0.83,108),Vector3(0.12,0.13,52),"#87715a",true)
	_box(Vector3(-9,0.43,108),Vector3(0.12,0.13,52),"#87715a",true)
	_box(Vector3(-13,0.014,68),Vector3(18,0.028,6),"#a5a29a")

func _rest_area() -> void:
	_box(Vector3(17,0.012,120),Vector3(24,0.024,22),"#626360")
	_box(Vector3(4.5,0.012,120),Vector3(4,0.024,6),"#626360")
	_box(Vector3(31,0.010,120),Vector3(12,0.020,22),"#a5a29a")
	for z in [114.0,126.0]:
		world._bench(Vector3(32,0,z),-1)
		world._bin(Vector3(34,0,z))
		_box(Vector3(29,0.78,z),Vector3(1.3,0.10,1.75),"#87715a",true)
		for offset in [-0.60,0.60]:
			_box(Vector3(29,0.39,z+offset),Vector3(0.12,0.78,0.12),"#454b4d")
	_box(Vector3(21,1.2,108.5),Vector3(0.12,2.4,0.12),"#727779",true)
	_box(Vector3(21,2.2,108.5),Vector3(3.8,0.8,0.12),"#36594e")
	_sign_text("PINEWAY REST AREA",Vector3(21,2.2,108.42),PI,0.0075)
	_box(Vector3(22,0.65,109),Vector3(0.12,1.3,0.12),"#676d70",true)
	_box(Vector3(22,1.25,109),Vector3(1.3,0.55,0.12),"#36594e")
	_sign_text("CLEANUP JOB",Vector3(22,1.25,109.08),0.0,0.005)
	for index in range(CLEANUP_POINTS.size()):
		var p: Vector3 = CLEANUP_POINTS[index]
		var litter := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.24,0.13,0.33)
		mesh.material = world._material(Color(["#f5d89c","#d9e8e4","#c47c4b"][index]))
		litter.mesh = mesh
		litter.position = p+Vector3.UP*0.10
		litter.rotation.y = float(index)*0.9
		add_child(litter)
		cleanup_props.append(litter)
		litter.hide()

func refresh_cleanup_props(active: bool,mask: int) -> void:
	for index in range(cleanup_props.size()):
		cleanup_props[index].visible = active and (mask & (1<<index))==0

func _build_race_markers() -> void:
	# A roadside sign plus non-colliding virtual checkpoint gates.
	_box(Vector3(5.8,1.3,59),Vector3(0.12,2.6,0.12),"#424b48",true)
	_box(Vector3(5.8,2.1,59),Vector3(2.2,0.64,0.12),"#36594e")
	_sign_text("PINEWAY TIME TRIAL",Vector3(5.8,2.1,58.92),PI,0.0045)
	_build_race_gate_set(RACE_POINTS,race_markers,false)
	_build_race_gate_set(CITY_RACE_POINTS,city_race_markers,true)

func _build_race_gate_set(points: Array, markers: Array[Node3D], city: bool) -> void:
	for i in range(points.size()):
		var gate := Node3D.new()
		gate.name = ("CityCheckpoint%d" if city else "RaceCheckpoint%d") % (i+1)
		gate.position = points[i]
		if city:
			var previous: Vector3 = CITY_RACE_START if i==0 else points[i-1]
			var direction: Vector3 = points[i]-previous
			gate.rotation.y = PI*0.5 if absf(direction.x)>absf(direction.z) else 0.0
		add_child(gate)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("#e6b849")
		material.emission_enabled = true
		material.emission = Color("#e6b849")
		material.emission_energy_multiplier = 0.65
		for spec in [[Vector3(-1.65,1.5,0),Vector3(0.10,3.0,0.10)],[Vector3(1.65,1.5,0),Vector3(0.10,3.0,0.10)],[Vector3(0,3.0,0),Vector3(3.4,0.12,0.10)]]:
			var mesh := BoxMesh.new()
			mesh.size = spec[1]
			mesh.material = material
			var bar := MeshInstance3D.new()
			bar.mesh = mesh
			bar.position = spec[0]
			bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			gate.add_child(bar)
		var label := Label3D.new()
		label.text = str(i+1)+"/"+str(points.size())
		label.position = Vector3(0,3.35,0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 48
		label.pixel_size = 0.009
		gate.add_child(label)
		gate.hide()
		markers.append(gate)

func show_race_checkpoint(index: int, city: bool = false) -> void:
	for i in range(race_markers.size()):
		race_markers[i].visible = not city and i==index
	for i in range(city_race_markers.size()):
		city_race_markers[i].visible = city and i==index

func _build_police_station() -> void:
	# Compact fictional district outpost, outside the existing service and farm lots.
	_box(Vector3(15,0.014,100),Vector3(20,0.028,12),"#626360")
	_box(Vector3(4.5,0.014,100),Vector3(4,0.028,5),"#626360")
	_box(Vector3(19,1.8,100),Vector3(9,3.6,7),"#b9bdbe",true)
	_box(Vector3(19,3.72,100),Vector3(9.5,0.24,7.5),"#283c55")
	_box(Vector3(14.44,2.8,100),Vector3(0.14,0.65,6.6),"#283c55")
	_sign_text("PINEWAY POLICE",Vector3(14.35,2.8,100),-PI/2.0,0.007)
	_box(Vector3(14.42,1.05,100),Vector3(0.10,2.1,1.5),"#43555f")
	for z in [97.8,102.2]:
		_box(Vector3(14.40,1.6,z),Vector3(0.10,1.12,1.65),"#43555f")
		_box(Vector3(14.34,1.6,z),Vector3(0.06,0.05,1.65),"#d0d5d3")
	for z in [97.0,103.0]:
		for x in [7.6,12.6]:
			_box(Vector3(x,0.032,z),Vector3(0.08,0.012,2.5),"#dedfd7")
	_sign_text("POLICE",Vector3(10.0,0.045,100),0.0,0.006)
	_box(Vector3(6.7,1.4,94.7),Vector3(0.12,2.8,0.12),"#424b48",true)
	_box(Vector3(6.7,2.4,94.7),Vector3(2.2,0.60,0.14),"#283c55")
	_sign_text("POLICE",Vector3(6.7,2.4,94.61),PI,0.007)

func _service_details() -> void:
	# Trim, pump controls and protective bollards outside the traffic aisles.
	for x in [20.0,34.0]:
		_box(Vector3(x,1.55,77.82),Vector3(0.18,3.0,0.12),"#36594e")
	_box(Vector3(27,0.13,77.25),Vector3(15,0.25,1.2),"#a5a29a")
	_box(Vector3(27,2.4,77.25),Vector3(4.0,0.18,1.35),"#36594e")
	for z in [77.0,83.0]:
		for side in [-1,1]:
			_box(Vector3(12.5+side*0.49,0.8,z),Vector3(0.10,1.0,0.12),"#292e31")
		for x in [11.85,13.15]:
			_box(Vector3(x,0.45,z+0.78),Vector3(0.15,0.9,0.15),"#d7ad49",true)
	# Original roadside price board and arcade fuel pricing.
	_box(Vector3(6.6,1.65,64),Vector3(0.20,3.3,0.22),"#424b48",true)
	_box(Vector3(6.6,2.65,64),Vector3(1.7,1.2,0.20),"#36594e")
	_sign_text("PINEWAY",Vector3(6.6,2.88,63.89),PI,0.007)
	_sign_text("FUEL $10 / 25%",Vector3(6.6,2.45,63.89),PI,0.0035)
	_sign_text("FUEL & REPAIR",Vector3(27,2.8,77.80),PI,0.005)
	_box(Vector3(26,0.85,64.9),Vector3(0.13,1.7,0.13),"#424b48",true)
	_box(Vector3(26,1.55,64.9),Vector3(3.2,0.85,0.16),"#36594e")
	_sign_text("PINEWAY AUTO SALES",Vector3(26,1.70,65.0),0.0,0.005)
	_sign_text("SPRINT $180   TRAIL $240",Vector3(26,1.40,65.0),0.0,0.0045)
	for x in [10.4,14.7]:
		for z in [76.0,84.0]:
			_box(Vector3(x,0.035,z),Vector3(1.7,0.015,0.08),"#d7ad49")

func _farm_details() -> void:
	# Small equipment shed away from the access path; solid exterior.
	_box(Vector3(-48,1.65,68),Vector3(7,3.3,5),"#7e7565",true)
	_box(Vector3(-48,3.38,68),Vector3(7.5,0.20,5.5),"#56514e")
	_box(Vector3(-48,1.35,70.56),Vector3(3.1,2.7,0.12),"#493c32")
	# Crops use one shared batch, not hundreds of individual mesh nodes.
	var crop_mesh := BoxMesh.new()
	crop_mesh.size = Vector3(0.42,0.32,0.48)
	crop_mesh.material = world._material(Color("#718052"))
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = crop_mesh
	batch.instance_count = 240
	for row in range(10):
		for plant in range(24):
			var x := -49.0+row*3.1
			var z := 87.0+plant*1.55
			var h := 0.75+0.25*sin(float(row*13+plant)*1.7)
			var basis := Basis.IDENTITY.scaled(Vector3(1,h,1))
			batch.set_instance_transform(row*24+plant,Transform3D(basis,Vector3(x,0.07+0.16*h,z)))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	add_child(instance)
	crop_count = batch.instance_count

func farm_target(step: int) -> Vector3:
	if step>=1 and step<=3:
		return FARM_CHECKPOINTS[step-1]
	return FARM_BOARD

func _build_farm_work_points() -> void:
	var p := FARM_BOARD+Vector3(-2,0,0)
	_box(p+Vector3(0,0.9,0),Vector3(0.13,1.8,0.13),"#87715a",true)
	_box(p+Vector3(0,1.65,0),Vector3(0.12,0.8,1.8),"#36594e")
	_sign_text("FARM WORK",p+Vector3(0.07,1.65,0),PI/2.0,0.006)
	for i in range(FARM_CHECKPOINTS.size()):
		var point: Vector3 = FARM_CHECKPOINTS[i]+Vector3(-2,0,0)
		_box(point+Vector3(0,0.5,0),Vector3(0.13,1.0,0.13),"#87715a",true)
		_box(point+Vector3(0,1.05,0),Vector3(0.10,0.45,0.65),"#d7ad49")
		_sign_text(str(i+1),point+Vector3(0.06,1.05,0),PI/2.0,0.008)

func _ranger_wall(p: Vector3,s: Vector3) -> void:
	_box(p,s,"#8a806b",true)
	ranger_wall_count += 1

func _build_ranger_station() -> void:
	# Open doorway and window apertures, not a solid exterior block.
	_box(Vector3(43,0.015,73),Vector3(12,0.03,3),"#8c8370")
	_box(Vector3(49,0.016,70.5),Vector3(3,0.032,5),"#8c8370")
	_box(Vector3(49,0.025,64),Vector3(10,0.05,8),"#a5a29a")
	_ranger_wall(Vector3(49,1.5,60),Vector3(10,3,0.22))
	for x in [46.0,52.0]:
		_ranger_wall(Vector3(x,1.5,68),Vector3(4,3,0.22))
	_ranger_wall(Vector3(49,2.7,68),Vector3(2,0.6,0.22))
	for x in [44.0,54.0]:
		_ranger_wall(Vector3(x,0.55,64),Vector3(0.22,1.1,8))
		_ranger_wall(Vector3(x,2.65,64),Vector3(0.22,0.7,8))
		for z in [61.4,66.6]:
			_ranger_wall(Vector3(x,1.75,z),Vector3(0.22,1.3,2.8))
		# Window sill and jambs leave genuine openings.
		_box(Vector3(x,1.09,64),Vector3(0.4,0.09,2.4),"#655645")
		for z in [62.8,65.2]:
			_box(Vector3(x,1.75,z),Vector3(0.30,1.3,0.10),"#655645")
	for side in [-1.0,1.0]:
		var roof := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(5.65,0.20,8.75)
		mesh.material = world._material(Color("#56514e"))
		roof.mesh = mesh
		roof.position = Vector3(49+side*2.65,3.83,64)
		roof.rotation.z = -side*0.28
		add_child(roof)
	# Close the two gables, with lightweight triangle meshes.
	var gable := SurfaceTool.new()
	gable.begin(Mesh.PRIMITIVE_TRIANGLES)
	gable.set_material(world._material(Color("#8a806b")))
	for z in [59.95,68.05]:
		var a := Vector3(44,3,z)
		var b := Vector3(54,3,z)
		var c := Vector3(49,4.52,z)
		for vertex in ([a,b,c] if z>64 else [a,c,b]):
			gable.add_vertex(vertex)
	gable.generate_normals()
	var gable_node := MeshInstance3D.new()
	gable_node.mesh = gable.commit()
	add_child(gable_node)
	# An abandoned desk, shelves and supply crates leave a central walkway.
	_box(Vector3(46,0.78,61.1),Vector3(2.6,0.12,0.9),"#655645",true)
	for x in [44.9,47.1]:
		_box(Vector3(x,0.35,61.1),Vector3(0.12,0.7,0.75),"#655645",true)
	for y in [0.35,0.95,1.55]:
		_box(Vector3(52, y,61),Vector3(2.7,0.09,0.65),"#655645",true)
	for x in [51.6,52.5]:
		_box(Vector3(x,0.35,66.7),Vector3(0.75,0.7,0.75),"#87715a",true)
	ranger_note_mesh = _box(RANGER_NOTE_POSITION,Vector3(0.28,0.025,0.36),"#e0d6b7")
	_box(Vector3(49,2.55,68.15),Vector3(3.1,0.38,0.08),"#36594e")
	_sign_text("OLD PINE RANGER STATION",Vector3(49,2.55,68.20),0.0,0.0065)

func ridge_height(x: float,z: float) -> float:
	if x<40.0 or x>60.0 or z<74.0 or z>88.0:
		return 0.0
	return 0.008+1.6*smoothstep(40.0,47.0,x)*(1.0-smoothstep(53.0,60.0,x))*smoothstep(74.0,78.0,z)*(1.0-smoothstep(84.0,88.0,z))

func _build_relay() -> void:
	# Walkable ridge connected to the existing ranger approach, without moving world bounds.
	_box(Vector3(49,0.015,73.5),Vector3(2.4,0.03,1),"#8c8370")
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#59644b")))
	for x in range(40,60):
		for z in range(74,88):
			var a := Vector3(x,ridge_height(x,z),z)
			var b := Vector3(x+1,ridge_height(x+1,z),z)
			var c := Vector3(x,ridge_height(x,z+1),z+1)
			var d := Vector3(x+1,ridge_height(x+1,z+1),z+1)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var hill := MeshInstance3D.new()
	hill.name = "RelayRidge"
	hill.mesh = terrain
	add_child(hill)
	var body := StaticBody3D.new()
	body.name = "RelayRidgeCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	# Small steel relay mast, service enclosure and accessible control panel.
	for x in [48.5,51.5]:
		for z in [79.5,81.0]:
			_box(Vector3(x,4.608,z),Vector3(0.16,6.0,0.16),"#676d70",true)
			relay_tower_legs += 1
	for y in [2.4,4.2,6.1,7.5]:
		for z in [79.5,81.0]:
			_box(Vector3(50,y,z),Vector3(3.2,0.10,0.10),"#676d70")
		for x in [48.5,51.5]:
			_box(Vector3(x,y,80.25),Vector3(0.10,0.10,1.65),"#676d70")
	_box(Vector3(50,8.0,80.25),Vector3(0.10,1.0,0.10),"#a5a29a")
	_box(Vector3(50,7.9,80.25),Vector3(2.8,0.12,0.15),"#a5a29a")
	_box(Vector3(50,2.08,82),Vector3(1.0,0.92,0.55),"#454b4d",true)
	_box(Vector3(50,2.52,82.01),Vector3(0.72,0.06,0.40),"#292e31")
	_box(Vector3(50.23,2.56,82.01),Vector3(0.12,0.025,0.12),"#b36d39")
	_sign_text("OLD PINE RELAY",Vector3(50,2.24,82.29),0.0,0.0045)

func can_read_relay(point: Vector3,on_foot: bool) -> bool:
	return on_foot and RELAY_SITE.has_point(Vector2(point.x,point.z)) and point.distance_to(RELAY_PANEL)<1.9

func read_relay(point: Vector3,on_foot: bool) -> bool:
	if not can_read_relay(point,on_foot):
		return false
	relay_discovered = true
	relay_note_found = true
	relay_remaining = 12.0
	return true

func update_discovery(delta: float, point: Vector3, on_foot: bool) -> void:
	discovery_remaining = maxf(0.0,discovery_remaining-delta)
	note_remaining = maxf(0.0,note_remaining-delta)
	relay_remaining = maxf(0.0,relay_remaining-delta)
	post_remaining = maxf(0.0,post_remaining-delta)
	cellar_remaining = maxf(0.0,cellar_remaining-delta)
	advance_cellar_door(delta)
	archive_remaining = maxf(0.0,archive_remaining-delta)
	cave_remaining = maxf(0.0,cave_remaining-delta)
	quarry_report_remaining = maxf(0.0,quarry_report_remaining-delta)
	pump_receiver_remaining = maxf(0.0,pump_receiver_remaining-delta)
	mine_report_remaining = maxf(0.0,mine_report_remaining-delta)
	signal_record_remaining = maxf(0.0,signal_record_remaining-delta)
	advance_signal_door(delta)
	advance_signal_event(delta)
	observatory_record_remaining = maxf(0.0,observatory_record_remaining-delta)
	west_relay_remaining = maxf(0.0,west_relay_remaining-delta)
	valley_camp_remaining = maxf(0.0,valley_camp_remaining-delta)
	waterworks_record_remaining = maxf(0.0,waterworks_record_remaining-delta)
	reservoir_record_remaining = maxf(0.0,reservoir_record_remaining-delta)
	dam_access_remaining = maxf(0.0,dam_access_remaining-delta)
	research_record_remaining = maxf(0.0,research_record_remaining-delta)
	advance_research_analysis(delta,point,on_foot)
	if not highland_seen and on_foot and point.z>=326.0 and point.z<=398.0 and absf(point.x)<78.0:
		highland_seen = true
		discovery_name = "Northstar Highlands"
		discovery_remaining = 5.0
	if not observatory_seen and on_foot and OBSERVATORY_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-OBSERVATORY_LEVEL)<0.6:
		observatory_seen = true
		discovery_name = "Northstar Observatory"
		discovery_remaining = 5.0
	_update_signal_chamber(delta,point,on_foot)
	if not pump_station_seen and on_foot and PUMP_STATION_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-PUMP_STATION_LEVEL)<0.6:
		pump_station_seen = true
		discovery_name = "Old Pumping Station"
		discovery_remaining = 5.0
	_update_ridge_audio(delta,point,on_foot)
	_update_creek_audio(point,on_foot)
	if not quarry_discovered and on_foot and QUARRY_SITE.has_point(Vector2(point.x,point.z)):
		quarry_discovered = true
		discovery_name = "Abandoned Quarry"
		discovery_remaining = 5.0
	if not lookout_discovered and on_foot and LOOKOUT_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-LOOKOUT_LEVEL)<1.0:
		lookout_discovered = true
		discovery_name = "Southwood Lookout"
		discovery_remaining = 5.0
	if not post_discovered and on_foot and POST_SITE.has_point(Vector2(point.x,point.z)):
		post_discovered = true
		discovery_name = "Southwood Listening Post"
		discovery_remaining = 5.0
	if not relay_discovered and on_foot and RELAY_SITE.has_point(Vector2(point.x,point.z)):
		relay_discovered = true
		discovery_name = "Old Pine Relay"
		discovery_remaining = 5.0
	if not ranger_discovered and on_foot and RANGER_SITE.has_point(Vector2(point.x,point.z)):
		ranger_discovered = true
		discovery_name = "Old Pine Ranger Station"
		discovery_remaining = 5.0

func can_read_ranger_note(point: Vector3, on_foot: bool) -> bool:
	return on_foot and Rect2(44.3,60.3,9.4,7.4).has_point(Vector2(point.x,point.z)) and point.distance_to(RANGER_NOTE_POSITION)<1.9

func read_ranger_note(point: Vector3, on_foot: bool) -> bool:
	if not can_read_ranger_note(point,on_foot):
		return false
	ranger_discovered = true
	ranger_note_found = true
	note_remaining = 12.0
	return true

func restore_exploration(discovered: bool, note_found: bool, relay_seen: bool = false, relay_read: bool = false, post_seen: bool = false, post_read: bool = false, cellar_read: bool = false, door_open: bool = false, archive_read: bool = false, panel_open: bool = false, lookout_seen: bool = false, cave_read: bool = false, quarry_seen: bool = false, quarry_report_read: bool = false, pump_seen: bool = false, pump_read: bool = false, mine_read: bool = false, signal_open: bool = false, signal_read: bool = false, event_done: bool = false, highland_discovered: bool = false, observatory_discovered: bool = false, observatory_record_read: bool = false, west_relay_read: bool = false, valley_camp_read: bool = false, waterworks_record_read: bool = false, reservoir_record_read: bool = false, dam_gate_open: bool = false, dam_access_read: bool = false, research_analysis_read: bool = false) -> void:
	ranger_discovered = discovered
	ranger_note_found = note_found
	discovery_remaining = 0.0
	note_remaining = 0.0
	relay_discovered = relay_seen
	relay_note_found = relay_read
	relay_remaining = 0.0
	post_discovered = post_seen
	post_note_found = post_read
	post_remaining = 0.0
	cellar_note_found = cellar_read
	cellar_remaining = 0.0
	set_cellar_door_open(door_open)
	archive_note_found = archive_read
	archive_remaining = 0.0
	set_archive_panel_open(panel_open)
	lookout_discovered = lookout_seen
	cave_note_found = cave_read
	quarry_discovered = quarry_seen
	quarry_report_found = quarry_report_read
	pump_station_seen = pump_seen
	pump_receiver_found = pump_read
	mine_report_found = mine_read
	set_signal_door_open(signal_open)
	signal_record_found = signal_read
	_restore_signal_event(event_done)
	highland_seen = highland_discovered
	observatory_seen = observatory_discovered
	observatory_record_found = observatory_record_read
	set_dam_access_open(dam_gate_open)
	research_analysis_done = research_analysis_read
	research_analysis_time = 0.0
	research_record_remaining = 0.0
	_update_research_display()
	dam_access_found = dam_access_read
	dam_access_remaining = 0.0
	_update_dam_terminal()
	reservoir_record_found = reservoir_record_read
	reservoir_record_remaining = 0.0
	_update_reservoir_console()
	waterworks_record_found = waterworks_record_read
	waterworks_record_remaining = 0.0
	_update_waterworks_receiver()
	valley_camp_found = valley_camp_read
	valley_camp_remaining = 0.0
	_update_valley_camp_note()
	west_relay_found = west_relay_read
	west_relay_remaining = 0.0
	_update_west_relay_indicator()
	observatory_record_remaining = 0.0
	_update_observatory_screen()
	signal_record_remaining = 0.0
	mine_report_remaining = 0.0
	pump_receiver_remaining = 0.0
	quarry_report_remaining = 0.0
	cave_remaining = 0.0

func _rest_details() -> void:
	# Small picnic shelter beside the existing tables; keep parking clear.
	for x in [27.5,33.5]:
		for z in [111.5,116.5]:
			_box(Vector3(x,1.25,z),Vector3(0.18,2.5,0.18),"#655645",true)
	_box(Vector3(30.5,2.58,114),Vector3(6.6,0.20,5.6),"#56514e")
	for x in [11.0,14.2,17.4,20.6,23.8]:
		_box(Vector3(x,0.026,127),Vector3(0.07,0.01,4.4),"#e0ded1")

func _build_trees() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 33033
	var trunk_mesh: Mesh = world.landscape._mesh("bark")
	var crown_mesh: Mesh = world.landscape._mesh("pine")
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	for mm in [trunks,crowns]:
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.instance_count = 24
	trunks.mesh = trunk_mesh
	crowns.mesh = crown_mesh
	for i in range(24):
		var side := -1.0 if i%2==0 else 1.0
		var p := Vector3(side*random.randf_range(61.0,74.0),0,random.randf_range(56.0,133.0))
		var h := random.randf_range(4.0,7.0)
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(h*0.07,h*0.85,h*0.07)),p+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(h*0.5,h*0.78,h*0.5)),p+Vector3.UP*h*0.68))
		var body := StaticBody3D.new()
		body.position = p+Vector3.UP*h*0.425
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = h*0.035
		shape.height = h*0.85
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
	for mm in [trunks,crowns]:
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = mm
		add_child(batch)
	tree_count = 24

func _build_farm_tracks() -> void:
	# Two connected level gravel lanes north of the cultivated field.
	# Surface overlays only; the original ground retains its collision.
	_box(Vector3(-13,0.0155,72.5),Vector3(3.2,0.031,8.0),"#8c8370")
	_box(Vector3(-32,0.016,77.4),Vector3(41.2,0.032,3.8),"#8c8370")
	for z in [76.35,78.45]:
		_box(Vector3(-32,0.019,z),Vector3(40.0,0.038,0.65),"#a49a85")
	farm_track_count = 2

func meadow_height(x: float,z: float) -> float:
	if x<44.0 or x>56.0 or z<96.0 or z>108.0:
		return 0.0
	var u := sin(PI*(x-44.0)/12.0)
	var v := sin(PI*(z-96.0)/12.0)
	return 0.006+1.20*u*u*v*v

func _build_walkable_mound() -> void:
	# A small off-road pedestrian terrain benchmark; roads remain level.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#59644b")))
	for x in range(44,56):
		for z in range(96,108):
			var a := Vector3(x,meadow_height(x,z),z)
			var b := Vector3(x+1,meadow_height(x+1,z),z)
			var c := Vector3(x,meadow_height(x,z+1),z+1)
			var d := Vector3(x+1,meadow_height(x+1,z+1),z+1)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	var hill := MeshInstance3D.new()
	hill.name = "WalkableMeadow"
	hill.mesh = terrain_mesh
	add_child(hill)
	var body := StaticBody3D.new()
	body.name = "MeadowTerrainCollider"
	# Dedicated terrain layer: pedestrian collision and vehicle height sampling.
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain_mesh.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)

func _pond_radius(angle: float) -> float:
	return 4.65+0.35*sin(angle*3.0+0.4)+0.22*cos(angle*5.0)

func pond_contains(point: Vector2) -> bool:
	var relative := point-POND_CENTER
	return relative.length()<=_pond_radius(relative.angle())

func _pond_vertex(angle: float,offset: float,height: float) -> Vector3:
	var p := POND_CENTER+Vector2(cos(angle),sin(angle))*(_pond_radius(angle)+offset)
	return Vector3(p.x,height,p.y)

func _build_pond_basin() -> void:
	# Three concentric rings, with a square perimeter matching the cutout.
	# Shallow wading only. Vehicle-only perimeter keeps the current car
	# controller out of the basin until water vehicle physics is supported.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#59644b")))
	var center := Vector3(POND_CENTER.x,-0.65,POND_CENTER.y)
	var rings: Array = []
	for row in range(3):
		var ring: Array[Vector3] = []
		for i in range(48):
			var angle := float(i)*TAU/48.0
			var dir := Vector2(cos(angle),sin(angle))
			var radius := _pond_radius(angle)
			if row==0:
				ring.append(_pond_vertex(angle,-radius*0.50,-0.65))
			elif row==1:
				ring.append(_pond_vertex(angle,0.0,0.0))
			else:
				var p := POND_CENTER+dir*(7.0/maxf(absf(dir.x),absf(dir.y)))
				ring.append(Vector3(p.x,0.0,p.y))
		rings.append(ring)
	for i in range(48):
		var next := (i+1)%48
		for vertex in [center,rings[0][i],rings[0][next]]:
			surface.add_vertex(vertex)
		for row in range(2):
			for vertex in [rings[row][i],rings[row+1][i],rings[row][next],rings[row][next],rings[row+1][i],rings[row+1][next]]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var mesh := surface.commit()
	var basin := MeshInstance3D.new()
	basin.name = "PondBasin"
	basin.mesh = mesh
	add_child(basin)
	var body := StaticBody3D.new()
	body.name = "PondBasinCollider"
	body.collision_layer = 5
	var collider := CollisionShape3D.new()
	collider.shape = mesh.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for side in range(4):
		var barrier := StaticBody3D.new()
		barrier.name = "PondVehicleBoundary%d" % side
		barrier.collision_layer = 8
		var shape := BoxShape3D.new()
		shape.size = Vector3(14.2,1.0,0.15) if side<2 else Vector3(0.15,1.0,14.2)
		barrier.position = Vector3(POND_CENTER.x,0.5,POND_CENTER.y)+Vector3(0,0,(-7.0 if side==0 else 7.0)) if side<2 else Vector3(POND_CENTER.x+(-7.0 if side==2 else 7.0),0.5,POND_CENTER.y)
		var boundary := CollisionShape3D.new()
		boundary.shape = shape
		barrier.add_child(boundary)
		add_child(barrier)

func pond_depth_at(point: Vector3) -> float:
	return maxf(0.0,POND_LEVEL-point.y) if pond_contains(Vector2(point.x,point.z)) else 0.0

func update_pond_ripples(delta: float, point: Vector3, wading: bool) -> void:
	for i in range(2):
		pond_ripples[i].z = minf(10.0,pond_ripples[i].z+delta)
	if wading and pond_depth_at(point)>0.03:
		var distance := Vector2(point.x-pond_last_position.x,point.z-pond_last_position.z).length()
		if not pond_was_wading:
			pond_step_distance = 0.6
		elif distance<1.0:
			pond_step_distance += distance
		if pond_step_distance>=0.6:
			pond_step_distance = 0.0
			pond_ripples[pond_ripple_count%2] = Vector4(point.x,point.z,0.0,1.0)
			pond_ripple_count += 1
			splash_count += 1
			splash_audio.position = Vector3(point.x,POND_LEVEL,point.z)
			splash_audio.play()
		pond_was_wading = true
	else:
		pond_was_wading = false
		pond_step_distance = 0.0
	pond_last_position = point
	pond_material.set_shader_parameter("step_ripple_a",pond_ripples[0])
	pond_material.set_shader_parameter("step_ripple_b",pond_ripples[1])
	_update_splash_drops()

func _build_pond_splash() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#a5c7d2")
	material.roughness = 0.30
	var drop := SphereMesh.new()
	drop.radius = 0.5
	drop.height = 1.0
	drop.radial_segments = 6
	drop.rings = 3
	drop.material = material
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = drop
	group.instance_count = 24
	splash_drops = MultiMeshInstance3D.new()
	splash_drops.name = "PondSplashDrops"
	splash_drops.multimesh = group
	splash_drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	splash_drops.visible = false
	add_child(splash_drops)
	splash_audio = AudioStreamPlayer3D.new()
	splash_audio.name = "PondSplashAudio"
	splash_audio.stream = _make_splash_sound()
	splash_audio.unit_size = 1.8
	splash_audio.max_distance = 15.0
	splash_audio.volume_db = -15.0
	add_child(splash_audio)

func _make_splash_sound() -> AudioStreamWAV:
	# Original short synthesized noise transient, no external audio assets.
	var random := RandomNumberGenerator.new()
	random.seed = 41041
	var samples := PackedByteArray()
	samples.resize(4410*2)
	var filtered := 0.0
	for i in range(4410):
		var t := float(i)/22050.0
		var noise := random.randf_range(-1.0,1.0)
		filtered = lerpf(filtered,noise,0.28)
		var envelope := minf(1.0,t*220.0)*exp(-t*23.0)
		var value := clampf((filtered*0.8+noise*0.22)*envelope,-1.0,1.0)
		samples.encode_s16(i*2,roundi(value*25000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = samples
	return stream

func _update_splash_drops() -> void:
	if pond_ripples[0].z>=0.50 and pond_ripples[1].z>=0.50:
		splash_drops.visible = false
		return
	var active := false
	for slot in range(2):
		var event := pond_ripples[slot]
		for i in range(12):
			var age := event.z
			var speed := 1.3+float(i%4)*0.32
			var height := age*speed-4.9*age*age
			var transform := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*0.001),Vector3(0,-10,0))
			if i<drops_per_step and event.w>0.0 and age<0.50 and height>0.0:
				var angle := float(i)*TAU/12.0+float(slot)*0.4
				var distance := 0.07+age*(0.6+float(i%3)*0.25)
				var position_at := Vector3(event.x+cos(angle)*distance,POND_LEVEL+height,event.y+sin(angle)*distance)
				var size := 0.038+float(i%3)*0.011
				transform = Transform3D(Basis.IDENTITY.scaled(Vector3(size,size*1.6,size)),position_at)
				active = true
			splash_drops.multimesh.set_instance_transform(slot*12+i,transform)
	splash_drops.visible = active

func _build_pond() -> void:
	# Water above a shallow collision-bearing basin; no swim physics yet.
	pond_material = ShaderMaterial.new()
	pond_material.shader = PondShader
	var water := SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	water.set_material(pond_material)
	var bank := SurfaceTool.new()
	bank.begin(Mesh.PRIMITIVE_TRIANGLES)
	bank.set_material(world._material(Color("#8c8370")))
	var center := Vector3(POND_CENTER.x,0.09,POND_CENTER.y)
	for i in range(48):
		var a := float(i)*TAU/48.0
		var b := float(i+1)*TAU/48.0
		var edge_a := _pond_vertex(a,0.0,0.09)
		var edge_b := _pond_vertex(b,0.0,0.09)
		for vertex in [center,edge_a,edge_b]:
			var relative := Vector2(vertex.x-center.x,vertex.z-center.z)
			var radial_uv := Vector2.ZERO if relative.length()<0.001 else relative.normalized()
			water.set_uv(Vector2(0.5,0.5)+radial_uv*0.5)
			water.add_vertex(vertex)
		var lip_a := _pond_vertex(a,0.25,0.16)
		var lip_b := _pond_vertex(b,0.25,0.16)
		var outer_a := _pond_vertex(a,1.0,0.012)
		var outer_b := _pond_vertex(b,1.0,0.012)
		for vertex in [edge_a,lip_a,edge_b,edge_b,lip_a,lip_b,lip_a,outer_a,lip_b,lip_b,outer_a,outer_b]:
			bank.add_vertex(vertex)
	water.generate_normals()
	water.generate_tangents()
	bank.generate_normals()
	for entry in [[water.commit(),"PondWater"],[bank.commit(),"PondBank"]]:
		var node := MeshInstance3D.new()
		node.name = entry[1]
		node.mesh = entry[0]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	pond_bank_segments = 48

func _reed_mesh() -> ArrayMesh:
	# Narrow tapered blades in a single mesh, shared seasonal foliage shader.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.landscape._mesh("leaf_dark").material)
	for i in range(7):
		var angle := float(i)*TAU/7.0
		var forward := Vector3(cos(angle),0,sin(angle))
		var across := Vector3(-sin(angle),0,cos(angle))
		var root := forward*0.04
		var mid := forward*0.10+Vector3.UP*(0.40+0.04*float(i%3))
		var tip := forward*0.24+Vector3.UP*(0.72+0.07*float(i%3))
		var a := root-across*0.027
		var b := root+across*0.027
		var c := mid-across*0.022
		var d := mid+across*0.022
		for vertex in [a,c,b,b,c,d,c,tip,d]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	return surface.commit()

func _pond_detail_batch(node_name: String, mesh: Mesh, transforms: Array[Transform3D]) -> void:
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	pond_detail_count += batch.instance_count

func _build_pond_shore() -> void:
	var reeds: Array[Transform3D] = []
	var stones: Array[Transform3D] = []
	var random := RandomNumberGenerator.new()
	random.seed = 40040
	# Interleave sectors to distribute even the Low quality prefix.
	for i in range(72):
		var angle := float(i%12)*TAU/12.0+float(floori(float(i)/12.0))*0.075+random.randf_range(-0.09,0.09)
		var p := _pond_vertex(angle,random.randf_range(0.25,0.7),0.14)
		var scale := random.randf_range(0.75,1.30)
		reeds.append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*scale),p))
	for i in range(36):
		var angle := float(i%12)*TAU/12.0+float(floori(float(i)/12.0))*0.16+random.randf_range(-0.08,0.08)
		var p := _pond_vertex(angle,random.randf_range(0.13,0.60),0.15)
		var scale := random.randf_range(0.22,0.45)
		stones.append(Transform3D(Basis(Vector3.UP,angle).scaled(Vector3(scale,scale*0.55,scale*0.85)),p))
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	_pond_detail_batch("PondReeds",_reed_mesh(),reeds)
	_pond_detail_batch("PondStones",rock,stones)

func _build_nature_details() -> void:
	# Decorative ground cover in two unused meadow strips, outside roads,
	# fields, car parks and existing tree trunks. Shared seasonal materials.
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var stone := SphereMesh.new()
	stone.radius = 0.5
	stone.height = 1.0
	stone.radial_segments = 7
	stone.rings = 4
	stone.material = world._material(Color("#77766d"))
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark"),stone]
	var counts := [360,48,36]
	var names := ["MeadowGrass","MeadowShrubs","MeadowStones"]
	var random := RandomNumberGenerator.new()
	random.seed = 36036
	for kind in range(3):
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = sources[kind]
		batch.instance_count = counts[kind]
		for i in range(batch.instance_count):
			var x := random.randf_range(42.0,56.0) if i%2==0 else random.randf_range(-60.0,-56.0)
			var p := Vector3(x,0.015,random.randf_range(56.0,133.0))
			var scale := random.randf_range(0.65,1.25)
			var size := Vector3.ONE*scale
			if kind==1:
				size = Vector3(0.8,0.52,0.75)*scale
				p.y = size.y*0.43
			elif kind==2:
				size = Vector3(0.65,0.30,0.48)*scale
				p.y = size.y*0.38
			if Vector2(p.x,p.z).distance_to(POND_CENTER)<6.0:
				p.z = 117.0-(133.0-p.z)*0.25
			if Rect2(42,57,15,19).has_point(Vector2(p.x,p.z)):
				p.z += 22.0
			if Rect2(40,74,20,14).has_point(Vector2(p.x,p.z)):
				p.z = 109.0 + fposmod(p.z,8.0)
			p.y += meadow_height(p.x,p.z)
			batch.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),p))
		var node := MultiMeshInstance3D.new()
		node.name = names[kind]
		node.multimesh = batch
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		nature_detail_count += batch.instance_count

func set_nature_quality(quality: int) -> void:
	var q := clampi(quality,0,2)
	drops_per_step = [4,8,12][q]
	var limits := [[90,210,360],[16,32,48],[12,24,36],[24,48,72],[12,24,36],[80,160,240],[32,64,96],[16,32,48],[48,96,144],[16,32,48],[32,64,96],[8,16,32],[50,100,160],[12,24,48],[8,16,24]]
	var names := ["MeadowGrass","MeadowShrubs","MeadowStones","PondReeds","PondStones","RidgeGrass","RidgeShrubs","RidgeFungi","ValleyGrass","ValleyShrubs","ReservoirGrass","ReservoirShrubs","NorthMeadowGrass","NorthMeadowShrubs","NorthMeadowRocks"]
	for i in range(names.size()):
		var node := get_node_or_null(names[i]) as MultiMeshInstance3D
		if node != null:
			node.multimesh.visible_instance_count = limits[i][q]

func southwood_height(x: float,z: float) -> float:
	if z<140.0 or z>200.0 or absf(x)>80.0:
		return 0.0
	var edge := smoothstep(140.0,151.0,z)
	var hills := smoothstep(8.0,24.0,absf(x))
	var clearing := 1.0-smoothstep(6.0,12.0,Vector2(x-30.0,z-180.0).length())
	var shelter_clear := 1.0-smoothstep(10.0,15.0,Vector2(x+24.0,z-180.0).length())
	var access := 1.0-smoothstep(3.0,8.0,absf(z-164.0))
	# Match the ramp's zero-height lip to the surrounding terrain.
	var entry_distance := Vector2(maxf(absf(x+11.0)-5.0,0.0),maxf(absf(z-176.0)-2.0,0.0)).length()
	var entry_blend := smoothstep(0.0,4.0,entry_distance)
	return entry_blend*edge*hills*(1.0-clearing)*(1.0-shelter_clear)*(1.0-access)* (1.3+0.8*sin(x*0.12+z*0.08)+0.6*cos(z*0.18))

func _build_southwood() -> void:
	# New ground joins the old district at z=140 without a boundary wall.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#59644b")))
	for x in range(-80,80,2):
		for z in range(140,200,2):
			if Rect2(x,z,2,2).intersects(CELLAR_CUTOUT) or Rect2(x,z,2,2).intersects(ARCHIVE_CUTOUT):
				continue
			var a := Vector3(x,southwood_height(x,z),z)
			var b := Vector3(x+2,southwood_height(x+2,z),z)
			var c := Vector3(x,southwood_height(x,z+2),z+2)
			var d := Vector3(x+2,southwood_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = "SouthwoodTerrain"
	mesh_node.mesh = terrain
	add_child(mesh_node)
	var body := StaticBody3D.new()
	body.name = "SouthwoodCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	_box(Vector3(15,0.016,164),Vector3(30,0.032,5),"#8c8370")
	_box(Vector3(30,0.016,164),Vector3(5,0.032,5),"#a49a85")
	# Winding footpath follows the terrain mesh rather than floating over slopes.
	var trail := SurfaceTool.new()
	trail.begin(Mesh.PRIMITIVE_TRIANGLES)
	trail.set_material(world._material(Color("#8c8370")))
	for z in range(165,177):
		var x0 := 30.0+2.0*sin(float(z-165)*0.18)
		var x1 := 30.0+2.0*sin(float(z-164)*0.18)
		var a := Vector3(x0-1.0,southwood_height(x0-1.0,z)+0.035,z)
		var b := Vector3(x0+1.0,southwood_height(x0+1.0,z)+0.035,z)
		var c := Vector3(x1-1.0,southwood_height(x1-1.0,z+1)+0.035,z+1)
		var d := Vector3(x1+1.0,southwood_height(x1+1.0,z+1)+0.035,z+1)
		for vertex in [a,b,c,b,d,c]:
			trail.add_vertex(vertex)
	trail.generate_normals()
	var trail_node := MeshInstance3D.new()
	trail_node.name = "SouthwoodTrail"
	trail_node.mesh = trail.commit()
	add_child(trail_node)
	_build_southwood_rocks()
	var random := RandomNumberGenerator.new()
	random.seed = 47047
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = 48
	crowns.instance_count = 48
	for i in range(48):
		var side := -1.0 if i%2==0 else 1.0
		var x := side*(12.0+float(floori(float(i)/2.0)%6)*10.0+random.randf_range(-2.5,2.5))
		var z := 146.0+float(floori(float(i)/12.0))*14.0+random.randf_range(-2.0,2.0)
		if side>0.0 and absf(x-30.0)<8.0 and z>156.0:
			x += 18.0
		if side>0.0 and absf(z-164.0)<5.0:
			z += 8.0
		if side<0.0 and SHELTER_SITE.grow(3.0).has_point(Vector2(x,z)):
			x = -42.0-float(i%3)*3.0
		if CELLAR_CUTOUT.grow(3.0).has_point(Vector2(x,z)) or ARCHIVE_CUTOUT.grow(3.0).has_point(Vector2(x,z)):
			x = -38.0-float(i%3)*3.0
		if z>=162.0 and absf(x-14.0)<4.0:
			x = 21.0
		var p := Vector3(x,southwood_height(x,z),z)
		var h := random.randf_range(5.5,9.0)
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(h*0.07,h*0.85,h*0.07)),p+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(h*0.55,h*0.8,h*0.55)),p+Vector3.UP*h*0.64))
		var trunk_body := StaticBody3D.new()
		trunk_body.position = p+Vector3.UP*h*0.425
		var shape := CylinderShape3D.new()
		shape.radius = h*0.035
		shape.height = h*0.85
		var trunk_collision := CollisionShape3D.new()
		trunk_collision.shape = shape
		trunk_body.add_child(trunk_collision)
		add_child(trunk_body)
	for group in [trunks,crowns]:
		var batch := MultiMeshInstance3D.new()
		batch.name = "SouthwoodTrunks" if group==trunks else "SouthwoodCrowns"
		batch.multimesh = group
		add_child(batch)
	southwood_tree_count = 48

func ridge_forest_height(x: float,z: float) -> float:
	# Continuous height at the former southern boundary; keep the trail gentle.
	var start_height := southwood_height(x,200.0)
	var hill := 0.45+2.55*(0.5+0.5*sin(x*0.095+z*0.065))*(0.5+0.5*cos(z*0.12-x*0.05))
	hill *= smoothstep(3.0,12.0,absf(x-14.0))
	var base := lerpf(start_height,hill,smoothstep(200.0,216.0,z))
	var site_distance := Vector2(maxf(absf(x-32.0)-6.0,0.0),maxf(absf(z-246.0)-4.0,0.0)).length()
	base = lerpf(LOOKOUT_LEVEL,base,smoothstep(0.0,8.0,site_distance))
	# Channel and banks share the existing physical two-meter terrain grid.
	var distance := absf(x-CREEK_X)
	var level := creek_level(z)
	var bank := creek_bank_radius(z)
	var channel := lerpf(level-creek_bed_depth(z),level+0.12,clampf(distance/bank,0.0,1.0))
	if distance>bank:
		channel = lerpf(level+0.12,level+0.24,clampf((distance-bank)/2.0,0.0,1.0))
	var length_blend := smoothstep(200.0,CREEK_START,z)*(1.0-smoothstep(CREEK_END,260.0,z))
	base = lerpf(base,channel,length_blend*(1.0-smoothstep(bank+2.0,bank+6.0,distance)))
	var cave_distance := Vector2(maxf(absf(x+42.0)-8.0,0.0),maxf(absf(z-246.0)-4.0,0.0)).length()
	return lerpf(ROCK_CAVE_LEVEL,base,smoothstep(0.0,6.0,cave_distance))

func _ridge_height_at(x: float,z: float) -> float:
	return southwood_height(x,z) if z<=200.0 else (ridge_forest_height(x,z) if z<=260.0 else (quarry_height(x,z) if z<=320.0 else highland_height(x,z)))

func _build_ridge_forest() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#59644b")))
	for x in range(-80,80,2):
		for z in range(200,260,2):
			var a := Vector3(x,ridge_forest_height(x,z),z)
			var b := Vector3(x+2,ridge_forest_height(x+2,z),z)
			var c := Vector3(x,ridge_forest_height(x,z+2),z+2)
			var d := Vector3(x+2,ridge_forest_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = "SouthwoodRidgeTerrain"
	mesh_node.mesh = terrain
	add_child(mesh_node)
	var body := StaticBody3D.new()
	body.name = "SouthwoodRidgeCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	# The four-meter gravel trail follows exactly the existing two-meter grid,
	# bypassing the archive roof and connecting to the service track at z=164.
	var trail := SurfaceTool.new()
	trail.begin(Mesh.PRIMITIVE_TRIANGLES)
	trail.set_material(world._material(Color("#8c8370")))
	for x in range(12,16,2):
		for z in range(164,260,2):
			var a := Vector3(x,_ridge_height_at(x,z)+0.035,z)
			var b := Vector3(x+2,_ridge_height_at(x+2,z)+0.035,z)
			var c := Vector3(x,_ridge_height_at(x,z+2)+0.035,z+2)
			var d := Vector3(x+2,_ridge_height_at(x+2,z+2)+0.035,z+2)
			for vertex in [a,b,c,b,d,c]:
				trail.add_vertex(vertex)
	trail.generate_normals()
	var trail_node := MeshInstance3D.new()
	trail_node.name = "SouthwoodRidgeTrail"
	trail_node.mesh = trail.commit()
	add_child(trail_node)
	driving_surfaces.append({"rect":Rect2(12,164,4,96),"kind":"gravel"})
	# Deterministic forest rows, with a clear trail and future landmark clearing.
	var random := RandomNumberGenerator.new()
	random.seed = 53053
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	var broadleaf := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	broadleaf.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	broadleaf.mesh = world.landscape._horizon_tree_mesh(1)
	trunks.instance_count = 72
	crowns.instance_count = 48
	broadleaf.instance_count = 24
	var pine_index := 0
	var leaf_index := 0
	for i in range(72):
		var x := -69.0+float(i%12)*12.0+random.randf_range(-4.2,4.2)
		var z := 205.0+float(floori(float(i)/12.0))*9.5+random.randf_range(-3.6,3.6)
		if absf(x-14.0)<6.0:
			x = 6.0 if x<14.0 else 22.0
		if LOOKOUT_SITE.grow(4.0).has_point(Vector2(x,z)) or (x>=13.0 and x<=28.0 and absf(z-245.0)<3.0):
			z = 225.0+random.randf_range(-4.0,4.0)
		if absf(x-CREEK_X)<creek_bank_radius(z)+4.0:
			x = -38.0 if x<CREEK_X else -16.0
		if x>=-35.0 and x<=-29.0 and z>=227.0:
			x = -40.0
		if x>=-23.0 and x<=16.0 and absf(z-230.0)<3.5:
			z = 235.0 if z>=230.0 else 224.0
		if ROCK_CAVE_SITE.grow(3.0).has_point(Vector2(x,z)):
			z = 235.0-float(i%3)*2.0
		var at := Vector3(x,ridge_forest_height(x,z),z)
		var leafy := i%3==0
		var h := random.randf_range(4.5,8.5) if leafy else random.randf_range(5.5,11.0)
		var width := h*(0.095 if leafy else 0.07)
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		var crown_width := h*(0.76 if leafy else 0.55)
		var pose := Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(crown_width,h*0.8,crown_width)),at+Vector3.UP*h*0.64)
		if leafy:
			broadleaf.set_instance_transform(leaf_index,pose)
			leaf_index += 1
		else:
			crowns.set_instance_transform(pine_index,pose)
			pine_index += 1
		var trunk_body := StaticBody3D.new()
		trunk_body.position = at+Vector3.UP*h*0.425
		var shape := CylinderShape3D.new()
		shape.radius = width*0.5
		shape.height = h*0.85
		var trunk_collision := CollisionShape3D.new()
		trunk_collision.shape = shape
		trunk_body.add_child(trunk_collision)
		add_child(trunk_body)
	for group in [trunks,crowns,broadleaf]:
		var batch := MultiMeshInstance3D.new()
		batch.name = "RidgeForestTrunks" if group==trunks else ("RidgeForestCrowns" if group==crowns else "RidgeBroadleafCrowns")
		batch.multimesh = group
		add_child(batch)
	ridge_forest_tree_count = 72

func _ridge_detail_allowed(point: Vector2) -> bool:
	return absf(point.x-14.0)>3.5 and not LOOKOUT_SITE.grow(2.0).has_point(point) and not Rect2(12,242,17,6).has_point(point) and absf(point.x-CREEK_X)>creek_bank_radius(point.y)+2.5 and not Rect2(-34,227,5,25).has_point(point) and not Rect2(-31,226,48,8).has_point(point) and not ROCK_CAVE_SITE.grow(3.0).has_point(point) and not Rect2(-38,244,6,4).has_point(point)

func _build_ridge_understory() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 55055
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark"),world.landscape._woodland_mushroom_mesh()]
	var names := ["RidgeGrass","RidgeShrubs","RidgeFungi"]
	var counts := [240,96,48]
	for kind in range(3):
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = sources[kind]
		group.instance_count = counts[kind]
		for i in range(group.instance_count):
			var x := random.randf_range(-75.0,75.0)
			var z := random.randf_range(202.0,256.0)
			# Keep every quality prefix distributed over the region.
			if not _ridge_detail_allowed(Vector2(x,z)):
				x = random.randf_range(-73.0,-54.0)
			var scale := random.randf_range(0.65,1.30)
			var size := Vector3.ONE*scale
			var offset := 0.02
			if kind==1:
				size = Vector3(1.0,0.65,0.85)*scale
				offset = size.y*0.38
			var at := Vector3(x,ridge_forest_height(x,z)+offset,z)
			group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
		var batch := MultiMeshInstance3D.new()
		batch.name = names[kind]
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		ridge_understory_count += group.instance_count
	ridge_bird_random.seed = 55056
	ridge_bird_audio = AudioStreamPlayer3D.new()
	ridge_bird_audio.name = "RidgeBirdAudio"
	ridge_bird_audio.stream = _make_ridge_bird_sound()
	ridge_bird_audio.unit_size = 3.0
	ridge_bird_audio.max_distance = 23.0
	ridge_bird_audio.volume_db = -20.0
	add_child(ridge_bird_audio)

func _update_ridge_audio(delta: float, point: Vector3, on_foot: bool) -> void:
	if not is_instance_valid(ridge_bird_audio):
		return
	if not on_foot or point.z<202.0 or point.y<0.0:
		ridge_bird_audio.stop()
		ridge_bird_timer = 4.0
		return
	ridge_bird_timer -= maxf(delta,0.0)
	if ridge_bird_timer<=0.0:
		var side := -1.0 if ridge_bird_random.randf()<0.5 else 1.0
		ridge_bird_audio.position = Vector3(clampf(point.x+side*9.0,-75.0,75.0),point.y+4.0,clampf(point.z+5.0,202.0,256.0))
		ridge_bird_audio.play()
		ridge_bird_timer = ridge_bird_random.randf_range(8.0,19.0)

func _make_ridge_bird_sound() -> AudioStreamWAV:
	# Original synthesized two-note chirp, not a sampled bird recording.
	var samples := PackedByteArray()
	samples.resize(22050*2)
	for i in range(22050):
		var t := float(i)/22050.0
		var value := 0.0
		for start in [0.08,0.43]:
			var u: float = t-start
			if u>=0.0 and u<0.18:
				var envelope := sin(PI*u/0.18)
				var phase := TAU*(1650.0*u+1450.0*u*u)
				value += sin(phase)*envelope*0.55
		samples.encode_s16(i*2,roundi(clampf(value,-1.0,1.0)*24000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = samples
	return stream

func creek_level(z: float) -> float:
	return 0.88-0.36*clampf((z-CREEK_START)/(CREEK_END-CREEK_START),0.0,1.0)-CASCADE_DROP*clampf((z-CASCADE_Z)/2.0,0.0,1.0)

func creek_pool_factor(z: float) -> float:
	return smoothstep(240.0,244.0,z)*(1.0-smoothstep(248.0,252.0,z))

func creek_bank_radius(z: float) -> float:
	return 2.0+2.0*creek_pool_factor(z)

func creek_bed_depth(z: float) -> float:
	return 0.42+0.13*creek_pool_factor(z)

func creek_water_radius(z: float) -> float:
	var depth := creek_bed_depth(z)
	return creek_bank_radius(z)*depth/(depth+0.12)

func creek_depth_at(point: Vector3) -> float:
	if point.z<CREEK_START or point.z>CREEK_END or absf(point.x-CREEK_X)>creek_water_radius(point.z):
		return 0.0
	return maxf(0.0,creek_level(point.z)-point.y)

func _build_creek() -> void:
	var material := ShaderMaterial.new()
	material.shader = CreekShader
	var water := SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	water.set_material(material)
	for z in range(208,252,2):
		var radius_a := creek_water_radius(z)
		var radius_b := creek_water_radius(z+2)
		var a := Vector3(CREEK_X-radius_a,creek_level(z),z)
		var b := Vector3(CREEK_X+radius_a,creek_level(z),z)
		var c := Vector3(CREEK_X-radius_b,creek_level(z+2),z+2)
		var d := Vector3(CREEK_X+radius_b,creek_level(z+2),z+2)
		for vertex in [a,b,c,b,d,c]:
			var radius := creek_water_radius(vertex.z)
			water.set_uv(Vector2((vertex.x-CREEK_X+radius)/(radius*2.0),(vertex.z-CREEK_START)/4.0))
			water.add_vertex(vertex)
	water.generate_normals()
	var water_node := MeshInstance3D.new()
	water_node.name = "RidgeCreekWater"
	water_node.mesh = water.commit()
	creek_pool_mesh = water_node
	water_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water_node)
	# Deck height matches the two banks, with collision on the terrain layer
	# so walking and safe-position raycasts agree about the bridge surface.
	var deck := creek_level(230.0)+0.25
	creek_bridge = _cellar_surface("RidgeCreekBridge",Vector3(-30,deck,228),Vector3(-22,deck,228),Vector3(-30,deck,232),Vector3(-22,deck,232),"#655645")
	for i in range(20):
		_box(Vector3(-29.8+float(i)*0.4,deck+0.014,230),Vector3(0.36,0.028,3.8),"#87715a")
	for z in [228.12,231.88]:
		_box(Vector3(-26,deck+0.76,z),Vector3(8,0.13,0.14),"#655645",true)
		for x in [-29.8,-27.9,-26.0,-24.1,-22.2]:
			_box(Vector3(x,deck+0.38,z),Vector3(0.13,0.76,0.13),"#655645",true)
	# A connecting path follows existing ground triangles and stops at bridge lip.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(-22,14,2):
		var a := Vector3(x,ridge_forest_height(x,228)+0.035,228)
		var b := Vector3(x+2,ridge_forest_height(x+2,228)+0.035,228)
		var c := Vector3(x,ridge_forest_height(x,232)+0.035,232)
		var d := Vector3(x+2,ridge_forest_height(x+2,232)+0.035,232)
		var m := Vector3(x,ridge_forest_height(x,230)+0.035,230)
		var n := Vector3(x+2,ridge_forest_height(x+2,230)+0.035,230)
		for vertex in [a,b,m,b,n,m,m,n,c,n,d,c]:
			path.add_vertex(vertex)
	path.generate_normals()
	var path_node := MeshInstance3D.new()
	path_node.name = "CreekFootpath"
	path_node.mesh = path.commit()
	add_child(path_node)
	driving_surfaces.append({"rect":Rect2(-22,228,36,4),"kind":"gravel"})
	# Bank stones are decorative, batched and kept clear of the bridge.
	var random := RandomNumberGenerator.new()
	random.seed = 56056
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 8
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 64
	for i in range(64):
		var side := -1.0 if i%2==0 else 1.0
		var z := 208.0+float(floori(float(i)/2.0))*1.38+random.randf_range(-0.4,0.4)
		if absf(z-230.0)<3.0:
			z += 7.0
		var x := CREEK_X+side*(creek_bank_radius(z)+random.randf_range(-0.3,0.7))
		var size := Vector3(random.randf_range(0.4,0.9),random.randf_range(0.22,0.52),random.randf_range(0.4,0.9))
		var at := Vector3(x,ridge_forest_height(x,z)+size.y*0.2,z)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "CreekBankStones"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	creek_bank_rock_count = group.instance_count
	creek_audio = AudioStreamPlayer3D.new()
	creek_audio.name = "CreekWaterAudio"
	creek_audio.stream = _make_creek_sound()
	creek_audio.unit_size = 3.0
	creek_audio.max_distance = 22.0
	creek_audio.volume_db = -23.0
	add_child(creek_audio)

func _build_cascade_details() -> void:
	# Shore path from western bridge landing, following exact terrain grid.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for z in range(230,250,2):
		var a := Vector3(-34,ridge_forest_height(-34,z)+0.035,z)
		var b := Vector3(-32,ridge_forest_height(-32,z)+0.035,z)
		var c := Vector3(-34,ridge_forest_height(-34,z+2)+0.035,z+2)
		var d := Vector3(-32,ridge_forest_height(-32,z+2)+0.035,z+2)
		for vertex in [a,b,c,b,d,c]:
			path.add_vertex(vertex)
	for x in range(-34,-30,2):
		var a := Vector3(x,ridge_forest_height(x,228)+0.035,228)
		var b := Vector3(x+2,ridge_forest_height(x+2,228)+0.035,228)
		var c := Vector3(x,ridge_forest_height(x,230)+0.035,230)
		var d := Vector3(x+2,ridge_forest_height(x+2,230)+0.035,230)
		var e := Vector3(x,ridge_forest_height(x,232)+0.035,232)
		var g := Vector3(x+2,ridge_forest_height(x+2,232)+0.035,232)
		for vertex in [a,b,c,b,d,c,c,d,e,d,g,e]:
			path.add_vertex(vertex)
	path.generate_normals()
	var path_node := MeshInstance3D.new()
	path_node.name = "CascadeShorePath"
	path_node.mesh = path.commit()
	add_child(path_node)
	driving_surfaces.append({"rect":Rect2(-34,230,2,20),"kind":"gravel"})
	driving_surfaces.append({"rect":Rect2(-34,228,4,4),"kind":"gravel"})
	# Mossy rock formations frame the drop and pool; noncolliding so wading
	# and the narrow bank trail remain accessible.
	var random := RandomNumberGenerator.new()
	random.seed = 57057
	var stone := SphereMesh.new()
	stone.radius = 0.5
	stone.height = 1.0
	stone.radial_segments = 8
	stone.rings = 5
	stone.material = world._material(Color("#77766d"))
	var moss := SphereMesh.new()
	moss.radius = 0.5
	moss.height = 1.0
	moss.radial_segments = 8
	moss.rings = 4
	var moss_material := StandardMaterial3D.new()
	moss_material.albedo_color = Color("#52633d")
	moss_material.roughness = 1.0
	moss.material = moss_material
	var stones := MultiMesh.new()
	var mosses := MultiMesh.new()
	for group in [stones,mosses]:
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = stone if group==stones else moss
		group.instance_count = 24
	for i in range(24):
		var side := -1.0 if i%2==0 else 1.0
		var z := 236.0+float(floori(float(i)/2.0))*1.28+random.randf_range(-0.3,0.3)
		var x := CREEK_X+side*(creek_bank_radius(z)+random.randf_range(0.35,1.05))
		var size := Vector3(random.randf_range(0.85,1.65),random.randf_range(0.50,1.0),random.randf_range(0.9,1.7))
		var at := Vector3(x,ridge_forest_height(x,z)+size.y*0.16,z)
		var yaw := random.randf_range(0.0,TAU)
		stones.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw).scaled(size),at))
		mosses.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3(size.x*0.62,size.y*0.16,size.z*0.64)),at+Vector3.UP*size.y*0.46))
	for group in [stones,mosses]:
		var batch := MultiMeshInstance3D.new()
		batch.name = "CascadeRocks" if group==stones else "CascadeMoss"
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	cascade_rock_count = stones.instance_count
	cascade_moss_count = mosses.instance_count

func _build_rock_cave() -> void:
	# Hand-built irregular arch shell. Both ends remain physically open.
	# Outer faces and inner faces share the same ring geometry and end caps.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#77766d")))
	var inner_profile: Array[Vector2] = [Vector2(-1.90,0),Vector2(-1.85,1.55),Vector2(-1.18,2.38),Vector2(0,2.62),Vector2(1.18,2.38),Vector2(1.85,1.55),Vector2(1.90,0)]
	var inner: Array = []
	var outer: Array = []
	for row in range(7):
		var inside: Array[Vector3] = []
		var outside: Array[Vector3] = []
		for i in range(inner_profile.size()):
			var profile := inner_profile[i]
			var wobble := sin(float(row)*1.8+float(i)*2.4)*0.10
			var x := -48.0+float(row)*2.0
			inside.append(Vector3(x,ROCK_CAVE_LEVEL+profile.y+wobble*minf(1.0,profile.y),246.0+profile.x+wobble))
			var outward := -1.0 if profile.x<0.0 else (1.0 if profile.x>0.0 else 0.0)
			outside.append(Vector3(x,ROCK_CAVE_LEVEL+profile.y+(0.62 if profile.y>0.0 else -0.08)+wobble*2.0,246.0+profile.x+outward*(0.68+0.12*sin(float(row)))))
		inner.append(inside)
		outer.append(outside)
	for row in range(6):
		for i in range(6):
			var a: Vector3 = inner[row][i]
			var b: Vector3 = inner[row+1][i]
			var c: Vector3 = inner[row][i+1]
			var d: Vector3 = inner[row+1][i+1]
			for vertex in [a,c,b,b,c,d]:
				surface.add_vertex(vertex)
			a = outer[row][i]
			b = outer[row+1][i]
			c = outer[row][i+1]
			d = outer[row+1][i+1]
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	for row in [0,6]:
		for i in range(6):
			var a: Vector3 = inner[row][i]
			var b: Vector3 = outer[row][i]
			var c: Vector3 = inner[row][i+1]
			var d: Vector3 = outer[row][i+1]
			var vertices := [a,b,c,b,d,c] if row==0 else [a,c,b,b,c,d]
			for vertex in vertices:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var shell := surface.commit()
	rock_cave_mesh = MeshInstance3D.new()
	rock_cave_mesh.name = "SouthwoodRockShelter"
	rock_cave_mesh.mesh = shell
	add_child(rock_cave_mesh)
	rock_cave_body = StaticBody3D.new()
	rock_cave_body.name = "RockShelterCollider"
	rock_cave_body.collision_layer = 1
	var collider := CollisionShape3D.new()
	var shape := shell.create_trimesh_shape()
	shape.backface_collision = true
	collider.shape = shape
	rock_cave_body.add_child(collider)
	add_child(rock_cave_body)
	# Vehicle-only blockers at either opening; no collision for pedestrians.
	for x in [-48.0,-36.0]:
		var barrier := StaticBody3D.new()
		barrier.collision_layer = 8
		barrier.position = Vector3(x,ROCK_CAVE_LEVEL+0.65,246)
		var block := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.14,1.3,3.8)
		block.shape = box
		barrier.add_child(block)
		add_child(barrier)
	# Short terrain-conforming footpath from the existing shore path.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(-36,-32,2):
		var a := Vector3(x,ridge_forest_height(x,244)+0.035,244)
		var b := Vector3(x+2,ridge_forest_height(x+2,244)+0.035,244)
		var c := Vector3(x,ridge_forest_height(x,246)+0.035,246)
		var d := Vector3(x+2,ridge_forest_height(x+2,246)+0.035,246)
		for vertex in [a,b,c,b,d,c]:
			path.add_vertex(vertex)
	path.generate_normals()
	var path_node := MeshInstance3D.new()
	path_node.name = "RockShelterPath"
	path_node.mesh = path.commit()
	add_child(path_node)
	driving_surfaces.append({"rect":Rect2(-36,244,4,2),"kind":"gravel"})
	_box(Vector3(-42,ROCK_CAVE_LEVEL+0.36,244.65),Vector3(1.1,0.72,0.55),"#77766d",true)
	_box(ROCK_CAVE_NOTE,Vector3(0.32,0.035,0.42),"#e0d6b7")
	_box(Vector3(-42.45,ROCK_CAVE_LEVEL+0.75,244.65),Vector3(0.16,0.10,0.21),"#454b4d")

func can_read_rock_cave(point: Vector3,on_foot: bool) -> bool:
	return on_foot and ROCK_CAVE_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-ROCK_CAVE_LEVEL)<0.6 and point.distance_to(ROCK_CAVE_NOTE)<1.9

func read_rock_cave(point: Vector3,on_foot: bool) -> bool:
	if not can_read_rock_cave(point,on_foot):
		return false
	cave_note_found = true
	cave_remaining = 12.0
	return true

func _update_creek_audio(point: Vector3,on_foot: bool) -> void:
	if not is_instance_valid(creek_audio):
		return
	var z := clampf(point.z,CREEK_START,CREEK_END)
	var at := Vector3(CREEK_X,creek_level(z),z)
	if not on_foot or point.distance_to(at)>22.0:
		if creek_audio.playing:
			creek_audio.stop()
		return
	creek_audio.position = at
	creek_audio.volume_db = -23.0+5.0*(1.0-smoothstep(0.0,7.0,absf(z-CASCADE_Z)))
	if not creek_audio.playing:
		creek_audio.play()

func _make_creek_sound() -> AudioStreamWAV:
	# Two-second deterministic filtered noise loop with seam crossfade.
	var random := RandomNumberGenerator.new()
	random.seed = 56057
	var count := 44100
	var crossfade := 1024
	var values := PackedFloat32Array()
	values.resize(count+crossfade)
	var slow := 0.0
	var fast := 0.0
	for i in range(values.size()):
		var noise := random.randf_range(-1.0,1.0)
		slow = lerpf(slow,noise,0.035)
		fast = lerpf(fast,noise,0.38)
		var t := float(i)/22050.0
		values[i] = (fast-slow)*0.48*(0.78+0.22*sin(TAU*2.0*t))
	var samples := PackedByteArray()
	samples.resize(count*2)
	for i in range(count):
		var value := values[i+crossfade]
		if i>=count-crossfade:
			var blend := float(i-count+crossfade)/float(crossfade-1)
			value = lerpf(value,values[i-count+crossfade],blend)
		samples.encode_s16(i*2,roundi(clampf(value,-1.0,1.0)*24000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	stream.data = samples
	return stream

func _lookout_wall(p: Vector3,s: Vector3) -> void:
	_box(p,s,"#655645",true)
	lookout_wall_count += 1

func _build_ridge_lookout() -> void:
	# Two-meter footpath precisely follows the collision mesh grid.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(14,28,2):
		var a := Vector3(x,ridge_forest_height(x,244)+0.04,244)
		var b := Vector3(x+2,ridge_forest_height(x+2,244)+0.04,244)
		var c := Vector3(x,ridge_forest_height(x,246)+0.04,246)
		var d := Vector3(x+2,ridge_forest_height(x+2,246)+0.04,246)
		for vertex in [a,b,c,b,d,c]:
			path.add_vertex(vertex)
	path.generate_normals()
	var path_node := MeshInstance3D.new()
	path_node.name = "LookoutFootpath"
	path_node.mesh = path.commit()
	add_child(path_node)
	driving_surfaces.append({"rect":Rect2(14,244,14,2),"kind":"gravel"})
	# Ground-level timber lookout, open entrance and south-facing observation window.
	var y := LOOKOUT_LEVEL
	_box(Vector3(32,y+0.025,246),Vector3(8,0.05,6),"#a5a29a")
	_lookout_wall(Vector3(32,y+1.4,243),Vector3(8,2.8,0.22))
	_lookout_wall(Vector3(36,y+1.4,246),Vector3(0.22,2.8,6))
	for z in [244.0,248.0]:
		_lookout_wall(Vector3(28,y+1.4,z),Vector3(0.22,2.8,2))
	_lookout_wall(Vector3(28,y+2.6,246),Vector3(0.22,0.4,2))
	_lookout_wall(Vector3(32,y+0.45,249),Vector3(8,0.9,0.22))
	_lookout_wall(Vector3(32,y+2.55,249),Vector3(8,0.5,0.22))
	for x in [28.2,32.0,35.8]:
		_lookout_wall(Vector3(x,y+1.65,249),Vector3(0.20,1.5,0.22))
	_box(Vector3(32,y+2.95,246),Vector3(8.7,0.3,6.7),"#454b4d",true)
	for z in [243.4,248.6]:
		_box(Vector3(32,y+2.78,z),Vector3(8.2,0.14,0.14),"#87715a")
	_box(Vector3(32,y+1.02,248.7),Vector3(7.7,0.16,0.48),"#87715a")
	_box(Vector3(35,y+0.38,244.4),Vector3(1.2,0.76,0.8),"#655645",true)
	_box(Vector3(30,y+0.47,243.6),Vector3(2.1,0.12,0.45),"#87715a")
	_sign_text("SOUTHWOOD LOOKOUT",Vector3(32,y+2.65,249.14),0.0,0.006)
	# Small rock and deadwood clusters away from trail and entrances.
	var random := RandomNumberGenerator.new()
	random.seed = 54054
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 8
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var rocks := MultiMesh.new()
	rocks.transform_format = MultiMesh.TRANSFORM_3D
	rocks.mesh = rock
	rocks.instance_count = 28
	for i in range(28):
		var x := 42.0+float(i%7)*4.0+random.randf_range(-1.0,1.0)
		var z := 222.0+float(floori(float(i)/7.0))*8.0+random.randf_range(-1.0,1.0)
		var size := Vector3(random.randf_range(0.7,2.0),random.randf_range(0.45,1.4),random.randf_range(0.8,2.0))
		var at := Vector3(x,ridge_forest_height(x,z)+size.y*0.25,z)
		rocks.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "RidgeLookoutRocks"
	batch.multimesh = rocks
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	for i in range(6):
		var x := -39.0-float(i%3)*10.0
		var z := 216.0+float(i)*6.5
		if ROCK_CAVE_SITE.grow(3.0).has_point(Vector2(x,z)):
			x = -56.0
		var log := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.16
		mesh.bottom_radius = 0.22
		mesh.height = 3.4
		mesh.radial_segments = 8
		mesh.material = world._material(Color("#655645"))
		log.mesh = mesh
		log.position = Vector3(x,ridge_forest_height(x,z)+0.19,z)
		log.rotation.z = PI*0.5
		add_child(log)
	ridge_detail_count = 34

func quarry_height(x: float,z: float) -> float:
	# Keep the former map seam exact; wide central excavation and layered
	# side benches, without unsafe deep drops or terrain above the save ray.
	var approach := smoothstep(260.0,276.0,z)
	var side := absf(x-14.0)
	var benches := 1.05*smoothstep(18.0,20.0,side)+1.15*smoothstep(26.0,28.0,side)+1.10*smoothstep(36.0,38.0,side)
	var end_bank := 0.35*smoothstep(308.0,316.0,z)*smoothstep(4.0,12.0,side)
	var floor_height := 0.12+0.12*sin(x*0.16)*sin(z*0.09)
	floor_height *= smoothstep(3.0,9.0,side)
	var base := lerpf(ridge_forest_height(x,260.0),floor_height+benches+end_bank,approach)
	var hall_distance := Vector2(maxf(absf(x-2.0)-8.0,0.0),maxf(absf(z-300.0)-10.0,0.0)).length()
	base = lerpf(PROCESSING_HALL_LEVEL,base,smoothstep(0.0,3.0,hall_distance))
	var equipment_distance := Vector2(maxf(absf(x-26.0)-6.0,0.0),maxf(absf(z-306.0)-8.0,0.0)).length()
	base = lerpf(PROCESSING_HALL_LEVEL,base,smoothstep(0.0,3.0,equipment_distance))
	var yard_distance := Vector2(maxf(absf(x+12.0)-10.0,0.0),maxf(absf(z-283.0)-7.0,0.0)).length()
	base = lerpf(QUARRY_YARD_LEVEL,base,smoothstep(0.0,4.0,yard_distance))
	var truck_distance := Vector2(maxf(absf(x-25.0)-5.0,0.0),maxf(absf(z-274.0)-5.0,0.0)).length()
	base = lerpf(QUARRY_YARD_LEVEL,base,smoothstep(0.0,3.0,truck_distance))
	var office_distance := Vector2(maxf(absf(x-3.0)-5.0,0.0),maxf(absf(z-281.0)-5.0,0.0)).length()
	base = lerpf(QUARRY_OFFICE_LEVEL,base,smoothstep(0.0,2.0,office_distance))
	var pump_distance := Vector2(maxf(absf(x+12.0)-8.0,0.0),maxf(absf(z-268.0)-4.0,0.0)).length()
	base = lerpf(PUMP_STATION_LEVEL,base,smoothstep(0.0,3.0,pump_distance))
	var tunnel_distance := Vector2(maxf(absf(x-49.0)-5.0,0.0),maxf(absf(z-304.0)-12.0,0.0)).length()
	base = lerpf(QUARRY_TUNNEL_ENTRY_LEVEL,base,smoothstep(0.0,6.0,tunnel_distance))
	var gallery_distance := Vector2(maxf(absf(x-62.0)-8.0,0.0),maxf(absf(z-309.0)-5.0,0.0)).length()
	var tech_distance := Vector2(maxf(absf(x-66.0)-4.0,0.0),maxf(absf(z-299.0)-5.0,0.0)).length()
	base = lerpf(QUARRY_TUNNEL_ENTRY_LEVEL,base,smoothstep(0.0,4.0,minf(gallery_distance,tech_distance)))
	var signal_distance := Vector2(maxf(absf(x-65.0)-5.0,0.0),maxf(absf(z-288.0)-6.0,0.0)).length()
	base = lerpf(QUARRY_TUNNEL_ENTRY_LEVEL,base,smoothstep(0.0,4.0,signal_distance))
	if x<=16.0 and x>=-80.0:
		var link_grade := lerpf(3.55,0.12,smoothstep(-80.0,14.0,x))
		var link_weight := (1.0-smoothstep(3.0,6.0,absf(z-VALLEY_LINK_Z)))*(1.0-smoothstep(10.0,16.0,x))
		base = lerpf(base,link_grade,link_weight)
	return base

func _build_quarry() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#77766d")))
	for x in range(-80,80,2):
		for z in range(260,320,2):
			if Rect2(x,z,2,2).intersects(QUARRY_TUNNEL_CUTOUT) or Rect2(x,z,2,2).intersects(MINE_GALLERY_CUTOUT) or Rect2(x,z,2,2).intersects(MINE_TECH_CUTOUT) or Rect2(x,z,2,2).intersects(SIGNAL_CHAMBER_CUTOUT):
				continue
			var a := Vector3(x,quarry_height(x,z),z)
			var b := Vector3(x+2,quarry_height(x+2,z),z)
			var c := Vector3(x,quarry_height(x,z+2),z+2)
			var d := Vector3(x+2,quarry_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	quarry_terrain = MeshInstance3D.new()
	quarry_terrain.name = "AbandonedQuarryTerrain"
	quarry_terrain.mesh = terrain
	add_child(quarry_terrain)
	var body := StaticBody3D.new()
	body.name = "QuarryTerrainCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	# Six-meter haul road connects to the four-meter forest approach.
	var road := SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	road.set_material(world._material(Color("#8c8370")))
	for x in range(10,18,2):
		for z in range(260,320,2):
			var a := Vector3(x,quarry_height(x,z)+0.04,z)
			var b := Vector3(x+2,quarry_height(x+2,z)+0.04,z)
			var c := Vector3(x,quarry_height(x,z+2)+0.04,z+2)
			var d := Vector3(x+2,quarry_height(x+2,z+2)+0.04,z+2)
			for vertex in [a,b,c,b,d,c]:
				road.add_vertex(vertex)
	road.generate_normals()
	var road_node := MeshInstance3D.new()
	road_node.name = "QuarryHaulRoad"
	road_node.mesh = road.commit()
	add_child(road_node)
	driving_surfaces.append({"rect":Rect2(10,260,8,60),"kind":"gravel"})
	# Low industrial retaining walls and the shell of an abandoned weigh station.
	var y := quarry_height(24,286)
	_box(Vector3(24,y+0.08,286),Vector3(8,0.16,6),"#a5a29a")
	_box(Vector3(24,y+1.35,283),Vector3(8,2.7,0.24),"#77766d",true)
	_box(Vector3(28,y+1.35,286),Vector3(0.24,2.7,6),"#77766d",true)
	for z in [284.0,288.0]:
		_box(Vector3(20,y+1.35,z),Vector3(0.24,2.7,2),"#77766d",true)
	_box(Vector3(24,y+2.85,286),Vector3(8.5,0.3,6.5),"#454b4d",true)
	_box(Vector3(24,y+0.48,288.65),Vector3(7.7,0.96,0.24),"#77766d",true)
	_box(Vector3(24,y+1.05,288.45),Vector3(7.7,0.16,0.5),"#655645")
	_sign_text("WEIGH STATION",Vector3(24,y+2.45,289.0),0.0,0.006)
	var sign_y := quarry_height(19,270)
	_box(Vector3(19,sign_y+1.15,270),Vector3(0.12,2.3,0.12),"#676d70",true)
	_box(Vector3(19,sign_y+2.1,270),Vector3(3.6,0.8,0.12),"#36594e")
	_sign_text("QUARRY  ↑",Vector3(19,sign_y+2.1,269.92),PI,0.008)
	# Scattered angular rubble, concentrated away from road and station.
	var random := RandomNumberGenerator.new()
	random.seed = 59059
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 6
	rock.rings = 3
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 64
	for i in range(64):
		var side := -1.0 if i%2==0 else 1.0
		var x := 14.0+side*random.randf_range(24.0,44.0)
		var z := random.randf_range(278.0,314.0)
		if Rect2(-25,274,25,18).has_point(Vector2(x,z)):
			x = -36.0-random.randf_range(0.0,6.0)
		if VALLEY_LINK.grow(2.0).has_point(Vector2(x,z)):
			z = 304.0
		if QUARRY_TUNNEL_CUTOUT.grow(4.0).has_point(Vector2(x,z)):
			x = 74.0+random.randf_range(0.0,2.0)
		var size := Vector3(random.randf_range(0.9,3.2),random.randf_range(0.5,1.8),random.randf_range(0.8,2.8))
		var at := Vector3(x,quarry_height(x,z)+size.y*0.28,z)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "QuarryRubble"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	quarry_rock_count = group.instance_count

func _processing_wall(point: Vector3,size: Vector3,color: String) -> void:
	_box(point,size,color,true)
	processing_wall_count += 1

func _build_processing_hall() -> void:
	var y := PROCESSING_HALL_LEVEL
	# Ground-level factory shell, open northern loading bay and east access.
	_box(Vector3(2,y+0.015,300),Vector3(12,0.03,16),"#a5a29a")
	_processing_wall(Vector3(-4,y+2.35,300),Vector3(0.22,4.7,16),"#676d70")
	_processing_wall(Vector3(2,y+2.35,308),Vector3(12,4.7,0.22),"#676d70")
	for x in [-2.5,6.5]:
		_processing_wall(Vector3(x,y+2.35,292),Vector3(3.0,4.7,0.22),"#676d70")
	_processing_wall(Vector3(2,y+4.25,292),Vector3(6,0.90,0.22),"#676d70")
	for z in [295.0,305.0]:
		_processing_wall(Vector3(8,y+2.35,z),Vector3(0.22,4.7,6),"#676d70")
	_processing_wall(Vector3(8,y+4.05,300),Vector3(0.22,1.30,4),"#676d70")
	# Flat corrugated metal roof and rusted exposed frame.
	_box(Vector3(2,y+4.85,300),Vector3(12.6,0.26,16.5),"#454b4d",true)
	for z in [292.3,296.0,300.0,304.0,307.7]:
		for x in [-3.75,7.75]:
			if x>0.0 and z==300.0:
				continue
			_box(Vector3(x,y+2.32,z),Vector3(0.24,4.64,0.24),"#875c45",true)
		_box(Vector3(2,y+4.52,z),Vector3(11.8,0.22,0.24),"#875c45")
	for i in range(13):
		var x := -4.0+float(i)
		_box(Vector3(x,y+5.0,300),Vector3(0.055,0.09,16.2),"#676d70")
	# Wall cladding ribs; keep the two loading openings unobstructed.
	for z in range(293,308):
		_box(Vector3(-4.14,y+2.35,float(z)),Vector3(0.07,4.4,0.10),"#454b4d")
	for x in range(-3,8):
		_box(Vector3(float(x),y+2.35,308.14),Vector3(0.10,4.4,0.07),"#454b4d")
	_sign_text("PROCESSING 02",Vector3(2,y+4.20,291.86),PI,0.009)
	# A stationary crusher body, feed hopper and control panel in the west bay.
	_box(Vector3(-1.5,y+0.60,303.5),Vector3(2.6,1.2,3.1),"#454b4d",true)
	_box(Vector3(-1.5,y+1.55,303.5),Vector3(2.35,0.70,2.7),"#875c45",true)
	_box(Vector3(-1.5,y+2.20,303.5),Vector3(2.75,0.60,2.95),"#676d70",true)
	_box(Vector3(-1.5,y+2.52,303.5),Vector3(2.15,0.08,2.15),"#292e31")
	_box(Vector3(0.2,y+0.75,305.2),Vector3(0.8,1.5,0.55),"#454b4d",true)
	for i in range(3):
		_box(Vector3(-0.02+float(i)*0.20,y+1.24,304.90),Vector3(0.10,0.10,0.04),"#b36d39")
	# External stopped conveyor. Solid frame supports an inclined belt.
	var start := Vector3(24,y+0.75,298)
	var finish := Vector3(24,y+3.00,310)
	var delta := finish-start
	var belt := world._box((start+finish)*0.5,Vector3(1.7,0.20,delta.length()),Color("#292e31"),true) as MeshInstance3D
	var belt_root := belt.get_parent() as Node3D
	belt_root.rotation.x = -atan2(delta.y,delta.z)
	for z in [298.0,302.0,306.0,310.0]:
		var height := lerpf(0.75,3.0,(z-298.0)/12.0)
		for x in [23.15,24.85]:
			_box(Vector3(x,y+height*0.5,z),Vector3(0.18,height,0.18),"#875c45",true)
		_box(Vector3(24,y+height-0.18,z),Vector3(1.9,0.15,0.16),"#875c45")
	for i in range(16):
		var at := start.lerp(finish,float(i)/15.0)
		for side in [-1.0,1.0]:
			_box(at+Vector3(side*0.90,0.10,0),Vector3(0.12,0.16,0.30),"#875c45")
		_box(at+Vector3(0,0.12,0),Vector3(1.62,0.10,0.12),"#676d70")
		conveyor_roller_count += 1
	# Two static corrugated storage containers, separate from the haul road.
	for z in [300.0,311.0]:
		var center := Vector3(30,y+1.25,z)
		_box(center,Vector3(2.45,2.5,5.8),"#875c45",true)
		for i in range(9):
			var rib_z: float = z-2.55+float(i)*0.63
			for side in [-1.0,1.0]:
				_box(Vector3(30+side*1.25,y+1.25,rib_z),Vector3(0.06,2.38,0.12),"#676d70")
		for x in [29.4,30.6]:
			_box(Vector3(x,y+1.2,z-2.94),Vector3(1.12,2.2,0.06),"#655645")
			_box(Vector3(x,y+1.2,z-3.00),Vector3(0.06,1.9,0.06),"#676d70")
		quarry_container_count += 1
	# Visible cross-link from the haul road; floor collision comes from terrain.
	_box(Vector3(9,y+0.045,300),Vector3(2.0,0.025,4.0),"#8c8370")
	driving_surfaces.append({"rect":Rect2(-4,292,12,16),"kind":"concrete"})
	# One small fixture; no electricity, repair or operation chores.
	var lamp := OmniLight3D.new()
	lamp.name = "ProcessingHallFill"
	lamp.position = Vector3(2,y+3.9,302)
	lamp.light_color = Color("#d4c6a9")
	lamp.light_energy = 0.16
	lamp.omni_range = 7.0
	lamp.shadow_enabled = false
	add_child(lamp)

func _yard_bar(a: Vector3,b: Vector3,width: float,color: String,solid: bool=false) -> void:
	var direction := b-a
	var mesh := world._box((a+b)*0.5,Vector3(width,direction.length(),width),Color(color),solid) as MeshInstance3D
	var pivot := mesh.get_parent() as Node3D
	pivot.basis = Basis(Quaternion(Vector3.UP,direction.normalized()))

func _yard_cylinder(at: Vector3,radius: float,length: float,color: String,sideways: bool=false) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 12
	mesh.material = world._material(Color(color))
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	if sideways:
		node.rotation.z = PI*0.5
	add_child(node)

func _build_quarry_yard() -> void:
	var y := QUARRY_YARD_LEVEL
	# Excavator parked west of haul road: tracked base, glazed cab, articulated
	# arm and bucket. Static collidable body, no driving or digging behavior.
	var ex := Vector3(-16,y,287)
	for side in [-1.0,1.0]:
		var track := ex+Vector3(side*1.05,0.40,0)
		_box(track,Vector3(0.64,0.8,3.9),"#292e31",true)
		for i in range(7):
			_yard_cylinder(track+Vector3(side*0.34,0.0,-1.62+float(i)*0.54),0.29,0.10,"#676d70",true)
	_box(ex+Vector3(0,0.86,0),Vector3(2.15,0.35,2.4),"#454b4d",true)
	_box(ex+Vector3(0,1.34,0.52),Vector3(2.4,0.95,2.35),"#a78b49",true)
	_box(ex+Vector3(-0.74,2.0,-0.45),Vector3(1.05,1.28,1.45),"#a78b49",true)
	_box(ex+Vector3(-0.74,2.13,-1.19),Vector3(0.88,0.85,0.045),"#43555f")
	_box(ex+Vector3(-1.28,2.13,-0.45),Vector3(0.045,0.82,1.12),"#43555f")
	_box(ex+Vector3(-0.74,2.69,-0.45),Vector3(1.15,0.12,1.55),"#454b4d")
	var boom_start := ex+Vector3(0.55,1.55,-0.65)
	var boom_joint := ex+Vector3(0.55,3.0,-2.15)
	var arm_end := ex+Vector3(0.55,0.67,-3.85)
	_yard_bar(boom_start,boom_joint,0.42,"#a78b49",true)
	_yard_bar(boom_joint,arm_end,0.30,"#a78b49",true)
	_yard_bar(boom_start+Vector3(0.24,0.18,0.0),boom_joint+Vector3(0.24,-0.28,0.0),0.12,"#676d70")
	_box(arm_end+Vector3(0,-0.29,-0.25),Vector3(1.1,0.66,1.0),"#655645",true)
	for i in range(5):
		_box(arm_end+Vector3(-0.42+float(i)*0.21,-0.52,-0.83),Vector3(0.12,0.13,0.35),"#676d70")
	quarry_vehicle_count += 1
	# Weathered dump truck, separate from weigh station and road.
	var truck := Vector3(25,y,274)
	_box(truck+Vector3(0,0.76,0),Vector3(2.28,0.55,6.9),"#454b4d",true)
	_box(truck+Vector3(0,1.48,-2.25),Vector3(2.4,1.5,1.9),"#875c45",true)
	_box(truck+Vector3(0,1.97,-3.23),Vector3(1.9,0.60,0.045),"#43555f")
	for side in [-1.0,1.0]:
		_box(truck+Vector3(side*1.22,1.97,-2.25),Vector3(0.045,0.60,1.30),"#43555f")
		for axle in [-2.4,1.35,2.7]:
			_yard_cylinder(truck+Vector3(side*1.15,0.50,axle),0.50,0.42,"#292e31",true)
			_yard_cylinder(truck+Vector3(side*1.39,0.50,axle),0.24,0.05,"#676d70",true)
		_box(truck+Vector3(side*1.15,1.59,0.9),Vector3(0.15,0.95,4.3),"#875c45",true)
	_box(truck+Vector3(0,1.14,0.9),Vector3(2.45,0.22,4.3),"#875c45",true)
	for z in [-1.20,3.0]:
		_box(truck+Vector3(0,1.59,z),Vector3(2.45,0.95,0.15),"#875c45",true)
	for x in [-0.8,0.8]:
		_box(truck+Vector3(x,0.98,-3.27),Vector3(0.35,0.18,0.06),"#d0c8b7")
	quarry_vehicle_count += 1
	# Open crew cabin. Flat terrain supplies floor collision; entrance faces road.
	_box(Vector3(-7,y+0.02,281),Vector3(6,0.04,6),"#a5a29a")
	for spec in [[Vector3(-10,y+1.35,281),Vector3(0.18,2.7,6)],[Vector3(-7,y+1.35,278),Vector3(6,2.7,0.18)],[Vector3(-7,y+1.35,284),Vector3(6,2.7,0.18)],[Vector3(-4,y+1.35,279),Vector3(0.18,2.7,2)],[Vector3(-4,y+1.35,283),Vector3(0.18,2.7,2)],[Vector3(-4,y+2.55,281),Vector3(0.18,0.3,2)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
		crew_cabin_wall_count += 1
	_box(Vector3(-7,y+2.84,281),Vector3(6.5,0.28,6.5),"#454b4d",true)
	_box(Vector3(-9.2,y+0.95,281),Vector3(0.70,1.9,2.0),"#676d70",true)
	for z in [280.35,281.0,281.65]:
		_box(Vector3(-8.83,y+1.0,z),Vector3(0.06,0.12,0.08),"#292e31")
	_box(Vector3(-7,y+0.45,283.2),Vector3(2.6,0.18,0.65),"#655645")
	for x in [-8.0,-6.0]:
		_box(Vector3(x,y+0.18,283.2),Vector3(0.12,0.36,0.55),"#676d70")
	_sign_text("CREW ROOM",Vector3(-3.89,y+2.52,281),PI/2.0,0.005)
	# Broken perimeter sections on graded western yard only. Ends remain open.
	for z in [277.5,280.5,286.5,289.5]:
		var at := Vector3(-21.0,y,z)
		for offset in [-1.5,1.5]:
			_box(at+Vector3(0,0.85,offset),Vector3(0.12,1.7,0.12),"#676d70",true)
		for height in [0.20,0.95,1.6]:
			_box(at+Vector3(0,height,0),Vector3(0.07,0.07,3.0),"#875c45")
		for i in range(9):
			_box(at+Vector3(0,0.90,-1.35+float(i)*0.34),Vector3(0.055,1.38,0.055),"#676d70")
		# Thin continuous collision behind visible bars.
		var barrier := StaticBody3D.new()
		barrier.position = at+Vector3.UP*0.85
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.12,1.7,3.0)
		collider.shape = shape
		barrier.add_child(collider)
		add_child(barrier)
		quarry_fence_sections += 1
	# Three coarse gravel piles, shaped as irregular low mounds with physical
	# collision, and no loose-rock rigid bodies.
	for center in [Vector2(-13,305),Vector2(-20,302),Vector2(39,296)]:
		var mound := SurfaceTool.new()
		mound.begin(Mesh.PRIMITIVE_TRIANGLES)
		mound.set_material(world._material(Color("#8c8370")))
		var top := Vector3(center.x,quarry_height(center.x,center.y)+1.2,center.y)
		for i in range(12):
			var a := float(i)*TAU/12.0
			var b := float(i+1)*TAU/12.0
			var r0 := 2.4+0.3*sin(float(i)*2.1)
			var r1 := 2.4+0.3*sin(float(i+1)*2.1)
			var pa: Vector2 = center+Vector2(cos(a),sin(a))*r0
			var pb: Vector2 = center+Vector2(cos(b),sin(b))*r1
			for vertex in [top,Vector3(pa.x,quarry_height(pa.x,pa.y)-0.02,pa.y),Vector3(pb.x,quarry_height(pb.x,pb.y)-0.02,pb.y)]:
				mound.add_vertex(vertex)
		mound.generate_normals()
		var terrain := mound.commit()
		var node := MeshInstance3D.new()
		node.name = "QuarryAggregatePile"
		node.mesh = terrain
		add_child(node)
		var body := StaticBody3D.new()
		body.collision_layer = 4
		var collider := CollisionShape3D.new()
		var shape := terrain.create_trimesh_shape()
		shape.backface_collision = true
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
		quarry_pile_count += 1

func _build_quarry_office() -> void:
	var y := QUARRY_OFFICE_LEVEL
	_box(Vector3(3,y+0.02,281),Vector3(8,0.04,6),"#a5a29a")
	# Open east entrance, solid north/west/south walls and physical roof.
	for spec in [[Vector3(-1,y+1.4,281),Vector3(0.22,2.8,6)],[Vector3(3,y+1.4,278),Vector3(8,2.8,0.22)],[Vector3(3,y+1.4,284),Vector3(8,2.8,0.22)],[Vector3(7,y+1.4,279),Vector3(0.22,2.8,2)],[Vector3(7,y+1.4,283),Vector3(0.22,2.8,2)],[Vector3(7,y+2.6,281),Vector3(0.22,0.4,2)]]:
		_box(spec[0],spec[1],"#b0a99a",true)
		quarry_office_wall_count += 1
	_box(Vector3(3,y+2.95,281),Vector3(8.5,0.3,6.5),"#454b4d",true)
	_sign_text("QUARRY OFFICE",Vector3(7.14,y+2.55,281),PI/2.0,0.006)
	_box(Vector3(1,y+0.42,279),Vector3(2.4,0.12,1.0),"#655645")
	for x in [0.0,2.0]:
		_box(Vector3(x,y+0.18,279),Vector3(0.16,0.36,0.85),"#676d70")
	# Raised document stand and passive, damaged receiver, not an interactive machine.
	_box(Vector3(1,y+0.66,279),Vector3(0.86,0.36,0.70),"#655645",true)
	_box(QUARRY_REPORT,Vector3(0.34,0.025,0.45),"#e0d6b7")
	_box(Vector3(2.0,y+0.61,279),Vector3(0.48,0.26,0.38),"#454b4d")
	for i in range(3):
		_box(Vector3(1.86+float(i)*0.14,y+0.70,279.21),Vector3(0.06,0.06,0.025),"#b36d39")
	_yard_bar(Vector3(2.18,y+0.72,279),Vector3(2.27,y+1.15,278.90),0.025,"#676d70")
	# Filing cabinet, stacked paper and spare chair, all clear of entrance.
	_box(Vector3(0.0,y+1.0,283.1),Vector3(0.74,2.0,0.74),"#676d70",true)
	for i in range(4):
		_box(Vector3(0.39,y+0.36+float(i)*0.43,283.1),Vector3(0.07,0.07,0.26),"#292e31")
	_box(Vector3(4.4,y+0.45,283.2),Vector3(0.48,0.10,0.48),"#655645")
	_box(Vector3(4.4,y+0.69,283.42),Vector3(0.48,0.45,0.10),"#655645")
	for x in [4.23,4.57]:
		for z in [283.03,283.37]:
			_box(Vector3(x,y+0.20,z),Vector3(0.06,0.40,0.06),"#676d70")
	_box(Vector3(8.5,y+0.035,281),Vector3(3.0,0.025,2.0),"#8c8370")
	driving_surfaces.append({"rect":QUARRY_OFFICE_SITE,"kind":"concrete"})
	var lamp := OmniLight3D.new()
	lamp.name = "QuarryOfficeFill"
	lamp.position = Vector3(3,y+2.4,281)
	lamp.light_color = Color("#d4c6a9")
	lamp.light_energy = 0.18
	lamp.omni_range = 5.0
	lamp.shadow_enabled = false
	add_child(lamp)

func can_read_quarry_report(point: Vector3,on_foot: bool) -> bool:
	return on_foot and QUARRY_OFFICE_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-QUARRY_OFFICE_LEVEL)<0.6 and point.distance_to(QUARRY_REPORT)<1.9

func read_quarry_report(point: Vector3,on_foot: bool) -> bool:
	if not can_read_quarry_report(point,on_foot):
		return false
	quarry_discovered = true
	quarry_report_found = true
	quarry_report_remaining = 12.0
	return true

func _build_pump_station() -> void:
	var y := PUMP_STATION_LEVEL
	# Ground-level technical building. Dry east side and flooded west bay.
	_box(Vector3(-12,y+0.012,268),Vector3(12,0.024,8),"#a5a29a")
	for spec in [[Vector3(-18,y+1.6,268),Vector3(0.22,3.2,8)],[Vector3(-12,y+1.6,264),Vector3(12,3.2,0.22)],[Vector3(-12,y+1.6,272),Vector3(12,3.2,0.22)],[Vector3(-6,y+1.6,265.5),Vector3(0.22,3.2,3)],[Vector3(-6,y+1.6,270.5),Vector3(0.22,3.2,3)],[Vector3(-6,y+2.9,268),Vector3(0.22,0.6,2)]]:
		_box(spec[0],spec[1],"#77766d",true)
		pump_wall_count += 1
	_box(Vector3(-12,y+3.35,268),Vector3(12.5,0.30,8.5),"#454b4d",true)
	_sign_text("PUMP STATION 03",Vector3(-5.86,y+2.84,268),PI/2.0,0.006)
	# Shallow static water surface above existing terrain collision.
	var mat := ShaderMaterial.new()
	mat.shader = CreekShader
	var water := SurfaceTool.new()
	water.begin(Mesh.PRIMITIVE_TRIANGLES)
	water.set_material(mat)
	var a := Vector3(-17.8,PUMP_WATER_LEVEL,264.2)
	var b := Vector3(-13.0,PUMP_WATER_LEVEL,264.2)
	var c := Vector3(-17.8,PUMP_WATER_LEVEL,271.8)
	var d := Vector3(-13.0,PUMP_WATER_LEVEL,271.8)
	for vertex in [a,b,c,b,d,c]:
		water.set_uv(Vector2((vertex.x+17.8)/4.8,(vertex.z-264.2)/4.0))
		water.add_vertex(vertex)
	water.generate_normals()
	var water_node := MeshInstance3D.new()
	water_node.name = "PumpStationFloodwater"
	water_node.mesh = water.commit()
	water_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water_node)
	# Two static pump units, original geometry, pipe elbows and motor housings.
	for z in [266.0,270.0]:
		_box(Vector3(-16,y+0.28,z),Vector3(1.7,0.56,1.65),"#454b4d",true)
		_yard_cylinder(Vector3(-16,y+0.92,z),0.50,1.10,"#875c45",true)
		_box(Vector3(-15.27,y+0.90,z),Vector3(0.60,0.65,0.80),"#676d70",true)
		_yard_bar(Vector3(-16.4,y+0.92,z),Vector3(-17.45,y+0.92,z),0.30,"#875c45")
		_yard_bar(Vector3(-17.45,y+0.92,z),Vector3(-17.45,y+2.40,z),0.30,"#875c45")
		_yard_bar(Vector3(-17.45,y+2.40,z),Vector3(-15.0,y+2.40,z),0.30,"#875c45")
		_yard_cylinder(Vector3(-16.2,y+2.4,z),0.26,0.10,"#676d70",true)
		pump_machine_count += 1
	_yard_bar(Vector3(-15,y+2.4,265),Vector3(-15,y+2.4,271),0.30,"#875c45")
	# Dry inspection desk and receiver, leaving an uninterrupted center aisle.
	_box(Vector3(-9,y+0.43,265.25),Vector3(2.2,0.14,0.85),"#655645")
	for x in [-9.9,-8.1]:
		_box(Vector3(x,y+0.18,265.25),Vector3(0.14,0.36,0.70),"#676d70")
	_box(Vector3(-9,y+0.72,265.25),Vector3(0.95,0.44,0.62),"#454b4d",true)
	_box(Vector3(-9,y+0.78,265.58),Vector3(0.55,0.18,0.04),"#43555f")
	for x in [-9.37,-8.63]:
		_yard_cylinder(Vector3(x,y+0.73,265.60),0.075,0.07,"#676d70")
	_yard_bar(Vector3(-9.36,y+0.92,265.15),Vector3(-9.48,y+1.55,265.08),0.04,"#676d70")
	_box(Vector3(-8.1,y+0.51,265.25),Vector3(0.32,0.025,0.44),"#e0d6b7")
	_box(Vector3(-9.0,y+1.0,271.45),Vector3(2.1,2.0,0.65),"#676d70",true)
	for x in [-9.5,-8.5]:
		_box(Vector3(x,y+1.44,271.09),Vector3(0.10,0.14,0.05),"#b36d39")
	# Short access track follows the terrain mesh rather than floating.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(-6,10,2):
		var p0 := Vector3(x,quarry_height(x,266)+0.04,266)
		var p1 := Vector3(x+2,quarry_height(x+2,266)+0.04,266)
		var p2 := Vector3(x,quarry_height(x,268)+0.04,268)
		var p3 := Vector3(x+2,quarry_height(x+2,268)+0.04,268)
		for vertex in [p0,p1,p2,p1,p3,p2]:
			path.add_vertex(vertex)
	path.generate_normals()
	var track := MeshInstance3D.new()
	track.name = "PumpStationAccess"
	track.mesh = path.commit()
	add_child(track)
	driving_surfaces.append({"rect":Rect2(-6,266,16,2),"kind":"gravel"})
	driving_surfaces.append({"rect":PUMP_STATION_SITE,"kind":"concrete"})
	var lamp := OmniLight3D.new()
	lamp.name = "PumpStationFill"
	lamp.position = Vector3(-11,y+2.75,268)
	lamp.light_color = Color("#d4c6a9")
	lamp.light_energy = 0.20
	lamp.omni_range = 6.0
	lamp.shadow_enabled = false
	add_child(lamp)

func pump_depth_at(point: Vector3) -> float:
	return maxf(0.0,PUMP_WATER_LEVEL-point.y) if PUMP_FLOODED_BAY.has_point(Vector2(point.x,point.z)) else 0.0

func can_read_pump_receiver(point: Vector3,on_foot: bool) -> bool:
	return on_foot and PUMP_STATION_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-PUMP_STATION_LEVEL)<0.6 and point.distance_to(PUMP_RECEIVER)<1.9

func read_pump_receiver(point: Vector3,on_foot: bool) -> bool:
	if not can_read_pump_receiver(point,on_foot):
		return false
	pump_station_seen = true
	pump_receiver_found = true
	pump_receiver_remaining = 12.0
	return true

func _build_quarry_tunnel() -> void:
	# Open physical descent, with a matching terrain lip at z=294.
	var top := QUARRY_TUNNEL_ENTRY_LEVEL
	var low := QUARRY_TUNNEL_FLOOR_LEVEL
	quarry_tunnel_ramp = _cellar_surface("QuarryAccessRamp",Vector3(44,top,294),Vector3(54,top,294),Vector3(44,low,304),Vector3(54,low,304))
	quarry_tunnel_floor = _cellar_surface("LowerQuarryFloor",Vector3(44,low,304),Vector3(54,low,304),Vector3(44,low,314),Vector3(54,low,314))
	# Concrete retaining walls, continuous at the covered passage.
	_box(Vector3(44.15,0.0,304),Vector3(0.30,4.0,20),"#676d70",true)
	# East wall split around the new four-meter mine gallery opening.
	_box(Vector3(53.85,0.0,301),Vector3(0.30,4.0,14),"#676d70",true)
	_box(Vector3(53.85,0.0,313),Vector3(0.30,4.0,2),"#676d70",true)
	_box(Vector3(53.85,0.88,310),Vector3(0.30,0.24,4),"#676d70",true)
	_box(Vector3(49,-0.5,313.85),Vector3(10,3.0,0.30),"#454b4d",true)
	_box(Vector3(49,0.87,309),Vector3(10,0.26,10),"#77766d",true)
	# Vehicle-only perimeter prevents cars from entering the ramp and trench.
	for entry in [[Vector3(49,1.50,294),Vector3(10,1,0.15)],[Vector3(44,1.50,304),Vector3(0.15,1,20)],[Vector3(54,1.50,304),Vector3(0.15,1,20)],[Vector3(49,1.50,314),Vector3(10,1,0.15)]]:
		var barrier := StaticBody3D.new()
		barrier.collision_layer = 8
		barrier.position = entry[0]
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = entry[1]
		collider.shape = shape
		barrier.add_child(collider)
		add_child(barrier)
	# Two clear signposts and an approach track, with no barrier across the
	# walking route. The lower chamber is empty apart from old utility props.
	for x in [45.0,53.0]:
		_box(Vector3(x,top+0.65,292.5),Vector3(0.14,1.3,0.14),"#676d70")
	_box(Vector3(49,top+2.42,293.92),Vector3(7.5,0.48,0.15),"#454b4d")
	_sign_text("LOWER ACCESS 04",Vector3(49,top+2.42,293.82),PI,0.007)
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(18,54,2):
		var a := Vector3(x,quarry_height(x,290)+0.04,290)
		var b := Vector3(x+2,quarry_height(x+2,290)+0.04,290)
		var c := Vector3(x,quarry_height(x,292)+0.04,292)
		var d := Vector3(x+2,quarry_height(x+2,292)+0.04,292)
		for vertex in [a,b,c,b,d,c]:
			path.add_vertex(vertex)
	for x in range(46,52,2):
		var a := Vector3(x,quarry_height(x,292)+0.04,292)
		var b := Vector3(x+2,quarry_height(x+2,292)+0.04,292)
		var c := Vector3(x,top+0.04,294)
		var d := Vector3(x+2,top+0.04,294)
		for vertex in [a,b,c,b,d,c]:
			path.add_vertex(vertex)
	path.generate_normals()
	var track := MeshInstance3D.new()
	track.name = "LowerAccessTrack"
	track.mesh = path.commit()
	add_child(track)
	driving_surfaces.append({"rect":Rect2(18,290,36,2),"kind":"gravel"})
	driving_surfaces.append({"rect":Rect2(46,292,6,2),"kind":"gravel"})
	# Old electrical conduits and support frames, mounted beside the passage.
	for z in [305.0,309.0,312.0]:
		for x in [44.48,53.52]:
			if x>50.0 and z>=309.0:
				continue
			_box(Vector3(x,low+1.30,z),Vector3(0.25,2.60,0.25),"#655645",true)
		_box(Vector3(49,0.52,z),Vector3(9.2,0.16,0.23),"#655645")
	for x in [44.8,53.2]:
		_yard_bar(Vector3(x,0.28,304.5),Vector3(x,0.28,313.5),0.065,"#292e31")
	_box(Vector3(45.1,low+0.65,311.8),Vector3(0.9,1.3,0.65),"#454b4d",true)
	_box(Vector3(45.1,low+0.9,311.45),Vector3(0.50,0.18,0.05),"#875c45")
	# Low-cost amber safety fixtures, with a dark central section.
	for z in [305.3,312.3]:
		_box(Vector3(49,0.51,z),Vector3(0.45,0.13,0.25),"#676d70")
		var lamp := OmniLight3D.new()
		lamp.name = "LowerAccessEmergencyLight"
		lamp.position = Vector3(49,0.32,z)
		lamp.light_color = Color("#ffab72")
		lamp.light_energy = 0.20
		lamp.omni_range = 4.0
		lamp.shadow_enabled = false
		add_child(lamp)
		quarry_tunnel_lights.append(lamp)

func _build_mine_gallery() -> void:
	var low := QUARRY_TUNNEL_FLOOR_LEVEL
	# Both annexes have the same continuous walkable floor as the access room.
	_cellar_surface("MineGalleryFloor",Vector3(54,low,304),Vector3(70,low,304),Vector3(54,low,314),Vector3(70,low,314),"#655645")
	_cellar_surface("MineTechnicalFloor",Vector3(62,low,294),Vector3(70,low,294),Vector3(62,low,304),Vector3(70,low,304),"#77766d")
	# Shared north boundary has an open four-meter passage x=64..68.
	for spec in [[Vector3(62,-0.5,313.85),Vector3(16,3,0.30)],[Vector3(69.85,-0.5,309),Vector3(0.30,3,10)],[Vector3(54.15,-0.5,306),Vector3(0.30,3,4)],[Vector3(54.15,-0.5,313),Vector3(0.30,3,2)],[Vector3(59,-0.5,304.15),Vector3(10,3,0.30)],[Vector3(69,-0.5,304.15),Vector3(2,3,0.30)],[Vector3(62.15,-0.5,299),Vector3(0.30,3,10)],[Vector3(69.85,-0.5,299),Vector3(0.30,3,10)],[Vector3(63.4,-0.5,294.15),Vector3(2.8,3,0.30)],[Vector3(68.6,-0.5,294.15),Vector3(2.8,3,0.30)],[Vector3(66,0.65,294.15),Vector3(2.4,0.70,0.30)]]:
		_box(spec[0],spec[1],"#615e56",true)
	_box(Vector3(62,0.87,309),Vector3(16,0.26,10),"#77766d",true)
	_box(Vector3(66,0.87,299),Vector3(8,0.26,10),"#77766d",true)
	# Decorative angular rock faces and timber supports stay outside the aisle.
	for x in [56.0,60.0,64.0,68.0]:
		_box(Vector3(x,low+1.30,313.50),Vector3(0.23,2.60,0.28),"#655645",true)
		if x!=64.0 and x!=68.0:
			_box(Vector3(x,low+1.30,304.50),Vector3(0.23,2.60,0.28),"#655645",true)
		_box(Vector3(x,0.54,309),Vector3(0.26,0.18,8.9),"#655645")
		mine_support_count += 1
	var random := RandomNumberGenerator.new()
	random.seed = 65065
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 6
	rock.rings = 3
	rock.material = world._material(Color("#514d46"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 32
	for i in range(32):
		var x := 55.0+float(i%16)*0.90
		var z := 313.3 if i<16 else 304.7
		if i>=16 and x>63.5:
			x = 56.0+random.randf_range(0.0,5.5)
		var size := Vector3(random.randf_range(0.6,1.3),random.randf_range(1.0,2.0),random.randf_range(0.45,0.75))
		var at := Vector3(x,low+size.y*0.50,z)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "MineWallRockDetails"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	# Low rails and sleepers are visual only; no trip or rigid-body simulation.
	for z in [309.45,310.55]:
		_box(Vector3(62,low+0.07,z),Vector3(15.6,0.12,0.08),"#676d70")
	for i in range(26):
		_box(Vector3(54.5+float(i)*0.60,low+0.025,310),Vector3(0.19,0.05,1.75),"#655645")
		mine_rail_tie_count += 1
	# Parked ore cart off the center track, with solid chassis and sides.
	var cart := Vector3(59.5,low,306.2)
	_box(cart+Vector3(0,0.35,0),Vector3(1.9,0.20,1.10),"#454b4d",true)
	_box(cart+Vector3(0,0.61,0),Vector3(1.8,0.32,1.05),"#875c45",true)
	for z in [-0.56,0.56]:
		_box(cart+Vector3(0,0.91,z),Vector3(1.8,0.40,0.10),"#875c45",true)
	for x in [-0.85,0.85]:
		_box(cart+Vector3(x,0.91,0),Vector3(0.10,0.40,1.10),"#875c45",true)
	for x in [-0.60,0.60]:
		for z in [-0.50,0.50]:
			var wheel := CylinderMesh.new()
			wheel.top_radius = 0.22
			wheel.bottom_radius = 0.22
			wheel.height = 0.11
			wheel.radial_segments = 10
			wheel.material = world._material(Color("#292e31"))
			var node := MeshInstance3D.new()
			node.mesh = wheel
			node.position = cart+Vector3(x,0.22,z)
			node.rotation.x = PI*0.5
			add_child(node)
	mine_cart_count = 1
	# The technical room holds a passive inspection console and paper record.
	_box(Vector3(68,low+0.42,296.5),Vector3(1.5,0.84,1.1),"#454b4d",true)
	_box(MINE_REPORT,Vector3(0.34,0.025,0.46),"#e0d6b7")
	_box(Vector3(68.45,low+1.10,296.65),Vector3(0.38,0.42,0.62),"#676d70")
	_box(Vector3(68.22,low+1.15,296.65),Vector3(0.04,0.15,0.34),"#43555f")
	_box(Vector3(63.0,low+0.95,296.0),Vector3(1.1,1.9,1.0),"#676d70",true)
	_sign_text("INSPECTION 05",Vector3(66,0.53,304.02),0.0,0.006)
	# Shadow-free fixtures, main route remains dim.
	for at in [Vector3(57,0.40,310),Vector3(66,0.40,305),Vector3(66,0.40,297)]:
		var lamp := OmniLight3D.new()
		lamp.name = "MineEmergencyLight"
		lamp.position = at
		lamp.light_color = Color("#ffab72")
		lamp.light_energy = 0.19
		lamp.omni_range = 4.0
		lamp.shadow_enabled = false
		add_child(lamp)

func can_read_mine_report(point: Vector3,on_foot: bool) -> bool:
	return on_foot and point.y< -1.5 and MINE_TECH_CUTOUT.has_point(Vector2(point.x,point.z)) and point.distance_to(MINE_REPORT)<1.9

func read_mine_report(point: Vector3,on_foot: bool) -> bool:
	if not can_read_mine_report(point,on_foot):
		return false
	mine_report_found = true
	mine_report_remaining = 12.0
	return true

func _build_signal_chamber() -> void:
	var low := QUARRY_TUNNEL_FLOOR_LEVEL
	_cellar_surface("SignalChamberFloor",Vector3(60,low,282),Vector3(70,low,282),Vector3(60,low,294),Vector3(70,low,294),"#77766d")
	for spec in [[Vector3(65,-0.5,282.15),Vector3(10,3,0.30)],[Vector3(60.15,-0.5,288),Vector3(0.30,3,12)],[Vector3(69.85,-0.5,288),Vector3(0.30,3,12)],[Vector3(61,-0.5,293.85),Vector3(2,3,0.30)]]:
		_box(spec[0],spec[1],"#454b4d",true)
	_box(Vector3(65,0.87,288),Vector3(10,0.26,12),"#77766d",true)
	var leaf := _box(SIGNAL_DOOR_CENTER,Vector3(2.38,2.30,0.20),"#676d70",true)
	signal_door = leaf.get_parent() as Node3D
	signal_door.name = "SignalSecurityDoor"
	signal_door_body = signal_door.get_child(1) as StaticBody3D
	for side in [-1.0,1.0]:
		var handle := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.24,0.08,0.10)
		mesh.material = world._material(Color("#292e31"))
		handle.mesh = mesh
		handle.position = Vector3(-0.75,0,side*0.14)
		signal_door.add_child(handle)
	signal_door_audio = AudioStreamPlayer3D.new()
	signal_door_audio.position = SIGNAL_DOOR_CENTER
	signal_door_audio.stream = _make_cellar_door_sound()
	signal_door_audio.unit_size = 2.0
	signal_door_audio.max_distance = 13.0
	signal_door_audio.volume_db = -14.0
	add_child(signal_door_audio)
	_sign_text("SIGNAL CHAMBER 06",Vector3(66,0.54,294.32),0.0,0.005)
	# Original installation: static cylindrical core, four steel uprights and
	# cool emissive rings. Centered away from doorway and record desk.
	_box(Vector3(65,low+0.18,288),Vector3(2.5,0.36,2.5),"#454b4d",true)
	_yard_cylinder(Vector3(65,low+1.30,288),0.68,1.84,"#676d70")
	_box(Vector3(65,low+1.30,288),Vector3(1.20,1.85,1.20),"#454b4d",true)
	for x in [64.0,66.0]:
		for z in [287.0,289.0]:
			_box(Vector3(x,low+1.28,z),Vector3(0.16,2.56,0.16),"#676d70",true)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#659eae")
	glow.emission_enabled = true
	glow.emission = Color("#77cde4")
	glow.emission_energy_multiplier = 0.8
	signal_glow = glow
	for h in [0.65,1.10,1.55,2.0]:
		var ring := CylinderMesh.new()
		ring.top_radius = 0.76
		ring.bottom_radius = 0.76
		ring.height = 0.085
		ring.radial_segments = 24
		ring.material = glow
		var node := MeshInstance3D.new()
		node.mesh = ring
		node.position = Vector3(65,low+h,288)
		add_child(node)
	_box(Vector3(62,low+0.45,285),Vector3(1.5,0.90,1.1),"#454b4d",true)
	_box(SIGNAL_RECORD,Vector3(0.36,0.025,0.48),"#e0d6b7")
	_box(Vector3(62.55,low+1.10,285),Vector3(0.45,0.4,0.55),"#676d70")
	_box(Vector3(62.55,low+1.15,285.29),Vector3(0.35,0.15,0.04),"#43555f")
	for z in [283.5,292.5]:
		_yard_bar(Vector3(60.55,0.27,z),Vector3(69.45,0.27,z),0.07,"#292e31")
	signal_light = OmniLight3D.new()
	signal_light.name = "SignalCorePulse"
	signal_light.position = Vector3(65,0.30,288)
	signal_light.light_color = Color("#77cde4")
	signal_light.light_energy = 0.35
	signal_light.omni_range = 5.0
	signal_light.shadow_enabled = false
	add_child(signal_light)
	signal_audio = AudioStreamPlayer3D.new()
	signal_audio.name = "SignalCoreHum"
	signal_audio.position = Vector3(65,-0.7,288)
	signal_audio.stream = _make_signal_hum()
	signal_audio.unit_size = 2.0
	signal_audio.max_distance = 15.0
	signal_audio.volume_db = -25.0
	add_child(signal_audio)
	# Accessible console to the east of the core, outside the walking route.
	_box(Vector3(67.2,low+0.46,289),Vector3(0.65,0.92,0.8),"#454b4d",true)
	_box(SIGNAL_ACTIVATOR,Vector3(0.18,0.12,0.38),"#676d70")
	_box(SIGNAL_ACTIVATOR+Vector3(-0.10,0.02,0),Vector3(0.035,0.08,0.24),"#659eae")
	signal_event_audio = AudioStreamPlayer3D.new()
	signal_event_audio.name = "SignalDecodedTone"
	signal_event_audio.position = Vector3(65,-0.6,288)
	signal_event_audio.stream = _make_signal_event_sound()
	signal_event_audio.unit_size = 2.0
	signal_event_audio.max_distance = 16.0
	signal_event_audio.volume_db = -19.0
	add_child(signal_event_audio)

func _make_signal_event_sound() -> AudioStreamWAV:
	# Original six-second rising tones, softly faded at both ends.
	var count := roundi(22050.0*SIGNAL_EVENT_DURATION)
	var samples := PackedByteArray()
	samples.resize(count*2)
	for i in range(count):
		var t := float(i)/22050.0
		var u := t/SIGNAL_EVENT_DURATION
		var fade := sin(PI*u)
		var sweep := TAU*(110.0*t+8.0*t*t)
		var value := fade*(0.46*sin(sweep)+0.20*sin(sweep*1.5)+0.12*sin(TAU*55.0*t))
		samples.encode_s16(i*2,roundi(value*10000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = samples
	return stream

func _make_signal_hum() -> AudioStreamWAV:
	# Two-second periodic waveform; integer frequencies preserve loop seam.
	var count := 44100
	var samples := PackedByteArray()
	samples.resize(count*2)
	for i in range(count):
		var t := float(i)/22050.0
		var envelope := 0.70+0.30*cos(TAU*0.5*t)
		var value := envelope*(0.62*sin(TAU*55.0*t)+0.23*sin(TAU*110.0*t)+0.10*sin(TAU*165.0*t))
		samples.encode_s16(i*2,roundi(value*10000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	stream.data = samples
	return stream

func _update_signal_chamber(delta: float,point: Vector3,on_foot: bool) -> void:
	if not is_instance_valid(signal_audio) or not is_instance_valid(signal_light):
		return
	var near := on_foot and point.y< -1.0 and point.distance_to(signal_audio.position)<15.0
	if not near:
		if signal_audio.playing:
			signal_audio.stop()
		return
	if not signal_audio.playing:
		signal_audio.play()
	signal_phase = fposmod(signal_phase+maxf(delta,0.0),2.0)
	if not signal_event_running:
		signal_light.light_energy = 0.30+0.15*(0.5+0.5*cos(PI*signal_phase))

func set_signal_door_open(open: bool) -> void:
	signal_door_open = open
	signal_door_progress = 1.0 if open else 0.0
	if is_instance_valid(signal_door_audio):
		signal_door_audio.stop()
	_apply_signal_door_pose()

func _apply_signal_door_pose() -> void:
	if is_instance_valid(signal_door):
		signal_door.position = SIGNAL_DOOR_CENTER+Vector3(2.6*smoothstep(0.0,1.0,signal_door_progress),0,0)

func advance_signal_door(delta: float) -> void:
	if signal_door_open and signal_door_progress<1.0:
		signal_door_progress = minf(1.0,signal_door_progress+maxf(delta,0.0)/SIGNAL_DOOR_DURATION)
		_apply_signal_door_pose()

func can_open_signal_door(point: Vector3,on_foot: bool) -> bool:
	return on_foot and mine_report_found and not signal_door_open and point.y< -1.5 and absf(point.x-66.0)<1.6 and absf(point.z-294.15)<1.7

func open_signal_door(point: Vector3,on_foot: bool) -> bool:
	if not can_open_signal_door(point,on_foot):
		return false
	signal_door_open = true
	if is_instance_valid(signal_door_audio):
		signal_door_audio.play()
	return true

func can_read_signal_record(point: Vector3,on_foot: bool) -> bool:
	return on_foot and signal_door_progress>=1.0 and point.y< -1.5 and SIGNAL_CHAMBER_CUTOUT.has_point(Vector2(point.x,point.z)) and point.distance_to(SIGNAL_RECORD)<1.9

func read_signal_record(point: Vector3,on_foot: bool) -> bool:
	if not can_read_signal_record(point,on_foot):
		return false
	signal_record_found = true
	signal_record_remaining = 12.0
	return true

func can_activate_signal(point: Vector3,on_foot: bool) -> bool:
	return on_foot and signal_door_progress>=1.0 and signal_record_found and not signal_event_done and not signal_event_running and point.y< -1.5 and SIGNAL_CHAMBER_CUTOUT.has_point(Vector2(point.x,point.z)) and point.distance_to(SIGNAL_ACTIVATOR)<1.9

func activate_signal(point: Vector3,on_foot: bool) -> bool:
	if not can_activate_signal(point,on_foot):
		return false
	signal_event_elapsed = 0.0
	signal_event_running = true
	if is_instance_valid(signal_event_audio):
		signal_event_audio.play()
	return true

func advance_signal_event(delta: float) -> void:
	signal_event_remaining = maxf(0.0,signal_event_remaining-maxf(delta,0.0))
	if not signal_event_running:
		return
	signal_event_elapsed = minf(SIGNAL_EVENT_DURATION,signal_event_elapsed+maxf(delta,0.0))
	var progress := signal_event_elapsed/SIGNAL_EVENT_DURATION
	var envelope := sin(PI*progress)
	if is_instance_valid(signal_light):
		signal_light.light_energy = 0.35+0.70*envelope
	if is_instance_valid(signal_glow):
		signal_glow.emission_energy_multiplier = 0.8+1.6*envelope
	if progress>=1.0:
		signal_event_running = false
		signal_event_done = true
		signal_event_remaining = 15.0
		if is_instance_valid(signal_glow):
			signal_glow.emission_energy_multiplier = 0.8

func _restore_signal_event(done: bool) -> void:
	signal_event_done = done
	signal_event_elapsed = 0.0
	signal_event_running = false
	signal_event_remaining = 0.0
	if is_instance_valid(signal_event_audio):
		signal_event_audio.stop()
	if is_instance_valid(signal_light):
		signal_light.light_energy = 0.35
	if is_instance_valid(signal_glow):
		signal_glow.emission_energy_multiplier = 0.8

func highland_road_x(z: float) -> float:
	return 14.0+14.0*sin((z-HIGHLAND_START)*0.085)

func highland_height(x: float,z: float) -> float:
	# Sinuous graded road through rocky hills. Blend exactly to quarry edge.
	var rise := 0.20+8.20*smoothstep(320.0,388.0,z)
	var offset := absf(x-highland_road_x(z))
	var relief := (2.5+3.0*(0.5+0.5*sin(x*0.095+z*0.064))+1.9*cos(x*0.07-z*0.11))*smoothstep(5.0,24.0,offset)
	var base := rise+relief
	var platform_distance := Vector2(maxf(absf(x-28.0)-8.0,0.0),maxf(absf(z-389.0)-7.0,0.0)).length()
	base = lerpf(OBSERVATORY_LEVEL,base,smoothstep(0.0,8.0,platform_distance))
	var parking_distance := Vector2(maxf(absf(x-15.0)-5.0,0.0),maxf(absf(z-380.0)-4.0,0.0)).length()
	base = lerpf(OBSERVATORY_LEVEL,base,smoothstep(0.0,7.0,parking_distance))
	var dish_distance := Vector2(maxf(absf(x-44.0)-6.0,0.0),maxf(absf(z-376.0)-6.0,0.0)).length()
	base = lerpf(OBSERVATORY_LEVEL,base,smoothstep(0.0,6.0,dish_distance))
	var terrace_distance := Vector2(maxf(absf(x-39.0)-5.0,0.0),maxf(absf(z-390.0)-4.0,0.0)).length()
	base = lerpf(OBSERVATORY_LEVEL,base,smoothstep(0.0,5.0,terrace_distance))
	if x<=highland_road_x(360.0)+2.0:
		var trail_grade := lerpf(rise,7.5,smoothstep(0.0,80.0,-x))
		base = lerpf(trail_grade,base,smoothstep(3.0,12.0,absf(z-360.0)))
	return lerpf(quarry_height(x,320.0),base,smoothstep(320.0,334.0,z))

func _build_highlands() -> void:
	# Shared terrain triangles provide seamless, non-floating gravel road color.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-80,80,2):
		for z in range(320,400,2):
			var a := Vector3(x,highland_height(x,z),z)
			var b := Vector3(x+2,highland_height(x+2,z),z)
			var c := Vector3(x,highland_height(x,z+2),z+2)
			var d := Vector3(x+2,highland_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var road_distance := absf(vertex.x-highland_road_x(vertex.z))
				var mottled := 0.5+0.5*sin(vertex.x*0.22+vertex.z*0.17)
				var ground := Color("#65705b").lerp(Color("#89847a"),mottled)
				var tint := Color("#9b907d").lerp(ground,smoothstep(3.0,5.5,road_distance))
				if vertex.x<=highland_road_x(360.0)+2.0 and absf(vertex.z-360.0)<=3.0:
					tint = Color("#9b907d")
				if OBSERVATORY_ACCESS.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#9b907d")
				if OBSERVATORY_SITE.has_point(Vector2(vertex.x,vertex.z)) or DISH_SITE.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#89867d")
				if OBSERVATORY_PARKING.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#626360")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	highland_terrain = MeshInstance3D.new()
	highland_terrain.name = "NorthstarHighlandTerrain"
	highland_terrain.mesh = terrain
	add_child(highland_terrain)
	var body := StaticBody3D.new()
	body.name = "NorthstarTerrainCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	# Follow the elevated perimeter rather than leaving the former quarry wall.
	for x in [79.5]:
		for z in range(324,400,8):
			var y := highland_height(x,z)
			_box(Vector3(x,y+0.2,z),Vector3(0.25,8.0,8.0),"#70746a",true)
	for x in range(-76,80,8):
		var y := highland_height(x,399.5)
		_box(Vector3(x,y+0.2,399.5),Vector3(8.0,8.0,0.25),"#70746a",true)
	# Batched angular rock formations, avoiding road and future building pad.
	var random := RandomNumberGenerator.new()
	random.seed = 68068
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 96
	for i in range(96):
		var z := random.randf_range(334.0,395.0)
		var x := highland_road_x(z)+(-1.0 if i%2==0 else 1.0)*random.randf_range(13.0,38.0)
		if OBSERVATORY_SITE.grow(5.0).has_point(Vector2(x,z)) or OBSERVATORY_ACCESS.grow(4.0).has_point(Vector2(x,z)) or OBSERVATORY_PARKING.grow(4.0).has_point(Vector2(x,z)) or DISH_SITE.grow(4.0).has_point(Vector2(x,z)) or OBSERVATORY_TERRACE.grow(4.0).has_point(Vector2(x,z)):
			x = -45.0-random.randf_range(0.0,12.0)
		if x<highland_road_x(360.0)+2.0 and absf(z-360.0)<8.0:
			z = 369.0
		var size := Vector3(random.randf_range(1.0,4.8),random.randf_range(0.8,3.0),random.randf_range(1.0,3.8))
		var at := Vector3(x,highland_height(x,z)+size.y*0.22,z)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "NorthstarRockFormations"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	highland_rock_count = group.instance_count
	# Landmark sign and a level survey foundation for the future observatory.
	var sx := highland_road_x(330.0)+6.0
	var sy := highland_height(sx,330.0)
	_box(Vector3(sx,sy+1.15,330),Vector3(0.12,2.3,0.12),"#676d70")
	_box(Vector3(sx,sy+2.10,330),Vector3(4.0,0.76,0.12),"#36594e")
	_sign_text("NORTHSTAR  ↑",Vector3(sx,sy+2.10,329.92),PI,0.008)
	_box(Vector3(28,OBSERVATORY_LEVEL+0.025,389),Vector3(12,0.05,10),"#a5a29a")
	driving_surfaces.append({"rect":Rect2(22,384,12,10),"kind":"concrete"})
	# The access spur and parking surface are now integrated into terrain colors.

func _observatory_shell_point(radius: float,theta: float,phi: float) -> Vector3:
	return Vector3(radius*sin(phi)*cos(theta),radius*cos(phi),radius*sin(phi)*sin(theta))

func _build_observatory() -> void:
	var y := OBSERVATORY_LEVEL
	# Walkable main building; wide north entry and glazed-looking panels.
	for spec in [[Vector3(22,y+1.6,389),Vector3(0.24,3.2,10)],[Vector3(34,y+1.6,386.25),Vector3(0.24,3.2,4.5)],[Vector3(34,y+1.6,392.75),Vector3(0.24,3.2,2.5)],[Vector3(34,y+2.85,390),Vector3(0.24,0.7,3)],[Vector3(28,y+1.6,394),Vector3(12,3.2,0.24)],[Vector3(24.4,y+1.6,384),Vector3(4.8,3.2,0.24)],[Vector3(31.6,y+1.6,384),Vector3(4.8,3.2,0.24)],[Vector3(28,y+2.85,384),Vector3(2.4,0.70,0.24)]]:
		_box(spec[0],spec[1],"#d0cdc1",true)
		observatory_wall_count += 1
	_box(Vector3(28,y+3.34,389),Vector3(12.5,0.28,10.5),"#454b4d",true)
	_box(Vector3(28,y+0.12,394.14),Vector3(12,0.24,0.08),"#676d70")
	for x in [24.5,31.5]:
		_box(Vector3(x,y+1.7,383.86),Vector3(2.2,1.35,0.06),"#43555f")
		_box(Vector3(x,y+1.7,383.80),Vector3(0.08,1.35,0.04),"#b0a99a")
	for z in [386.5,391.5]:
		_box(Vector3(21.86,y+1.7,z),Vector3(0.06,1.35,2.1),"#43555f")
	_sign_text("NORTHSTAR OBSERVATORY",Vector3(28,y+2.84,383.85),PI,0.006)
	# Astronomical dome: an actual hemisphere, above the main roof.
	_yard_cylinder(Vector3(28,y+3.66,389),3.7,0.36,"#676d70")
	var dome := SurfaceTool.new()
	dome.begin(Mesh.PRIMITIVE_TRIANGLES)
	dome.set_material(world._material(Color("#e0ded1")))
	for row in range(10):
		var p0 := float(row)*PI*0.5/10.0
		var p1 := float(row+1)*PI*0.5/10.0
		for col in range(32):
			var t0 := float(col)*TAU/32.0
			var t1 := float(col+1)*TAU/32.0
			var a := _observatory_shell_point(3.6,t0,p0)
			var b := _observatory_shell_point(3.6,t1,p0)
			var c := _observatory_shell_point(3.6,t0,p1)
			var d := _observatory_shell_point(3.6,t1,p1)
			if row>0:
				for vertex in [a,c,b]:
					dome.add_vertex(vertex)
			for vertex in [b,c,d]:
				dome.add_vertex(vertex)
	dome.generate_normals()
	observatory_dome = MeshInstance3D.new()
	observatory_dome.name = "NorthstarAstronomyDome"
	observatory_dome.position = Vector3(28,y+3.84,389)
	observatory_dome.mesh = dome.commit()
	add_child(observatory_dome)
	# A dark curved shutter seam following the dome surface.
	for i in range(10):
		var a := _observatory_shell_point(3.63,-PI*0.5,float(i)*PI*0.5/10.0)+observatory_dome.position
		var b := _observatory_shell_point(3.63,-PI*0.5,float(i+1)*PI*0.5/10.0)+observatory_dome.position
		_yard_bar(a,b,0.32,"#454b4d")
	# Separate radio dish, original concave geometry on a stationary pedestal.
	_box(Vector3(44,y+0.12,376),Vector3(4.5,0.24,4.5),"#a5a29a")
	_box(Vector3(44,y+1.0,376),Vector3(1.35,2.0,1.35),"#676d70",true)
	_yard_cylinder(Vector3(44,y+2.05,376),0.92,0.38,"#454b4d")
	var dish_mat := StandardMaterial3D.new()
	dish_mat.albedo_color = Color("#c4c6c1")
	dish_mat.roughness = 0.65
	dish_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var dish := SurfaceTool.new()
	dish.begin(Mesh.PRIMITIVE_TRIANGLES)
	dish.set_material(dish_mat)
	for row in range(6):
		var r0 := 4.0*float(row)/6.0
		var r1 := 4.0*float(row+1)/6.0
		for col in range(40):
			var t0 := TAU*float(col)/40.0
			var t1 := TAU*float(col+1)/40.0
			var a := Vector3(r0*cos(t0),r0*r0*0.085,r0*sin(t0))
			var b := Vector3(r1*cos(t0),r1*r1*0.085,r1*sin(t0))
			var c := Vector3(r0*cos(t1),r0*r0*0.085,r0*sin(t1))
			var d := Vector3(r1*cos(t1),r1*r1*0.085,r1*sin(t1))
			for vertex in ([a,b,d] if row==0 else [a,b,c,b,d,c]):
				dish.add_vertex(vertex)
	dish.generate_normals()
	observatory_dish = MeshInstance3D.new()
	observatory_dish.name = "NorthstarRadioDish"
	observatory_dish.mesh = dish.commit()
	observatory_dish.position = Vector3(44,y+2.8,376)
	observatory_dish.rotation.x = deg_to_rad(20.0)
	add_child(observatory_dish)
	var feed := observatory_dish.position+observatory_dish.basis*Vector3(0,2.4,0)
	_yard_cylinder(feed,0.14,0.50,"#454b4d")
	for angle in [0.0,TAU/3.0,TAU*2.0/3.0]:
		var edge := observatory_dish.position+observatory_dish.basis*Vector3(3.7*cos(angle),1.16,3.7*sin(angle))
		_yard_bar(edge,feed,0.075,"#676d70")
	# Four marked parking places on the graded apron. Unobstructed access.
	for x in [11.0,13.4,15.8,18.2]:
		_box(Vector3(x,y+0.045,376.9),Vector3(0.07,0.02,1.6),"#e0ded1")
	_box(Vector3(15,y+0.045,376.25),Vector3(8.0,0.02,0.07),"#e0ded1")
	_box(Vector3(28,y+0.035,383),Vector3(2.4,0.025,2.0),"#a5a29a")
	# Simple empty reception area for future story content.
	_box(Vector3(31.8,y+0.55,391.7),Vector3(2.4,1.1,0.8),"#655645",true)
	var lamp := OmniLight3D.new()
	lamp.name = "ObservatoryReceptionFill"
	lamp.position = Vector3(28,y+2.8,389)
	lamp.light_color = Color("#d4e0e5")
	lamp.light_energy = 0.18
	lamp.omni_range = 6.0
	lamp.shadow_enabled = false
	add_child(lamp)

func _build_observatory_interior() -> void:
	var y := OBSERVATORY_LEVEL
	# Split reception/control room from rear laboratory, with a central aisle.
	for spec in [[Vector3(24.4,y+1.6,389),Vector3(4.8,3.2,0.18)],[Vector3(31.6,y+1.6,389),Vector3(4.8,3.2,0.18)],[Vector3(28,y+2.85,389),Vector3(2.4,0.70,0.18)]]:
		_box(spec[0],spec[1],"#b0a99a",true)
		observatory_partition_count += 1
	_sign_text("RESEARCH LAB",Vector3(28,y+2.82,388.88),PI,0.005)
	# Consoles with fixed original graphical displays; no simulated operating system.
	observatory_screen_material = StandardMaterial3D.new()
	observatory_screen_material.albedo_color = Color("#264450")
	observatory_screen_material.emission_enabled = true
	observatory_screen_material.emission = Color("#5b9eb6")
	observatory_screen_material.emission_energy_multiplier = 0.35
	for z in [385.8,387.2,388.3]:
		_box(Vector3(33.05,y+0.52,z),Vector3(1.35,1.04,0.95),"#676d70",true)
		_box(Vector3(33.0,y+1.12,z),Vector3(0.22,0.58,0.80),"#292e31")
		var screen := MeshInstance3D.new()
		var panel := BoxMesh.new()
		panel.size = Vector3(0.035,0.43,0.66)
		panel.material = observatory_screen_material if z==387.2 else world._material(Color("#43555f"))
		screen.mesh = panel
		screen.position = Vector3(32.87,y+1.12,z)
		add_child(screen)
		for j in range(3):
			_box(Vector3(32.52,y+1.055,z-0.22+float(j)*0.22),Vector3(0.12,0.04,0.13),"#b0a99a")
		observatory_monitor_count += 1
	# Equipment in rear laboratory; safe clear routes between benches.
	_box(Vector3(23.1,y+0.48,392.2),Vector3(1.3,0.96,2.3),"#676d70",true)
	_box(Vector3(23.1,y+1.02,392.2),Vector3(1.45,0.12,2.4),"#d0cdc1")
	_yard_cylinder(Vector3(23.1,y+1.20,392.2),0.18,0.30,"#454b4d")
	_yard_bar(Vector3(23.1,y+1.35,392.2),Vector3(23.3,y+1.66,392.2),0.11,"#676d70")
	_box(Vector3(23.3,y+1.68,392.2),Vector3(0.35,0.12,0.20),"#292e31")
	_box(Vector3(24.5,y+0.95,393.3),Vector3(1.4,1.9,0.65),"#676d70",true)
	for i in range(4):
		_box(Vector3(24.5,y+0.35+float(i)*0.40,392.95),Vector3(0.42,0.06,0.04),"#292e31")
	# Tabletop optical instrument with tripod, and sample notebooks.
	for at in [Vector3(24.7,y+0.08,386.0),Vector3(23.9,y+0.08,387.5),Vector3(25.5,y+0.08,387.5)]:
		_yard_bar(at,Vector3(24.7,y+1.05,387),0.09,"#676d70")
	_yard_bar(Vector3(24.7,y+1.0,387.2),Vector3(24.7,y+1.65,386.15),0.32,"#454b4d")
	_box(Vector3(24.7,y+0.55,387),Vector3(0.48,1.10,0.48),"#676d70",true)
	_box(Vector3(31.8,y+1.12,391.7),Vector3(0.48,0.035,0.34),"#e0d6b7")
	# One additional bounded lab light, no shadow or power-management cost.
	var lamp := OmniLight3D.new()
	lamp.name = "ObservatoryLabFill"
	lamp.position = Vector3(26,y+2.8,392)
	lamp.light_color = Color("#d4e0e5")
	lamp.light_energy = 0.25
	lamp.omni_range = 5.0
	lamp.shadow_enabled = false
	add_child(lamp)
	# Ground-level terrace, reached through the new east opening.
	_box(Vector3(35,y+0.025,390),Vector3(2,0.05,3),"#a5a29a")
	_box(Vector3(40,y+0.025,390),Vector3(8,0.05,8),"#a5a29a")
	for spec in [[Vector3(40,y+0.55,386.1),Vector3(8,1.1,0.12)],[Vector3(40,y+0.55,393.9),Vector3(8,1.1,0.12)],[Vector3(43.9,y+0.55,390),Vector3(0.12,1.1,8)]]:
		var rail_center: Vector3 = spec[0]
		var rail_size: Vector3 = spec[1]
		var along_x := rail_size.x>rail_size.z
		var length := rail_size.x if along_x else rail_size.z
		for i in range(9):
			var offset := -length*0.5+float(i)*length/8.0
			var shift := Vector3(offset,0,0) if along_x else Vector3(0,0,offset)
			_box(rail_center+shift,Vector3(0.08,1.1,0.08),"#676d70")
		_box(rail_center+Vector3.UP*0.50,Vector3(rail_size.x,0.10,rail_size.z),"#676d70",true)
		var barrier := StaticBody3D.new()
		barrier.position = rail_center
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = rail_size
		collider.shape = shape
		barrier.add_child(collider)
		add_child(barrier)
		observatory_terrace_rail_count += 1
	_box(Vector3(39,y+0.46,393.0),Vector3(2.6,0.16,0.55),"#655645")
	for x in [38.0,40.0]:
		_box(Vector3(x,y+0.20,393),Vector3(0.12,0.40,0.48),"#676d70")
	driving_surfaces.append({"rect":OBSERVATORY_TERRACE,"kind":"concrete"})
	_update_observatory_screen()

func _update_observatory_screen() -> void:
	if is_instance_valid(observatory_screen_material):
		observatory_screen_material.albedo_color = Color("#497f74") if observatory_record_found else Color("#264450")
		observatory_screen_material.emission = Color("#82d3ad") if observatory_record_found else Color("#5b9eb6")

func can_analyze_observatory(point: Vector3,on_foot: bool) -> bool:
	return on_foot and signal_event_done and OBSERVATORY_BUILDING.has_point(Vector2(point.x,point.z)) and absf(point.y-OBSERVATORY_LEVEL)<0.6 and point.distance_to(OBSERVATORY_TERMINAL)<1.9

func analyze_observatory(point: Vector3,on_foot: bool) -> bool:
	if not can_analyze_observatory(point,on_foot):
		return false
	observatory_seen = true
	observatory_record_found = true
	observatory_record_remaining = 15.0
	_update_observatory_screen()
	return true

func _build_highland_trees() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 69069
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = 30
	crowns.instance_count = 30
	for i in range(30):
		var x := -69.0+float(i%5)*8.0+random.randf_range(-1.6,1.6)
		var z := 335.0+float(floori(float(i)/5.0))*10.0+random.randf_range(-1.7,1.7)
		if absf(z-360.0)<7.0:
			z = 369.0+random.randf_range(0.0,2.0)
		var at := Vector3(x,highland_height(x,z),z)
		var h := random.randf_range(5.5,9.0)
		var width := h*0.07
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(h*0.55,h*0.80,h*0.55)),at+Vector3.UP*h*0.64))
		var body := StaticBody3D.new()
		body.position = at+Vector3.UP*h*0.425
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = width*0.5
		shape.height = h*0.85
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
	for spec in [["HighlandTrunks",trunks],["HighlandCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	highland_tree_count = 30

func west_ridge_trail_z(x: float) -> float:
	return 360.0 if x>=-80.0 else 360.0+13.0*smoothstep(0.0,48.0,-80.0-x)+3.0*sin((-80.0-x)*0.11)

func west_ridge_height(x: float,z: float) -> float:
	var distance := -80.0-x
	var grade := lerpf(7.5,WEST_RELAY_LEVEL,smoothstep(0.0,48.0,distance))
	var relief := (2.1+1.6*sin(x*0.14+z*0.09)+0.9*cos(z*0.18))*smoothstep(3.0,18.0,absf(z-west_ridge_trail_z(x)))
	var base := grade+relief
	var pad_distance := Vector2(maxf(absf(x+128.0)-6.0,0.0),maxf(absf(z-376.0)-6.0,0.0)).length()
	base = lerpf(WEST_RELAY_LEVEL,base,smoothstep(0.0,5.0,pad_distance))
	return lerpf(highland_height(-80.0,z),base,smoothstep(0.0,12.0,distance))

func _build_western_ridge() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(320,400,2):
			var a := Vector3(x,west_ridge_height(x,z),z)
			var b := Vector3(x+2,west_ridge_height(x+2,z),z)
			var c := Vector3(x,west_ridge_height(x,z+2),z+2)
			var d := Vector3(x+2,west_ridge_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var ground := Color("#65705b").lerp(Color("#89847a"),0.5+0.5*sin(vertex.x*0.22+vertex.z*0.17))
				var tint := Color("#9b907d").lerp(ground,smoothstep(2.0,4.5,absf(vertex.z-west_ridge_trail_z(vertex.x))))
				if vertex.z<=west_ridge_trail_z(-110.0) and absf(vertex.x-north_valley_road_x(vertex.z))<=3.0:
					tint = Color("#9b907d")
				if WEST_RELAY_SITE.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#89867d")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "WesternRidgeTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for z in range(324,400,8):
		var y := west_ridge_height(-139.5,z)
		_box(Vector3(-139.5,y+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	for z in [399.5]:
		for x in range(-136,-80,8):
			var y := west_ridge_height(x,z)
			_box(Vector3(x,y+0.2,z),Vector3(8,8,0.25),"#70746a",true)
	# Last four-meter boundary segment closes the rectangular extension.
	for z in [399.5]:
		var y := west_ridge_height(-82,z)
		_box(Vector3(-82,y+0.2,z),Vector3(4,8,0.25),"#70746a",true)
	var random := RandomNumberGenerator.new()
	random.seed = 71071
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 48
	for i in range(48):
		var x := random.randf_range(-136.0,-85.0)
		var z := random.randf_range(326.0,394.0)
		if absf(z-west_ridge_trail_z(x))<8.0 or WEST_RELAY_SITE.grow(4.0).has_point(Vector2(x,z)) or absf(x-north_valley_road_x(z))<6.0:
			z = 339.0+random.randf_range(-5.0,5.0)
			if absf(x-north_valley_road_x(z))<6.0:
				x = -92.0
		var size := Vector3(random.randf_range(1.0,3.8),random.randf_range(0.8,2.6),random.randf_range(1.0,3.5))
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),Vector3(x,west_ridge_height(x,z)+size.y*0.22,z)))
	var batch := MultiMeshInstance3D.new()
	batch.name = "WesternRidgeRocks"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	west_ridge_rock_count = group.instance_count
	var y := WEST_RELAY_LEVEL
	# Open south-facing service cabin and a stationary lattice tower.
	_box(Vector3(-128,y+0.025,372),Vector3(8,0.05,4),"#a5a29a")
	for spec in [[Vector3(-132,y+1.4,372),Vector3(0.20,2.8,4)],[Vector3(-124,y+1.4,372),Vector3(0.20,2.8,4)],[Vector3(-128,y+1.4,370),Vector3(8,2.8,0.20)],[Vector3(-130.5,y+1.4,374),Vector3(3,2.8,0.20)],[Vector3(-125.5,y+1.4,374),Vector3(3,2.8,0.20)],[Vector3(-128,y+2.55,374),Vector3(2,0.5,0.20)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
	_box(Vector3(-128,y+2.95,372),Vector3(8.4,0.30,4.4),"#454b4d",true)
	_sign_text("WESTERN RELAY",Vector3(-128,y+2.52,374.12),0.0,0.006)
	_box(Vector3(-129.4,y+0.48,371.5),Vector3(1.2,0.96,0.8),"#676d70",true)
	_box(WEST_RELAY_CONSOLE,Vector3(0.70,0.25,0.36),"#454b4d")
	west_relay_indicator = StandardMaterial3D.new()
	west_relay_indicator.emission_enabled = true
	var panel := BoxMesh.new()
	panel.size = Vector3(0.45,0.12,0.04)
	panel.material = west_relay_indicator
	var screen := MeshInstance3D.new()
	screen.mesh = panel
	screen.position = WEST_RELAY_CONSOLE+Vector3(0,0.02,0.20)
	add_child(screen)
	_box(Vector3(-128,y+0.15,379),Vector3(4.0,0.30,4.0),"#454b4d",true)
	for x in [-1.4,1.4]:
		for z in [-1.4,1.4]:
			var bottom := Vector3(-128+x,y+0.3,379+z)
			var top := Vector3(-128+x*0.32,y+12.0,379+z*0.32)
			_yard_bar(bottom,top,0.16,"#676d70",true)
			west_tower_support_count += 1
	for level in range(4):
		var h := float(level)*2.8+0.3
		var h2 := h+2.8
		var w := lerpf(1.4,0.45,h/12.0)
		var w2 := lerpf(1.4,0.45,h2/12.0)
		for side in [-1.0,1.0]:
			_yard_bar(Vector3(-128-w,y+h,379+side*w),Vector3(-128+w2,y+h2,379+side*w2),0.08,"#875c45")
			_yard_bar(Vector3(-128+side*w,y+h,379-w),Vector3(-128+side*w2,y+h2,379+w2),0.08,"#875c45")
	_yard_bar(Vector3(-128,y+11.7,379),Vector3(-128,y+14.2,379),0.12,"#676d70")
	for h in [12.4,13.4]:
		_box(Vector3(-128,y+h,379),Vector3(2.4,0.08,0.12),"#676d70")
	_update_west_relay_indicator()


func north_valley_road_x(z: float) -> float:
	return -110.0 if z>=320.0 else -110.0+6.0*sin((320.0-z)*0.065)

func north_valley_height(x: float,z: float) -> float:
	var distance := absf(x-north_valley_road_x(z))
	var floor_height := 2.0+4.0*smoothstep(260.0,320.0,z)
	var relief := (1.4+0.9*sin(x*0.15+z*0.09))*smoothstep(4.0,15.0,distance)
	var base := lerpf(floor_height+relief,west_ridge_height(x,320.0),smoothstep(300.0,320.0,z))
	# Match the exact quarry seam; soften the grade on the new connector.
	if x>=-108.0:
		var road_grade := lerpf(base,quarry_height(-80.0,z),smoothstep(-108.0,-80.0,x))
		base = lerpf(base,road_grade,1.0-smoothstep(3.0,7.0,absf(z-VALLEY_LINK_Z)))
	base = lerpf(base,quarry_height(-80.0,z),smoothstep(-92.0,-80.0,x))
	var pad_distance := Vector2(maxf(absf(x+126.0)-5.0,0.0),maxf(absf(z-286.0)-5.0,0.0)).length()
	base = lerpf(VALLEY_CABIN_LEVEL,base,smoothstep(0.0,4.0,pad_distance))
	var camp_distance := Vector2(maxf(absf(x+94.0)-6.0,0.0),maxf(absf(z-274.0)-6.0,0.0)).length()
	return lerpf(VALLEY_CAMP_LEVEL,base,smoothstep(0.0,3.0,camp_distance))

func _build_northern_valley() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(260,320,2):
			var a := Vector3(x,north_valley_height(x,z),z)
			var b := Vector3(x+2,north_valley_height(x+2,z),z)
			var c := Vector3(x,north_valley_height(x,z+2),z+2)
			var d := Vector3(x+2,north_valley_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#52674b").lerp(Color("#84906a"),0.5+0.5*sin(vertex.x*0.17+vertex.z*0.13))
				surface.set_color(Color("#9b907d").lerp(grass,smoothstep(2.5,5.0,absf(vertex.x-north_valley_road_x(vertex.z)))))
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "NorthernValleyTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.name = "NorthernValleyCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	# Preserve the outside boundary and open the quarry-side connection only.
	for x in [-139.5,-80.5]:
		for z in range(264,320,8):
			if x> -100.0 and z>=312:
				continue
			_box(Vector3(x,north_valley_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
		if x< -100.0:
			_box(Vector3(x,north_valley_height(x,318),318),Vector3(0.25,8,4),"#70746a",true)
	# Former northern edge is now joined to the waterworks district.
	# Two shared batches with physical trunks, away from the maintenance track.
	var random := RandomNumberGenerator.new()
	random.seed = 72072
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = 40
	crowns.instance_count = 40
	for i in range(40):
		var z := 264.0+float(i%10)*5.5+random.randf_range(-1.0,1.0)
		var x := north_valley_road_x(z)+(-1.0 if i<20 else 1.0)*(10.0+float(floori(float(i)/10.0)%2)*7.0)+random.randf_range(-1.2,1.2)
		if x>=-110.0 and z>=307.0:
			z = 304.0
		if VALLEY_CABIN_SITE.grow(3.0).has_point(Vector2(x,z)) or VALLEY_CABIN_PATH.grow(2.0).has_point(Vector2(x,z)):
			x = -135.0+random.randf_range(-1.0,1.0)
			z = 267.0+float(i%10)*3.2
		if VALLEY_CAMP_SITE.grow(2.0).has_point(Vector2(x,z)) or VALLEY_CAMP_PATH.grow(2.0).has_point(Vector2(x,z)):
			x = -86.0
			z = 284.0+float(i%10)*2.1
		var at := Vector3(x,north_valley_height(x,z),z)
		var h := random.randf_range(5.5,8.5)
		var width := h*0.07
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(h*0.55,h*0.80,h*0.55)),at+Vector3.UP*h*0.64))
		var trunk_body := StaticBody3D.new()
		trunk_body.position = at+Vector3.UP*h*0.425
		var trunk_shape := CylinderShape3D.new()
		trunk_shape.radius = width*0.5
		trunk_shape.height = h*0.85
		var trunk_collider := CollisionShape3D.new()
		trunk_collider.shape = trunk_shape
		trunk_body.add_child(trunk_collider)
		add_child(trunk_body)
	for spec in [["NorthernValleyTrunks",trunks],["NorthernValleyCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	north_valley_tree_count = 40
	var sign_x := north_valley_road_x(306.0)+5.0
	var sign_y := north_valley_height(sign_x,306.0)
	_box(Vector3(sign_x,sign_y+1.0,306),Vector3(0.12,2.0,0.12),"#655645",true)
	_box(Vector3(sign_x,sign_y+2.0,306),Vector3(2.8,0.65,0.12),"#36594e")
	_sign_text("NORTHERN VALLEY",Vector3(sign_x,sign_y+2.0,306.08),0.0,0.006)


func valley_link_height(x: float,z: float) -> float:
	return north_valley_height(x,z) if x< -80.0 else quarry_height(x,z)

func _build_valley_link() -> void:
	# Grid-aligned overlay follows the physical ground exactly, no second collider.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#8c8370")))
	for x in range(-110,16,2):
		for z in range(310,318,2):
			var a := Vector3(x,valley_link_height(x,z)+0.04,z)
			var b := Vector3(x+2,valley_link_height(x+2,z)+0.04,z)
			var c := Vector3(x,valley_link_height(x,z+2)+0.04,z+2)
			var d := Vector3(x+2,valley_link_height(x+2,z+2)+0.04,z+2)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var road := MeshInstance3D.new()
	road.name = "ValleyQuarryLink"
	road.mesh = surface.commit()
	add_child(road)
	# Signs sit outside both the road and the former boundary opening.
	for x in [-90.0,-40.0]:
		var y := valley_link_height(x,308.0)
		_box(Vector3(x,y+0.9,308),Vector3(0.12,1.8,0.12),"#676d70",true)
		_box(Vector3(x,y+1.75,308),Vector3(2.8,0.65,0.12),"#36594e")
		_sign_text("QUARRY  →" if x< -80.0 else "VALLEY  ←",Vector3(x,y+1.75,308.08),0.0,0.006)


func _build_valley_cabin() -> void:
	var y := VALLEY_CABIN_LEVEL
	# Timber shelter with open doorway, glazed windows and a shallow pitched roof.
	_box(Vector3(-126,y+0.025,286),Vector3(8,0.05,8),"#a5a29a")
	for spec in [[Vector3(-130,y+1.35,286),Vector3(0.22,2.7,8)],[Vector3(-126,y+1.35,282),Vector3(8,2.7,0.22)],[Vector3(-128.4,y+1.35,290),Vector3(3.2,2.7,0.22)],[Vector3(-123.6,y+1.35,290),Vector3(3.2,2.7,0.22)],[Vector3(-126,y+0.48,290),Vector3(1.6,0.96,0.22)],[Vector3(-126,y+2.42,290),Vector3(1.6,0.56,0.22)],[Vector3(-122,y+1.35,283.4),Vector3(0.22,2.7,2.8)],[Vector3(-122,y+1.35,288.6),Vector3(0.22,2.7,2.8)],[Vector3(-122,y+2.50,286),Vector3(0.22,0.4,2.4)]]:
		_box(spec[0],spec[1],"#655645",true)
		valley_cabin_wall_count += 1
	_box(Vector3(-126,y+1.55,290),Vector3(1.6,1.18,0.08),"#43555f",true)
	_box(Vector3(-126,y+1.55,290.06),Vector3(0.08,1.18,0.08),"#87715a")
	_box(Vector3(-126,y+1.55,290.06),Vector3(1.6,0.08,0.08),"#87715a")
	# Flat structural ceiling keeps collision simple beneath decorative sloped roof.
	_box(Vector3(-126,y+2.83,286),Vector3(8.7,0.26,8.7),"#454b4d",true)
	for side in [-1.0,1.0]:
		var roof := _box(Vector3(-126+side*2.15,y+3.45,286),Vector3(4.5,0.18,8.9),"#454b4d")
		roof.rotation.z = -side*0.23
	_box(Vector3(-126,y+3.98,286),Vector3(0.18,0.16,9.0),"#676d70")
	for z in [282.0,290.0]:
		for i in range(7):
			var x := -129.0+float(i)
			var h := 0.9-absf(x+126.0)*0.20
			_box(Vector3(x,y+2.96+h*0.5,z),Vector3(1.0,h,0.18),"#655645")
	for i in range(6):
		var h := y+0.35+float(i)*0.40
		_box(Vector3(-130.12,h,286),Vector3(0.08,0.045,8),"#87715a")
	_box(Vector3(-128.7,y+0.48,284.3),Vector3(1.4,0.12,2.0),"#87715a",true)
	_box(Vector3(-128.7,y+0.60,284.3),Vector3(1.3,0.14,1.9),"#84906a")
	_box(Vector3(-128.7,y+0.70,283.6),Vector3(1.0,0.12,0.45),"#d0c8b7")
	_box(Vector3(-128.8,y+0.85,288.6),Vector3(1.7,0.16,0.7),"#87715a",true)
	for x in [-129.4,-128.2]:
		_box(Vector3(x,y+0.36,288.6),Vector3(0.16,0.72,0.58),"#655645")
	_box(Vector3(-124,y+0.38,288.8),Vector3(1.0,0.76,0.8),"#655645",true)
	_box(Vector3(-124,y+0.80,288.8),Vector3(0.9,0.08,0.7),"#87715a")
	_sign_text("FOREST CABIN",Vector3(-121.86,y+2.50,286),PI/2.0,0.006)
	# Gravel apron follows the same two-meter grid as the terrain collider.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(-122,-100,2):
		for z in range(284,288,2):
			var a := Vector3(x,north_valley_height(x,z)+0.04,z)
			var b := Vector3(x+2,north_valley_height(x+2,z)+0.04,z)
			var c := Vector3(x,north_valley_height(x,z+2)+0.04,z+2)
			var d := Vector3(x+2,north_valley_height(x+2,z+2)+0.04,z+2)
			for vertex in [a,b,c,b,d,c]:
				path.add_vertex(vertex)
	path.generate_normals()
	var node := MeshInstance3D.new()
	node.name = "ValleyCabinPath"
	node.mesh = path.commit()
	add_child(node)
	# Small woodpile, sheltered outdoor bench and stack of firewood.
	_box(Vector3(-128,y+0.08,280),Vector3(3.0,0.16,1.2),"#655645")
	for row in range(3):
		for i in range(7):
			var x := -129.25+float(i)*0.38
			var h := y+0.32+float(row)*0.32
			_yard_bar(Vector3(x,h,279.55),Vector3(x,h,280.45),0.29,"#87715a")
	_box(Vector3(-124,y+0.46,292),Vector3(2.4,0.15,0.55),"#87715a",true)
	for x in [-124.8,-123.2]:
		_box(Vector3(x,y+0.19,292),Vector3(0.16,0.38,0.48),"#655645")

func _build_valley_understory() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 74074
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark")]
	var names := ["ValleyGrass","ValleyShrubs"]
	var counts := [144,48]
	for kind in range(2):
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = sources[kind]
		group.instance_count = counts[kind]
		for i in range(group.instance_count):
			var z := random.randf_range(264.0,305.0)
			var x := north_valley_road_x(z)+(-1.0 if i%2==0 else 1.0)*random.randf_range(6.0,17.0)
			if VALLEY_CABIN_SITE.grow(3.0).has_point(Vector2(x,z)) or VALLEY_CABIN_PATH.grow(2.0).has_point(Vector2(x,z)):
				z = 265.0+random.randf_range(0.0,8.0)
			if VALLEY_CAMP_SITE.grow(2.0).has_point(Vector2(x,z)) or VALLEY_CAMP_PATH.grow(2.0).has_point(Vector2(x,z)):
				x = -116.0
				z = 265.0+random.randf_range(0.0,6.0)
			var scale := random.randf_range(0.65,1.25)
			var size := Vector3.ONE*scale if kind==0 else Vector3(1.0,0.65,0.85)*scale
			var offset := 0.02 if kind==0 else size.y*0.38
			var at := Vector3(x,north_valley_height(x,z)+offset,z)
			group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
		var batch := MultiMeshInstance3D.new()
		batch.name = names[kind]
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		valley_understory_count += group.instance_count


func _build_valley_camp() -> void:
	var y := VALLEY_CAMP_LEVEL
	# Two static A-frame canvas tents, open ends and simple raised bedding.
	for center in [-97.0,-91.0]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(world._material(Color("#887b55")))
		var a := Vector3(center-1.6,y+0.12,269)
		var b := Vector3(center+1.6,y+0.12,269)
		var c := Vector3(center,y+2.2,269)
		var d := a+Vector3(0,0,3.0)
		var e := b+Vector3(0,0,3.0)
		var f := c+Vector3(0,0,3.0)
		for vertex in [a,c,d,c,f,d,c,b,f,b,e,f,d,f,e]:
			surface.add_vertex(vertex)
		surface.generate_normals()
		var tent := MeshInstance3D.new()
		tent.name = "ValleyCanvasTent"
		tent.mesh = surface.commit()
		add_child(tent)
		for z in [269.0,272.0]:
			_yard_bar(Vector3(center-1.6,y+0.12,z),Vector3(center,y+2.2,z),0.07,"#676d70")
			_yard_bar(Vector3(center+1.6,y+0.12,z),Vector3(center,y+2.2,z),0.07,"#676d70")
		_box(Vector3(center,y+0.15,270.5),Vector3(1.0,0.24,2.1),"#84906a")
	# Cold fire ring, logs and field table. No fire, cooking or sleep simulation.
	for i in range(12):
		var angle := float(i)*TAU/12.0
		_box(Vector3(-97+cos(angle)*0.75,y+0.16,277+sin(angle)*0.75),Vector3(0.38,0.32,0.38),"#77766d")
	for i in range(3):
		_yard_bar(Vector3(-97.45,y+0.12+float(i)*0.05,276.6+float(i)*0.24),Vector3(-96.55,y+0.20,277.3-float(i)*0.20),0.14,"#454b4d")
	_box(Vector3(-94,y+0.72,276),Vector3(1.8,0.16,0.95),"#87715a",true)
	for x in [-94.65,-93.35]:
		_box(Vector3(x,y+0.32,276),Vector3(0.12,0.64,0.78),"#655645")
	valley_camp_note_mesh = _box(VALLEY_CAMP_NOTE,Vector3(0.38,0.035,0.26),"#d0c8b7")
	_box(Vector3(-93.5,y+0.42,278.6),Vector3(1.0,0.84,0.8),"#655645",true)
	_box(Vector3(-91.0,y+0.45,276.5),Vector3(2.0,0.16,0.6),"#87715a",true)
	for x in [-91.7,-90.3]:
		_box(Vector3(x,y+0.18,276.5),Vector3(0.15,0.36,0.5),"#655645")
	# Short approach, following the physical terrain grid.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(-110,-98,2):
		for z in range(272,276,2):
			var a := Vector3(x,north_valley_height(x,z)+0.04,z)
			var b := Vector3(x+2,north_valley_height(x+2,z)+0.04,z)
			var c := Vector3(x,north_valley_height(x,z+2)+0.04,z+2)
			var d := Vector3(x+2,north_valley_height(x+2,z+2)+0.04,z+2)
			for vertex in [a,b,c,b,d,c]:
				path.add_vertex(vertex)
	path.generate_normals()
	var node := MeshInstance3D.new()
	node.name = "ValleyCampPath"
	node.mesh = path.commit()
	add_child(node)
	_update_valley_camp_note()

func _update_valley_camp_note() -> void:
	if is_instance_valid(valley_camp_note_mesh):
		valley_camp_note_mesh.visible = not valley_camp_found

func can_read_valley_camp(point: Vector3,on_foot: bool) -> bool:
	return on_foot and west_relay_found and not valley_camp_found and VALLEY_CAMP_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-VALLEY_CAMP_LEVEL)<0.6 and point.distance_to(VALLEY_CAMP_NOTE)<1.9

func read_valley_camp(point: Vector3,on_foot: bool) -> bool:
	if not can_read_valley_camp(point,on_foot):
		return false
	valley_camp_found = true
	valley_camp_remaining = 15.0
	_update_valley_camp_note()
	return true


func waterworks_road_x(z: float) -> float:
	return north_valley_road_x(260.0)+5.0*sin((260.0-z)*0.065)

func waterworks_height(x: float,z: float) -> float:
	var distance := absf(x-waterworks_road_x(z))
	var base := 1.8+0.6*sin(z*0.06)+(1.2+0.6*sin(x*0.17+z*0.11))*smoothstep(4.0,12.0,distance)
	var pad_distance := Vector2(maxf(absf(x+127.0)-9.0,0.0),maxf(absf(z-222.0)-8.0,0.0)).length()
	base = lerpf(WATERWORKS_LEVEL,base,smoothstep(0.0,4.0,pad_distance))
	return lerpf(base,north_valley_height(x,260.0),smoothstep(246.0,260.0,z))

func _build_waterworks_district() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(200,260,2):
			var a := Vector3(x,waterworks_height(x,z),z)
			var b := Vector3(x+2,waterworks_height(x+2,z),z)
			var c := Vector3(x,waterworks_height(x,z+2),z+2)
			var d := Vector3(x+2,waterworks_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#52674b").lerp(Color("#84906a"),0.5+0.5*sin(vertex.x*0.17+vertex.z*0.13))
				var tint := Color("#9b907d").lerp(grass,smoothstep(2.5,5.0,absf(vertex.x-waterworks_road_x(vertex.z))))
				if WATERWORKS_SITE.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#89867d")
				if WATERWORKS_SPUR.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#9b907d")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "WaterworksTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.name = "WaterworksTerrainCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.5]:
		for z in range(204,260,8):
			_box(Vector3(x,waterworks_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
		_box(Vector3(x,waterworks_height(x,258)+0.2,258),Vector3(0.25,8,4),"#70746a",true)
	# Former northern edge now joins the reservoir district.
	# Utility station with open service entrance and physical interior.
	var y := WATERWORKS_LEVEL
	_box(Vector3(-127,y+0.025,222),Vector3(12,0.05,10),"#a5a29a")
	for spec in [[Vector3(-133,y+2.0,222),Vector3(0.25,4,10)],[Vector3(-121,y+2.0,218.8),Vector3(0.25,4,3.6)],[Vector3(-121,y+2.0,225.2),Vector3(0.25,4,3.6)],[Vector3(-121,y+3.45,222),Vector3(0.25,1.1,2.8)],[Vector3(-127,y+2.0,217),Vector3(12,4,0.25)],[Vector3(-127,y+2.0,227),Vector3(12,4,0.25)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
		waterworks_wall_count += 1
	_box(Vector3(-127,y+4.15,222),Vector3(12.6,0.30,10.6),"#454b4d",true)
	for z in [220.45,223.55]:
		_box(Vector3(-120.83,y+1.4,z),Vector3(0.10,2.8,0.12),"#676d70")
	for z in [219.0,225.0]:
		_box(Vector3(-120.83,y+2.55,z),Vector3(0.10,1.1,1.7),"#43555f")
		_box(Vector3(-120.75,y+2.55,z),Vector3(0.08,1.1,0.08),"#676d70")
	for i in range(9):
		_box(Vector3(-133+float(i)*1.5,y+0.30,227.16),Vector3(0.12,0.6,0.12),"#875c45")
	_sign_text("OLD WATERWORKS",Vector3(-120.77,y+3.45,222),PI/2.0,0.006)
	# Static external pipes and support brackets, away from access road.
	_yard_bar(Vector3(-134.5,y+0.6,218),Vector3(-134.5,y+3.0,218),0.38,"#875c45")
	_yard_bar(Vector3(-134.5,y+3.0,218),Vector3(-133.0,y+3.0,218),0.38,"#875c45")
	_yard_bar(Vector3(-134.5,y+0.6,218),Vector3(-134.5,y+0.6,226),0.38,"#875c45")
	# Low-cost batched stones outside the driveway and utility yard.
	var random := RandomNumberGenerator.new()
	random.seed = 76076
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 32
	for i in range(32):
		var z := random.randf_range(204.0,255.0)
		var x := waterworks_road_x(z)+(-1.0 if i%2==0 else 1.0)*random.randf_range(8.0,17.0)
		if WATERWORKS_SITE.grow(3.0).has_point(Vector2(x,z)) or WATERWORKS_SPUR.grow(2.0).has_point(Vector2(x,z)):
			z = 244.0+random.randf_range(0.0,8.0)
		var size := Vector3(random.randf_range(0.7,1.8),random.randf_range(0.45,1.0),random.randf_range(0.7,1.8))
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),Vector3(x,waterworks_height(x,z)+size.y*0.25,z)))
	var batch := MultiMeshInstance3D.new()
	batch.name = "WaterworksRocks"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	waterworks_rock_count = group.instance_count
	_build_waterworks_interior()


func _build_waterworks_interior() -> void:
	var y := WATERWORKS_LEVEL
	# Two static pump assemblies with clear central aisle.
	for z in [218.6,225.4]:
		_box(Vector3(-127.5,y+0.16,z),Vector3(3.2,0.32,1.9),"#676d70",true)
		_box(Vector3(-127.5,y+0.75,z),Vector3(1.7,0.86,1.2),"#497f74",true)
		_yard_bar(Vector3(-129.4,y+0.85,z),Vector3(-126.6,y+0.85,z),0.50,"#454b4d")
		_yard_bar(Vector3(-126.6,y+0.85,z),Vector3(-126.6,y+2.8,z),0.32,"#875c45")
		_yard_bar(Vector3(-126.6,y+2.8,z),Vector3(-130.5,y+2.8,z),0.32,"#875c45")
		for i in range(5):
			_box(Vector3(-128.0+float(i)*0.25,y+1.21,z),Vector3(0.09,0.16,1.25),"#676d70")
		waterworks_pump_count += 1
	# Receiver cabinet and illuminated status panel.
	_box(Vector3(-131,y+0.55,222),Vector3(1.15,1.10,1.6),"#676d70",true)
	_box(WATERWORKS_RECEIVER,Vector3(0.64,0.15,0.86),"#454b4d")
	waterworks_receiver_material = StandardMaterial3D.new()
	waterworks_receiver_material.emission_enabled = true
	var panel := BoxMesh.new()
	panel.size = Vector3(0.035,0.22,0.66)
	panel.material = waterworks_receiver_material
	var screen := MeshInstance3D.new()
	screen.mesh = panel
	screen.position = WATERWORKS_RECEIVER+Vector3(0.35,0.10,0)
	add_child(screen)
	for z in [221.5,222.0,222.5]:
		_box(Vector3(-130.4,y+0.93,z),Vector3(0.06,0.09,0.09),"#292e31")
	# Electrical cabinets, wall-mounted sign and two restrained ceiling lights.
	for z in [219.1,224.9]:
		_box(Vector3(-132.25,y+1.0,z),Vector3(0.65,2.0,1.4),"#454b4d",true)
		_box(Vector3(-131.91,y+1.2,z),Vector3(0.04,0.35,0.85),"#676d70")
		_box(Vector3(-127,y+3.85,z),Vector3(1.5,0.10,0.30),"#d0c8b7")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-127,y+3.55,z)
		lamp.light_color = Color("#d0dfd9")
		lamp.light_energy = 0.65
		lamp.omni_range = 5.5
		lamp.shadow_enabled = false
		add_child(lamp)
	_sign_text("RECEIVER",Vector3(-132.85,y+2.45,222),PI/2.0,0.006)
	_update_waterworks_receiver()

func _update_waterworks_receiver() -> void:
	if is_instance_valid(waterworks_receiver_material):
		var color := Color("#82d3ad") if waterworks_record_found else Color("#b36d39")
		waterworks_receiver_material.albedo_color = color
		waterworks_receiver_material.emission = color
		waterworks_receiver_material.emission_energy_multiplier = 0.65

func can_inspect_waterworks(point: Vector3,on_foot: bool) -> bool:
	return on_foot and valley_camp_found and not waterworks_record_found and Rect2(-133,217,12,10).has_point(Vector2(point.x,point.z)) and absf(point.y-WATERWORKS_LEVEL)<0.6 and point.distance_to(WATERWORKS_RECEIVER)<1.9

func inspect_waterworks(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_waterworks(point,on_foot):
		return false
	waterworks_record_found = true
	waterworks_record_remaining = 15.0
	_update_waterworks_receiver()
	return true


func reservoir_road_x(z: float) -> float:
	return lerpf(-99.0,waterworks_road_x(200.0),smoothstep(180.0,200.0,z))

func reservoir_height(x: float,z: float) -> float:
	var distance := absf(x-reservoir_road_x(z))
	var base := 2.3+0.55*sin(x*0.14+z*0.1)*smoothstep(4.0,10.0,distance)
	var basin := maxf(absf(x+124.0)/12.0,absf(z-165.0)/15.0)
	base = lerpf(0.35,base,smoothstep(0.73,1.14,basin))
	base = lerpf(base,waterworks_height(x,200.0),smoothstep(186.0,200.0,z))
	var pad := Vector2(maxf(absf(x+89.0)-5.0,0.0),maxf(absf(z-189.0)-5.0,0.0)).length()
	return lerpf(RESERVOIR_STATION_LEVEL,base,smoothstep(0.0,4.0,pad))

func _build_reservoir_district() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(140,200,2):
			var a := Vector3(x,reservoir_height(x,z),z)
			var b := Vector3(x+2,reservoir_height(x+2,z),z)
			var c := Vector3(x,reservoir_height(x,z+2),z+2)
			var d := Vector3(x+2,reservoir_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#52674b").lerp(Color("#84906a"),0.5+0.5*sin(vertex.x*0.17+vertex.z*0.13))
				var tint := Color("#9b907d").lerp(grass,smoothstep(2.5,5.0,absf(vertex.x-reservoir_road_x(vertex.z))))
				if RESERVOIR_FENCE.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#87715a")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "ReservoirTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.name = "ReservoirTerrainCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.5]:
		for z in range(144,200,8):
			_box(Vector3(x,reservoir_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
		_box(Vector3(x,reservoir_height(x,198)+0.2,198),Vector3(0.25,8,4),"#70746a",true)
	# Dry side of the dam now joins the inspection district.
	# Reuse the original animated water material without extra reflection passes.
	var water_mat := ShaderMaterial.new()
	water_mat.shader = PondShader
	water_mat.set_shader_parameter("deep_color",Color("#254c58"))
	water_mat.set_shader_parameter("shallow_color",Color("#476965"))
	var plane := PlaneMesh.new()
	plane.size = RESERVOIR_WATER.size
	plane.material = water_mat
	var water := MeshInstance3D.new()
	water.name = "ReservoirWater"
	water.mesh = plane
	water.position = Vector3(-124,RESERVOIR_LEVEL,165)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	# Concrete dam at the north end; rail barriers keep the basin out of play.
	_box(Vector3(-124,1.8,148),Vector3(28,3.0,1.0),"#a5a29a",true)
	_box(Vector3(-124,3.36,148),Vector3(28,0.12,1.3),"#676d70")
	reservoir_barrier_count += 1
	for x in [-138.0,-110.0]:
		var sections: Array[Vector2] = []
		if x< -120.0:
			sections.append(Vector2(148,182))
		else:
			sections.append(Vector2(148,172))
			sections.append(Vector2(176,182))
		for section in sections:
			var midpoint := (section.x+section.y)*0.5
			var length := section.y-section.x
			_box(Vector3(x,2.4,midpoint),Vector3(0.18,3.4,length),"#676d70",true).visible = false
			for z in range(int(section.x),int(section.y)+1,2):
				_box(Vector3(x,3.0,z),Vector3(0.12,1.6,0.12),"#676d70")
			for height in [2.65,3.45]:
				_box(Vector3(x,height,midpoint),Vector3(0.10,0.10,length),"#676d70")
		reservoir_barrier_count += 1
	_box(Vector3(-124,2.4,182),Vector3(28,3.4,0.18),"#676d70",true).visible = false
	for x in range(-138,-109,2):
		_box(Vector3(x,3.0,182),Vector3(0.12,1.6,0.12),"#676d70")
	for height in [2.65,3.45]:
		_box(Vector3(-124,height,182),Vector3(28,0.10,0.10),"#676d70")
	reservoir_barrier_count += 1
	# Shore vegetation is a single shared seasonal mesh batch.
	var random := RandomNumberGenerator.new()
	random.seed = 78078
	var reeds := MultiMesh.new()
	reeds.transform_format = MultiMesh.TRANSFORM_3D
	reeds.mesh = _reed_mesh()
	reeds.instance_count = 64
	for i in range(reeds.instance_count):
		var x := -135.0 if i%2==0 else -113.0
		var z := random.randf_range(151.0,179.0)
		var scale := random.randf_range(0.8,1.4)
		reeds.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3.ONE*scale),Vector3(x,reservoir_height(x,z),z)))
	var batch := MultiMeshInstance3D.new()
	batch.name = "ReservoirReeds"
	batch.multimesh = reeds
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	reservoir_reed_count = reeds.instance_count
	var sign_y := reservoir_height(-104,176)
	_box(Vector3(-104,sign_y+1.0,176),Vector3(0.12,2.0,0.12),"#676d70",true)
	_box(Vector3(-104,sign_y+2.0,176),Vector3(3.0,0.7,0.12),"#36594e")
	_sign_text("NORTHSTAR RESERVOIR",Vector3(-104,sign_y+2.0,176.08),0.0,0.005)


func _build_reservoir_pier() -> void:
	var y := RESERVOIR_PIER_LEVEL
	# Physical deck belongs to the terrain layer so save restoration samples it.
	var body := StaticBody3D.new()
	body.name = "ReservoirPierDeck"
	body.collision_layer = 4
	body.position = Vector3(-113.5,y-0.12,174)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(13,0.24,4)
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	for i in range(26):
		var x := -119.75+float(i)*0.5
		_box(Vector3(x,y-0.12,174),Vector3(0.48,0.24,4),"#87715a")
	for x in [-119.0,-115.0,-111.0]:
		for z in [172.5,175.5]:
			_box(Vector3(x,1.35,z),Vector3(0.25,2.2,0.25),"#655645")
	for z in [172.0,176.0]:
		_box(Vector3(-113.5,y+0.65,z),Vector3(13,1.30,0.15),"#676d70",true).visible = false
		for h in [0.45,1.05]:
			_box(Vector3(-113.5,y+h,z),Vector3(13,0.11,0.12),"#676d70")
		for x in range(-120,-106,2):
			_box(Vector3(x,y+0.55,z),Vector3(0.13,1.10,0.13),"#676d70")
		reservoir_pier_rail_count += 1
	_box(Vector3(-120,y+0.65,174),Vector3(0.15,1.3,4),"#676d70",true).visible = false
	for h in [0.45,1.05]:
		_box(Vector3(-120,y+h,174),Vector3(0.12,0.11,4),"#676d70")
	reservoir_pier_rail_count += 1
	# Narrow central gap for the player, not the test vehicle.
	for z in [172.5,173.25,174.75,175.5]:
		_box(Vector3(-107.2,y+0.48,z),Vector3(0.22,0.96,0.22),"#875c45",true)
	# Short wedge ramp from existing ground to the deck.
	var ramp := SurfaceTool.new()
	ramp.begin(Mesh.PRIMITIVE_TRIANGLES)
	ramp.set_material(world._material(Color("#8c8370")))
	var a := Vector3(-107,y,172)
	var b := Vector3(-105,reservoir_height(-105,172)+0.04,172)
	var c := Vector3(-107,y,176)
	var d := Vector3(-105,reservoir_height(-105,176)+0.04,176)
	for vertex in [a,b,c,b,d,c]:
		ramp.add_vertex(vertex)
	ramp.generate_normals()
	var mesh := ramp.commit()
	var ramp_node := MeshInstance3D.new()
	ramp_node.mesh = mesh
	add_child(ramp_node)
	var ramp_body := StaticBody3D.new()
	ramp_body.collision_layer = 4
	var ramp_collision := CollisionShape3D.new()
	ramp_collision.shape = mesh.create_trimesh_shape()
	ramp_body.add_child(ramp_collision)
	add_child(ramp_body)

func _build_reservoir_station() -> void:
	var y := RESERVOIR_STATION_LEVEL
	# Small accessible control shelter with open west-facing entrance.
	_box(Vector3(-89,y+0.025,189),Vector3(8,0.05,6),"#a5a29a")
	for spec in [[Vector3(-85,y+1.4,189),Vector3(0.22,2.8,6)],[Vector3(-89,y+1.4,186),Vector3(8,2.8,0.22)],[Vector3(-89,y+1.4,192),Vector3(8,2.8,0.22)],[Vector3(-93,y+1.4,187),Vector3(0.22,2.8,2)],[Vector3(-93,y+1.4,191),Vector3(0.22,2.8,2)],[Vector3(-93,y+2.6,189),Vector3(0.22,0.4,2)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
		reservoir_station_wall_count += 1
	_box(Vector3(-89,y+2.95,189),Vector3(8.5,0.3,6.5),"#454b4d",true)
	_box(Vector3(-86,y+0.55,189),Vector3(1.0,1.1,2.0),"#676d70",true)
	reservoir_console_material = StandardMaterial3D.new()
	reservoir_console_material.emission_enabled = true
	var panel := BoxMesh.new()
	panel.size = Vector3(0.08,0.32,1.25)
	panel.material = reservoir_console_material
	var display := MeshInstance3D.new()
	display.mesh = panel
	display.position = Vector3(-86.55,y+0.88,189)
	add_child(display)
	_update_reservoir_console()
	for z in [188.4,189.0,189.6]:
		_box(Vector3(-86.56,y+0.65,z),Vector3(0.08,0.10,0.10),"#875c45")
	_box(Vector3(-89,y+0.85,190.9),Vector3(2.4,0.15,0.75),"#87715a",true)
	for x in [-89.9,-88.1]:
		_box(Vector3(x,y+0.36,190.9),Vector3(0.15,0.72,0.65),"#655645")
	_sign_text("RESERVOIR SERVICE",Vector3(-93.14,y+2.55,189),-PI/2.0,0.005)
	# Static switchgear and monitoring equipment; keep the central aisle clear.
	for z in [187.0,191.0]:
		_box(Vector3(-85.6,y+1.25,z),Vector3(0.7,2.5,1.0),"#454b4d",true)
		_box(Vector3(-85.21,y+1.4,z),Vector3(0.04,0.45,0.65),"#676d70")
		reservoir_equipment_count += 1
	_box(Vector3(-89,y+2.65,189),Vector3(1.6,0.12,0.30),"#d0c8b7")
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-89,y+2.5,189)
	lamp.light_color = Color("#d0dfd9")
	lamp.light_energy = 0.65
	lamp.omni_range = 5.0
	lamp.shadow_enabled = false
	add_child(lamp)
	# Dam-side inspection valves on dry land outside the pedestrian route.
	for x in [-132.0,-116.0]:
		var ground := reservoir_height(x,144.0)
		_box(Vector3(x,ground+0.15,144),Vector3(1.5,0.3,1.4),"#a5a29a",true)
		_yard_bar(Vector3(x,ground+0.3,144),Vector3(x,ground+1.15,144),0.38,"#875c45")
		_yard_bar(Vector3(x-0.65,ground+1.15,144),Vector3(x+0.65,ground+1.15,144),0.36,"#676d70")
		_yard_bar(Vector3(x,ground+1.15,144),Vector3(x,ground+1.6,144),0.12,"#676d70")
		_yard_bar(Vector3(x-0.30,ground+1.6,144),Vector3(x+0.30,ground+1.6,144),0.12,"#875c45")
		reservoir_equipment_count += 1

func _update_reservoir_console() -> void:
	if is_instance_valid(reservoir_console_material):
		var color := Color("#82d3ad") if reservoir_record_found else Color("#b36d39")
		reservoir_console_material.albedo_color = color
		reservoir_console_material.emission = color
		reservoir_console_material.emission_energy_multiplier = 0.65

func can_inspect_reservoir(point: Vector3,on_foot: bool) -> bool:
	return on_foot and waterworks_record_found and not reservoir_record_found and Rect2(-93,186,8,6).has_point(Vector2(point.x,point.z)) and absf(point.y-RESERVOIR_STATION_LEVEL)<0.6 and point.distance_to(RESERVOIR_CONSOLE)<1.9

func inspect_reservoir(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_reservoir(point,on_foot):
		return false
	reservoir_record_found = true
	reservoir_record_remaining = 15.0
	_update_reservoir_console()
	return true

func _build_reservoir_understory() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 79079
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark")]
	var names := ["ReservoirGrass","ReservoirShrubs"]
	var counts := [96,32]
	for kind in range(2):
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = sources[kind]
		group.instance_count = counts[kind]
		for i in range(group.instance_count):
			var z := random.randf_range(143.0,195.0)
			var x := -86.0 if i%2==0 else -106.0
			x += random.randf_range(-1.0,1.0)
			if absf(x-reservoir_road_x(z))<5.0 or RESERVOIR_STATION.grow(2.0).has_point(Vector2(x,z)) or RESERVOIR_PIER.grow(3.0).has_point(Vector2(x,z)):
				z = 143.0+random.randf_range(0.0,4.0)
			var scale := random.randf_range(0.65,1.25)
			var size := Vector3.ONE*scale if kind==0 else Vector3(1.0,0.65,0.85)*scale
			var offset := 0.02 if kind==0 else size.y*0.38
			group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),Vector3(x,reservoir_height(x,z)+offset,z)))
		var batch := MultiMeshInstance3D.new()
		batch.name = names[kind]
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		reservoir_understory_count += group.instance_count


func dam_road_x(z: float) -> float:
	return -99.0+3.0*sin((140.0-z)*0.065)

func dam_height(x: float,z: float) -> float:
	var base := 2.3+0.65*sin(x*0.13+z*0.08)*smoothstep(4.0,12.0,absf(x-dam_road_x(z)))
	var corridor := Vector2(maxf(absf(x+124.0)-3.0,0.0),maxf(absf(z-124.0)-13.0,0.0)).length()
	base = lerpf(DAM_PASSAGE_LEVEL,base,smoothstep(0.0,4.0,corridor))
	# Raised banks flank the recessed inspection passage, leaving its floor clear.
	var side := smoothstep(2.2,5.5,absf(x+124.0))*(1.0-smoothstep(8.0,11.0,absf(x+124.0)))
	var length := 1.0-smoothstep(9.0,12.0,absf(z-123.0))
	base += 2.5*side*length
	var room_distance := Vector2(maxf(absf(x+124.0)-4.5,0.0),maxf(absf(z-107.0)-5.5,0.0)).length()
	base = lerpf(DAM_PASSAGE_LEVEL,base,smoothstep(0.0,3.0,room_distance))
	return lerpf(base,reservoir_height(x,140.0),smoothstep(136.0,140.0,z))

func _build_dam_district() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(100,140,2):
			if research_contains(Vector2(x+1,z+1)):
				continue
			var a := Vector3(x,dam_height(x,z),z)
			var b := Vector3(x+2,dam_height(x+2,z),z)
			var c := Vector3(x,dam_height(x,z+2),z+2)
			var d := Vector3(x+2,dam_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#52674b").lerp(Color("#84906a"),0.5+0.5*sin(vertex.x*0.17+vertex.z*0.13))
				var tint := Color("#9b907d").lerp(grass,smoothstep(2.5,5.0,absf(vertex.x-dam_road_x(vertex.z))))
				if DAM_PASSAGE_PATH.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#9b907d")
				if DAM_PASSAGE.has_point(Vector2(vertex.x,vertex.z)) or DAM_ACCESS_ROOM.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#a5a29a")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "DamInspectionTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.name = "DamInspectionTerrainCollider"
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.5]:
		for z in range(104,140,8):
			_box(Vector3(x,dam_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Northern edge now connects to the open meadows.
	_build_dam_inspection_passage()

func _build_dam_inspection_passage() -> void:
	var y := DAM_PASSAGE_LEVEL
	# Closed-end dry gallery, six structural bays embedded between raised banks.
	_box(Vector3(-124,y+0.025,123),Vector3(4,0.05,22),"#a5a29a")
	for i in range(6):
		var length := 22.0/6.0
		var z := 112.0+(float(i)+0.5)*length
		for x in [-126.15,-121.85]:
			_box(Vector3(x,y+1.5,z),Vector3(0.30,3.0,length+0.02),"#a5a29a",true)
		# Roof uses obstacle layer, not terrain: ground restoration samples the floor.
		_box(Vector3(-124,y+3.15,z),Vector3(4.9,0.3,length+0.02),"#676d70",true)
		_box(Vector3(-124,y+3.44,z),Vector3(5.4,0.28,length+0.02),"#59644b")
		dam_passage_segment_count += 1
	# Retaining portal, warning sign and pedestrian-only entry.
	for x in [-126.65,-121.35]:
		_box(Vector3(x,y+1.55,134),Vector3(1.0,3.1,0.5),"#a5a29a",true)
	_box(Vector3(-124,y+3.15,134),Vector3(6.3,0.5,0.5),"#a5a29a",true)
	_sign_text("DAM INSPECTION",Vector3(-124,y+3.16,134.28),0.0,0.005)
	for x in [-125.5,-124.75,-123.25,-122.5]:
		_box(Vector3(x,y+0.48,135),Vector3(0.20,0.96,0.20),"#875c45",true)
	# Fixed conduit and fixtures along the side, outside the central walking lane.
	_yard_bar(Vector3(-125.65,y+2.35,113),Vector3(-125.65,y+2.35,133),0.18,"#875c45")
	for z in [116.0,123.0,130.0]:
		_box(Vector3(-124,y+2.88,z),Vector3(0.65,0.12,0.30),"#d0c8b7")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-124,y+2.65,z)
		lamp.light_color = Color("#d0dfd9")
		lamp.light_energy = 0.6
		lamp.omni_range = 5.2
		lamp.shadow_enabled = false
		add_child(lamp)
		dam_passage_lamp_count += 1
	# Fixed frame around the independently controlled access gate.
	for x in [-125.65,-122.35]:
		_box(Vector3(x,y+1.5,112),Vector3(0.95,3.0,0.32),"#676d70",true)
	_box(Vector3(-124,y+2.85,112),Vector3(2.35,0.30,0.32),"#676d70",true)
	dam_gate_body = StaticBody3D.new()
	dam_gate_body.name = "DamAccessGate"
	dam_gate_body.position = Vector3(-124,y+1.35,112)
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.4,2.7,0.32)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	dam_gate_body.add_child(collider)
	var gate := BoxMesh.new()
	gate.size = shape.size
	gate.material = world._material(Color("#454b4d"))
	dam_gate_mesh = MeshInstance3D.new()
	dam_gate_mesh.mesh = gate
	dam_gate_body.add_child(dam_gate_mesh)
	add_child(dam_gate_body)
	_sign_text("RESTRICTED ACCESS",Vector3(-124,y+2.85,112.18),0.0,0.005)
	set_dam_access_open(dam_access_open)
	_build_dam_access_room()


func _build_dam_access_room() -> void:
	var y := DAM_PASSAGE_LEVEL
	_box(Vector3(-124,y+0.025,107),Vector3(8,0.05,10),"#a5a29a")
	for spec in [[Vector3(-128,y+1.5,107),Vector3(0.28,3.0,10)],[Vector3(-120,y+1.5,103),Vector3(0.28,3.0,2)],[Vector3(-120,y+1.5,111),Vector3(0.28,3.0,2)],[Vector3(-124,y+1.5,102),Vector3(8,3.0,0.28)],[Vector3(-127.1,y+1.5,112),Vector3(1.8,3.0,0.28)],[Vector3(-120.9,y+1.5,112),Vector3(1.8,3.0,0.28)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
	_box(Vector3(-124,y+3.15,107),Vector3(8.5,0.3,10.5),"#676d70",true)
	_box(Vector3(-124,y+3.44,107),Vector3(8.7,0.28,10.7),"#59644b")
	# Electrical racks on the side walls and a record terminal facing the entry.
	for x in [-127.1,-120.9]:
		for z in [105.0,108.5]:
			if x> -124.0:
				continue
			_box(Vector3(x,y+1.05,z),Vector3(1.0,2.1,1.3),"#454b4d",true)
			var facing := 1.0 if x< -124.0 else -1.0
			for i in range(3):
				_box(Vector3(x+facing*0.52,y+0.55+float(i)*0.45,z),Vector3(0.06,0.18,0.90),"#676d70")
	_box(Vector3(-124,y+0.55,104.5),Vector3(1.8,1.1,0.9),"#676d70",true)
	dam_terminal_material = StandardMaterial3D.new()
	dam_terminal_material.emission_enabled = true
	var panel := BoxMesh.new()
	panel.size = Vector3(1.3,0.36,0.08)
	panel.material = dam_terminal_material
	var display := MeshInstance3D.new()
	display.mesh = panel
	display.position = Vector3(-124,y+1.23,104.96)
	add_child(display)
	for z in [105.0,110.0]:
		_box(Vector3(-124,y+2.88,z),Vector3(1.0,0.12,0.30),"#d0c8b7")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-124,y+2.65,z)
		lamp.light_color = Color("#d0dfd9")
		lamp.light_energy = 0.7
		lamp.omni_range = 5.2
		lamp.shadow_enabled = false
		add_child(lamp)
	_sign_text("INSPECTION ARCHIVE",Vector3(-124,y+2.3,102.16),0.0,0.006)
	_update_dam_terminal()
	_build_research_station()


func research_contains(point: Vector2, margin: float = 0.0) -> bool:
	return RESEARCH_RAMP.grow(margin).has_point(point) or RESEARCH_STATION.grow(margin).has_point(point)

func research_floor_height(x: float) -> float:
	return lerpf(DAM_PASSAGE_LEVEL,RESEARCH_LEVEL,clampf((x+120.0)/12.0,0.0,1.0))

func _research_surface(mesh: Mesh, name_value: String, layer: int) -> void:
	var node := MeshInstance3D.new()
	node.name = name_value
	node.mesh = mesh
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = layer
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	body.add_child(shape)
	add_child(body)

func _build_research_station() -> void:
	# Removed grid cells are replaced by physical ramp and station floor (layer 4).
	# Roofs are obstacles, allowing saves to sample the floor rather than the roof.
	for ceiling in [false,true]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(world._material(Color("#676d70" if ceiling else "#a5a29a")))
		for x in range(-120,-108,2):
			var ya := research_floor_height(x)+(3.15 if ceiling else 0.0)
			var yb := research_floor_height(x+2)+(3.15 if ceiling else 0.0)
			var a := Vector3(x,ya,104)
			var b := Vector3(x+2,yb,104)
			var c := Vector3(x,ya,110)
			var d := Vector3(x+2,yb,110)
			# Double-sided ceiling triangles also collide from the interior.
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
			if ceiling:
				for vertex in [a,c,b,b,c,d]:
					surface.add_vertex(vertex)
		surface.generate_normals()
		_research_surface(surface.commit(),"ResearchRampRoof" if ceiling else "ResearchRampFloor",1 if ceiling else 4)
	# Walls follow the grade in short overlapping bays, with room for the player.
	for i in range(6):
		var x := -119.0+float(i)*2.0
		var lower := research_floor_height(x+1.0)
		var upper := research_floor_height(x-1.0)+3.3
		for z in [103.9,110.1]:
			_box(Vector3(x,(lower+upper)*0.5,z),Vector3(2.04,upper-lower,0.28),"#a5a29a",true)
		if i%2==0:
			_box(Vector3(x,research_floor_height(x)+2.85,107),Vector3(0.5,0.10,0.30),"#d0c8b7")
			var light := OmniLight3D.new()
			light.position = Vector3(x,research_floor_height(x)+2.65,107)
			light.omni_range = 5.2
			light.light_energy = 0.65
			light.shadow_enabled = false
			add_child(light)
			research_light_count += 1
	# Level subterranean laboratory, isolated from the reservoir water.
	var y := RESEARCH_LEVEL
	var floor := SurfaceTool.new()
	floor.begin(Mesh.PRIMITIVE_TRIANGLES)
	floor.set_material(world._material(Color("#89867d")))
	for vertex in [Vector3(-108,y,102),Vector3(-100,y,102),Vector3(-108,y,112),Vector3(-100,y,102),Vector3(-100,y,112),Vector3(-108,y,112)]:
		floor.add_vertex(vertex)
	floor.generate_normals()
	_research_surface(floor.commit(),"ResearchStationFloor",4)
	for spec in [[Vector3(-104,y+2.0,102),Vector3(8,4,0.28)],[Vector3(-104,y+2.0,112),Vector3(8,4,0.28)],[Vector3(-100,y+2.0,107),Vector3(0.28,4,10)],[Vector3(-108,y+2.0,103),Vector3(0.28,4,2)],[Vector3(-108,y+2.0,111),Vector3(0.28,4,2)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
	_box(Vector3(-104,y+3.85,107),Vector3(8.3,0.3,10.3),"#676d70",true)
	_box(Vector3(-104,y+4.15,107),Vector3(8.5,0.3,10.5),"#59644b")
	# Low clearance bulkhead above the passage, leaving a 3.15 m opening.
	_box(Vector3(-108,y+3.5,107),Vector3(0.28,0.65,6),"#676d70",true)
	for z in [103.2,110.8]:
		for x in [-106.3,-102.6]:
			_box(Vector3(x,y+0.95,z),Vector3(1.7,1.9,0.85),"#454b4d",true)
			var facing := 1.0 if z<107.0 else -1.0
			for i in range(3):
				_box(Vector3(x,y+0.45+float(i)*0.5,z+facing*0.45),Vector3(1.35,0.15,0.06),"#676d70")
			research_rack_count += 1
	for z in [105.0,109.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-104,y+3.3,z)
		lamp.light_color = Color("#d0dfd9")
		lamp.light_energy = 0.7
		lamp.omni_range = 5.5
		lamp.shadow_enabled = false
		add_child(lamp)
		research_light_count += 1
	_box(Vector3(-101.1,y+0.55,107),Vector3(1.0,1.1,2.4),"#676d70",true)
	_sign_text("RESEARCH STATION",Vector3(-100.17,y+2.55,107),-PI/2.0,0.006)
	_build_research_equipment()

func _build_research_equipment() -> void:
	var y := RESEARCH_LEVEL
	# Original low-poly laboratory instruments, all outside the main aisle.
	for z in [104.9,109.1]:
		_box(Vector3(-101.0,y+0.48,z),Vector3(1.2,0.96,1.3),"#676d70",true)
		_box(Vector3(-101.0,y+1.12,z),Vector3(0.9,0.32,0.9),"#454b4d")
		for i in range(3):
			_box(Vector3(-101.47,y+1.13,z-0.28+float(i)*0.28),Vector3(0.04,0.12,0.12),"#82a094")
		research_equipment_count += 1
	# Receiver display, keyboard and fixed cable runs.
	research_display_material = StandardMaterial3D.new()
	research_display_material.emission_enabled = true
	var panel := BoxMesh.new()
	panel.size = Vector3(0.10,0.50,1.6)
	panel.material = research_display_material
	var display := MeshInstance3D.new()
	display.mesh = panel
	display.position = Vector3(-101.28,y+1.45,107)
	add_child(display)
	_box(Vector3(-101.40,y+1.45,107),Vector3(0.12,0.60,1.75),"#454b4d")
	display.position.x = -101.49
	_box(Vector3(-101.46,y+1.13,107),Vector3(0.25,0.06,1.15),"#292e31")
	_yard_bar(Vector3(-100.35,y+2.45,104),Vector3(-100.35,y+2.45,110),0.14,"#875c45")
	_yard_bar(Vector3(-100.35,y+1.15,107),Vector3(-100.35,y+2.45,107),0.14,"#875c45")
	for z in [105.0,109.0]:
		_yard_bar(Vector3(-100.35,y+1.15,z),Vector3(-100.35,y+2.45,z),0.14,"#875c45")
	research_equipment_count += 1
	_update_research_display()

func _update_research_display() -> void:
	if not is_instance_valid(research_display_material):
		return
	var color := Color("#b36d39")
	if research_analysis_done:
		color = Color("#82d3ad")
	elif research_analysis_time>0.0:
		color = Color("#80b6ed")
	research_display_material.albedo_color = color
	research_display_material.emission = color
	research_display_material.emission_energy_multiplier = 0.65

func can_start_research_analysis(point: Vector3,on_foot: bool) -> bool:
	return on_foot and dam_access_found and not research_analysis_done and research_analysis_time<=0.0 and RESEARCH_STATION.has_point(Vector2(point.x,point.z)) and absf(point.y-RESEARCH_LEVEL)<0.6 and point.distance_to(RESEARCH_CONSOLE)<1.9

func start_research_analysis(point: Vector3,on_foot: bool) -> bool:
	if not can_start_research_analysis(point,on_foot):
		return false
	research_analysis_time = RESEARCH_ANALYSIS_SECONDS
	_update_research_display()
	return true

func advance_research_analysis(delta: float,point: Vector3,on_foot: bool) -> void:
	if research_analysis_time<=0.0:
		return
	if not on_foot or not RESEARCH_STATION.has_point(Vector2(point.x,point.z)) or absf(point.y-RESEARCH_LEVEL)>0.6 or point.distance_to(RESEARCH_CONSOLE)>3.0:
		research_analysis_time = 0.0
		_update_research_display()
		return
	research_analysis_time = maxf(0.0,research_analysis_time-maxf(delta,0.0))
	if research_analysis_time<=0.0:
		research_analysis_done = true
		research_record_remaining = 15.0
		_update_research_display()


func set_dam_access_open(open: bool) -> void:
	dam_access_open = open
	if is_instance_valid(dam_gate_body):
		dam_gate_body.collision_layer = 0 if open else 1
		dam_gate_body.collision_mask = 0 if open else 1
	if is_instance_valid(dam_gate_mesh):
		dam_gate_mesh.visible = not open

func can_open_dam_access(point: Vector3,on_foot: bool) -> bool:
	return on_foot and reservoir_record_found and not dam_access_open and DAM_PASSAGE.has_point(Vector2(point.x,point.z)) and absf(point.y-DAM_PASSAGE_LEVEL)<0.6 and point.distance_to(DAM_ACCESS_GATE)<2.0

func open_dam_access(point: Vector3,on_foot: bool) -> bool:
	if not can_open_dam_access(point,on_foot):
		return false
	set_dam_access_open(true)
	return true

func _update_dam_terminal() -> void:
	if is_instance_valid(dam_terminal_material):
		var color := Color("#82d3ad") if dam_access_found else Color("#b36d39")
		dam_terminal_material.albedo_color = color
		dam_terminal_material.emission = color
		dam_terminal_material.emission_energy_multiplier = 0.65

func can_inspect_dam_access(point: Vector3,on_foot: bool) -> bool:
	return on_foot and dam_access_open and not dam_access_found and DAM_ACCESS_ROOM.has_point(Vector2(point.x,point.z)) and absf(point.y-DAM_PASSAGE_LEVEL)<0.6 and point.distance_to(DAM_ACCESS_TERMINAL)<1.9

func inspect_dam_access(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_dam_access(point,on_foot):
		return false
	dam_access_found = true
	dam_access_remaining = 15.0
	_update_dam_terminal()
	return true


func north_meadow_road_x(z: float) -> float:
	return lerpf(-97.0+4.0*sin((100.0-z)*0.065),dam_road_x(100.0),smoothstep(90.0,100.0,z))

func north_meadow_height(x: float,z: float) -> float:
	var distance := absf(x-north_meadow_road_x(z))
	var base := 2.4+(1.2+0.9*sin(x*0.12+z*0.10)+0.45*cos(z*0.17))*smoothstep(4.0,16.0,distance)
	var pad := Vector2(maxf(absf(x+126.0)-7.0,0.0),maxf(absf(z-70.0)-6.0,0.0)).length()
	base = lerpf(NORTH_MEADOW_LEVEL,base,smoothstep(0.0,5.0,pad))
	return lerpf(base,dam_height(x,100.0),smoothstep(90.0,100.0,z))

func _build_north_meadows() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(50,100,2):
			var a := Vector3(x,north_meadow_height(x,z),z)
			var b := Vector3(x+2,north_meadow_height(x+2,z),z)
			var c := Vector3(x,north_meadow_height(x,z+2),z+2)
			var d := Vector3(x+2,north_meadow_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#607749").lerp(Color("#9ba66b"),0.5+0.5*sin(vertex.x*0.17+vertex.z*0.13))
				var tint := Color("#a49a85").lerp(grass,smoothstep(2.5,5.0,absf(vertex.x-north_meadow_road_x(vertex.z))))
				if NORTH_MEADOW_PATH.has_point(Vector2(vertex.x,vertex.z)) or NORTH_MEADOW_SITE.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#a49a85")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	_research_surface(surface.commit(),"NorthMeadowTerrain",4)
	for x in [-139.5,-80.5]:
		for z in range(54,99,8):
			_box(Vector3(x,north_meadow_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	_box(Vector3(-139.5,north_meadow_height(-139.5,99)+0.2,99),Vector3(0.25,8,2),"#70746a",true)
	_box(Vector3(-80.5,north_meadow_height(-80.5,99)+0.2,99),Vector3(0.25,8,2),"#70746a",true)
	# Connect the meadow road to Cedar Glen.
	# Open scenic picnic clearing, benches and a low timber fence.
	var y := NORTH_MEADOW_LEVEL
	for z in [66.5,73.5]:
		_box(Vector3(-126,y+0.48,z),Vector3(2.4,0.16,0.55),"#87715a",true)
		for x in [-126.8,-125.2]:
			_box(Vector3(x,y+0.2,z),Vector3(0.18,0.40,0.48),"#655645")
	_box(Vector3(-126,y+0.82,70),Vector3(2.1,0.15,1.1),"#87715a",true)
	for x in [-126.75,-125.25]:
		_box(Vector3(x,y+0.37,70),Vector3(0.15,0.74,0.85),"#655645")
	for z in range(64,77,2):
		_box(Vector3(-132,y+0.5,z),Vector3(0.15,1.0,0.15),"#655645",true)
	for height in [0.35,0.8]:
		_box(Vector3(-132,y+height,70),Vector3(0.12,0.14,12),"#87715a")
	_box(Vector3(-119,y+0.9,66),Vector3(0.12,1.8,0.12),"#676d70",true)
	_box(Vector3(-119,y+1.8,66),Vector3(2.7,0.65,0.12),"#36594e")
	_sign_text("NORTHSTAR MEADOWS",Vector3(-119,y+1.8,66.08),0.0,0.005)
	# Fixed parcel drop point beside picnic clearing, out of the walking lane.
	_box(Vector3(-121,NORTH_MEADOW_LEVEL+0.48,72),Vector3(1.0,0.96,0.8),"#54776d",true)
	_box(Vector3(-121,NORTH_MEADOW_LEVEL+1.02,72),Vector3(1.12,0.12,0.92),"#676d70")
	_sign_text("PARCEL DROP",Vector3(-121,NORTH_MEADOW_LEVEL+0.72,72.42),0.0,0.005)
	_build_north_meadow_details()

func _build_north_meadow_details() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 85085
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var stone := SphereMesh.new()
	stone.radius = 0.5
	stone.height = 1.0
	stone.radial_segments = 7
	stone.rings = 4
	stone.material = world._material(Color("#77766d"))
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark"),stone]
	var names := ["NorthMeadowGrass","NorthMeadowShrubs","NorthMeadowRocks"]
	var counts := [160,48,24]
	for kind in range(3):
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = sources[kind]
		group.instance_count = counts[kind]
		for i in range(group.instance_count):
			var x := random.randf_range(-136.0,-84.0)
			var z := random.randf_range(54.0,96.0)
			if absf(x-north_meadow_road_x(z))<5.0 or NORTH_MEADOW_PATH.grow(2.0).has_point(Vector2(x,z)) or NORTH_MEADOW_SITE.grow(2.0).has_point(Vector2(x,z)):
				x = random.randf_range(-136.0,-130.0)
				z = random.randf_range(83.0,95.0)
			var scale := random.randf_range(0.65,1.35)
			var size := Vector3.ONE*scale if kind==0 else Vector3(1.0,0.65,0.85)*scale
			var offset := 0.02 if kind==0 else size.y*0.32
			group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),Vector3(x,north_meadow_height(x,z)+offset,z)))
		var batch := MultiMeshInstance3D.new()
		batch.name = names[kind]
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		if kind==2:
			north_meadow_rock_count = group.instance_count
		else:
			north_meadow_vegetation_count += group.instance_count


func cedar_glen_road_x(z: float) -> float:
	return lerpf(-104.0,north_meadow_road_x(50.0),smoothstep(38.0,50.0,z))

func cedar_glen_height(x: float,z: float) -> float:
	var base := CEDAR_GLEN_LEVEL
	var margin := smoothstep(25.0,30.0,absf(x+110.0))
	base += margin*0.4*sin(z*0.2)
	base = lerpf(base,north_meadow_height(x,50.0),smoothstep(41.0,50.0,z))
	# Grade toward the flat town only inside the link corridor, retaining the meadow seam.
	var link_weight := smoothstep(39.0,40.0,z)*(1.0-smoothstep(46.0,50.0,z))*smoothstep(-96.0,-80.0,x)
	return lerpf(base,0.0,link_weight)

func _build_cedar_glen() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 1.0
	surface.set_material(mat)
	for x in range(-140,-80,2):
		for z in range(0,50,2):
			var a := Vector3(x,cedar_glen_height(x,z),z)
			var b := Vector3(x+2,cedar_glen_height(x+2,z),z)
			var c := Vector3(x,cedar_glen_height(x,z+2),z+2)
			var d := Vector3(x+2,cedar_glen_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var tint := Color("#6a8050").lerp(Color("#8d985f"),0.5+0.5*sin(vertex.x*0.19+vertex.z*0.16))
				if absf(vertex.x-cedar_glen_road_x(vertex.z))<=3.0:
					tint = Color("#626360")
				for driveway in CEDAR_GLEN_DRIVEWAYS:
					if driveway.has_point(Vector2(vertex.x,vertex.z)):
						tint = Color("#a49a85")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	_research_surface(surface.commit(),"CedarGlenTerrain",4)
	# Exact six-meter asphalt ribbon sampled from the underlying terrain.
	var road := SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	road.set_material(world._material(Color("#626360")))
	for z in range(0,50,2):
		var xa := cedar_glen_road_x(z)
		var xb := cedar_glen_road_x(z+2)
		var a := Vector3(xa-3,cedar_glen_height(xa-3,z)+0.035,z)
		var b := Vector3(xa+3,cedar_glen_height(xa+3,z)+0.035,z)
		var c := Vector3(xb-3,cedar_glen_height(xb-3,z+2)+0.035,z+2)
		var d := Vector3(xb+3,cedar_glen_height(xb+3,z+2)+0.035,z+2)
		for vertex in [a,b,c,b,d,c]:
			road.add_vertex(vertex)
	road.generate_normals()
	var road_node := MeshInstance3D.new()
	road_node.name = "CedarGlenRoad"
	road_node.mesh = road.commit()
	add_child(road_node)
	for z in range(4,49,8):
		_box(Vector3(-139.5,cedar_glen_height(-139.5,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	_box(Vector3(-139.5,cedar_glen_height(-139.5,49)+0.2,49),Vector3(0.25,8,2),"#70746a",true)
	# East barrier retains only the sections outside the new road opening.
	for z in range(4,36,8):
		_box(Vector3(-80.5,cedar_glen_height(-80.5,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	_box(Vector3(-80.5,cedar_glen_height(-80.5,35.5)+0.2,35.5),Vector3(0.25,8,7),"#70746a",true)
	_box(Vector3(-80.5,cedar_glen_height(-80.5,48.5)+0.2,48.5),Vector3(0.25,8,3),"#70746a",true)
	_build_cedar_town_link()
	_build_cedar_traffic_pads()
	_build_cedar_walkways()
	for x in range(-136,-80,8):
		_box(Vector3(x,cedar_glen_height(x,0.5)+0.2,0.5),Vector3(8,8,0.25),"#70746a",true)
	_box(Vector3(-82,cedar_glen_height(-82,0.5)+0.2,0.5),Vector3(4,8,0.25),"#70746a",true)
	# Four elevated residential exteriors use the established original house kit.
	var colors := [Color("#b4b2a1"),Color("#779090"),Color("#a18b78"),Color("#d0c8b7")]
	var y := CEDAR_GLEN_LEVEL
	for row in range(2):
		var z := 12.0+float(row)*22.0
		for side in [-1,1]:
			var x := -125.0 if side==-1 else -88.0
			var index := row*2+(0 if side==-1 else 1)
			world._house(Vector3(x,y,z),colors[index],-side,index%3)
			cedar_glen_house_count += 1
			var mailbox_x := -109.0 if side==-1 else -99.0
			_box(Vector3(mailbox_x,y+0.53,z+2.7),Vector3(0.12,1.06,0.12),"#655645",true)
			_box(Vector3(mailbox_x,y+1.12,z+2.7),Vector3(0.42,0.25,0.36),"#676d70")
			_box(Vector3(mailbox_x+float(side)*0.22,y+1.12,z+2.7),Vector3(0.045,0.16,0.09),"#a05a43")
			cedar_glen_mailbox_count += 1
	# Parking pads are separated from the through road.
	for z in [12.0,34.0]:
		_box(Vector3(-114,y+0.025,z),Vector3(5,0.05,4),"#a49a85")
		_box(Vector3(-96,y+0.025,z),Vector3(4,0.05,4),"#a49a85")
	for z in [2.8,23.0,43.0]:
		for x in [-135.0,-117.0]:
			_box(Vector3(x,y+0.55,z),Vector3(0.15,1.1,0.15),"#655645",true)
		for height in [0.35,0.85]:
			_box(Vector3(-126,y+height,z),Vector3(18,0.13,0.12),"#87715a")
	# Village sign is placed away from the driving lane.
	var sign_y := cedar_glen_height(-112,45)
	_box(Vector3(-112,sign_y+1.0,45),Vector3(0.12,2.0,0.12),"#676d70",true)
	_box(Vector3(-112,sign_y+2.0,45),Vector3(3.0,0.7,0.12),"#36594e")
	_sign_text("CEDAR GLEN",Vector3(-112,sign_y+2.0,45.08),0.0,0.007)
	_build_cedar_market()
	_build_delivery_drop_points()




func delivery_point(id: String) -> Vector3:
	match id:
		"waterworks":
			return Vector3(-118,waterworks_height(-118,222),222)
		"cabin":
			return Vector3(-120,north_valley_height(-120,286),286)
		"farm_supplies":
			return Vector3(-14,0,68)
		"rest_supplies":
			return Vector3(24,0,120)
	return MARKET_DELIVERY_POINT

func _build_delivery_drop_points() -> void:
	for id in ["waterworks","cabin","farm_supplies","rest_supplies"]:
		var p := delivery_point(id)
		var z := p.z+2.0
		var y := p.y
		if id=="waterworks":
			y = waterworks_height(p.x,z)
		elif id=="cabin":
			y = north_valley_height(p.x,z)
		_box(Vector3(p.x,y+0.48,z),Vector3(1.0,0.96,0.8),"#54776d",true)
		_box(Vector3(p.x,y+1.02,z),Vector3(1.12,0.12,0.92),"#676d70")
		_sign_text("PARCEL DROP",Vector3(p.x,y+0.72,z+0.42),0.0,0.005)

func _build_cedar_market() -> void:
	var y := CEDAR_GLEN_LEVEL
	# Small original corner store: recessed west entrance, accessible retail floor.
	_box(Vector3(-88,y+0.025,23),Vector3(8,0.05,8),"#a5a29a")
	for spec in [[Vector3(-84,y+1.5,23),Vector3(0.24,3,8)],[Vector3(-88,y+1.5,19),Vector3(8,3,0.24)],[Vector3(-88,y+1.5,27),Vector3(8,3,0.24)],[Vector3(-92,y+1.5,20.4),Vector3(0.24,3,2.8)],[Vector3(-92,y+1.5,25.6),Vector3(0.24,3,2.8)],[Vector3(-92,y+2.75,23),Vector3(0.24,0.5,2.4)]]:
		_box(spec[0],spec[1],"#d0c8b7",true)
		cedar_market_wall_count += 1
	_box(Vector3(-88,y+3.12,23),Vector3(8.5,0.24,8.5),"#454b4d",true)
	for z in [19.25,26.75]:
		_box(Vector3(-88,y+3.35,z),Vector3(8.5,0.38,0.26),"#36594e")
	_box(Vector3(-92.45,y+2.75,23),Vector3(1.0,0.16,4.0),"#36594e")
	_box(Vector3(-92.15,y+2.56,23),Vector3(0.10,0.52,3.8),"#36594e")
	_sign_text("CEDAR MARKET",Vector3(-92.22,y+2.56,23),-PI/2.0,0.005)
	# Dark framed storefront glazing is decorative on the solid facade.
	for z in [20.4,25.6]:
		_box(Vector3(-92.14,y+1.52,z),Vector3(0.10,1.6,2.1),"#454b4d")
		_box(Vector3(-92.21,y+1.52,z),Vector3(0.06,1.42,1.92),"#43555f")
		_box(Vector3(-92.26,y+1.52,z),Vector3(0.04,1.44,0.08),"#d0c8b7")
	# Retail shelving at north/south walls, open center aisle.
	var palette := ["#875c45","#84906a","#d0c8b7","#a49a85","#54776d"]
	for z in [19.65,26.35]:
		for x in [-89.8,-87.5]:
			_box(Vector3(x,y+0.95,z),Vector3(1.8,1.9,0.65),"#655645",true)
			var facing := 1.0 if z<23.0 else -1.0
			for shelf in range(3):
				var h := y+0.45+float(shelf)*0.46
				_box(Vector3(x,h,z+facing*0.37),Vector3(1.8,0.07,0.28),"#a49a85")
				for item in range(4):
					var item_x: float = float(x)-0.60+float(item)*0.40
					_box(Vector3(item_x,h+0.16,z+facing*0.37),Vector3(0.22,0.25,0.20),palette[(item+shelf)%palette.size()])
					cedar_market_product_count += 1
			cedar_market_shelf_count += 1
	# Counter is below greeting ray height; clerk has standing room behind it.
	_box(Vector3(-86.3,y+0.48,23),Vector3(0.65,0.96,2.5),"#87715a",true)
	_box(Vector3(-86.3,y+1.0,23),Vector3(0.76,0.08,2.65),"#454b4d")
	_box(Vector3(-86.3,y+1.13,23.85),Vector3(0.45,0.18,0.42),"#676d70")
	for z in [21.0,25.0]:
		_box(Vector3(-88,y+2.89,z),Vector3(1.4,0.10,0.30),"#d0c8b7")
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-88,y+2.65,z)
		lamp.light_color = Color("#e8dfc9")
		lamp.light_energy = 0.65
		lamp.omni_range = 5.2
		lamp.shadow_enabled = false
		add_child(lamp)
	# One small parking bay along the road and a level connection to the door.
	_box(Vector3(-99,y+0.075,26),Vector3(3,0.04,5),"#626360")
	for x in [-100.45,-97.55]:
		_box(Vector3(x,y+0.10,26),Vector3(0.08,0.015,4.8),"#e0ded1")
	_box(Vector3(-94.1,y+0.055,23),Vector3(4.0,0.03,2.2),"#a5a29a")

func _build_cedar_town_link() -> void:
	# Overlay follows the existing terrain grid exactly, with no second collision layer.
	var road := SurfaceTool.new()
	road.begin(Mesh.PRIMITIVE_TRIANGLES)
	road.set_material(world._material(Color("#626360")))
	for x in range(-104,-80,2):
		for z in range(40,46,2):
			var a := Vector3(x,cedar_glen_height(x,z)+0.045,z)
			var b := Vector3(x+2,cedar_glen_height(x+2,z)+0.045,z)
			var c := Vector3(x,cedar_glen_height(x,z+2)+0.045,z+2)
			var d := Vector3(x+2,cedar_glen_height(x+2,z+2)+0.045,z+2)
			for vertex in [a,b,c,b,d,c]:
				road.add_vertex(vertex)
	road.generate_normals()
	var node := MeshInstance3D.new()
	node.name = "CedarTownLink"
	node.mesh = road.commit()
	add_child(node)
	# Direction signs outside the driving lane; no NPC graph changes.
	for spec in [[Vector2(-94,47),"PINEWAY"],[Vector2(-74,38),"CEDAR GLEN"]]:
		var point: Vector2 = spec[0]
		var y := cedar_glen_height(point.x,point.y) if point.x< -80.0 else 0.0
		_box(Vector3(point.x,y+0.9,point.y),Vector3(0.10,1.8,0.10),"#676d70",true)
		_box(Vector3(point.x,y+1.85,point.y),Vector3(2.6,0.65,0.12),"#36594e")
		_sign_text(spec[1],Vector3(point.x,y+1.85,point.y+0.08),0.0,0.007)


func _build_cedar_walkways() -> void:
	# Two pedestrian strips remain outside the through road and turning pads.
	for area in [CEDAR_WEST_WALK,CEDAR_EAST_WALK]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(world._material(Color("#a5a29a")))
		for z in range(int(area.position.y),int(area.end.y),2):
			var x0: float = area.position.x
			var x1: float = area.end.x
			var a := Vector3(x0,cedar_glen_height(x0,z)+0.06,z)
			var b := Vector3(x1,cedar_glen_height(x1,z)+0.06,z)
			var c := Vector3(x0,cedar_glen_height(x0,z+2)+0.06,z+2)
			var d := Vector3(x1,cedar_glen_height(x1,z+2)+0.06,z+2)
			for vertex in [a,b,c,b,d,c]:
				surface.add_vertex(vertex)
		surface.generate_normals()
		var node := MeshInstance3D.new()
		node.name = "CedarWestWalk" if cedar_walk_count==0 else "CedarEastWalk"
		node.mesh = surface.commit()
		add_child(node)
		cedar_walk_count += 1
	# Bench seats outside the strips; keep the walking centerlines clear.
	for x in [-116.0,-95.0]:
		var center_z := 22.0 if x< -100.0 else 19.0
		var y := cedar_glen_height(x,center_z)
		_box(Vector3(x,y+0.46,center_z),Vector3(0.52,0.14,1.8),"#87715a",true)
		for offset in [-0.6,0.6]:
			_box(Vector3(x,y+0.19,center_z+offset),Vector3(0.45,0.38,0.14),"#655645")

func _build_cedar_traffic_pads() -> void:
	for area in [CEDAR_TURN_PAD,CEDAR_JUNCTION_PAD]:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(world._material(Color("#626360")))
		for x in range(int(area.position.x),int(area.end.x)):
			for z in range(int(area.position.y),int(area.end.y)):
				var a := Vector3(x,cedar_glen_height(x,z)+0.055,z)
				var b := Vector3(x+1,cedar_glen_height(x+1,z)+0.055,z)
				var c := Vector3(x,cedar_glen_height(x,z+1)+0.055,z+1)
				var d := Vector3(x+1,cedar_glen_height(x+1,z+1)+0.055,z+1)
				for vertex in [a,b,c,b,d,c]:
					surface.add_vertex(vertex)
		surface.generate_normals()
		var node := MeshInstance3D.new()
		node.mesh = surface.commit()
		add_child(node)

func _cedar_route_point(curve: Curve3D,p: Vector2) -> void:
	var y := cedar_glen_height(p.x,p.y) if p.x< -80.0 else 0.0
	curve.add_point(Vector3(p.x,y+0.07,p.y))

func _cedar_route_line(curve: Curve3D,a: Vector2,b: Vector2) -> void:
	var steps := maxi(1,ceili(a.distance_to(b)/0.6))
	for i in range(1,steps+1):
		_cedar_route_point(curve,a.lerp(b,float(i)/float(steps)))

func _cedar_route_corner(curve: Curve3D,a: Vector2,b: Vector2,c: Vector2) -> void:
	for i in range(1,17):
		var t := float(i)/16.0
		_cedar_route_point(curve,a.lerp(b,t).lerp(b.lerp(c,t),t))

func cedar_traffic_route() -> Curve3D:
	# A standalone shuttle loop on the new road. It turns before the city junction.
	var curve := Curve3D.new()
	curve.bake_interval = 0.15
	_cedar_route_point(curve,Vector2(-70,44.5))
	_cedar_route_corner(curve,Vector2(-70,44.5),Vector2(-66,44.5),Vector2(-64,46.2))
	for i in range(1,25):
		var angle := PI*float(i)/24.0
		_cedar_route_point(curve,Vector2(-64+3.2*sin(angle),43+3.2*cos(angle)))
	_cedar_route_corner(curve,Vector2(-64,39.8),Vector2(-66,41.5),Vector2(-70,41.5))
	_cedar_route_line(curve,Vector2(-70,41.5),Vector2(-97,41.5))
	_cedar_route_corner(curve,Vector2(-97,41.5),Vector2(-102.5,41.5),Vector2(-102.5,36))
	_cedar_route_line(curve,Vector2(-102.5,36),Vector2(-102.5,14))
	_cedar_route_corner(curve,Vector2(-102.5,14),Vector2(-100.8,11),Vector2(-100.8,8))
	for i in range(1,25):
		var angle := PI*float(i)/24.0
		_cedar_route_point(curve,Vector2(-104+3.2*cos(angle),8-3.2*sin(angle)))
	_cedar_route_corner(curve,Vector2(-107.2,8),Vector2(-107.2,11),Vector2(-105.5,14))
	_cedar_route_line(curve,Vector2(-105.5,14),Vector2(-105.5,36))
	_cedar_route_corner(curve,Vector2(-105.5,36),Vector2(-105.5,44.5),Vector2(-96,44.5))
	_cedar_route_line(curve,Vector2(-96,44.5),Vector2(-70,44.5))
	return curve

func _update_west_relay_indicator() -> void:
	if is_instance_valid(west_relay_indicator):
		var color := Color("#82d3ad") if west_relay_found else Color("#b36d39")
		west_relay_indicator.albedo_color = color
		west_relay_indicator.emission = color
		west_relay_indicator.emission_energy_multiplier = 0.65

func can_inspect_west_relay(point: Vector3,on_foot: bool) -> bool:
	return on_foot and observatory_record_found and WEST_RELAY_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-WEST_RELAY_LEVEL)<0.6 and point.distance_to(WEST_RELAY_CONSOLE)<1.9

func inspect_west_relay(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_west_relay(point,on_foot):
		return false
	west_relay_found = true
	west_relay_remaining = 15.0
	_update_west_relay_indicator()
	return true

func _build_southwood_rocks() -> void:
	# Hand-authored rock clusters frame an open clearing, never the trail.
	var random := RandomNumberGenerator.new()
	random.seed = 47048
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 36
	for i in range(36):
		var angle := float(i)*TAU/36.0
		var distance := 9.0+random.randf_range(0.0,5.0)
		var x := 30.0+cos(angle)*distance
		var z := 180.0+sin(angle)*distance
		if absf(x-30.0)<3.0:
			x += 5.0 if x>=30.0 else -5.0
		var size := Vector3(random.randf_range(0.8,2.4),random.randf_range(0.5,1.8),random.randf_range(0.8,2.2))
		var p := Vector3(x,southwood_height(x,z)+size.y*0.25,z)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),p))
	var node := MultiMeshInstance3D.new()
	node.name = "SouthwoodRocks"
	node.multimesh = group
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	southwood_rock_count = group.instance_count

func _post_wall(p: Vector3,s: Vector3) -> void:
	_box(p,s,"#77766d",true)
	post_wall_count += 1

func _build_listening_post() -> void:
	# A compact concrete monitoring station with a genuine entrance.
	_box(Vector3(30,0.025,180),Vector3(8,0.05,6),"#a5a29a")
	_post_wall(Vector3(30,1.35,183),Vector3(8,2.7,0.24))
	for x in [26.0,34.0]:
		_post_wall(Vector3(x,1.35,180),Vector3(0.24,2.7,6))
	for x in [27.5,32.5]:
		_post_wall(Vector3(x,1.35,177),Vector3(3.0,2.7,0.24))
	_post_wall(Vector3(30,2.55,177),Vector3(2,0.3,0.24))
	_box(Vector3(30,2.83,180),Vector3(8.5,0.26,6.5),"#454b4d")
	_box(Vector3(30,0.47,182.1),Vector3(2.4,0.94,0.70),"#454b4d",true)
	_box(Vector3(30,0.96,182.1),Vector3(2.35,0.08,0.78),"#292e31")
	_box(Vector3(29.5,1.17,182.34),Vector3(0.85,0.38,0.12),"#292e31")
	_box(Vector3(29.5,1.17,182.26),Vector3(0.70,0.27,0.04),"#36594e")
	for i in range(5):
		_box(Vector3(30.2+i*0.17,1.02,182.0),Vector3(0.08,0.05,0.10),"#b36d39")
	_box(Vector3(32.8,0.45,181.5),Vector3(0.75,0.9,0.75),"#655645",true)
	_box(Vector3(33,3.8,182),Vector3(0.09,2.0,0.09),"#676d70")
	_box(Vector3(33,4.55,182),Vector3(1.7,0.09,0.09),"#676d70")
	_box(Vector3(30,2.5,176.86),Vector3(3.1,0.34,0.08),"#454b4d")
	_sign_text("SOUTHWOOD LISTENING POST",Vector3(30,2.5,176.80),PI,0.006)

func can_read_post(point: Vector3,on_foot: bool) -> bool:
	return on_foot and Rect2(26.3,177.3,7.4,5.4).has_point(Vector2(point.x,point.z)) and point.distance_to(POST_PANEL)<1.9

func read_post(point: Vector3,on_foot: bool) -> bool:
	if not can_read_post(point,on_foot):
		return false
	post_discovered = true
	post_note_found = true
	post_remaining = 12.0
	return true

func _shelter_wall(p: Vector3,s: Vector3) -> void:
	_box(p,s,"#454b4d",true)
	shelter_wall_count += 1

func _build_shelter() -> void:
	# Earth-covered surface shelter. Floor remains at existing ground elevation,
	# so it does not require stacked underground save/raycast support.
	_box(Vector3(-12,0.014,164),Vector3(24,0.028,3),"#8c8370")
	_box(Vector3(-24,0.015,169),Vector3(2.4,0.03,10),"#8c8370")
	_box(Vector3(-24,0.025,180),Vector3(10,0.05,14),"#a5a29a")
	_shelter_wall(Vector3(-29,1.35,180),Vector3(0.35,2.7,14))
	_shelter_wall(Vector3(-19,1.35,180),Vector3(0.35,2.7,14))
	_shelter_wall(Vector3(-24,1.35,187),Vector3(10,2.7,0.35))
	for x in [-27.1,-20.9]:
		_shelter_wall(Vector3(x,1.35,173),Vector3(3.8,2.7,0.35))
	_shelter_wall(Vector3(-24,2.55,173),Vector3(2.4,0.3,0.35))
	# Offset internal baffle creates a bent, walkable route.
	_shelter_wall(Vector3(-25.5,1.35,178),Vector3(6.7,2.7,0.3))
	_shelter_wall(Vector3(-22.5,1.35,182),Vector3(6.7,2.7,0.3))
	_shelter_wall(Vector3(-24,2.85,180),Vector3(10.5,0.3,14.5))
	_box(Vector3(-24,3.10,180),Vector3(10.8,0.20,14.8),"#59644b")
	# Low earth banks outside the structure, not inside the passage.
	for side in [-1.0,1.0]:
		_box(Vector3(-24+side*5.8,1.15,180),Vector3(2.1,2.3,14.2),"#59644b",true)
	_box(Vector3(-24,2.35,172.77),Vector3(3.2,0.23,0.08),"#676d70")
	_sign_text("SHELTER 07",Vector3(-24,2.35,172.71),PI,0.006)
	_box(Vector3(-27.2,0.45,185.8),Vector3(1.0,0.9,0.75),"#655645",true)
	_box(Vector3(-25.6,0.35,185.8),Vector3(0.9,0.7,0.7),"#655645",true)

func _cellar_surface(node_name: String, a: Vector3,b: Vector3,c: Vector3,d: Vector3, color: String = "#77766d") -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color(color)))
	for vertex in [a,b,c,b,d,c]:
		surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	return node

func _build_cellar() -> void:
	# Separate physical entrance near Shelter 07; no teleport.
	# The ramp descends three meters over eight meters.
	cellar_ramp = _cellar_surface("CellarRamp",Vector3(-16,0,176),Vector3(-6,0,176),Vector3(-16,-3,184),Vector3(-6,-3,184))
	cellar_floor = _cellar_surface("CellarFloor",Vector3(-16,-3,184),Vector3(-6,-3,184),Vector3(-16,-3,194),Vector3(-6,-3,194))
	_box(Vector3(-15.85,-1.3,185),Vector3(0.30,3.8,18),"#454b4d",true)
	# East wall aperture from z=190 to 192 connects to the hidden corridor.
	_box(Vector3(-6.15,-1.3,183),Vector3(0.30,3.8,14),"#454b4d",true)
	_box(Vector3(-6.15,-1.3,193),Vector3(0.30,3.8,2),"#454b4d",true)
	_box(Vector3(-6.15,-0.18,191),Vector3(0.30,0.36,2),"#454b4d",true)
	_box(Vector3(-11,-1.5,193.85),Vector3(10,3.0,0.3),"#454b4d",true)
	_box(Vector3(-11,-0.12,189),Vector3(10,0.24,10),"#454b4d",true)
	# Vehicle-only perimeter; pedestrians can enter the ramp.
	for entry in [[Vector3(-11,0.5,176),Vector3(10,1,0.15)],[Vector3(-16,0.5,185),Vector3(0.15,1,18)],[Vector3(-6,0.5,185),Vector3(0.15,1,18)],[Vector3(-11,0.5,194),Vector3(10,1,0.15)]]:
		var barrier := StaticBody3D.new()
		barrier.collision_layer = 8
		barrier.position = entry[0]
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = entry[1]
		collider.shape = shape
		barrier.add_child(collider)
		add_child(barrier)
	_box(Vector3(-14,-2.5,192),Vector3(1.3,1.0,0.9),"#655645",true)
	# Partition the existing chamber into an access corridor and radio room.
	for x in [-13.8,-8.2]:
		_box(Vector3(x,-1.56,189),Vector3(3.8,2.88,0.22),"#454b4d",true)
	_box(Vector3(-11,-0.41,189),Vector3(1.8,0.58,0.22),"#454b4d",true)
	var leaf := _box(CELLAR_DOOR_CENTER,Vector3(1.78,2.30,0.18),"#676d70",true)
	cellar_door = leaf.get_parent() as Node3D
	cellar_door.name = "CellarSecurityDoor"
	cellar_door_body = cellar_door.get_child(1) as StaticBody3D
	for side in [-1.0,1.0]:
		var handle := MeshInstance3D.new()
		var handle_mesh := BoxMesh.new()
		handle_mesh.size = Vector3(0.23,0.08,0.10)
		handle_mesh.material = world._material(Color("#292e31"))
		handle.mesh = handle_mesh
		handle.position = Vector3(-0.65,-0.1,side*0.14)
		cellar_door.add_child(handle)
	_sign_text("RADIO ROOM",Vector3(-11,-0.48,188.87),PI,0.005)
	cellar_door_audio = AudioStreamPlayer3D.new()
	cellar_door_audio.name = "SecurityDoorAudio"
	cellar_door_audio.position = CELLAR_DOOR_CENTER
	cellar_door_audio.stream = _make_cellar_door_sound()
	cellar_door_audio.unit_size = 2.0
	cellar_door_audio.max_distance = 13.0
	cellar_door_audio.volume_db = -12.0
	add_child(cellar_door_audio)
	# Two static, shadow-free lights: limited cost and no power-management chore.
	for fixture in [Vector3(-11,-0.36,186.1),Vector3(-11,-0.36,191.2)]:
		_box(fixture,Vector3(0.50,0.17,0.24),"#454b4d")
		var lens := MeshInstance3D.new()
		var lens_mesh := BoxMesh.new()
		lens_mesh.size = Vector3(0.36,0.07,0.15)
		var lens_mat := StandardMaterial3D.new()
		lens_mat.albedo_color = Color("#d77c39")
		lens_mat.emission_enabled = true
		lens_mat.emission = Color("#ff9a51")
		lens_mat.emission_energy_multiplier = 0.7
		lens_mesh.material = lens_mat
		lens.mesh = lens_mesh
		lens.position = fixture-Vector3(0,0.10,0)
		add_child(lens)
		var lamp := OmniLight3D.new()
		lamp.position = fixture-Vector3(0,0.25,0)
		lamp.light_color = Color("#ffab72")
		lamp.light_energy = 0.28
		lamp.omni_range = 4.0
		lamp.shadow_enabled = false
		add_child(lamp)
		cellar_emergency_lights.append(lamp)
	# Workbench, original transmitter, dials, cable and stored equipment.
	_box(Vector3(-9,-2.28,192),Vector3(2.6,0.14,0.85),"#655645",true)
	for x in [-10.1,-7.9]:
		_box(Vector3(x,-2.65,192),Vector3(0.16,0.70,0.65),"#676d70",true)
	_box(CELLAR_TRANSMITTER,Vector3(0.80,0.32,0.42),"#292e31")
	_box(Vector3(-9.13,-2.02,191.78),Vector3(0.36,0.13,0.025),"#36594e")
	for x in [-8.85,-8.70]:
		_box(Vector3(x,-2.04,191.77),Vector3(0.08,0.08,0.05),"#b36d39")
	_box(Vector3(-9.3,-1.69,192.1),Vector3(0.035,0.50,0.035),"#676d70")
	_box(Vector3(-9.8,-2.19,192.1),Vector3(0.65,0.035,0.04),"#292e31")
	for y in [-2.7,-2.1,-1.5]:
		_box(Vector3(-15.35,y,190),Vector3(0.65,0.09,2.1),"#676d70",true)
	_box(Vector3(-15.35,-2.48,189.5),Vector3(0.45,0.38,0.5),"#655645")
	_box(Vector3(-15.4,1.4,175.6),Vector3(0.10,2.8,0.10),"#676d70")
	_sign_text("LOWER ACCESS",Vector3(-15.4,2.5,175.5),PI,0.006)

func _build_archive() -> void:
	# Continuous physical floor under a covered cutout. The narrow passage
	# connects the existing radio room to the east-side archive, without teleport.
	_cellar_surface("ArchiveFloor",Vector3(-6,-3,186),Vector3(10,-3,186),Vector3(-6,-3,194),Vector3(10,-3,194))
	_box(Vector3(2,-0.12,190),Vector3(16,0.24,8),"#454b4d",true)
	_box(Vector3(2,0.035,190),Vector3(16,0.07,8),"#59644b")
	for z in [186.15,193.85]:
		_box(Vector3(2,-1.5,z),Vector3(16,3,0.30),"#454b4d",true)
	_box(Vector3(9.85,-1.5,190),Vector3(0.30,3,8),"#454b4d",true)
	# Passage north/south walls enclose unused voids beneath the roof.
	for z in [189.85,192.15]:
		_box(Vector3(-3,-1.5,z),Vector3(6,3,0.30),"#454b4d",true)
	for z in [188,193]:
		var extent := 4.0 if z==188 else 2.0
		_box(Vector3(0,-1.5,z),Vector3(0.30,3,extent),"#454b4d",true)
	# Concealed concrete-faced sliding panel, with physical leaf collision.
	var panel_mesh := _box(ARCHIVE_PANEL_CENTER,Vector3(0.18,2.88,1.98),"#454b4d",true)
	archive_panel = panel_mesh.get_parent() as Node3D
	archive_panel.name = "ArchiveSecretPanel"
	archive_panel_body = archive_panel.get_child(1) as StaticBody3D
	for side in [-1.0,1.0]:
		_box(Vector3(-5.85+side*0.25,-1.65,189.65),Vector3(0.10,0.22,0.19),"#676d70")
		_box(Vector3(-5.85+side*0.31,-1.65,189.65),Vector3(0.03,0.08,0.08),"#b36d39")
	# A desk and paper file with shelving away from the access path.
	_box(Vector3(7.5,-2.23,192),Vector3(2.4,0.14,0.85),"#655645",true)
	for x in [6.5,8.5]:
		_box(Vector3(x,-2.65,192),Vector3(0.12,0.70,0.65),"#676d70",true)
	_box(ARCHIVE_DOCUMENT,Vector3(0.32,0.035,0.42),"#e0d6b7")
	for y in [-2.7,-2.05,-1.4]:
		_box(Vector3(9.3,y,188.5),Vector3(0.65,0.09,2.1),"#676d70",true)
		for z in [188.0,188.7,189.3]:
			_box(Vector3(9.3,y+0.20,z),Vector3(0.38,0.32,0.30),"#87715a")
	_box(Vector3(2,-2.55,187),Vector3(0.9,0.9,0.8),"#655645",true)
	# A small warm emergency fixture makes the document visible without chores.
	var lamp := OmniLight3D.new()
	lamp.name = "ArchiveEmergencyLight"
	lamp.position = Vector3(6,-0.5,190)
	lamp.light_color = Color("#ffb178")
	lamp.light_energy = 0.35
	lamp.omni_range = 5.0
	lamp.shadow_enabled = false
	add_child(lamp)
	# Vehicle-only perimeter; roof remains accessible on foot.
	for entry in [[Vector3(2,0.5,186),Vector3(16,1,0.15)],[Vector3(2,0.5,194),Vector3(16,1,0.15)],[Vector3(10,0.5,190),Vector3(0.15,1,8)]]:
		var barrier := StaticBody3D.new()
		barrier.collision_layer = 8
		barrier.position = entry[0]
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = entry[1]
		collider.shape = shape
		barrier.add_child(collider)
		add_child(barrier)

func set_archive_panel_open(open: bool) -> void:
	archive_panel_open = open
	if is_instance_valid(archive_panel):
		archive_panel.position = ARCHIVE_PANEL_CENTER + (Vector3(0,0,2.15) if open else Vector3.ZERO)

func can_open_archive_panel(point: Vector3,on_foot: bool) -> bool:
	return on_foot and not archive_panel_open and point.y < -2.5 and absf(point.x-ARCHIVE_PANEL_CENTER.x)<1.6 and absf(point.z-ARCHIVE_PANEL_CENTER.z)<1.5

func open_archive_panel(point: Vector3,on_foot: bool) -> bool:
	if not can_open_archive_panel(point,on_foot):
		return false
	set_archive_panel_open(true)
	return true

func journal_entries() -> Array[String]:
	var entries: Array[String] = []
	if ranger_note_found:
		entries.append(RANGER_NOTE_TEXT)
	if relay_note_found:
		entries.append(RELAY_TEXT)
	if post_note_found:
		entries.append(POST_TEXT)
	if cellar_note_found:
		entries.append(CELLAR_TEXT)
	if archive_note_found:
		entries.append(ARCHIVE_TEXT)
	if cave_note_found:
		entries.append(ROCK_CAVE_TEXT)
	if quarry_report_found:
		entries.append(QUARRY_REPORT_TEXT)
	if pump_receiver_found:
		entries.append(PUMP_RECEIVER_TEXT)
	if mine_report_found:
		entries.append(MINE_REPORT_TEXT)
	if signal_record_found:
		entries.append(SIGNAL_RECORD_TEXT)
	if signal_event_done:
		entries.append(SIGNAL_EVENT_TEXT)
	if observatory_record_found:
		entries.append(OBSERVATORY_RECORD_TEXT)
	if west_relay_found:
		entries.append(WEST_RELAY_TEXT)
	if valley_camp_found:
		entries.append(VALLEY_CAMP_TEXT)
	if waterworks_record_found:
		entries.append(WATERWORKS_TEXT)
	if reservoir_record_found:
		entries.append(RESERVOIR_RECORD_TEXT)
	if dam_access_found:
		entries.append(DAM_ACCESS_TEXT)
	if research_analysis_done:
		entries.append(RESEARCH_RECORD_TEXT)
	return entries

func underground_contains(point: Vector2, margin: float = 0.0) -> bool:
	return research_contains(point,margin) or CELLAR_CUTOUT.grow(margin).has_point(point) or ARCHIVE_CUTOUT.grow(margin).has_point(point) or QUARRY_TUNNEL_CUTOUT.grow(margin).has_point(point) or MINE_GALLERY_CUTOUT.grow(margin).has_point(point) or MINE_TECH_CUTOUT.grow(margin).has_point(point) or SIGNAL_CHAMBER_CUTOUT.grow(margin).has_point(point)

func can_read_archive(point: Vector3,on_foot: bool) -> bool:
	return on_foot and point.y < -2.5 and ARCHIVE_CUTOUT.has_point(Vector2(point.x,point.z)) and point.distance_to(ARCHIVE_DOCUMENT)<1.9

func read_archive(point: Vector3,on_foot: bool) -> bool:
	if not can_read_archive(point,on_foot):
		return false
	archive_note_found = true
	archive_remaining = 12.0
	return true

func set_cellar_door_open(open: bool) -> void:
	# Save restoration is immediate and silent.
	cellar_door_open = open
	cellar_door_progress = 1.0 if open else 0.0
	if is_instance_valid(cellar_door_audio):
		cellar_door_audio.stop()
	_apply_cellar_door_pose()

func _apply_cellar_door_pose() -> void:
	if is_instance_valid(cellar_door):
		cellar_door.position = CELLAR_DOOR_CENTER + Vector3(2.0*smoothstep(0.0,1.0,cellar_door_progress),0,0)

func advance_cellar_door(delta: float) -> void:
	if cellar_door_open and cellar_door_progress < 1.0:
		cellar_door_progress = minf(1.0,cellar_door_progress+maxf(delta,0.0)/CELLAR_DOOR_DURATION)
		_apply_cellar_door_pose()

func _make_cellar_door_sound() -> AudioStreamWAV:
	# Original synthesized metal rumble and two latch transients.
	var random := RandomNumberGenerator.new()
	random.seed = 707049
	var samples := PackedByteArray()
	var count := roundi(22050.0*CELLAR_DOOR_DURATION)
	samples.resize(count*2)
	var filtered := 0.0
	for i in range(count):
		var t := float(i)/22050.0
		filtered = lerpf(filtered,random.randf_range(-1.0,1.0),0.16)
		var envelope := sin(PI*clampf(t/CELLAR_DOOR_DURATION,0.0,1.0))
		var latch := exp(-t*48.0)*sin(TAU*170.0*t)
		var end_t := maxf(0.0,t-1.0)
		var end_latch := exp(-end_t*35.0)*sin(TAU*115.0*end_t) if t>=1.0 else 0.0
		var value := (filtered*0.52+sin(TAU*57.0*t)*0.14)*envelope+latch*0.22+end_latch*0.25
		samples.encode_s16(i*2,roundi(clampf(value,-1.0,1.0)*24000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = samples
	return stream

func can_open_cellar_door(point: Vector3,on_foot: bool) -> bool:
	return on_foot and not cellar_door_open and point.y < -2.5 and absf(point.x-CELLAR_DOOR_CENTER.x)<1.5 and absf(point.z-CELLAR_DOOR_CENTER.z)<1.5

func open_cellar_door(point: Vector3,on_foot: bool) -> bool:
	if not can_open_cellar_door(point,on_foot):
		return false
	cellar_door_open = true
	if is_instance_valid(cellar_door_audio):
		cellar_door_audio.play()
	return true

func can_read_cellar(point: Vector3,on_foot: bool) -> bool:
	return on_foot and point.y < -2.5 and CELLAR_CUTOUT.has_point(Vector2(point.x,point.z)) and point.distance_to(CELLAR_TRANSMITTER)<1.9

func read_cellar(point: Vector3,on_foot: bool) -> bool:
	if not can_read_cellar(point,on_foot):
		return false
	cellar_note_found = true
	cellar_remaining = 12.0
	return true

func contains_position(p: Vector3) -> bool:
	return (absf(p.x)<=78.0 and p.z>=49.0 and p.z<=398.0) or (p.x>=-138.0 and p.x< -78.0 and p.z>=2.0 and p.z<=398.0)
