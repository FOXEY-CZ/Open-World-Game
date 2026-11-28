extends Node3D
## Flat, continuous authored extension. World coordinates remain compatible with old saves.
const SOUTH_END := 400.0
const WIDTH := 160.0
const AREA := 99200.0
var world
var small_visual_details: Array[MeshInstance3D] = []
var detail_view_distance := 140.0
var landmark_names := ["Pineway Service","Alder Farm","Pineway Rest Area","Old Pine Ranger Station","Old Pine Relay","Southwood Listening Post","Southwood Shelter","Southwood Lookout","Southwood Rock Shelter","Abandoned Quarry","Old Pumping Station","Lower Quarry Access","Old Mine Gallery","Sealed Signal Chamber","Northstar Highlands","Northstar Observatory","Western Ridge Relay","Westwind Lookout","Northern Valley","Valley General Store","Greywater Reservoir","Greywater Dam Facility","Blackpine Forest","Blackpine Service Station","Ashfall Rail Depot","Cinder Junction","Cinder Transfer Tunnel","Emberwatch Highlands","Emberwatch Relay","Emberwatch Lookout","Meridian Array","Meridian Control Center","Silvercrest Pass"]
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
const WEST_LOOKOUT := Rect2(-118,332,12,8)
const WEST_LOOKOUT_LEVEL := 12.0
const WEST_FOOTPATH := Rect2(-114,340,4,36)
const WEST_ARCHIVE := Vector3(-125.2,12.48,371.1)
const WEST_ARCHIVE_TEXT := "Relay maintenance archive: Follow the old service road into Northern Valley. The forwarding station is listed as inactive, despite the continuing transmissions."
var west_archive_found := false
var west_archive_remaining := 0.0
var west_lookout_seen := false
var west_forest_count := 0
var west_lookout_rail_count := 0
var west_wind: AudioStreamPlayer3D
const SILVERCREST_SITE := Rect2(-140,-320,60,80)
const SILVERCREST_REST := Rect2(-116,-291,25,10)
const SILVERCREST_LEVEL := 14.0
var silvercrest_seen := false
var silvercrest_tree_count := 0
var silvercrest_rock_count := 0
var silvercrest_marker_count := 0
const MERIDIAN_SITE := Rect2(-140,-240,60,80)
const MERIDIAN_YARD := Rect2(-119,-232,37,62)
const MERIDIAN_CONTROL_SITE := Rect2(-117,-230,14,10)
const MERIDIAN_LEVEL := 13.0
var meridian_seen := false
var meridian_dish_count := 0
var meridian_wall_count := 0
const MERIDIAN_TERMINAL := Vector3(-104.33,14.55,-225)
const MERIDIAN_ACTIVATION_DURATION := 6.0
const MERIDIAN_RETURN_TEXT := "Meridian return channel: The signal is not a warning from another person. It is a recording of a journey you have not made yet. The return coordinates point to a place beyond the mapped roads."
var meridian_activated := false
var meridian_activation_running := false
var meridian_activation_elapsed := 0.0
var meridian_return_remaining := 0.0
var meridian_terminal_material: StandardMaterial3D
var meridian_activation_audio: AudioStreamPlayer3D
var meridian_dish_audio: AudioStreamPlayer3D
var meridian_dish_pivots: Array[Node3D] = []
var meridian_dish_rest_tilts: Array[float] = []
var meridian_equipment_count := 0
var meridian_server_count := 0
var meridian_cable_count := 0
var meridian_terminal_display: MeshInstance3D
var meridian_lab_lights: Array[OmniLight3D] = []
var meridian_dish_meshes: Array[MeshInstance3D] = []
const EMBERWATCH_SITE := Rect2(-140,-160,60,80)
const EMBERWATCH_RELAY_SITE := Rect2(-111,-143,12,10)
const EMBERWATCH_LEVEL := 12.0
const EMBERWATCH_FOOTPATH := Rect2(-116,-150,2,40)
const EMBERWATCH_LOOKOUT := Rect2(-120,-156,8,6)
const EMBERWATCH_LOOKOUT_LEVEL := 12.5
var emberwatch_nature_sites: Array[Vector2] = []
var emberwatch_detail_count := 0
var emberwatch_lookout_rail_count := 0
var emberwatch_wind: AudioStreamPlayer3D
var emberwatch_seen := false
var emberwatch_rock_count := 0
var emberwatch_tree_count := 0
var emberwatch_mast: MeshInstance3D
var emberwatch_wall_count := 0
var emberwatch_equipment_count := 0
var emberwatch_cable_count := 0
var emberwatch_console_display: MeshInstance3D
var emberwatch_interior_lights: Array[OmniLight3D] = []
const EMBERWATCH_CONSOLE := Vector3(-100.27,13.45,-138)
const EMBERWATCH_SEQUENCE_DURATION := 4.0
const EMBERWATCH_TRANSMISSION_TEXT := "Emberwatch decoded transmission: The repeaters were built to record signals from a future date. The last transmission carries your own call sign. A return channel is still open at Meridian Array."
var emberwatch_transmission_found := false
var emberwatch_sequence_running := false
var emberwatch_sequence_elapsed := 0.0
var emberwatch_transmission_remaining := 0.0
var emberwatch_console_material: StandardMaterial3D
var emberwatch_sequence_audio: AudioStreamPlayer3D
const CINDER_SITE := Rect2(-140,-80,60,80)
const CINDER_PORTAL_SITE := Rect2(-115,-70,18,14)
const CINDER_LEVEL := 4.8
var cinder_seen := false
var cinder_track_count := 0
var cinder_sleeper_count := 0
var cinder_rock_count := 0
var cinder_portal_door: MeshInstance3D
const CINDER_TUNNEL_SITE := Rect2(-109.3,-77.0,6.6,15.9)
const CINDER_GATE_CENTER := Vector3(-106,6.9,-61.1)
const CINDER_GATE_DURATION := 1.6
const CINDER_FACILITY_SITE := Rect2(-118,-77,8.4,9)
const CINDER_CARGO_RECORD := Vector3(-116.9,5.75,-73.5)
const CINDER_CARGO_TEXT := "Cinder cargo record: The crates contain signal repeaters, not ore. The final unit was never delivered. Its destination is listed as the abandoned Emberwatch relay."
var cinder_cargo_found := false
var cinder_cargo_remaining := 0.0
var cinder_cargo_indicator: StandardMaterial3D
var cinder_facility_light: OmniLight3D
var cinder_crate_count := 0
var cinder_transfer_count := 0
var cinder_gate_open := false
var cinder_gate_progress := 0.0
var cinder_gate_pivots: Array[Node3D] = []
var cinder_gate_bodies: Array[StaticBody3D] = []
var cinder_gate_audio: AudioStreamPlayer3D
var cinder_tunnel_lights: Array[OmniLight3D] = []
var cinder_tunnel_sleeper_count := 0
const ASHFALL_SITE := Rect2(-140,0,60,80)
const ASHFALL_YARD := Rect2(-120,10,38,56)
const ASHFALL_DEPOT_SITE := Rect2(-118,20,12,22)
const ASHFALL_LEVEL := 4.4
const ASHFALL_ARCHIVE := Vector3(-108.05,5.48,31)
const ASHFALL_ARCHIVE_TEXT := "Ashfall freight archive: The cargo was never unloaded here. The original manifest identifies a sealed transfer tunnel at Cinder Junction. The midnight signal marks a route, not a train."
var ashfall_archive_found := false
var ashfall_archive_remaining := 0.0
var ashfall_archive_indicator: StandardMaterial3D
var ashfall_seen := false
var ashfall_track_count := 0
var ashfall_sleeper_count := 0
var ashfall_wagon_count := 0
var ashfall_wall_count := 0
var ashfall_container_count := 0
var ashfall_signal_count := 0
var ashfall_fence_count := 0
var ashfall_night_lights: Array[OmniLight3D] = []
var ashfall_lamp_material: StandardMaterial3D
var ashfall_beacon_material: StandardMaterial3D
var ashfall_beacon_active := false
var ashfall_ambient_audio: AudioStreamPlayer3D
var ashfall_metal_audio: AudioStreamPlayer3D
var ashfall_metal_timer := 8.0
var ashfall_loading_platform: MeshInstance3D
var ashfall_loading_ramp: MeshInstance3D
const BLACKPINE_SITE := Rect2(-140,80,60,80)
const BLACKPINE_STATION_SITE := Rect2(-110,104,12,10)
const BLACKPINE_STATION_LEVEL := 4.2
const BLACKPINE_RECEIVER := Vector3(-99.75,5.25,109)
const BLACKPINE_TRANSMISSION_TEXT := "Blackpine transmission: Archive recovered. The last delivery was diverted to the abandoned Ashfall rail depot. Do not follow the lights after midnight."
var blackpine_transmission_found := false
var blackpine_transmission_remaining := 0.0
var blackpine_receiver_indicator: StandardMaterial3D
var blackpine_receiver_audio: AudioStreamPlayer3D
var blackpine_seen := false
const BLACKPINE_FOOTPATH := Rect2(-116,108,2,42)
var blackpine_tree_count := 0
var blackpine_tree_sites: Array[Vector2] = []
var blackpine_detail_count := 0
var blackpine_wind: AudioStreamPlayer3D
var blackpine_bird: AudioStreamPlayer3D
var blackpine_bird_timer := 5.0
var blackpine_wall_count := 0
var blackpine_equipment_count := 0
var blackpine_cable_count := 0
var blackpine_station_light: OmniLight3D
const GREYWATER_SITE := Rect2(-140,160,60,80)
const GREYWATER_BASIN := Rect2(-116,172,30,48)
const GREYWATER_WATER_LEVEL := 1.15
const GREYWATER_FACILITY_SITE := Rect2(-111,226,12,8)
const GREYWATER_FACILITY_LEVEL := 2.8
const GREYWATER_CONSOLE := Vector3(-100.93,4.15,230)
const GREYWATER_SIGNAL_TEXT := "Greywater control log: The reservoir was never the source. A buried cable carries the signal to the decommissioned Blackpine service station beyond the northern shore."
var greywater_signal_found := false
var greywater_signal_remaining := 0.0
var greywater_signal_indicator: StandardMaterial3D
var greywater_facility_wall_count := 0
var greywater_facility_equipment_count := 0
var greywater_facility_light: OmniLight3D
var greywater_seen := false
var greywater_water: MeshInstance3D
var greywater_dam: MeshInstance3D
var greywater_rail_count := 0
var greywater_tree_count := 0
var greywater_rock_count := 0
var greywater_shrub_count := 0
const NORTH_VALLEY_SITE := Rect2(-140,240,60,80)
const NORTH_STATION_SITE := Rect2(-114,254,16,14)
const NORTH_STATION_LEVEL := 3.2
const NORTH_STATION_CONSOLE := Vector3(-106.3,4.38,257.02)
const NORTH_STATION_TEXT := "Forwarding station: The carrier signal is live. A second transmission originates from the abandoned Greywater reservoir north of the valley."
var north_station_found := false
var north_station_remaining := 0.0
var north_station_indicator: StandardMaterial3D
var north_valley_seen := false
var north_valley_rock_count := 0
var north_valley_house_count := 0
var north_station_wall_count := 0
const VALLEY_STORE_SITE := Rect2(-110,271,8,6)
const VALLEY_STORE_LEVEL := 4.4
const VALLEY_STORE_APRON := Rect2(-116,270,6,8)
var valley_store_wall_count := 0
var valley_garden_count := 0
var valley_lamp_count := 0
var valley_bus_stop: MeshInstance3D
var valley_street_detail_count := 0
var valley_tree_count := 0
var valley_station_detail_count := 0
var valley_bird: AudioStreamPlayer3D
var valley_bird_timer := 6.0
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
	for x in [-79.5,79.5]:
		box.call(Vector3(x,1.8,185),Vector3(0.25,3.8,271),Color("#70746a"),true)
	_service_stop()
	_farm()
	_rest_area()
	_build_trees()
	_service_details()
	_farm_details()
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
	_build_western_details()
	_build_northern_valley()
	_build_valley_settlement()
	_build_valley_life_details()
	_build_valley_landscape_details()
	_build_greywater_reservoir()
	_build_greywater_facility()
	_build_greywater_nature()
	_build_blackpine()
	_build_blackpine_atmosphere()
	_build_blackpine_station_details()
	_build_ashfall()
	_build_ashfall_industrial_details()
	_build_ashfall_nightfall()
	_build_ashfall_archive()
	_build_cinder()
	_build_cinder_transfer_tunnel()
	_build_cinder_facility()
	_build_emberwatch()
	_build_emberwatch_atmosphere()
	_build_emberwatch_relay_interior()
	_build_emberwatch_sequence()
	_build_meridian()
	_build_meridian_research_center()
	_build_meridian_activation()
	_build_silvercrest()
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
	var instance: MeshInstance3D = world._box(p,s,Color(c),solid)
	# Only small non-colliding decoration: never terrain, walls, solid furniture or roads.
	if not solid and maxf(s.x,maxf(s.y,s.z))<=1.5:
		small_visual_details.append(instance)
		_apply_small_detail_budget(instance,2)
	return instance

func driving_surface_at(point: Vector2) -> String:
	# Latest overlays take precedence; road network remains authoritative.
	if world.road_network.is_road(point):
		return "asphalt"
	if SILVERCREST_SITE.has_point(point):
		return "gravel" if absf(point.x-silvercrest_road_x(point.y))<=3.0 or Rect2(-132,-291,41,10).has_point(point) else "grass"
	if MERIDIAN_SITE.has_point(point) and (absf(point.x-meridian_road_x(point.y))<=3.0 or MERIDIAN_YARD.has_point(point) or Rect2(-134,-227,17,4).has_point(point)):
		return "gravel"
	if EMBERWATCH_SITE.has_point(point) and (absf(point.x-emberwatch_road_x(point.y))<=3.0 or Rect2(-132,-140,21,4).has_point(point) or EMBERWATCH_LOOKOUT.has_point(point)):
		return "gravel"
	if EMBERWATCH_FOOTPATH.has_point(point):
		return "soil"
	if CINDER_SITE.has_point(point) and (absf(point.x-cinder_road_x(point.y))<=3.0 or Rect2(-126,-58,28,8).has_point(point)):
		return "gravel"
	if ASHFALL_SITE.has_point(point) and (ASHFALL_YARD.has_point(point) or absf(point.x-ashfall_road_x(point.y))<=3.0):
		return "gravel"
	if BLACKPINE_SITE.has_point(point) and absf(point.x-blackpine_road_x(point.y))<=3.0:
		return "gravel"
	if GREYWATER_SITE.has_point(point) and absf(point.x-greywater_road_x(point.y))<=3.0:
		return "gravel"
	if VALLEY_STORE_APRON.has_point(point):
		return "asphalt"
	if point.x< -80.0 and point.y>=240.0 and point.y<=320.0 and absf(point.x-north_valley_road_x(point.y))<=3.0:
		return "asphalt" if point.y>=270.0 and point.y<=294.0 else "gravel"
	if point.x< -80.0 and point.y>=320.0 and point.y<=372.0 and absf(point.x-north_ridge_access_x(point.y))<=3.0:
		return "gravel"
	if point.x>=-130.0 and point.x<=highland_road_x(360.0)+2.0 and absf(point.y-west_ridge_trail_z(point.x))<=3.0:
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
	return "grass" if point.y>=49.0 or MERIDIAN_SITE.has_point(point) or EMBERWATCH_SITE.has_point(point) or CINDER_SITE.has_point(point) or ASHFALL_SITE.has_point(point) else "asphalt"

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

func _service_stop() -> void:
	# Two access lanes and paved forecourt, without curb steps.
	_box(Vector3(21,0.011,80),Vector3(32,0.022,28),"#626360")
	for z in [69.0,91.0]:
		_box(Vector3(4.5,0.011,z),Vector3(4,0.022,6),"#626360")
	_box(Vector3(27,1.85,82),Vector3(15,3.7,8),"#d0c8b7",true)
	_box(Vector3(27,3.85,82),Vector3(15.6,0.30,8.5),"#3d4247")
	_box(Vector3(27,3.05,77.92),Vector3(14.5,0.65,0.16),"#36594e")
	_sign_text("PINEWAY SERVICE",Vector3(27,3.05,77.81),PI,0.011)
	for x in [22.0,31.0]:
		world._window_z(Vector3(x,1.75,77.98),-1,Color("#dedad1"))
	_box(Vector3(27,1.04,77.91),Vector3(1.7,2.08,0.12),"#43555f")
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
	# Original roadside price board; intentionally no currency or prices yet.
	_box(Vector3(6.6,1.65,64),Vector3(0.20,3.3,0.22),"#424b48",true)
	_box(Vector3(6.6,2.65,64),Vector3(1.7,1.2,0.20),"#36594e")
	_sign_text("PINEWAY",Vector3(6.6,2.88,63.89),PI,0.007)
	_sign_text("SERVICE",Vector3(6.6,2.45,63.89),PI,0.007)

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
	advance_cinder_gate(delta)
	advance_signal_event(delta)
	observatory_record_remaining = maxf(0.0,observatory_record_remaining-delta)
	west_relay_remaining = maxf(0.0,west_relay_remaining-delta)
	west_archive_remaining = maxf(0.0,west_archive_remaining-delta)
	north_station_remaining = maxf(0.0,north_station_remaining-delta)
	greywater_signal_remaining = maxf(0.0,greywater_signal_remaining-delta)
	blackpine_transmission_remaining = maxf(0.0,blackpine_transmission_remaining-delta)
	ashfall_archive_remaining = maxf(0.0,ashfall_archive_remaining-delta)
	cinder_cargo_remaining = maxf(0.0,cinder_cargo_remaining-delta)
	advance_emberwatch_sequence(delta)
	advance_meridian_activation(delta)
	_update_west_wind(point,on_foot)
	_update_valley_bird(delta,point,on_foot)
	_update_blackpine_audio(delta,point,on_foot)
	_update_emberwatch_audio(point,on_foot)
	_update_ashfall_nightfall(delta,point,on_foot,world.world_clock.daylight,world.world_clock.hour)
	if not silvercrest_seen and on_foot and SILVERCREST_SITE.has_point(Vector2(point.x,point.z)) and point.z< -244.0:
		silvercrest_seen = true
		discovery_name = "Silvercrest Pass"
		discovery_remaining = 5.0
	if not meridian_seen and on_foot and MERIDIAN_SITE.has_point(Vector2(point.x,point.z)) and point.z< -164.0:
		meridian_seen = true
		discovery_name = "Meridian Array"
		discovery_remaining = 5.0
	if not emberwatch_seen and on_foot and EMBERWATCH_SITE.has_point(Vector2(point.x,point.z)) and point.z< -84.0:
		emberwatch_seen = true
		discovery_name = "Emberwatch Highlands"
		discovery_remaining = 5.0
	if not cinder_seen and on_foot and CINDER_SITE.has_point(Vector2(point.x,point.z)) and point.z< -4.0:
		cinder_seen = true
		discovery_name = "Cinder Junction"
		discovery_remaining = 5.0
	if not ashfall_seen and on_foot and ASHFALL_SITE.has_point(Vector2(point.x,point.z)) and point.z<76.0:
		ashfall_seen = true
		discovery_name = "Ashfall Rail Depot"
		discovery_remaining = 5.0
	if not blackpine_seen and on_foot and BLACKPINE_SITE.has_point(Vector2(point.x,point.z)) and point.z<156.0:
		blackpine_seen = true
		discovery_name = "Blackpine Forest"
		discovery_remaining = 5.0
	if not greywater_seen and on_foot and GREYWATER_SITE.has_point(Vector2(point.x,point.z)) and point.z<236.0:
		greywater_seen = true
		discovery_name = "Greywater Reservoir"
		discovery_remaining = 5.0
	if not north_valley_seen and on_foot and NORTH_VALLEY_SITE.has_point(Vector2(point.x,point.z)) and point.z<316.0:
		north_valley_seen = true
		discovery_name = "Northern Valley"
		discovery_remaining = 5.0
	if not west_lookout_seen and on_foot and WEST_LOOKOUT.has_point(Vector2(point.x,point.z)) and absf(point.y-WEST_LOOKOUT_LEVEL)<0.6:
		west_lookout_seen = true
		discovery_name = "Westwind Lookout"
		discovery_remaining = 5.0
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

func restore_exploration(discovered: bool, note_found: bool, relay_seen: bool = false, relay_read: bool = false, post_seen: bool = false, post_read: bool = false, cellar_read: bool = false, door_open: bool = false, archive_read: bool = false, panel_open: bool = false, lookout_seen: bool = false, cave_read: bool = false, quarry_seen: bool = false, quarry_report_read: bool = false, pump_seen: bool = false, pump_read: bool = false, mine_read: bool = false, signal_open: bool = false, signal_read: bool = false, event_done: bool = false, highland_discovered: bool = false, observatory_discovered: bool = false, observatory_record_read: bool = false, west_relay_read: bool = false, west_archive_read: bool = false, west_lookout_discovered: bool = false, north_valley_discovered: bool = false, north_station_read: bool = false, greywater_discovered: bool = false, greywater_signal_read: bool = false, blackpine_discovered: bool = false, blackpine_transmission_read: bool = false, ashfall_discovered: bool = false, ashfall_archive_read: bool = false, cinder_discovered: bool = false, cinder_gate_unlocked: bool = false, cinder_cargo_read: bool = false, emberwatch_discovered: bool = false, emberwatch_transmission_read: bool = false, meridian_discovered: bool = false, meridian_return_received: bool = false, silvercrest_discovered: bool = false) -> void:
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
	west_relay_found = west_relay_read
	west_archive_found = west_archive_read
	west_archive_remaining = 0.0
	west_lookout_seen = west_lookout_discovered
	north_valley_seen = north_valley_discovered
	north_station_found = north_station_read
	greywater_seen = greywater_discovered
	greywater_signal_found = greywater_signal_read
	blackpine_seen = blackpine_discovered
	ashfall_seen = ashfall_discovered
	cinder_seen = cinder_discovered
	emberwatch_seen = emberwatch_discovered
	meridian_seen = meridian_discovered
	silvercrest_seen = silvercrest_discovered
	_restore_meridian_activation(meridian_return_received)
	_restore_emberwatch_sequence(emberwatch_transmission_read)
	set_cinder_gate_open(cinder_gate_unlocked)
	cinder_cargo_found = cinder_cargo_read
	cinder_cargo_remaining = 0.0
	_update_cinder_cargo_indicator()
	ashfall_archive_found = ashfall_archive_read
	ashfall_archive_remaining = 0.0
	_update_ashfall_archive_indicator()
	blackpine_transmission_found = blackpine_transmission_read
	blackpine_transmission_remaining = 0.0
	if is_instance_valid(blackpine_receiver_audio):
		blackpine_receiver_audio.stop()
	_update_blackpine_receiver_indicator()
	greywater_signal_remaining = 0.0
	_update_greywater_signal_indicator()
	north_station_remaining = 0.0
	_update_north_station_indicator()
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

func _apply_small_detail_budget(instance: MeshInstance3D,quality: int) -> void:
	instance.visibility_range_end = [45.0,85.0,140.0][quality]
	instance.visibility_range_end_margin = 8.0
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if quality==2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func set_visual_detail_quality(quality: int) -> void:
	var q := clampi(quality,0,2)
	detail_view_distance = [45.0,85.0,140.0][q]
	for instance in small_visual_details:
		if is_instance_valid(instance):
			_apply_small_detail_budget(instance,q)
	# Batch centres represent local regions, so use a conservative range for understory.
	for name_key in ["MeadowGrass","MeadowShrubs","MeadowStones","PondReeds","PondStones","RidgeGrass","RidgeShrubs","RidgeFungi","BlackpineGrass","BlackpineShrubs","BlackpineRocks","BlackpineStumps","BlackpineLogs","EmberwatchGrass","EmberwatchShrubs","EmberwatchScree"]:
		var batch := get_node_or_null(name_key) as MultiMeshInstance3D
		if batch != null:
			batch.visibility_range_end = [95.0,145.0,230.0][q]
			batch.visibility_range_end_margin = 12.0

func set_nature_quality(quality: int) -> void:
	var q := clampi(quality,0,2)
	drops_per_step = [4,8,12][q]
	var limits := [[90,210,360],[16,32,48],[12,24,36],[24,48,72],[12,24,36],[80,160,240],[32,64,96],[16,32,48],[40,80,120],[16,32,48],[8,16,24],[32,64,96],[12,24,36],[6,12,18]]
	var names := ["MeadowGrass","MeadowShrubs","MeadowStones","PondReeds","PondStones","RidgeGrass","RidgeShrubs","RidgeFungi","BlackpineGrass","BlackpineShrubs","BlackpineRocks","EmberwatchGrass","EmberwatchShrubs","EmberwatchScree"]
	for i in range(names.size()):
		var node := get_node_or_null(names[i]) as MultiMeshInstance3D
		if node != null:
			node.multimesh.visible_instance_count = mini(node.multimesh.instance_count,limits[i][q])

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
	if not on_foot or point.z<202.0 or point.z>=260.0 or point.y<0.0:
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
	return lerpf(QUARRY_TUNNEL_ENTRY_LEVEL,base,smoothstep(0.0,4.0,signal_distance))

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
	for center in [Vector2(-13,311),Vector2(-20,302),Vector2(39,296)]:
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

# Visual-only shoulder tint, shared by the existing vertex-coloured terrain.
# Keep the road core and distant natural ground unchanged. The shoulder
# varies continuously in world space, including across district boundaries.
func terrain_shoulder_tint(point: Vector3, distance: float, core_width: float, road_color: Color, ground_color: Color) -> Color:
	var d := absf(distance)
	var width := 2.5+0.35*sin(point.x*0.47+point.z*0.31)+0.20*sin(point.z*0.77-point.x*0.19)
	var blend := smoothstep(core_width,core_width+width,d)
	var shoulder := sin(blend*PI)
	var dust := Color("#887b65").lerp(Color("#a09278"),0.5+0.5*sin(point.x*0.53+point.z*0.41))
	return road_color.lerp(ground_color,blend).lerp(dust,shoulder*0.38)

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
	surface.set_material(world.terrain_surface_material())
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
				var tint := terrain_shoulder_tint(vertex,road_distance,3.0,Color("#9b907d"),ground)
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
	var foot_grade := lerpf(WEST_LOOKOUT_LEVEL,grade,smoothstep(340.0,374.0,z))
	if z>=340.0 and z<=376.0:
		base = lerpf(foot_grade,base,smoothstep(2.0,7.0,absf(x+112.0)))
	var lookout_distance := Vector2(maxf(absf(x+112.0)-6.0,0.0),maxf(absf(z-336.0)-4.0,0.0)).length()
	base = lerpf(WEST_LOOKOUT_LEVEL,base,smoothstep(0.0,5.0,lookout_distance))
	if z<=372.0:
		var access_blend := (1.0-smoothstep(3.0,8.0,absf(x-north_ridge_access_x(z))))*(1.0-smoothstep(368.0,372.0,z))
		base = lerpf(11.5,base,1.0-access_blend)
	return lerpf(highland_height(-80.0,z),base,smoothstep(0.0,12.0,distance))

func _build_western_ridge() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(320,400,2):
			var a := Vector3(x,west_ridge_height(x,z),z)
			var b := Vector3(x+2,west_ridge_height(x+2,z),z)
			var c := Vector3(x,west_ridge_height(x,z+2),z+2)
			var d := Vector3(x+2,west_ridge_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var ground := Color("#65705b").lerp(Color("#89847a"),0.5+0.5*sin(vertex.x*0.22+vertex.z*0.17))
				var tint := terrain_shoulder_tint(vertex,vertex.z-west_ridge_trail_z(vertex.x),2.0,Color("#9b907d"),ground)
				if vertex.z<=372.0 and absf(vertex.x-north_ridge_access_x(vertex.z))<=3.0:
					tint = Color("#9b907d")
				if WEST_FOOTPATH.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#a49a85")
				if WEST_LOOKOUT.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#89867d")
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
		if absf(z-west_ridge_trail_z(x))<8.0 or WEST_RELAY_SITE.grow(4.0).has_point(Vector2(x,z)):
			z = 339.0+random.randf_range(-5.0,5.0)
		if WEST_LOOKOUT.grow(3.0).has_point(Vector2(x,z)) or WEST_FOOTPATH.grow(3.0).has_point(Vector2(x,z)):
			x = -92.0+random.randf_range(-3.0,3.0)
			z = 330.0+random.randf_range(0.0,5.0)
		if z<=372.0 and absf(x-north_ridge_access_x(z))<7.0:
			x = -92.0+random.randf_range(-2.0,2.0)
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

func _build_western_details() -> void:
	# Two deterministic forest batches with physical trunks; preserve trail and views.
	var random := RandomNumberGenerator.new()
	random.seed = 72072
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = 36
	crowns.instance_count = 36
	for i in range(36):
		var x := (-135.0 if i%2==0 else -99.0)+float((i/2)%3)*4.0+random.randf_range(-0.7,0.7)
		var z := 327.0+float(floori(float(i)/6.0))*10.0+random.randf_range(-1.0,1.0)
		if absf(z-west_ridge_trail_z(x))<6.0 or WEST_RELAY_SITE.grow(4.0).has_point(Vector2(x,z)):
			z = 386.0+float(i%3)*3.0
			x = -99.0-float(i%4)*2.5
		if z<=372.0 and absf(x-north_ridge_access_x(z))<6.0:
			x = -136.0 if x< -120.0 else -94.0
		var h := random.randf_range(5.5,9.0)
		var width := h*0.07
		var at := Vector3(x,west_ridge_height(x,z),z)
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(h*0.55,h*0.8,h*0.55)),at+Vector3.UP*h*0.64))
		var body := StaticBody3D.new()
		body.position = at+Vector3.UP*h*0.425
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = width*0.5
		shape.height = h*0.85
		collider.shape = shape
		body.add_child(collider)
		add_child(body)
	for spec in [["WestRidgeTrunks",trunks],["WestRidgeCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	west_forest_count = 36
	driving_surfaces.append({"rect":WEST_FOOTPATH,"kind":"gravel"})
	# Open lookout with a flat terrain-backed surface, three solid railings.
	var y := WEST_LOOKOUT_LEVEL
	_box(Vector3(-112,y+0.025,336),Vector3(12,0.05,8),"#a5a29a")
	for spec in [[Vector3(-112,y+0.55,332.15),Vector3(12,1.1,0.12)],[Vector3(-117.85,y+0.55,336),Vector3(0.12,1.1,8)],[Vector3(-106.15,y+0.55,336),Vector3(0.12,1.1,8)]]:
		var center: Vector3 = spec[0]
		var size: Vector3 = spec[1]
		var along_x := size.x>size.z
		var span := size.x if along_x else size.z
		for i in range(9):
			var offset := -span*0.5+float(i)*span/8.0
			_box(center+(Vector3(offset,0,0) if along_x else Vector3(0,0,offset)),Vector3(0.08,1.1,0.08),"#676d70")
		_box(center+Vector3.UP*0.50,Vector3(size.x,0.10,size.z),"#676d70",true)
		var rail := StaticBody3D.new()
		rail.position = center
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		rail.add_child(collider)
		add_child(rail)
		west_lookout_rail_count += 1
	_box(Vector3(-109,y+0.46,333.4),Vector3(2.5,0.14,0.55),"#655645")
	for x in [-110.0,-108.0]:
		_box(Vector3(x,y+0.20,333.4),Vector3(0.12,0.4,0.48),"#676d70")
	_box(Vector3(-116,y+0.8,334),Vector3(0.12,1.6,0.12),"#676d70")
	_box(Vector3(-116,y+1.5,334),Vector3(1.6,0.48,0.12),"#454b4d")
	_sign_text("WESTWIND LOOKOUT",Vector3(-116,y+1.5,334.08),0.0,0.005)
	# Service archive in the existing cabin, away from the original console.
	y = WEST_RELAY_LEVEL
	_box(Vector3(-125.2,y+0.46,371.1),Vector3(1.0,0.92,0.70),"#676d70",true)
	_box(WEST_ARCHIVE,Vector3(0.42,0.035,0.50),"#e0d6b7")
	for i in range(3):
		_box(Vector3(-125.2,y+0.22+float(i)*0.25,371.47),Vector3(0.35,0.05,0.04),"#292e31")
	# Low-cost ambient mountain wind, original filtered noise and seamless loop.
	west_wind = AudioStreamPlayer3D.new()
	west_wind.name = "WestRidgeWind"
	west_wind.stream = _make_west_wind()
	west_wind.unit_size = 8.0
	west_wind.max_distance = 30.0
	west_wind.volume_db = -26.0
	add_child(west_wind)

func _make_west_wind() -> AudioStreamWAV:
	var random := RandomNumberGenerator.new()
	random.seed = 72073
	var count := 44100
	var samples := PackedFloat32Array()
	samples.resize(count)
	var filtered := 0.0
	for i in range(count):
		filtered = lerpf(filtered,random.randf_range(-1.0,1.0),0.035)
		samples[i] = filtered*0.75
	for i in range(1024):
		var blend := float(i)/1023.0
		samples[count-1024+i] = lerpf(samples[count-1024+i],samples[i],blend)
	var bytes := PackedByteArray()
	bytes.resize((count-1024)*2)
	for i in range(count-1024):
		bytes.encode_s16(i*2,roundi(clampf(samples[i+1024],-1.0,1.0)*16000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count-1024
	stream.data = bytes
	return stream

func _update_west_wind(point: Vector3,on_foot: bool) -> void:
	if not is_instance_valid(west_wind):
		return
	if not on_foot or not WEST_RIDGE_SITE.has_point(Vector2(point.x,point.z)) or (WEST_RELAY_SITE.has_point(Vector2(point.x,point.z)) and point.z<374.0):
		if west_wind.playing:
			west_wind.stop()
		return
	west_wind.position = point+Vector3(3.0,3.0,-4.0)
	if not west_wind.playing:
		west_wind.play()

func can_read_west_archive(point: Vector3,on_foot: bool) -> bool:
	return on_foot and west_relay_found and WEST_RELAY_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-WEST_RELAY_LEVEL)<0.6 and point.distance_to(WEST_ARCHIVE)<1.9

func read_west_archive(point: Vector3,on_foot: bool) -> bool:
	if not can_read_west_archive(point,on_foot):
		return false
	west_archive_found = true
	west_archive_remaining = 15.0
	return true

func north_ridge_access_x(z: float) -> float:
	return -128.0+8.0*smoothstep(320.0,368.0,z)

func north_valley_road_x(z: float) -> float:
	return -128.0+10.0*sin((320.0-z)*0.035)

func north_valley_height(x: float,z: float) -> float:
	var grade := 1.8+9.7*smoothstep(240.0,320.0,z)
	var offset := absf(x-north_valley_road_x(z))
	var relief := (1.8+1.4*sin(x*0.13+z*0.11)+1.2*cos(z*0.13))*smoothstep(4.0,17.0,offset)
	var base := grade+relief
	var station_distance := Vector2(maxf(absf(x+106.0)-8.0,0.0),maxf(absf(z-261.0)-7.0,0.0)).length()
	base = lerpf(NORTH_STATION_LEVEL,base,smoothstep(0.0,7.0,station_distance))
	for pad in [Vector3(-97,4.8,284),Vector3(-97,7.0,302)]:
		var distance := Vector2(maxf(absf(x-pad.x)-6.0,0.0),maxf(absf(z-pad.z)-5.0,0.0)).length()
		base = lerpf(pad.y,base,smoothstep(0.0,6.0,distance))
	for pad in [Vector3(-132,5.4,278),Vector3(-132,8.0,294)]:
		var distance := Vector2(maxf(absf(x-pad.x)-5.0,0.0),maxf(absf(z-pad.z)-4.0,0.0)).length()
		base = lerpf(pad.y,base,smoothstep(0.0,4.0,distance))
	var store_distance := Vector2(maxf(absf(x+110.0)-6.0,0.0),maxf(absf(z-274.0)-4.0,0.0)).length()
	base = lerpf(VALLEY_STORE_LEVEL,base,smoothstep(0.0,3.0,store_distance))
	return lerpf(base,west_ridge_height(x,320.0),smoothstep(308.0,320.0,z))

func _build_northern_valley() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(240,320,2):
			var a := Vector3(x,north_valley_height(x,z),z)
			var b := Vector3(x+2,north_valley_height(x+2,z),z)
			var c := Vector3(x,north_valley_height(x,z+2),z+2)
			var d := Vector3(x+2,north_valley_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var mottled := 0.5+0.5*sin(vertex.x*0.19+vertex.z*0.14)
				var ground := Color("#596a43").lerp(Color("#84906a"),mottled)
				var tint := terrain_shoulder_tint(vertex,vertex.x-north_valley_road_x(vertex.z),2.0,Color("#9b907d"),ground)
				if vertex.z>=270.0 and vertex.z<=294.0:
					tint = terrain_shoulder_tint(vertex,vertex.x-north_valley_road_x(vertex.z),2.0,Color("#626360"),ground)
				if NORTH_STATION_SITE.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#89867d")
				if VALLEY_STORE_APRON.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#626360")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "NorthernValleyTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(244,320,8):
			var y := north_valley_height(x,z)
			_box(Vector3(x,y+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# North edge is open to Greywater Reservoir.
	# Sparse rock batches along the outer banks, away from road and houses.
	var random := RandomNumberGenerator.new()
	random.seed = 73073
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#77766d"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	group.instance_count = 40
	for i in range(40):
		var z := random.randf_range(245.0,314.0)
		var x := random.randf_range(-137.0,-134.0) if i%2==0 else random.randf_range(-87.0,-84.0)
		if z>=268.0 and z<=310.0:
			z = 244.0+random.randf_range(0.0,8.0)
		var size := Vector3(random.randf_range(0.8,2.8),random.randf_range(0.6,1.7),random.randf_range(0.8,2.4))
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),Vector3(x,north_valley_height(x,z)+size.y*0.22,z)))
	var batch := MultiMeshInstance3D.new()
	batch.name = "NorthernValleyRocks"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	north_valley_rock_count = group.instance_count
	# Two closed residential shells establish a small settlement, not inhabitants.
	for pad in [Vector3(-97,4.8,284),Vector3(-97,7.0,302)]:
		_box(pad+Vector3(0,1.45,0),Vector3(9,2.9,7),"#d0c8b7",true)
		_box(pad+Vector3(0,3.02,0),Vector3(9.6,0.24,7.6),"#56514e")
		_box(pad+Vector3(0,3.38,0),Vector3(7.5,0.48,5.5),"#56514e")
		_box(pad+Vector3(0,1.0,-3.56),Vector3(1.15,2,0.12),"#655645")
		for x in [-2.7,2.7]:
			_box(pad+Vector3(x,1.65,-3.56),Vector3(1.55,1.18,0.12),"#43555f")
			_box(pad+Vector3(x,1.65,3.56),Vector3(1.55,1.18,0.12),"#43555f")
		north_valley_house_count += 1
	# Forwarding station with open west entry and no new clue yet.
	var y := NORTH_STATION_LEVEL
	_box(Vector3(-106,y+0.025,261),Vector3(12,0.05,10),"#a5a29a")
	for spec in [[Vector3(-106,y+1.5,256),Vector3(12,3,0.24)],[Vector3(-106,y+1.5,266),Vector3(12,3,0.24)],[Vector3(-100,y+1.5,261),Vector3(0.24,3,10)],[Vector3(-112,y+1.5,258),Vector3(0.24,3,4)],[Vector3(-112,y+1.5,264),Vector3(0.24,3,4)],[Vector3(-112,y+2.65,261),Vector3(0.24,0.7,2)]]:
		_box(spec[0],spec[1],"#a5a29a",true)
		north_station_wall_count += 1
	_box(Vector3(-106,y+3.16,261),Vector3(12.5,0.32,10.5),"#454b4d",true)
	_sign_text("NORTHERN FORWARDING STATION",Vector3(-112.15,y+2.66,261),-PI*0.5,0.005)
	_box(Vector3(-101.5,y+0.9,263.5),Vector3(1.1,1.8,1.4),"#676d70",true)
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#8c8370")))
	for x in range(-120,-112,2):
		for z in range(260,262,2):
			for v in [Vector2(x,z),Vector2(x+2,z),Vector2(x,z+2),Vector2(x+2,z),Vector2(x+2,z+2),Vector2(x,z+2)]:
				path.add_vertex(Vector3(v.x,north_valley_height(v.x,v.y)+0.035,v.y))
	path.generate_normals()
	var track := MeshInstance3D.new()
	track.name = "NorthernStationAccess"
	track.mesh = path.commit()
	add_child(track)
	driving_surfaces.append({"rect":Rect2(-120,260,8,2),"kind":"gravel"})
	var sx := north_valley_road_x(312.0)+5.0
	var sy := north_valley_height(sx,312.0)
	_box(Vector3(sx,sy+1.0,312),Vector3(0.12,2,0.12),"#676d70")
	_box(Vector3(sx,sy+1.9,312),Vector3(3.2,0.60,0.12),"#36594e")
	_sign_text("NORTHERN VALLEY",Vector3(sx,sy+1.9,312.08),0.0,0.007)

func greywater_road_x(z: float) -> float:
	return north_valley_road_x(240.0)-3.0*sin((240.0-z)*0.024)

func greywater_height(x: float,z: float) -> float:
	var road_offset := absf(x-greywater_road_x(z))
	var upland := 2.4+0.7*sin(x*0.17+z*0.07)*smoothstep(3.0,12.0,road_offset)
	var basin_distance := Vector2(maxf(absf(x+101.0)-11.0,0.0),maxf(absf(z-196.0)-20.0,0.0)).length()
	var base := lerpf(0.35,upland,smoothstep(0.0,4.0,basin_distance))
	base = lerpf(base,north_valley_height(x,240.0),smoothstep(228.0,240.0,z))
	# Level the building pad and its short approach without altering the valley seam.
	var pad_distance := Vector2(maxf(absf(x+105.0)-7.0,0.0),maxf(absf(z-230.0)-4.0,0.0)).length()
	base = lerpf(GREYWATER_FACILITY_LEVEL,base,smoothstep(0.0,4.0,pad_distance))
	var path_weight := (1.0-smoothstep(1.5,4.0,absf(z-230.0)))*smoothstep(-124.0,-112.0,x)*(1.0-smoothstep(-110.0,-107.0,x))
	return lerpf(base,GREYWATER_FACILITY_LEVEL,path_weight)

func _build_greywater_reservoir() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(160,240,2):
			var a := Vector3(x,greywater_height(x,z),z)
			var b := Vector3(x+2,greywater_height(x+2,z),z)
			var c := Vector3(x,greywater_height(x,z+2),z+2)
			var e := Vector3(x+2,greywater_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,e,c]:
				var grass := Color("#596a43").lerp(Color("#84906a"),0.5+0.5*sin(vertex.x*0.19+vertex.z*0.14))
				var tint := terrain_shoulder_tint(vertex,vertex.x-greywater_road_x(vertex.z),2.0,Color("#9b907d"),grass)
				if vertex.y<1.6:
					tint = Color("#79776a")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var land := MeshInstance3D.new()
	land.name = "GreywaterTerrain"
	land.mesh = terrain
	add_child(land)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	# Water is fenced scenery for now; no swimming or vehicle access.
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(30,48)
	var water_mat := ShaderMaterial.new()
	water_mat.shader = preload("res://shaders/greywater_water.gdshader")
	water_mesh.material = water_mat
	greywater_water = MeshInstance3D.new()
	greywater_water.name = "GreywaterWater"
	greywater_water.mesh = water_mesh
	greywater_water.position = Vector3(-101,GREYWATER_WATER_LEVEL,196)
	greywater_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(greywater_water)
	# Continuous solid safety barriers around the basin, separate from the road.
	for x in [-116.0,-86.0]:
		for z in range(174,220,4):
			var a := Vector3(x,greywater_height(x,z-2)+0.8,z-2)
			var b := Vector3(x,greywater_height(x,z+2)+0.8,z+2)
			_yard_bar(a,b,0.20,"#727779",true)
			_box(Vector3(x,greywater_height(x,z)+0.8,z),Vector3(0.20,1.6,0.20),"#727779",true)
			# Full-height collision panels avoid access to unsimulated water.
			_box(Vector3(x,greywater_height(x,z)+0.65,z),Vector3(0.18,1.7,4.0),"#676d70",true)
			greywater_rail_count += 1
	_box(Vector3(-101,greywater_height(-101,172)+0.65,172),Vector3(30,2.0,0.35),"#676d70",true)
	greywater_dam = _box(Vector3(-101,greywater_height(-101,220)+0.45,220),Vector3(30,2.8,2.2),"#a5a29a",true)
	greywater_dam.name = "GreywaterDam"
	for x in [-111.0,-101.0,-91.0]:
		_box(Vector3(x,greywater_height(-101,220)+1.55,221.2),Vector3(0.65,0.7,0.65),"#727779",true)
	# Scenic dry pull-off next to the dam, open to the approach road.
	var sign_at := Vector3(-119,greywater_height(-119,228),228)
	_box(sign_at+Vector3.UP*1.05,Vector3(0.13,2.1,0.13),"#727779",true)
	_box(sign_at+Vector3.UP*1.85,Vector3(3.6,0.65,0.12),"#36594e")
	_sign_text("GREYWATER RESERVOIR",sign_at+Vector3(0,1.85,0.08),0.0,0.006)
	# Retain world-edge protection without closing the new seam.
	for x in [-139.5,-80.15]:
		for z in range(164,240,8):
			_box(Vector3(x,greywater_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Northern edge now opens into Blackpine Forest.

func blackpine_road_x(z: float) -> float:
	return greywater_road_x(160.0)+3.5*sin((160.0-z)*0.043)

func blackpine_height(x: float,z: float) -> float:
	var offset := absf(x-blackpine_road_x(z))
	var grade := 2.4+1.6*(1.0-smoothstep(80.0,160.0,z))
	var relief := (0.9*sin(x*0.19+z*0.12)+0.5*cos(z*0.22))*smoothstep(3.0,12.0,offset)
	var base := grade+relief
	var pad_distance := Vector2(maxf(absf(x+104.0)-7.0,0.0),maxf(absf(z-109.0)-6.0,0.0)).length()
	base = lerpf(BLACKPINE_STATION_LEVEL,base,smoothstep(0.0,5.0,pad_distance))
	return lerpf(base,greywater_height(x,160.0),smoothstep(148.0,160.0,z))

func _build_blackpine() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(80,160,2):
			var a := Vector3(x,blackpine_height(x,z),z)
			var b := Vector3(x+2,blackpine_height(x+2,z),z)
			var c := Vector3(x,blackpine_height(x,z+2),z+2)
			var d := Vector3(x+2,blackpine_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#44573a").lerp(Color("#697653"),0.5+0.5*sin(vertex.x*0.21+vertex.z*0.17))
				var tint := terrain_shoulder_tint(vertex,vertex.x-blackpine_road_x(vertex.z),2.0,Color("#9b907d"),grass)
				if Rect2(-124,108,14,2).has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#8c8370")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "BlackpineTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(84,160,8):
			_box(Vector3(x,blackpine_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Northern edge opens into Ashfall rail yard.
	# Deterministic forest placement outside the road and station access.
	var random := RandomNumberGenerator.new()
	random.seed = 82082
	var sites: Array[Vector2] = []
	for x in range(-135,-84,6):
		for z in range(85,156,6):
			var site := Vector2(x+random.randf_range(-1.0,1.0),z+random.randf_range(-1.0,1.0))
			if absf(site.x-blackpine_road_x(site.y))<5.0 or Rect2(-132,101,37,17).has_point(site) or BLACKPINE_FOOTPATH.grow(2.0).has_point(site):
				continue
			sites.append(site)
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = sites.size()
	crowns.instance_count = sites.size()
	for i in range(sites.size()):
		var site: Vector2 = sites[i]
		var at := Vector3(site.x,blackpine_height(site.x,site.y),site.y)
		var h := random.randf_range(5.0,8.0)
		var width := h*0.07
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(h*0.55,h*0.80,h*0.55)),at+Vector3.UP*h*0.64))
		var trunk := StaticBody3D.new()
		trunk.position = at+Vector3.UP*h*0.425
		var shape := CylinderShape3D.new()
		shape.radius = width*0.5
		shape.height = h*0.85
		var trunk_shape := CollisionShape3D.new()
		trunk_shape.shape = shape
		trunk.add_child(trunk_shape)
		add_child(trunk)
	for spec in [["BlackpineTrunks",trunks],["BlackpineCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	blackpine_tree_count = sites.size()
	blackpine_tree_sites = sites
	# Walk-in disused service station, with a clear western entrance.
	var y := BLACKPINE_STATION_LEVEL
	_box(Vector3(-104,y+0.025,109),Vector3(12,0.05,10),"#a5a29a")
	for spec in [[Vector3(-104,y+1.5,104),Vector3(12,3,0.24)],[Vector3(-104,y+1.5,114),Vector3(12,3,0.24)],[Vector3(-98,y+1.5,109),Vector3(0.24,3,10)],[Vector3(-110,y+1.5,106),Vector3(0.24,3,4)],[Vector3(-110,y+1.5,112),Vector3(0.24,3,4)],[Vector3(-110,y+2.65,109),Vector3(0.24,0.7,2)]]:
		_box(spec[0],spec[1],"#8b8b7e",true)
		blackpine_wall_count += 1
	_box(Vector3(-104,y+3.16,109),Vector3(12.5,0.32,10.5),"#454b4d",true)
	_sign_text("BLACKPINE SERVICE",Vector3(-110.16,y+2.66,109),-PI*0.5,0.006)
	_box(Vector3(-99.3,y+0.9,106),Vector3(1.2,1.8,1.6),"#676d70",true)
	_box(Vector3(-103,y+0.85,113),Vector3(2.3,1.7,0.9),"#655645",true)
	driving_surfaces.append({"rect":Rect2(-124,108,14,2),"kind":"gravel"})
	var access := SurfaceTool.new()
	access.begin(Mesh.PRIMITIVE_TRIANGLES)
	access.set_material(world._material(Color("#8c8370")))
	for x in range(-128,-110,2):
		for v in [Vector2(x,108),Vector2(x+2,108),Vector2(x,110),Vector2(x+2,108),Vector2(x+2,110),Vector2(x,110)]:
			access.add_vertex(Vector3(v.x,blackpine_height(v.x,v.y)+0.035,v.y))
	access.generate_normals()
	var track := MeshInstance3D.new()
	track.name = "BlackpineStationAccess"
	track.mesh = access.commit()
	add_child(track)
	driving_surfaces.append({"rect":Rect2(-128,108,18,2),"kind":"gravel"})

func ashfall_road_x(z: float) -> float:
	return blackpine_road_x(80.0)+2.0*sin((80.0-z)*0.035)

func ashfall_height(x: float,z: float) -> float:
	var offset := absf(x-ashfall_road_x(z))
	var base := 4.0+0.65*sin(x*0.16+z*0.13)*smoothstep(3.0,12.0,offset)
	var yard_distance := Vector2(maxf(absf(x+101.0)-19.0,0.0),maxf(absf(z-38.0)-28.0,0.0)).length()
	base = lerpf(ASHFALL_LEVEL,base,smoothstep(0.0,6.0,yard_distance))
	return lerpf(base,blackpine_height(x,80.0),smoothstep(68.0,80.0,z))

func _build_ashfall() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(0,80,2):
			var a := Vector3(x,ashfall_height(x,z),z)
			var b := Vector3(x+2,ashfall_height(x+2,z),z)
			var c := Vector3(x,ashfall_height(x,z+2),z+2)
			var d := Vector3(x+2,ashfall_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#555c43").lerp(Color("#74745a"),0.5+0.5*sin(vertex.x*0.21+vertex.z*0.17))
				var tint := terrain_shoulder_tint(vertex,vertex.x-ashfall_road_x(vertex.z),2.0,Color("#9b907d"),grass)
				if ASHFALL_YARD.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#898377").lerp(Color("#706e64"),0.5+0.5*sin(vertex.x*0.7+vertex.z*0.4))
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "AshfallTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(4,80,8):
			_box(Vector3(x,ashfall_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Northern edge opens into Cinder Junction.
	# Two static rail sidings, each with ballast, twin rails and batched sleepers.
	var y := ASHFALL_LEVEL
	var sleeper_mesh := BoxMesh.new()
	sleeper_mesh.size = Vector3(2.45,0.10,0.24)
	sleeper_mesh.material = world._material(Color("#655645"))
	var sleepers := MultiMesh.new()
	sleepers.transform_format = MultiMesh.TRANSFORM_3D
	sleepers.mesh = sleeper_mesh
	sleepers.instance_count = 132
	var index := 0
	for x in [-101.0,-91.0]:
		_box(Vector3(x,y+0.025,38),Vector3(3.3,0.05,52),"#77766d")
		for side in [-1.0,1.0]:
			_box(Vector3(x+side*0.76,y+0.13,38),Vector3(0.075,0.12,52),"#875c45")
			_box(Vector3(x+side*0.76,y+0.20,38),Vector3(0.055,0.025,52),"#727779")
		for i in range(66):
			sleepers.set_instance_transform(index,Transform3D(Basis.IDENTITY,Vector3(x,y+0.075,12.4+float(i)*0.78)))
			index += 1
		for z in [12.5,63.5]:
			_box(Vector3(x,y+0.45,z),Vector3(2.1,0.75,0.24),"#454b4d",true)
		ashfall_track_count += 1
	var batch := MultiMeshInstance3D.new()
	batch.name = "AshfallSleepers"
	batch.multimesh = sleepers
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	ashfall_sleeper_count = index
	# Walk-in depot shed, west entrance faces the gravel approach.
	_box(Vector3(-112,y+0.025,31),Vector3(12,0.05,22),"#a5a29a")
	for spec in [[Vector3(-112,y+2,20),Vector3(12,4,0.25)],[Vector3(-112,y+2,42),Vector3(12,4,0.25)],[Vector3(-106,y+2,31),Vector3(0.25,4,22)],[Vector3(-118,y+2,24.5),Vector3(0.25,4,9)],[Vector3(-118,y+2,37.5),Vector3(0.25,4,9)],[Vector3(-118,y+3.55,31),Vector3(0.25,0.9,4)]]:
		_box(spec[0],spec[1],"#8b8b7e",true)
		ashfall_wall_count += 1
	_box(Vector3(-112,y+4.18,31),Vector3(12.7,0.36,22.7),"#454b4d",true)
	_sign_text("ASHFALL RAIL DEPOT",Vector3(-118.16,y+3.58,31),-PI*0.5,0.007)
	for z in [24.0,38.0]:
		_box(Vector3(-106.5,y+0.9,z),Vector3(0.8,1.8,2.4),"#676d70",true)
	# Three stationary freight wagons; wheel assemblies and roof details are visual.
	_ashfall_wagon(-101,24,"#875c45")
	_ashfall_wagon(-101,43,"#676d70")
	_ashfall_wagon(-91,38,"#655645")
	var access := SurfaceTool.new()
	access.begin(Mesh.PRIMITIVE_TRIANGLES)
	access.set_material(world._material(Color("#8c8370")))
	for x in range(-130,-118,2):
		for v in [Vector2(x,28),Vector2(x+2,28),Vector2(x,34),Vector2(x+2,28),Vector2(x+2,34),Vector2(x,34)]:
			access.add_vertex(Vector3(v.x,ashfall_height(v.x,v.y)+0.04,v.y))
	access.generate_normals()
	var spur := MeshInstance3D.new()
	spur.name = "AshfallDepotAccess"
	spur.mesh = access.commit()
	add_child(spur)
	driving_surfaces.append({"rect":Rect2(-130,28,12,6),"kind":"gravel"})

func cinder_road_x(z: float) -> float:
	return ashfall_road_x(0.0)+2.5*sin(-z*0.035)

func cinder_height(x: float,z: float) -> float:
	var offset := absf(x-cinder_road_x(z))
	var base := 4.2+0.6*(1.0-smoothstep(-52.0,-10.0,z))
	var relief := (1.4+0.9*sin(x*0.19+z*0.14)+0.65*cos(z*0.23))*smoothstep(4.0,13.0,offset)
	var h := base+relief
	var pad_distance := Vector2(maxf(absf(x+106.0)-9.0,0.0),maxf(absf(z+65.0)-13.0,0.0)).length()
	h = lerpf(CINDER_LEVEL,h,smoothstep(0.0,6.0,pad_distance))
	var facility_distance := Vector2(maxf(absf(x+113.8)-5.2,0.0),maxf(absf(z+72.5)-5.5,0.0)).length()
	h = lerpf(CINDER_LEVEL,h,smoothstep(0.0,4.0,facility_distance))
	var track_distance := Vector2(maxf(absf(x+100.0)-9.0,0.0),maxf(absf(z+31.0)-24.0,0.0)).length()
	h = lerpf(CINDER_LEVEL,h,1.0-smoothstep(0.0,5.0,track_distance))
	return lerpf(h,ashfall_height(x,0.0),smoothstep(-12.0,0.0,z))

func _build_cinder() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(-80,0,2):
			var a := Vector3(x,cinder_height(x,z),z)
			var b := Vector3(x+2,cinder_height(x+2,z),z)
			var c := Vector3(x,cinder_height(x,z+2),z+2)
			var d := Vector3(x+2,cinder_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var stone := Color("#77766d").lerp(Color("#555b4b"),0.5+0.5*sin(vertex.x*0.31+vertex.z*0.23))
				var tint := terrain_shoulder_tint(vertex,vertex.x-cinder_road_x(vertex.z),2.0,Color("#9b907d"),stone)
				if Rect2(-126,-58,28,8).has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#898377")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "CinderTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(-76,0,8):
			_box(Vector3(x,cinder_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Northern edge opens into Emberwatch; existing tunnel back walls retained.
	# Disconnected static sidings, stopped before the sealed transfer portal.
	var y := CINDER_LEVEL
	var sleeper_mesh := BoxMesh.new()
	sleeper_mesh.size = Vector3(2.45,0.10,0.24)
	sleeper_mesh.material = world._material(Color("#655645"))
	var sleepers := MultiMesh.new()
	sleepers.transform_format = MultiMesh.TRANSFORM_3D
	sleepers.mesh = sleeper_mesh
	sleepers.instance_count = 110
	var index := 0
	for x in [-106.0,-94.0]:
		_box(Vector3(x,y+0.025,-31),Vector3(3.3,0.05,44),"#77766d")
		for side in [-1.0,1.0]:
			_box(Vector3(x+side*0.76,y+0.13,-31),Vector3(0.075,0.12,44),"#875c45")
			_box(Vector3(x+side*0.76,y+0.20,-31),Vector3(0.055,0.025,44),"#727779")
		for i in range(55):
			sleepers.set_instance_transform(index,Transform3D(Basis.IDENTITY,Vector3(x,y+0.075,-52.3+float(i)*0.78)))
			index += 1
		for z in [-52.0,-10.0]:
			_box(Vector3(x,y+0.45,z),Vector3(2.1,0.75,0.24),"#454b4d",true)
		cinder_track_count += 1
	var batch := MultiMeshInstance3D.new()
	batch.name = "CinderSleepers"
	batch.multimesh = sleepers
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	cinder_sleeper_count = index
	# Portal with two solid sliding leaves, parked inside the retaining piers.
	for x in [-111.2,-100.8]:
		_box(Vector3(x,y+2.6,-62),Vector3(3.6,5.2,3.8),"#77766d",true)
	_box(Vector3(-106,y+4.8,-62),Vector3(13.9,1.2,3.8),"#77766d",true)
	for side in [-1.0,1.0]:
		var leaf := _box(CINDER_GATE_CENTER+Vector3(side*1.65,0,0),Vector3(3.30,4.2,0.38),"#454b4d",true)
		var pivot := leaf.get_parent() as Node3D
		pivot.name = "CinderGateLeft" if side<0.0 else "CinderGateRight"
		cinder_gate_pivots.append(pivot)
		cinder_gate_bodies.append(pivot.get_child(1) as StaticBody3D)
		if side<0.0:
			cinder_portal_door = leaf
		for offset in [-1.1,0.0,1.1]:
			var rib := _box(pivot.position+Vector3(offset,0,0.23),Vector3(0.12,4.0,0.08),"#676d70")
			var rib_root := rib.get_parent() as Node3D
			rib_root.reparent(pivot,true)
		var stripe := _box(pivot.position+Vector3(0,-0.5,0.27),Vector3(3.0,0.18,0.12),"#875c45")
		var stripe_root := stripe.get_parent() as Node3D
		stripe_root.reparent(pivot,true)
	_sign_text("CINDER TRANSFER",Vector3(-106,y+4.78,-60.05),0.0,0.009)
	# Rock clusters conceal the retaining structure, avoiding roads and tracks.
	var random := RandomNumberGenerator.new()
	random.seed = 90090
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#68695f"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = rock
	var sites: Array[Vector2] = []
	for attempt in range(600):
		if sites.size()>=48:
			break
		var site := Vector2(random.randf_range(-136.0,-84.0),random.randf_range(-75.0,-7.0))
		if absf(site.x-cinder_road_x(site.y))<7.0 or Rect2(-112,-56,24,51).has_point(site) or Rect2(-129,-78,33,31).has_point(site):
			continue
		sites.append(site)
	group.instance_count = sites.size()
	for i in range(sites.size()):
		var site: Vector2 = sites[i]
		var size := Vector3(random.randf_range(1.0,3.2),random.randf_range(0.7,2.4),random.randf_range(1.0,2.8))
		var at := Vector3(site.x,cinder_height(site.x,site.y)+size.y*0.25,site.y)
		group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var rocks := MultiMeshInstance3D.new()
	rocks.name = "CinderRockClusters"
	rocks.multimesh = group
	rocks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rocks)
	cinder_rock_count = sites.size()

func emberwatch_road_x(z: float) -> float:
	return cinder_road_x(-80.0)+3.0*sin((-80.0-z)*0.065)

func emberwatch_height(x: float,z: float) -> float:
	var offset := absf(x-emberwatch_road_x(z))
	var grade := 4.8+7.0*(1.0-smoothstep(-154.0,-80.0,z))
	var relief := (2.1+1.25*sin(x*0.18+z*0.13)+0.85*cos(z*0.19))*smoothstep(3.0,12.0,offset)
	var h := grade+relief
	var pad_distance := Vector2(maxf(absf(x+105.0)-7.0,0.0),maxf(absf(z+138.0)-6.0,0.0)).length()
	h = lerpf(EMBERWATCH_LEVEL,h,smoothstep(0.0,7.0,pad_distance))
	var lookout_distance := Vector2(maxf(absf(x+116.0)-4.0,0.0),maxf(absf(z+153.0)-3.0,0.0)).length()
	h = lerpf(EMBERWATCH_LOOKOUT_LEVEL,h,smoothstep(0.0,4.0,lookout_distance))
	return lerpf(h,cinder_height(x,-80.0),smoothstep(-92.0,-80.0,z))

func _build_emberwatch() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(-160,-80,2):
			var a := Vector3(x,emberwatch_height(x,z),z)
			var b := Vector3(x+2,emberwatch_height(x+2,z),z)
			var c := Vector3(x,emberwatch_height(x,z+2),z+2)
			var d := Vector3(x+2,emberwatch_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#4e5e44").lerp(Color("#747960"),0.5+0.5*sin(vertex.x*0.19+vertex.z*0.13))
				var ground := grass.lerp(Color("#807d71"),smoothstep(8.0,15.0,vertex.y)*0.65)
				var tint := terrain_shoulder_tint(vertex,vertex.x-emberwatch_road_x(vertex.z),2.0,Color("#9b907d"),ground)
				if Rect2(-129,-140,18,4).has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#898377")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "EmberwatchTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(-156,-80,8):
			_box(Vector3(x,emberwatch_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Northern edge opens into Meridian Array.
	# Walk-in relay building, western entry and graded gravel access.
	var y := EMBERWATCH_LEVEL
	_box(Vector3(-105,y+0.025,-138),Vector3(12,0.05,10),"#a5a29a")
	for spec in [[Vector3(-105,y+1.5,-143),Vector3(12,3,0.24)],[Vector3(-105,y+1.5,-133),Vector3(12,3,0.24)],[Vector3(-99,y+1.5,-138),Vector3(0.24,3,10)],[Vector3(-111,y+1.5,-141),Vector3(0.24,3,4)],[Vector3(-111,y+1.5,-135),Vector3(0.24,3,4)],[Vector3(-111,y+2.65,-138),Vector3(0.24,0.7,2)]]:
		_box(spec[0],spec[1],"#8b8b7e",true)
		emberwatch_wall_count += 1
	_box(Vector3(-105,y+3.16,-138),Vector3(12.5,0.32,10.5),"#454b4d",true)
	_sign_text("EMBERWATCH RELAY",Vector3(-111.16,y+2.66,-138),-PI*0.5,0.006)
	# Interior furniture is built separately in _build_emberwatch_relay_interior().
	var access := SurfaceTool.new()
	access.begin(Mesh.PRIMITIVE_TRIANGLES)
	access.set_material(world._material(Color("#8c8370")))
	for x in range(-132,-111,2):
		var end_x := mini(x+2,-111)
		for v in [Vector2(x,-140),Vector2(end_x,-140),Vector2(x,-138),Vector2(end_x,-140),Vector2(end_x,-138),Vector2(x,-138),Vector2(x,-138),Vector2(end_x,-138),Vector2(x,-136),Vector2(end_x,-138),Vector2(end_x,-136),Vector2(x,-136)]:
			access.add_vertex(Vector3(v.x,emberwatch_height(v.x,v.y)+0.04,v.y))
	access.generate_normals()
	var spur := MeshInstance3D.new()
	spur.name = "EmberwatchRelayAccess"
	spur.mesh = access.commit()
	add_child(spur)
	driving_surfaces.append({"rect":Rect2(-132,-140,21,4),"kind":"gravel"})
	# Lattice relay tower on a separate footing, clear of the doorway and road.
	var mast_at := Vector3(-94,emberwatch_height(-94,-138),-138)
	emberwatch_mast = _box(mast_at+Vector3(0,0.20,0),Vector3(3.0,0.40,3.0),"#a5a29a",true)
	emberwatch_mast.name = "EmberwatchMastFoundation"
	for sx in [-1.0,1.0]:
		for sz in [-1.0,1.0]:
			_yard_bar(mast_at+Vector3(sx*1.1,0.4,sz*1.1),mast_at+Vector3(sx*0.32,12.4,sz*0.32),0.11,"#676d70",true)
	for h in [3.0,6.0,9.0,12.0]:
		var radius := lerpf(1.1,0.32,h/12.4)
		for side in [-1.0,1.0]:
			_yard_bar(mast_at+Vector3(-radius,h,side*radius),mast_at+Vector3(radius,h,side*radius),0.09,"#454b4d")
			_yard_bar(mast_at+Vector3(side*radius,h,-radius),mast_at+Vector3(side*radius,h,radius),0.09,"#454b4d")
	_box(mast_at+Vector3(0,12.9,0),Vector3(0.12,1.1,0.12),"#676d70")
	_box(mast_at+Vector3(0,12.2,0),Vector3(2.3,0.10,0.10),"#727779")
	_box(mast_at+Vector3(0,11.8,0),Vector3(0.10,0.10,2.0),"#727779")
	_build_emberwatch_nature()

func meridian_road_x(z: float) -> float:
	return emberwatch_road_x(-160.0)+2.5*sin((-160.0-z)*0.045)

func meridian_height(x: float,z: float) -> float:
	var offset := absf(x-meridian_road_x(z))
	var h := 12.1+0.9*(1.0-smoothstep(-225.0,-160.0,z))+1.1*sin(x*0.19+z*0.13)*smoothstep(3.0,12.0,offset)
	var yard_distance := Vector2(maxf(absf(x+100.5)-18.5,0.0),maxf(absf(z+201.0)-31.0,0.0)).length()
	h = lerpf(MERIDIAN_LEVEL,h,smoothstep(0.0,5.0,yard_distance))
	return lerpf(h,emberwatch_height(x,-160.0),smoothstep(-172.0,-160.0,z))

func _build_meridian() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(-240,-160,2):
			var a := Vector3(x,meridian_height(x,z),z)
			var b := Vector3(x+2,meridian_height(x+2,z),z)
			var c := Vector3(x,meridian_height(x,z+2),z+2)
			var d := Vector3(x+2,meridian_height(x+2,z+2),z+2)
			for vertex in [a,b,c,b,d,c]:
				var grass := Color("#59644b").lerp(Color("#817d6e"),0.5+0.5*sin(vertex.x*0.21+vertex.z*0.19))
				var tint := terrain_shoulder_tint(vertex,vertex.x-meridian_road_x(vertex.z),2.0,Color("#9b907d"),grass)
				if MERIDIAN_YARD.has_point(Vector2(vertex.x,vertex.z)):
					tint = Color("#898377").lerp(Color("#77766d"),0.5+0.5*sin(vertex.x*0.5+vertex.z*0.4))
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "MeridianTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(-236,-160,8):
			_box(Vector3(x,meridian_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	# Two static parabolic dishes on physical supports; their bowls are decorative.
	_build_meridian_dish(Vector3(-96,MERIDIAN_LEVEL,-185),-0.42)
	_build_meridian_dish(Vector3(-96,MERIDIAN_LEVEL,-207),0.38)
	# A walk-in control building with a clear west-facing entrance.
	var y := MERIDIAN_LEVEL
	_box(Vector3(-110,y+0.025,-225),Vector3(14,0.05,10),"#a5a29a")
	for spec in [[Vector3(-110,y+1.6,-230),Vector3(14,3.2,0.24)],[Vector3(-110,y+1.6,-220),Vector3(14,3.2,0.24)],[Vector3(-103,y+1.6,-225),Vector3(0.24,3.2,10)],[Vector3(-117,y+1.6,-228.1),Vector3(0.24,3.2,3.8)],[Vector3(-117,y+1.6,-221.9),Vector3(0.24,3.2,3.8)],[Vector3(-117,y+2.8,-225),Vector3(0.24,0.8,2.4)]]:
		_box(spec[0],spec[1],"#8b8b7e",true)
		meridian_wall_count += 1
	_box(Vector3(-110,y+3.36,-225),Vector3(14.5,0.32,10.5),"#454b4d",true)
	_sign_text("MERIDIAN CONTROL",Vector3(-117.16,y+2.8,-225),-PI*0.5,0.006)
	# Research equipment is built separately in _build_meridian_research_center().
	var access := SurfaceTool.new()
	access.begin(Mesh.PRIMITIVE_TRIANGLES)
	access.set_material(world._material(Color("#8c8370")))
	for x in range(-134,-117,2):
		var end_x := mini(x+2,-117)
		for z in [-227,-225]:
			for v in [Vector2(x,z),Vector2(end_x,z),Vector2(x,z+2),Vector2(end_x,z),Vector2(end_x,z+2),Vector2(x,z+2)]:
				access.add_vertex(Vector3(v.x,meridian_height(v.x,v.y)+0.04,v.y))
	access.generate_normals()
	var spur := MeshInstance3D.new()
	spur.name = "MeridianControlAccess"
	spur.mesh = access.commit()
	add_child(spur)
	driving_surfaces.append({"rect":Rect2(-134,-227,17,4),"kind":"gravel"})
	# Small static transformer hut beside the service yard, away from the access.
	_box(Vector3(-111,y+1.3,-191),Vector3(5,2.6,4),"#77766d",true)
	_box(Vector3(-111,y+2.73,-191),Vector3(5.4,0.26,4.4),"#454b4d",true)
	_box(Vector3(-113.54,y+1.02,-191),Vector3(0.06,2.04,1.15),"#454b4d")
	_sign_text("POWER",Vector3(-113.59,y+2.13,-191),-PI*0.5,0.004)

# Northward extension. Existing Meridian edge is sampled exactly at the seam.
func silvercrest_road_x(z: float) -> float:
	return meridian_road_x(-240.0)+3.0*sin((-240.0-z)*0.043)

func silvercrest_height(x: float,z: float) -> float:
	var distance := absf(x-silvercrest_road_x(z))
	var h := 13.0+1.6*(1.0-smoothstep(-315.0,-240.0,z))+1.4*sin(x*0.17+z*0.11)*smoothstep(4.0,12.0,distance)
	var pad := Vector2(maxf(absf(x+110.5)-19.5,0.0),maxf(absf(z+286.0)-5.0,0.0)).length()
	h = lerpf(SILVERCREST_LEVEL,h,smoothstep(0.0,6.0,pad))
	return lerpf(h,meridian_height(x,-240.0),smoothstep(-252.0,-240.0,z))

func _build_silvercrest() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world.terrain_surface_material())
	for x in range(-140,-80,2):
		for z in range(-320,-240,2):
			for point in [Vector2(x,z),Vector2(x+2,z),Vector2(x,z+2),Vector2(x+2,z),Vector2(x+2,z+2),Vector2(x,z+2)]:
				var vertex := Vector3(point.x,silvercrest_height(point.x,point.y),point.y)
				var grass := Color("#526047").lerp(Color("#827d70"),0.5+0.5*sin(point.x*0.19+point.y*0.13))
				var tint := terrain_shoulder_tint(vertex,point.x-silvercrest_road_x(point.y),2.0,Color("#9b907d"),grass)
				if Rect2(-132,-291,41,10).has_point(point):
					tint = Color("#898377")
				surface.set_color(tint)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var terrain := surface.commit()
	var node := MeshInstance3D.new()
	node.name = "SilvercrestTerrain"
	node.mesh = terrain
	add_child(node)
	var body := StaticBody3D.new()
	body.collision_layer = 4
	var collider := CollisionShape3D.new()
	collider.shape = terrain.create_trimesh_shape()
	body.add_child(collider)
	add_child(body)
	for x in [-139.5,-80.15]:
		for z in range(-316,-240,8):
			_box(Vector3(x,silvercrest_height(x,z)+0.2,z),Vector3(0.25,8,8),"#70746a",true)
	for x in range(-136,-80,8):
		_box(Vector3(x,silvercrest_height(x,-319.5)+0.2,-319.5),Vector3(8,8,0.25),"#70746a",true)
	_box(Vector3(-82,silvercrest_height(-82,-319.5)+0.2,-319.5),Vector3(4,8,0.25),"#70746a",true)
	# Open roadside shelter, clear parking apron and bench.
	var y := SILVERCREST_LEVEL
	for x in [-101.0,-95.0]:
		for z in [-289.0,-284.0]:
			_box(Vector3(x,y+1.25,z),Vector3(0.20,2.5,0.20),"#655645",true)
	_box(Vector3(-98,y+2.60,-286.5),Vector3(6.6,0.20,5.6),"#56514e")
	_box(Vector3(-98,y+0.48,-289),Vector3(2.5,0.12,0.46),"#655645",true)
	for x in [-99.0,-97.0]:
		_box(Vector3(x,y+0.23,-289),Vector3(0.14,0.46,0.36),"#676d70",true)
	_sign_text("SILVERCREST PASS",Vector3(-98,y+2.39,-283.65),0.0,0.006)
	driving_surfaces.append({"rect":Rect2(-132,-291,41,10),"kind":"gravel"})
	_build_silvercrest_trees()
	_build_silvercrest_details()

func _build_silvercrest_details() -> void:
	var y := SILVERCREST_LEVEL
	# Picnic furniture sits off the through-road, on the level apron.
	var table := _box(Vector3(-109,y+0.78,-287.5),Vector3(2.4,0.12,0.85),"#655645",true)
	table.name = "SilvercrestPicnicTable"
	for x in [-109.85,-108.15]:
		_box(Vector3(x,y+0.36,-287.5),Vector3(0.13,0.72,0.72),"#676d70",true)
	for z in [-288.45,-286.55]:
		_box(Vector3(-109,y+0.44,z),Vector3(2.4,0.12,0.35),"#87715a",true)
		for x in [-109.85,-108.15]:
			_box(Vector3(x,y+0.20,z),Vector3(0.13,0.40,0.30),"#676d70",true)
	# Information board faces the open apron, away from the shelter entrance.
	for x in [-93.2,-91.8]:
		_box(Vector3(x,y+0.95,-290),Vector3(0.13,1.9,0.13),"#655645",true)
	_box(Vector3(-92.5,y+1.50,-290),Vector3(1.7,0.90,0.12),"#655645",true)
	_box(Vector3(-92.5,y+1.50,-289.92),Vector3(1.55,0.76,0.035),"#a5a29a")
	_sign_text("SILVERCREST",Vector3(-92.5,y+1.71,-289.89),0.0,0.0035)
	_sign_text("REST AREA",Vector3(-92.5,y+1.42,-289.89),0.0,0.0035)
	# Short roadside guideposts are outside the driving strip and non-colliding.
	for z in [-250.0,-278.0,-300.0,-312.0]:
		for side in [-1.0,1.0]:
			var x := silvercrest_road_x(z)+side*4.4
			var ground := silvercrest_height(x,z)
			_box(Vector3(x,ground+0.42,z),Vector3(0.13,0.84,0.13),"#a5a29a")
			_box(Vector3(x,ground+0.67,z),Vector3(0.15,0.12,0.15),"#986b54")
			silvercrest_marker_count += 1
	# One shared rock mesh and batch, kept outside the road and picnic area.
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 7
	mesh.rings = 4
	mesh.material = world._material(Color("#68695f"))
	var rocks := MultiMesh.new()
	rocks.transform_format = MultiMesh.TRANSFORM_3D
	rocks.mesh = mesh
	var sites: Array[Vector2] = []
	for z in [-309,-301,-295,-275,-269,-261]:
		for x in [-137,-112,-89]:
			if absf(float(x)-silvercrest_road_x(float(z)))>7.0:
				sites.append(Vector2(x,z))
	rocks.instance_count = sites.size()
	for i in range(sites.size()):
		var point := sites[i]
		var size := Vector3(1.0+0.6*absf(sin(i*2.7)),0.65+0.4*absf(cos(i*1.7)),0.8+0.5*absf(cos(i*2.1)))
		var at := Vector3(point.x,silvercrest_height(point.x,point.y)+size.y*0.25,point.y)
		rocks.set_instance_transform(i,Transform3D(Basis(Vector3.UP,float(i)*1.3).scaled(size),at))
	var batch := MultiMeshInstance3D.new()
	batch.name = "SilvercrestRocks"
	batch.multimesh = rocks
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	silvercrest_rock_count = sites.size()

func _build_silvercrest_trees() -> void:
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	var sites: Array[Vector2] = []
	for z in [-313,-305,-298,-273,-265,-257]:
		for x in [-135,-116,-105,-87]:
			var point := Vector2(x,z)
			if absf(point.x-silvercrest_road_x(point.y))>6.0:
				sites.append(point)
	trunks.instance_count = sites.size()
	crowns.instance_count = sites.size()
	for i in range(sites.size()):
		var point := sites[i]
		var at := Vector3(point.x,silvercrest_height(point.x,point.y),point.y)
		var h := 4.8+1.6*(0.5+0.5*sin(float(i)*2.1))
		var width := h*0.07
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(h*0.55,h*0.8,h*0.55)),at+Vector3.UP*h*0.64))
		var trunk := StaticBody3D.new()
		trunk.position = at+Vector3.UP*h*0.425
		var shape := CylinderShape3D.new()
		shape.radius = width*0.5
		shape.height = h*0.85
		var coll := CollisionShape3D.new()
		coll.shape = shape
		trunk.add_child(coll)
		add_child(trunk)
	for spec in [["SilvercrestTrunks",trunks],["SilvercrestCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	silvercrest_tree_count = sites.size()

func _build_meridian_research_center() -> void:
	var y := MERIDIAN_LEVEL
	# Three server racks face south, away from the unobstructed central aisle.
	for x in [-105.0,-107.0,-109.0]:
		var rack := _box(Vector3(x,y+1.16,-229.05),Vector3(1.45,2.32,1.30),"#343b3c",true)
		rack.name = "MeridianServerRack%d" % meridian_server_count
		for i in range(6):
			var h := 0.36+float(i)*0.32
			_box(Vector3(x,y+h,-228.38),Vector3(1.29,0.27,0.055),"#676d70")
			_box(Vector3(x-0.18,y+h,-228.34),Vector3(0.62,0.075,0.035),"#292e31")
			for dx in [0.26,0.42,0.55]:
				_box(Vector3(x+dx,y+h,-228.31),Vector3(0.055,0.055,0.035),"#688b83")
		meridian_server_count += 1
		meridian_equipment_count += 1
	# Main terminal faces the entrance; activation state is assigned after construction.
	var console := _box(Vector3(-103.95,y+0.52,-225),Vector3(1.3,1.04,2.6),"#676d70",true)
	console.name = "MeridianMainTerminal"
	_box(Vector3(-103.93,y+1.52,-225),Vector3(0.74,0.78,1.86),"#454b4d",true)
	meridian_terminal_display = _box(MERIDIAN_TERMINAL,Vector3(0.045,0.46,1.57),"#242d31")
	meridian_terminal_display.name = "MeridianTerminalDisplay"
	_box(Vector3(-104.36,y+1.08,-225),Vector3(0.39,0.06,1.18),"#292e31")
	for i in range(4):
		_box(Vector3(-104.49+float(i)*0.085,y+1.12,-225),Vector3(0.055,0.025,1.06),"#727779")
	for z in [-226.04,-225.85,-224.15,-223.96]:
		_box(Vector3(-104.36,y+1.09,z),Vector3(0.09,0.065,0.09),"#967846")
	meridian_equipment_count += 1
	# Long instrument bench with oscilloscope-style enclosure and cable sockets.
	var bench := _box(Vector3(-113.4,y+0.91,-228.85),Vector3(4.0,0.14,1.1),"#655645",true)
	bench.name = "MeridianInstrumentBench"
	for x in [-115.15,-111.65]:
		_box(Vector3(x,y+0.42,-228.85),Vector3(0.14,0.84,0.9),"#676d70",true)
	_box(Vector3(-114.2,y+1.23,-228.92),Vector3(1.05,0.50,0.62),"#85877b")
	_box(Vector3(-114.38,y+1.25,-228.59),Vector3(0.56,0.29,0.045),"#242d31")
	for h in [1.12,1.34]:
		_box(Vector3(-113.83,y+h,-228.57),Vector3(0.12,0.12,0.045),"#454b4d")
	_box(Vector3(-112.65,y+1.16,-228.9),Vector3(0.82,0.36,0.63),"#676d70")
	for x in [-112.86,-112.65,-112.44]:
		_box(Vector3(x,y+1.19,-228.56),Vector3(0.075,0.075,0.04),"#292e31")
	meridian_equipment_count += 1
	# Separate research table with a passive receiver sample under a transparent cover.
	var table := _box(Vector3(-110.5,y+0.94,-221.5),Vector3(3.2,0.15,1.35),"#a5a29a",true)
	table.name = "MeridianResearchTable"
	for x in [-111.85,-109.15]:
		_box(Vector3(x,y+0.44,-221.5),Vector3(0.15,0.88,1.1),"#676d70",true)
	_box(Vector3(-110.5,y+1.12,-221.5),Vector3(1.55,0.22,0.88),"#454b4d")
	for x in [-110.98,-110.02]:
		_box(Vector3(x,y+1.30,-221.5),Vector3(0.22,0.14,0.64),"#875c45")
	_yard_cylinder(Vector3(-110.5,y+1.42,-221.5),0.23,0.46,"#727779",true)
	var cover := _box(Vector3(-110.5,y+1.63,-221.5),Vector3(1.70,0.72,1.02),"#8eaaab")
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.52,0.70,0.72,0.18)
	glass.roughness = 0.18
	cover.material_override = glass
	meridian_equipment_count += 1
	var cabinet := _box(Vector3(-105.4,y+0.95,-220.85),Vector3(2.5,1.9,1.05),"#676d70",true)
	cabinet.name = "MeridianArchiveCabinet"
	for x in [-106.03,-104.77]:
		_box(Vector3(x,y+0.95,-221.39),Vector3(1.12,1.75,0.06),"#85877b")
		_box(Vector3(x,y+1.02,-221.43),Vector3(0.35,0.065,0.055),"#343b3c")
	meridian_equipment_count += 1
	# High cable routes link racks and terminal without obstructing the player.
	for x in [-105.0,-107.0,-109.0]:
		_yard_bar(Vector3(x,y+2.35,-229.05),Vector3(x,y+2.92,-229.05),0.075,"#343b3c")
		_yard_bar(Vector3(x,y+2.92,-229.05),Vector3(x,y+2.92,-227.2),0.075,"#343b3c")
		meridian_cable_count += 2
	_yard_bar(Vector3(-109,y+2.92,-227.2),Vector3(-103.95,y+2.92,-227.2),0.11,"#454b4d")
	_yard_bar(Vector3(-103.95,y+2.92,-227.2),Vector3(-103.95,y+2.92,-225),0.11,"#454b4d")
	_yard_bar(Vector3(-103.95,y+2.92,-225),Vector3(-103.95,y+1.91,-225),0.075,"#343b3c")
	meridian_cable_count += 3
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#d2ccb9")
	glow.emission_enabled = true
	glow.emission = Color("#d2ccb9")
	glow.emission_energy_multiplier = 0.5
	for at in [Vector3(-113,y+3.03,-225),Vector3(-106.5,y+3.03,-225)]:
		_box(at+Vector3(0,0.08,0),Vector3(1.5,0.13,0.35),"#454b4d")
		var diffuser := _box(at,Vector3(1.3,0.04,0.24),"#c9c1a7")
		diffuser.material_override = glow
		var light := OmniLight3D.new()
		light.name = "MeridianLabLight%d" % meridian_lab_lights.size()
		light.position = at+Vector3(0,-0.13,0)
		light.light_color = Color("#d6c6a5")
		light.light_energy = 0.42
		light.omni_range = 7.0
		light.shadow_enabled = false
		add_child(light)
		meridian_lab_lights.append(light)

func _build_meridian_activation() -> void:
	meridian_terminal_material = StandardMaterial3D.new()
	meridian_terminal_material.emission_enabled = true
	meridian_terminal_display.material_override = meridian_terminal_material
	meridian_activation_audio = AudioStreamPlayer3D.new()
	meridian_activation_audio.name = "MeridianReturnAudio"
	meridian_activation_audio.position = MERIDIAN_TERMINAL
	meridian_activation_audio.stream = _make_meridian_activation_audio(false)
	meridian_activation_audio.unit_size = 3.0
	meridian_activation_audio.max_distance = 15.0
	meridian_activation_audio.volume_db = -20.0
	add_child(meridian_activation_audio)
	meridian_dish_audio = AudioStreamPlayer3D.new()
	meridian_dish_audio.name = "MeridianDishMotorAudio"
	meridian_dish_audio.position = Vector3(-96,MERIDIAN_LEVEL+4.0,-196)
	meridian_dish_audio.stream = _make_meridian_activation_audio(true)
	meridian_dish_audio.unit_size = 8.0
	meridian_dish_audio.max_distance = 38.0
	meridian_dish_audio.volume_db = -23.0
	add_child(meridian_dish_audio)
	_restore_meridian_activation(false)

func _make_meridian_activation_audio(motor: bool) -> AudioStreamWAV:
	# Original bounded electronic and mechanical sound effects, not speech.
	var count := 132300
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var random := RandomNumberGenerator.new()
	random.seed = 99099 if motor else 99100
	var noise := 0.0
	for i in range(count):
		var t := float(i)/22050.0
		noise = lerpf(noise,random.randf_range(-1.0,1.0),0.12)
		var fade := smoothstep(0.0,0.35,t)*(1.0-smoothstep(5.35,6.0,t))
		var value := noise*0.12
		if motor:
			value += 0.24*sin(TAU*(46.0*t+2.0*t*t))+0.12*sin(TAU*93.0*t)*(0.65+0.35*sin(TAU*3.0*t))
		else:
			value += 0.15*sin(TAU*(130.0*t+11.0*t*t))
			for start in [0.55,2.1,3.8,5.0]:
				var u: float = t-start
				if u>=0.0 and u<0.5:
					value += sin(TAU*(380.0*u+60.0*u*u))*sin(PI*u/0.5)*0.32
		bytes.encode_s16(i*2,roundi(clampf(value*fade,-1.0,1.0)*14000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = bytes
	return stream

func _update_meridian_activation_pose() -> void:
	var progress := clampf(meridian_activation_elapsed/MERIDIAN_ACTIVATION_DURATION,0.0,1.0)
	var eased := smoothstep(0.0,1.0,progress)
	for i in range(meridian_dish_pivots.size()):
		meridian_dish_pivots[i].rotation.x = lerpf(meridian_dish_rest_tilts[i],0.48,eased)
		meridian_dish_pivots[i].rotation.y = lerpf(0.0,0.68,eased)
	if not is_instance_valid(meridian_terminal_material):
		return
	var color := Color("#242d31")
	var emission := 0.0
	var energy := 0.42
	if meridian_activation_running:
		color = Color("#b36d39").lerp(Color("#82d3ad"),progress)
		emission = 0.35+0.65*progress
		energy += 0.18*sin(PI*progress)
	elif meridian_activated:
		color = Color("#82d3ad")
		emission = 0.8
	meridian_terminal_material.albedo_color = color
	meridian_terminal_material.emission = color
	meridian_terminal_material.emission_energy_multiplier = emission
	for light in meridian_lab_lights:
		light.light_energy = energy

func _restore_meridian_activation(activated: bool) -> void:
	meridian_activated = activated
	meridian_activation_running = false
	meridian_activation_elapsed = MERIDIAN_ACTIVATION_DURATION if activated else 0.0
	meridian_return_remaining = 0.0
	if is_instance_valid(meridian_activation_audio):
		meridian_activation_audio.stop()
	if is_instance_valid(meridian_dish_audio):
		meridian_dish_audio.stop()
	_update_meridian_activation_pose()

func can_activate_meridian(point: Vector3,on_foot: bool) -> bool:
	return on_foot and emberwatch_transmission_found and not meridian_activation_running and MERIDIAN_CONTROL_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-MERIDIAN_LEVEL)<0.6 and point.distance_to(MERIDIAN_TERMINAL)<2.3

func activate_meridian(point: Vector3,on_foot: bool) -> bool:
	if not can_activate_meridian(point,on_foot):
		return false
	if meridian_activated:
		meridian_return_remaining = 20.0
		return true
	meridian_activation_elapsed = 0.0
	meridian_activation_running = true
	_update_meridian_activation_pose()
	if is_instance_valid(meridian_activation_audio):
		meridian_activation_audio.play()
	if is_instance_valid(meridian_dish_audio):
		meridian_dish_audio.play()
	return true

func advance_meridian_activation(delta: float) -> void:
	meridian_return_remaining = maxf(0.0,meridian_return_remaining-maxf(delta,0.0))
	if not meridian_activation_running:
		return
	meridian_activation_elapsed = minf(MERIDIAN_ACTIVATION_DURATION,meridian_activation_elapsed+maxf(delta,0.0))
	if meridian_activation_elapsed>=MERIDIAN_ACTIVATION_DURATION:
		meridian_activation_running = false
		meridian_activated = true
		meridian_return_remaining = 20.0
		if is_instance_valid(meridian_activation_audio):
			meridian_activation_audio.stop()
		if is_instance_valid(meridian_dish_audio):
			meridian_dish_audio.stop()
	_update_meridian_activation_pose()

func _meridian_dish_vertex(r: float,a: float) -> Vector3:
	return Vector3(r*cos(a),1.75*pow(r/4.5,2.0),r*sin(a))

func _build_meridian_dish(at: Vector3,tilt: float) -> void:
	var foundation := _box(at+Vector3(0,0.20,0),Vector3(4.2,0.40,4.2),"#a5a29a",true)
	foundation.name = "MeridianDishFoundation%d" % meridian_dish_count
	_box(at+Vector3(0,2.15,0),Vector3(1.45,3.9,1.45),"#676d70",true)
	# Connect the pedestal to the raised dish pivot; no floating bowl.
	_box(at+Vector3(0,4.62,0),Vector3(1.1,1.24,1.1),"#454b4d",true)
	for side in [-1.0,1.0]:
		_yard_bar(at+Vector3(side*1.7,0.4,0),at+Vector3(side*0.6,3.8,0),0.22,"#454b4d",true)
	var pivot := Node3D.new()
	pivot.name = "MeridianDish%d" % meridian_dish_count
	pivot.position = at+Vector3(0,5.2,0)
	pivot.rotation.x = tilt
	add_child(pivot)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#a6aaa6")
	mat.metallic = 0.30
	mat.roughness = 0.68
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	# Triangulated bowl, 48 angular segments and six radial bands.
	for i in range(48):
		var a := TAU*float(i)/48.0
		var b := TAU*float(i+1)/48.0
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(_meridian_dish_vertex(0.75,a))
		st.add_vertex(_meridian_dish_vertex(0.75,b))
		for j in range(1,6):
			var r0 := float(j)*0.75
			var r1 := float(j+1)*0.75
			for v in [_meridian_dish_vertex(r0,a),_meridian_dish_vertex(r1,a),_meridian_dish_vertex(r0,b),_meridian_dish_vertex(r1,a),_meridian_dish_vertex(r1,b),_meridian_dish_vertex(r0,b)]:
				st.add_vertex(v)
	st.generate_normals()
	var dish := MeshInstance3D.new()
	dish.name = "MeridianParabolicBowl"
	dish.mesh = st.commit()
	pivot.add_child(dish)
	meridian_dish_meshes.append(dish)
	meridian_dish_pivots.append(pivot)
	meridian_dish_rest_tilts.append(tilt)
	# Feed horn and three structural supports in the same tilted local coordinate system.
	var horn := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.32
	cylinder.bottom_radius = 0.23
	cylinder.height = 0.9
	cylinder.radial_segments = 12
	cylinder.material = world._material(Color("#454b4d"))
	horn.mesh = cylinder
	horn.position = Vector3(0,3.0,0)
	pivot.add_child(horn)
	for i in range(3):
		var a := TAU*float(i)/3.0
		var start := _meridian_dish_vertex(4.3,a)
		var finish := Vector3(0,2.85,0)
		var direction := finish-start
		var support := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.095,direction.length(),0.095)
		mesh.material = world._material(Color("#676d70"))
		support.mesh = mesh
		support.position = (start+finish)*0.5
		support.basis = Basis(Quaternion(Vector3.UP,direction.normalized()))
		pivot.add_child(support)
	meridian_dish_count += 1

func _build_emberwatch_nature() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 93093
	var sites: Array[Vector2] = []
	for attempt in range(1600):
		if sites.size()>=54:
			break
		var site := Vector2(random.randf_range(-136.0,-84.0),random.randf_range(-155.0,-86.0))
		if absf(site.x-emberwatch_road_x(site.y))<6.0 or Rect2(-134,-149,45,22).has_point(site) or EMBERWATCH_FOOTPATH.grow(2.0).has_point(site) or EMBERWATCH_LOOKOUT.grow(2.0).has_point(site):
			continue
		var clear := true
		for prior in sites:
			if prior.distance_to(site)<3.0:
				clear = false
				break
		if clear:
			sites.append(site)
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#68695f"))
	var rocks := MultiMesh.new()
	rocks.transform_format = MultiMesh.TRANSFORM_3D
	rocks.mesh = rock
	rocks.instance_count = mini(36,sites.size())
	for i in range(rocks.instance_count):
		var site: Vector2 = sites[i]
		var size := Vector3(random.randf_range(1.2,3.4),random.randf_range(0.8,2.7),random.randf_range(1.2,3.0))
		var at := Vector3(site.x,emberwatch_height(site.x,site.y)+size.y*0.25,site.y)
		rocks.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(size),at))
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = maxi(0,sites.size()-36)
	crowns.instance_count = trunks.instance_count
	for i in range(trunks.instance_count):
		var site: Vector2 = sites[i+36]
		var at := Vector3(site.x,emberwatch_height(site.x,site.y),site.y)
		var h := random.randf_range(4.0,6.8)
		var width := h*0.07
		trunks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(width,h*0.85,width)),at+Vector3.UP*h*0.425))
		crowns.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(h*0.55,h*0.8,h*0.55)),at+Vector3.UP*h*0.64))
		var trunk := StaticBody3D.new()
		trunk.position = at+Vector3.UP*h*0.425
		var shape := CylinderShape3D.new()
		shape.radius = width*0.5
		shape.height = h*0.85
		var coll := CollisionShape3D.new()
		coll.shape = shape
		trunk.add_child(coll)
		add_child(trunk)
	for spec in [["EmberwatchRocks",rocks],["EmberwatchTrunks",trunks],["EmberwatchCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	emberwatch_rock_count = rocks.instance_count
	emberwatch_tree_count = trunks.instance_count
	emberwatch_nature_sites = sites

func _build_emberwatch_atmosphere() -> void:
	# Two-metre soil path follows the same terrain triangles as the physical ground.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(world._material(Color("#87715a")))
	for z in range(-150,-110,2):
		# The existing gravel station access crosses the path.
		if z>=-140 and z< -136:
			continue
		for v in [Vector2(-116,z),Vector2(-114,z),Vector2(-116,z+2),Vector2(-114,z),Vector2(-114,z+2),Vector2(-116,z+2)]:
			surface.add_vertex(Vector3(v.x,emberwatch_height(v.x,v.y)+0.04,v.y))
	surface.generate_normals()
	var path := MeshInstance3D.new()
	path.name = "EmberwatchFootpath"
	path.mesh = surface.commit()
	add_child(path)
	driving_surfaces.append({"rect":EMBERWATCH_FOOTPATH,"kind":"soil"})
	# Level lookout clearing, with a central south entrance and east-facing view.
	var y := EMBERWATCH_LOOKOUT_LEVEL
	var deck := _box(Vector3(-116,y+0.025,-153),Vector3(8,0.05,6),"#898377")
	deck.name = "EmberwatchLookoutDeck"
	driving_surfaces.append({"rect":EMBERWATCH_LOOKOUT,"kind":"gravel"})
	for spec in [[Vector2(-119.65,-155.65),Vector2(-112.35,-155.65)],[Vector2(-119.65,-155.65),Vector2(-119.65,-150.35)],[Vector2(-112.35,-155.65),Vector2(-112.35,-150.35)],[Vector2(-119.65,-150.35),Vector2(-116.25,-150.35)],[Vector2(-113.75,-150.35),Vector2(-112.35,-150.35)]]:
		var a: Vector2 = spec[0]
		var b: Vector2 = spec[1]
		for h in [0.48,1.05]:
			_yard_bar(Vector3(a.x,y+h,a.y),Vector3(b.x,y+h,b.y),0.10,"#676d70",true)
		var count := maxi(1,ceili(a.distance_to(b)/2.0))
		for i in range(count+1):
			var p := a.lerp(b,float(i)/float(count))
			_box(Vector3(p.x,y+0.53,p.y),Vector3(0.12,1.06,0.12),"#676d70",true)
		emberwatch_lookout_rail_count += 1
	# Bench faces the open highland view; it does not block the central aisle.
	_box(Vector3(-118.5,y+0.47,-153),Vector3(0.52,0.12,1.9),"#655645",true)
	_box(Vector3(-118.79,y+0.82,-153),Vector3(0.10,0.52,1.9),"#655645",true)
	for z in [-153.65,-152.35]:
		_box(Vector3(-118.5,y+0.22,z),Vector3(0.43,0.44,0.11),"#676d70",true)
	_box(Vector3(-117.4,y+0.85,-150.7),Vector3(0.12,1.7,0.12),"#676d70",true)
	_box(Vector3(-117.4,y+1.75,-150.7),Vector3(1.7,0.42,0.10),"#655645")
	_sign_text("EMBERWATCH LOOKOUT",Vector3(-117.4,y+1.75,-150.63),0.0,0.0045)
	# Bounded small foliage and scree batches, with existing large objects excluded.
	var random := RandomNumberGenerator.new()
	random.seed = 94094
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var stone := SphereMesh.new()
	stone.radius = 0.5
	stone.height = 1.0
	stone.radial_segments = 7
	stone.rings = 4
	stone.material = world._material(Color("#807d71"))
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark"),stone]
	var names := ["EmberwatchGrass","EmberwatchShrubs","EmberwatchScree"]
	var counts := [96,36,18]
	for kind in range(sources.size()):
		var transforms: Array[Transform3D] = []
		for attempt in range(2400):
			if transforms.size()>=counts[kind]:
				break
			var site := Vector2(random.randf_range(-136.0,-84.0),random.randf_range(-155.0,-85.0))
			if not _emberwatch_detail_allowed(site):
				continue
			var scale := random.randf_range(0.65,1.35)
			var size := Vector3.ONE*scale
			var lift := 0.02
			if kind==1:
				size = Vector3(1.0,0.55,0.85)*scale
				lift = size.y*0.36
			elif kind==2:
				size = Vector3(1.6,0.6,1.1)*scale
				lift = size.y*0.23
			var rotation := Basis(Vector3.UP,random.randf_range(0.0,TAU))
			var at := Vector3(site.x,emberwatch_height(site.x,site.y)+lift,site.y)
			transforms.append(Transform3D(Basis(rotation.x*size.x,rotation.y*size.y,rotation.z*size.z),at))
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = sources[kind]
		group.instance_count = transforms.size()
		for i in range(transforms.size()):
			group.set_instance_transform(i,transforms[i])
		var batch := MultiMeshInstance3D.new()
		batch.name = names[kind]
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		emberwatch_detail_count += group.instance_count
	emberwatch_wind = AudioStreamPlayer3D.new()
	emberwatch_wind.name = "EmberwatchWind"
	emberwatch_wind.stream = _make_west_wind()
	emberwatch_wind.unit_size = 8.0
	emberwatch_wind.max_distance = 32.0
	emberwatch_wind.volume_db = -25.0
	add_child(emberwatch_wind)

func _build_emberwatch_relay_interior() -> void:
	var y := EMBERWATCH_LEVEL
	# Equipment is arranged around the perimeter; the western doorway and central aisle remain clear.
	for z in [-141.0,-135.5]:
		var rack := _box(Vector3(-100.1,y+1.13,z),Vector3(1.25,2.26,1.55),"#454b4d",true)
		rack.name = "EmberwatchRadioRack%d" % emberwatch_equipment_count
		for i in range(5):
			var h := 0.40+float(i)*0.35
			_box(Vector3(-100.75,y+h,z),Vector3(0.06,0.29,1.42),"#676d70")
			_box(Vector3(-100.80,y+h,z-0.35),Vector3(0.045,0.12,0.47),"#292e31")
			for dz in [0.12,0.31,0.50]:
				_box(Vector3(-100.81,y+h,z+dz),Vector3(0.035,0.07,0.08),"#967846")
		emberwatch_equipment_count += 1
	var console := _box(Vector3(-100.1,y+0.52,-138),Vector3(1.40,1.04,2.2),"#676d70",true)
	console.name = "EmberwatchControlConsole"
	_box(Vector3(-99.84,y+1.40,-138),Vector3(0.80,0.69,1.65),"#454b4d",true)
	emberwatch_console_display = _box(EMBERWATCH_CONSOLE,Vector3(0.045,0.37,1.28),"#242d31")
	emberwatch_console_display.name = "EmberwatchConsoleDisplay"
	# Monitor, keyboard and rotary controls; sequence state is assigned after construction.
	_box(Vector3(-100.56,y+1.075,-138),Vector3(0.47,0.055,0.91),"#292e31")
	for i in range(4):
		_box(Vector3(-100.58+float(i)*0.10,y+1.11,-138),Vector3(0.065,0.025,0.78),"#727779")
	for z in [-138.89,-138.68,-137.32,-137.11]:
		_box(Vector3(-100.58,y+1.08,z),Vector3(0.09,0.07,0.10),"#967846")
	emberwatch_equipment_count += 1
	var desk := _box(Vector3(-107.5,y+0.86,-142.1),Vector3(3.2,0.16,1.05),"#655645",true)
	desk.name = "EmberwatchMaintenanceDesk"
	for x in [-108.9,-106.1]:
		_box(Vector3(x,y+0.39,-142.1),Vector3(0.14,0.78,0.85),"#676d70",true)
	# Chunky period computer with a dark screen, facing into the room.
	_box(Vector3(-108.2,y+1.24,-142.16),Vector3(0.72,0.61,0.67),"#85877b")
	_box(Vector3(-108.2,y+1.27,-141.81),Vector3(0.55,0.37,0.045),"#292e31")
	_box(Vector3(-108.2,y+0.98,-141.62),Vector3(0.67,0.07,0.30),"#676d70")
	_box(Vector3(-106.7,y+1.09,-142.16),Vector3(0.52,0.30,0.48),"#875c45")
	emberwatch_equipment_count += 1
	var shelf := _box(Vector3(-103.0,y+0.96,-134),Vector3(2.0,1.92,0.8),"#454b4d",true)
	shelf.name = "EmberwatchPartsCabinet"
	for h in [0.44,0.90,1.36]:
		_box(Vector3(-103.0,y+h,-134.42),Vector3(1.80,0.30,0.045),"#676d70")
		_box(Vector3(-103.0,y+h,-134.46),Vector3(0.38,0.06,0.06),"#292e31")
	emberwatch_equipment_count += 1
	# Decorative overhead cable tray and feeder lines stay above head height.
	for z in [-141.0,-138.0,-135.5]:
		_yard_bar(Vector3(-99.65,y+2.67,z),Vector3(-105.0,y+2.67,z),0.065,"#343b3c")
		emberwatch_cable_count += 1
	for x in [-104.85,-105.15]:
		_yard_bar(Vector3(x,y+2.67,-141.0),Vector3(x,y+2.67,-134.0),0.075,"#454b4d")
		emberwatch_cable_count += 1
	for z in [-141.0,-138.0,-135.5]:
		_yard_bar(Vector3(-99.65,y+2.30,z),Vector3(-99.65,y+2.67,z),0.07,"#454b4d")
		emberwatch_cable_count += 1
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#d2ccb9")
	glow.emission_enabled = true
	glow.emission = Color("#d2ccb9")
	glow.emission_energy_multiplier = 0.45
	for z in [-140.4,-135.6]:
		_box(Vector3(-105,y+2.83,z),Vector3(1.45,0.13,0.32),"#454b4d")
		var diffuser := _box(Vector3(-105,y+2.75,z),Vector3(1.25,0.04,0.23),"#c9c1a7")
		diffuser.material_override = glow
		var light := OmniLight3D.new()
		light.name = "EmberwatchInteriorLight%d" % emberwatch_interior_lights.size()
		light.position = Vector3(-105,y+2.65,z)
		light.light_color = Color("#d6c6a5")
		light.light_energy = 0.34
		light.omni_range = 6.0
		light.shadow_enabled = false
		add_child(light)
		emberwatch_interior_lights.append(light)

func _build_emberwatch_sequence() -> void:
	emberwatch_console_material = StandardMaterial3D.new()
	emberwatch_console_material.emission_enabled = true
	emberwatch_console_display.material_override = emberwatch_console_material
	emberwatch_sequence_audio = AudioStreamPlayer3D.new()
	emberwatch_sequence_audio.name = "EmberwatchDecoderAudio"
	emberwatch_sequence_audio.position = EMBERWATCH_CONSOLE
	emberwatch_sequence_audio.stream = _make_emberwatch_sequence_audio()
	emberwatch_sequence_audio.unit_size = 3.0
	emberwatch_sequence_audio.max_distance = 15.0
	emberwatch_sequence_audio.volume_db = -20.0
	add_child(emberwatch_sequence_audio)
	_restore_emberwatch_sequence(false)

func _make_emberwatch_sequence_audio() -> AudioStreamWAV:
	# Original four-second synthesized decoder sweep and soft confirmation tones.
	var count := 88200
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var random := RandomNumberGenerator.new()
	random.seed = 96096
	var noise := 0.0
	for i in range(count):
		var t := float(i)/22050.0
		noise = lerpf(noise,random.randf_range(-1.0,1.0),0.14)
		var fade := smoothstep(0.0,0.22,t)*(1.0-smoothstep(3.65,4.0,t))
		var value := noise*0.16
		value += 0.12*sin(TAU*(110.0*t+18.0*t*t))
		for start in [0.65,1.55,2.50,3.20]:
			var u: float = t-start
			if u>=0.0 and u<0.40:
				value += sin(TAU*(390.0*u+80.0*u*u))*sin(PI*u/0.40)*0.32
		bytes.encode_s16(i*2,roundi(clampf(value*fade,-1.0,1.0)*14000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = bytes
	return stream

func _update_emberwatch_sequence_pose() -> void:
	if not is_instance_valid(emberwatch_console_material):
		return
	var color := Color("#242d31")
	var energy := 0.0
	var light_energy := 0.34
	if emberwatch_sequence_running:
		var progress := clampf(emberwatch_sequence_elapsed/EMBERWATCH_SEQUENCE_DURATION,0.0,1.0)
		color = Color("#b36d39").lerp(Color("#82d3ad"),progress)
		energy = 0.35+0.65*progress
		light_energy = 0.34+0.20*sin(PI*progress)
	elif emberwatch_transmission_found:
		color = Color("#82d3ad")
		energy = 0.75
	emberwatch_console_material.albedo_color = color
	emberwatch_console_material.emission = color
	emberwatch_console_material.emission_energy_multiplier = energy
	for light in emberwatch_interior_lights:
		light.light_energy = light_energy

func _restore_emberwatch_sequence(found: bool) -> void:
	emberwatch_transmission_found = found
	emberwatch_sequence_running = false
	emberwatch_sequence_elapsed = EMBERWATCH_SEQUENCE_DURATION if found else 0.0
	emberwatch_transmission_remaining = 0.0
	if is_instance_valid(emberwatch_sequence_audio):
		emberwatch_sequence_audio.stop()
	_update_emberwatch_sequence_pose()

func can_activate_emberwatch(point: Vector3,on_foot: bool) -> bool:
	return on_foot and cinder_cargo_found and not emberwatch_sequence_running and EMBERWATCH_RELAY_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-EMBERWATCH_LEVEL)<0.6 and point.distance_to(EMBERWATCH_CONSOLE)<2.2

func activate_emberwatch(point: Vector3,on_foot: bool) -> bool:
	if not can_activate_emberwatch(point,on_foot):
		return false
	if emberwatch_transmission_found:
		emberwatch_transmission_remaining = 18.0
		return true
	emberwatch_sequence_elapsed = 0.0
	emberwatch_sequence_running = true
	_update_emberwatch_sequence_pose()
	if is_instance_valid(emberwatch_sequence_audio):
		emberwatch_sequence_audio.play()
	return true

func advance_emberwatch_sequence(delta: float) -> void:
	emberwatch_transmission_remaining = maxf(0.0,emberwatch_transmission_remaining-maxf(delta,0.0))
	if not emberwatch_sequence_running:
		return
	emberwatch_sequence_elapsed = minf(EMBERWATCH_SEQUENCE_DURATION,emberwatch_sequence_elapsed+maxf(delta,0.0))
	if emberwatch_sequence_elapsed>=EMBERWATCH_SEQUENCE_DURATION:
		emberwatch_sequence_running = false
		emberwatch_transmission_found = true
		emberwatch_transmission_remaining = 18.0
	_update_emberwatch_sequence_pose()

func _emberwatch_detail_allowed(site: Vector2) -> bool:
	if not EMBERWATCH_SITE.grow(-3.0).has_point(site) or absf(site.x-emberwatch_road_x(site.y))<5.5:
		return false
	if EMBERWATCH_FOOTPATH.grow(1.4).has_point(site) or EMBERWATCH_LOOKOUT.grow(2.0).has_point(site) or Rect2(-134,-149,45,22).has_point(site):
		return false
	for prior in emberwatch_nature_sites:
		if prior.distance_to(site)<1.9:
			return false
	return true

func _emberwatch_audio_allowed(point: Vector3,on_foot: bool) -> bool:
	var site := Vector2(point.x,point.z)
	return on_foot and EMBERWATCH_SITE.has_point(site) and not EMBERWATCH_RELAY_SITE.has_point(site)

func _update_emberwatch_audio(point: Vector3,on_foot: bool) -> void:
	if not is_instance_valid(emberwatch_wind):
		return
	if not _emberwatch_audio_allowed(point,on_foot):
		if emberwatch_wind.playing:
			emberwatch_wind.stop()
		return
	emberwatch_wind.position = Vector3(clampf(point.x+4.0,-136.0,-84.0),point.y+3.0,clampf(point.z-3.0,-156.0,-84.0))
	if not emberwatch_wind.playing:
		emberwatch_wind.play()

func _build_cinder_transfer_tunnel() -> void:
	var y := CINDER_LEVEL
	# Covered cut-and-cover corridor on the level terrain pad. Roof is not walkable.
	_box(Vector3(-102.55,y+2.15,-69.8),Vector3(0.30,4.30,14.4),"#77766d",true)
	# West wall interrupted by a 2.4 m side chamber opening at z=-72.
	for spec in [[-66.7,8.2],[-75.1,3.8]]:
		_box(Vector3(-109.45,y+2.15,float(spec[0])),Vector3(0.30,4.30,float(spec[1])),"#77766d",true)
	_box(Vector3(-109.45,y+3.75,-72),Vector3(0.30,1.10,2.4),"#77766d",true)
	_box(Vector3(-106,y+4.45,-69.8),Vector3(7.2,0.30,14.4),"#77766d",true)
	_box(Vector3(-106,y+2.15,-77.15),Vector3(7.2,4.30,0.30),"#77766d",true)
	# Rock-colored retaining cover outside the roof, with no terrain collision above the corridor.
	_box(Vector3(-106,y+4.85,-69.8),Vector3(9.0,0.50,14.4),"#555b4b")
	_box(Vector3(-106,y+0.025,-69.05),Vector3(6.6,0.05,15.9),"#898377")
	for side in [-1.0,1.0]:
		_box(Vector3(-106+side*0.76,y+0.13,-69.05),Vector3(0.075,0.12,15.9),"#875c45")
		_box(Vector3(-106+side*0.76,y+0.20,-69.05),Vector3(0.055,0.025,15.9),"#727779")
	var sleeper := BoxMesh.new()
	sleeper.size = Vector3(2.45,0.10,0.24)
	sleeper.material = world._material(Color("#655645"))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.mesh = sleeper
	group.instance_count = 20
	for i in range(20):
		group.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(-106,y+0.075,-76.4+float(i)*0.78)))
	var batch := MultiMeshInstance3D.new()
	batch.name = "CinderTunnelSleepers"
	batch.multimesh = group
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	cinder_tunnel_sleeper_count = group.instance_count
	# Side service cabinets leave the full central pedestrian route clear.
	for spec in [Vector3(-108.5,y+0.95,-66.8),Vector3(-103.5,y+0.95,-73.8)]:
		var cabinet := _box(spec,Vector3(0.8,1.9,1.6),"#676d70",true)
		cabinet.name = "CinderTunnelServiceCabinet"
	for z in [-65.2,-70.0,-74.7]:
		for x in [-109.14,-102.86]:
			_box(Vector3(x,y+2.05,z),Vector3(0.28,4.10,0.32),"#454b4d")
		_box(Vector3(-106,y+4.09,z),Vector3(6.65,0.25,0.32),"#454b4d")
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#d1b58a")
	glow.emission_enabled = true
	glow.emission = Color("#e6bc82")
	glow.emission_energy_multiplier = 0.55
	for z in [-65.4,-73.6]:
		var fixture := _box(Vector3(-106,y+3.95,z),Vector3(0.8,0.12,0.24),"#c9c1a7")
		fixture.material_override = glow
		var light := OmniLight3D.new()
		light.name = "CinderTunnelEmergencyLight"
		light.position = Vector3(-106,y+3.75,z)
		light.light_color = Color("#e6bc82")
		light.light_energy = 0.55
		light.omni_range = 6.0
		light.shadow_enabled = false
		add_child(light)
		cinder_tunnel_lights.append(light)
	_sign_text("TRANSFER 02",Vector3(-106,y+2.65,-76.97),0.0,0.006)
	cinder_gate_audio = AudioStreamPlayer3D.new()
	cinder_gate_audio.name = "CinderGateAudio"
	cinder_gate_audio.position = CINDER_GATE_CENTER
	cinder_gate_audio.stream = _make_cellar_door_sound()
	cinder_gate_audio.unit_size = 3.0
	cinder_gate_audio.max_distance = 15.0
	cinder_gate_audio.volume_db = -18.0
	add_child(cinder_gate_audio)

func _build_cinder_facility() -> void:
	var y := CINDER_LEVEL
	# Covered side chamber, connected only through the gated tunnel.
	for spec in [[Vector3(-118.15,y+2.15,-72.5),Vector3(0.30,4.30,9.3)],[Vector3(-113.8,y+2.15,-77.15),Vector3(8.7,4.30,0.30)],[Vector3(-113.8,y+2.15,-67.85),Vector3(8.7,4.30,0.30)]]:
		_box(spec[0],spec[1],"#77766d",true)
	_box(Vector3(-113.8,y+4.45,-72.5),Vector3(8.7,0.30,9.3),"#77766d",true)
	_box(Vector3(-113.8,y+4.85,-72.5),Vector3(9.0,0.50,9.5),"#555b4b")
	_box(Vector3(-113.8,y+0.025,-72.5),Vector3(8.4,0.05,9.0),"#898377")
	# Static freight transfer conveyor against the north wall, leaving the central aisle.
	var belt := _box(Vector3(-113.7,y+0.85,-75.75),Vector3(5.2,0.32,1.25),"#454b4d",true)
	belt.name = "CinderTransferConveyor"
	for x in [-116.0,-114.5,-113.0,-111.5]:
		_box(Vector3(x,y+0.35,-75.75),Vector3(0.18,0.7,1.1),"#676d70",true)
	for i in range(13):
		_box(Vector3(-116.0+float(i)*0.38,y+1.04,-75.75),Vector3(0.12,0.08,1.15),"#727779")
	cinder_transfer_count = 1
	for site in [Vector2(-115.8,-69.1),Vector2(-113.8,-69.1),Vector2(-111.8,-69.1)]:
		var crate := _box(Vector3(site.x,y+0.65,site.y),Vector3(1.45,1.3,1.25),"#655645",true)
		crate.name = "CinderSealedCargo%d" % cinder_crate_count
		for x in [-0.48,0.48]:
			_box(Vector3(site.x+x,y+0.65,site.y-0.64),Vector3(0.13,1.30,0.07),"#676d70")
			_box(Vector3(site.x+x,y+1.32,site.y),Vector3(0.13,0.06,1.25),"#676d70")
		_box(Vector3(site.x,y+0.92,site.y-0.65),Vector3(0.42,0.22,0.04),"#c9c1a7")
		cinder_crate_count += 1
	var desk := _box(Vector3(-117.35,y+0.48,-73.5),Vector3(1.0,0.96,1.5),"#676d70",true)
	desk.name = "CinderCargoRecords"
	var record := _box(CINDER_CARGO_RECORD,Vector3(0.32,0.05,0.42),"#c9c1a7")
	cinder_cargo_indicator = StandardMaterial3D.new()
	cinder_cargo_indicator.emission_enabled = true
	record.material_override = cinder_cargo_indicator
	_update_cinder_cargo_indicator()
	_sign_text("TRANSFER RECORDS",Vector3(-117.0,y+1.5,-73.5),PI*0.5,0.004)
	cinder_facility_light = OmniLight3D.new()
	cinder_facility_light.name = "CinderFacilityEmergencyLight"
	cinder_facility_light.position = Vector3(-113.8,y+3.9,-72.5)
	cinder_facility_light.light_color = Color("#d1b58a")
	cinder_facility_light.light_energy = 0.65
	cinder_facility_light.omni_range = 7.0
	cinder_facility_light.shadow_enabled = false
	add_child(cinder_facility_light)
	_box(Vector3(-113.8,y+4.1,-72.5),Vector3(1.0,0.15,0.28),"#c9c1a7")

func _update_cinder_cargo_indicator() -> void:
	if is_instance_valid(cinder_cargo_indicator):
		var color := Color("#82d3ad") if cinder_cargo_found else Color("#b36d39")
		cinder_cargo_indicator.albedo_color = color
		cinder_cargo_indicator.emission = color
		cinder_cargo_indicator.emission_energy_multiplier = 0.3

func can_read_cinder_cargo(point: Vector3,on_foot: bool) -> bool:
	return on_foot and cinder_gate_progress>=1.0 and ashfall_archive_found and CINDER_FACILITY_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-CINDER_LEVEL)<0.6 and point.distance_to(CINDER_CARGO_RECORD)<2.0

func read_cinder_cargo(point: Vector3,on_foot: bool) -> bool:
	if not can_read_cinder_cargo(point,on_foot):
		return false
	cinder_cargo_found = true
	cinder_cargo_remaining = 15.0
	_update_cinder_cargo_indicator()
	return true

func _apply_cinder_gate_pose() -> void:
	for i in range(cinder_gate_pivots.size()):
		var side := -1.0 if i==0 else 1.0
		cinder_gate_pivots[i].position = CINDER_GATE_CENTER+Vector3(side*(1.65+3.45*smoothstep(0.0,1.0,cinder_gate_progress)),0,0)

func set_cinder_gate_open(value: bool) -> void:
	cinder_gate_open = value
	cinder_gate_progress = 1.0 if value else 0.0
	_apply_cinder_gate_pose()
	if is_instance_valid(cinder_gate_audio):
		cinder_gate_audio.stop()

func advance_cinder_gate(delta: float) -> void:
	if cinder_gate_open and cinder_gate_progress<1.0:
		cinder_gate_progress = minf(1.0,cinder_gate_progress+maxf(delta,0.0)/CINDER_GATE_DURATION)
		_apply_cinder_gate_pose()

func can_open_cinder_gate(point: Vector3,on_foot: bool) -> bool:
	return on_foot and ashfall_archive_found and not cinder_gate_open and absf(point.y-CINDER_LEVEL)<0.6 and absf(point.x-CINDER_GATE_CENTER.x)<2.5 and point.z> -61.1 and point.z< -58.2

func open_cinder_gate(point: Vector3,on_foot: bool) -> bool:
	if not can_open_cinder_gate(point,on_foot):
		return false
	cinder_gate_open = true
	if is_instance_valid(cinder_gate_audio):
		cinder_gate_audio.play()
	return true

func _build_ashfall_industrial_details() -> void:
	var y := ASHFALL_LEVEL
	# Separate freight storage from the open west approach and both rail sidings.
	_ashfall_container(Vector3(-115,y,59),"#875c45")
	_ashfall_container(Vector3(-110,y,59),"#666f69")
	_ashfall_container(Vector3(-86,y,20),"#79705c")
	ashfall_loading_platform = _box(Vector3(-112,y+0.30,49),Vector3(4.0,0.60,6.0),"#a5a29a",true)
	ashfall_loading_platform.name = "AshfallLoadingPlatform"
	# Ramped access at south end, physical deck with a continuous sloped top.
	var rise := 0.60
	var run := 2.4
	ashfall_loading_ramp = _box(Vector3(-112,y+rise*0.5-0.06,46-run*0.5),Vector3(3.2,0.12,sqrt(run*run+rise*rise)),"#a5a29a",true)
	ashfall_loading_ramp.name = "AshfallLoadingRamp"
	var ramp_pivot := ashfall_loading_ramp.get_parent() as Node3D
	ramp_pivot.rotation.x = -atan2(rise,run)
	for z in [46.3,51.7]:
		_box(Vector3(-114.06,y+0.52,z),Vector3(0.10,0.15,0.35),"#967846")
		_box(Vector3(-109.94,y+0.52,z),Vector3(0.10,0.15,0.35),"#967846")
	# Stacked freight pallets outside the walkway and rail clearance.
	for z in [48.0,50.2]:
		_box(Vector3(-117.2,y+0.12,z),Vector3(1.7,0.24,1.35),"#655645",true)
		_box(Vector3(-117.2,y+0.64,z),Vector3(1.45,0.80,1.15),"#87715a",true)
		for dz in [-0.38,0.38]:
			_box(Vector3(-117.2,y+1.06,z+dz),Vector3(1.45,0.05,0.09),"#454b4d")
	# Static, unpowered signal heads. Dark lenses are intentional.
	for site in [Vector2(-104,14.5),Vector2(-88,61)]:
		_ashfall_signal(site)
	# Open-ended industrial fence along east edge; no gate across the road.
	for z in range(14,63,6):
		var at := Vector3(-83.8,y,float(z))
		_box(at+Vector3(0,0.94,0),Vector3(0.16,1.88,0.16),"#676d70",true)
		if z<62:
			for h in [0.55,1.55]:
				_box(at+Vector3(0,h,3),Vector3(0.07,0.10,6),"#676d70",true)
			for offset in [1.0,2.0,3.0,4.0,5.0]:
				_box(at+Vector3(0,1.05,offset),Vector3(0.045,1.0,0.045),"#727779")
			ashfall_fence_count += 1
	# Directional sign outside the vehicle approach, facing west.
	_box(Vector3(-121,y+0.9,37.5),Vector3(0.12,1.8,0.12),"#676d70",true)
	_box(Vector3(-121,y+1.9,37.5),Vector3(0.12,0.55,2.4),"#454b4d")
	_sign_text("FREIGHT ONLY",Vector3(-121.08,y+1.9,37.5),-PI*0.5,0.006)

func _ashfall_container(at: Vector3,color: String) -> void:
	var shell := _box(at+Vector3(0,1.30,0),Vector3(2.45,2.60,6.0),color,true)
	shell.name = "AshfallContainer%d" % ashfall_container_count
	# Shared corrugation geometry and contrasting weathered corner posts.
	for side in [-1.0,1.0]:
		for i in range(11):
			var z := -2.65+float(i)*0.53
			_box(at+Vector3(side*1.25,1.30,z),Vector3(0.07,2.30,0.11),"#676d70")
		for z in [-2.97,2.97]:
			_box(at+Vector3(side*1.20,1.30,z),Vector3(0.15,2.60,0.15),"#875c45")
	for x in [-0.58,0.58]:
		_box(at+Vector3(x,1.30,3.03),Vector3(1.10,2.35,0.07),color)
		_box(at+Vector3(x,1.30,3.09),Vector3(0.055,2.15,0.055),"#727779")
		_box(at+Vector3(x+0.16,1.14,3.12),Vector3(0.25,0.07,0.06),"#454b4d")
	_box(at+Vector3(0,2.62,0),Vector3(2.53,0.10,6.05),"#676d70")
	ashfall_container_count += 1

func _ashfall_signal(site: Vector2) -> void:
	var at := Vector3(site.x,ASHFALL_LEVEL,site.y)
	_box(at+Vector3(0,0.13,0),Vector3(0.65,0.26,0.65),"#a5a29a",true)
	var mast := _box(at+Vector3(0,1.75,0),Vector3(0.14,3.5,0.14),"#676d70",true)
	mast.name = "AshfallSignal%d" % ashfall_signal_count
	_box(at+Vector3(0,3.0,0),Vector3(0.36,0.95,0.40),"#292e31")
	for spec in [[2.74,"#4d3533"],[3.0,"#544c33"],[3.26,"#344b40"]]:
		var lens := _box(at+Vector3(-0.19,float(spec[0]),0),Vector3(0.05,0.20,0.22),spec[1])
		if ashfall_signal_count==1 and is_equal_approx(float(spec[0]),3.26):
			ashfall_beacon_material = StandardMaterial3D.new()
			ashfall_beacon_material.albedo_color = Color("#344b40")
			ashfall_beacon_material.emission_enabled = true
			ashfall_beacon_material.emission = Color("#85d5cc")
			ashfall_beacon_material.emission_energy_multiplier = 0.0
			lens.material_override = ashfall_beacon_material
		_box(at+Vector3(-0.24,float(spec[0])+0.13,0),Vector3(0.16,0.06,0.30),"#292e31")
	ashfall_signal_count += 1

func _build_ashfall_nightfall() -> void:
	# Two low-cost, shadow-free local lights, separate from the town lamp budget.
	ashfall_lamp_material = StandardMaterial3D.new()
	ashfall_lamp_material.albedo_color = Color("#c4b598")
	ashfall_lamp_material.emission_enabled = true
	ashfall_lamp_material.emission = Color("#e6bc82")
	ashfall_lamp_material.emission_energy_multiplier = 0.0
	for at in [Vector3(-119,ASHFALL_LEVEL+3.4,31),Vector3(-114.8,ASHFALL_LEVEL+3.9,49)]:
		_box(at+Vector3(0,0.18,0),Vector3(0.55,0.16,0.40),"#454b4d")
		var lens := _box(at,Vector3(0.42,0.11,0.30),"#c4b598")
		lens.material_override = ashfall_lamp_material
		var light := OmniLight3D.new()
		light.name = "AshfallNightLamp%d" % ashfall_night_lights.size()
		light.position = at+Vector3(0,-0.18,0)
		light.light_color = Color("#e6bc82")
		light.omni_range = 10.0
		light.light_energy = 0.0
		light.shadow_enabled = false
		light.visible = false
		add_child(light)
		ashfall_night_lights.append(light)
	_box(Vector3(-118.6,ASHFALL_LEVEL+3.58,31),Vector3(0.8,0.14,0.15),"#676d70")
	# Support the loading-yard lamp without placing a post on the ramp.
	_box(Vector3(-114.8,ASHFALL_LEVEL+1.95,49),Vector3(0.12,3.90,0.12),"#676d70",true)
	ashfall_ambient_audio = AudioStreamPlayer3D.new()
	ashfall_ambient_audio.name = "AshfallYardWind"
	ashfall_ambient_audio.position = Vector3(-108,ASHFALL_LEVEL+2.5,49)
	ashfall_ambient_audio.stream = _make_west_wind()
	ashfall_ambient_audio.unit_size = 8.0
	ashfall_ambient_audio.max_distance = 42.0
	ashfall_ambient_audio.volume_db = -26.0
	add_child(ashfall_ambient_audio)
	ashfall_metal_audio = AudioStreamPlayer3D.new()
	ashfall_metal_audio.name = "AshfallMetalCreak"
	ashfall_metal_audio.position = Vector3(-101,ASHFALL_LEVEL+2.0,43)
	ashfall_metal_audio.stream = _make_ashfall_metal_sound()
	ashfall_metal_audio.unit_size = 4.0
	ashfall_metal_audio.max_distance = 32.0
	ashfall_metal_audio.volume_db = -23.0
	add_child(ashfall_metal_audio)

func _make_ashfall_metal_sound() -> AudioStreamWAV:
	# Original short, damped metal resonance; no imported audio.
	var count := 33075
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	for i in range(count):
		var t := float(i)/22050.0
		var envelope := smoothstep(0.0,0.08,t)*exp(-3.2*t)*(1.0-smoothstep(1.2,1.5,t))
		var value := envelope*(0.44*sin(TAU*(137.0*t+7.0*t*t))+0.23*sin(TAU*273.0*t)+0.12*sin(TAU*419.0*t))
		bytes.encode_s16(i*2,roundi(clampf(value,-1.0,1.0)*13000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = bytes
	return stream

func ashfall_beacon_allowed(hour: float,daylight: float) -> bool:
	return blackpine_transmission_found and hour>=0.0 and hour<3.0 and daylight<0.25

func _update_ashfall_nightfall(delta: float,point: Vector3,on_foot: bool,daylight: float,hour: float) -> void:
	if not is_instance_valid(ashfall_lamp_material) or not is_instance_valid(ashfall_beacon_material):
		return
	var near := ASHFALL_SITE.grow(12.0).has_point(Vector2(point.x,point.z))
	var darkness := 1.0-smoothstep(0.15,0.45,daylight)
	ashfall_lamp_material.emission_energy_multiplier = darkness*0.9 if near else 0.0
	for light in ashfall_night_lights:
		light.visible = near and darkness>0.01 and point.distance_to(light.position)<38.0
		light.light_energy = darkness*0.75 if light.visible else 0.0
	ashfall_beacon_active = near and ashfall_beacon_allowed(hour,daylight)
	ashfall_beacon_material.albedo_color = Color("#85d5cc") if ashfall_beacon_active else Color("#344b40")
	ashfall_beacon_material.emission_energy_multiplier = 1.15 if ashfall_beacon_active else 0.0
	if not is_instance_valid(ashfall_ambient_audio) or not is_instance_valid(ashfall_metal_audio):
		return
	var outdoor := on_foot and ASHFALL_SITE.has_point(Vector2(point.x,point.z)) and not ASHFALL_DEPOT_SITE.has_point(Vector2(point.x,point.z))
	if not outdoor:
		ashfall_ambient_audio.stop()
		ashfall_metal_audio.stop()
		ashfall_metal_timer = 8.0
		return
	if not ashfall_ambient_audio.playing:
		ashfall_ambient_audio.play()
	if darkness<0.5:
		ashfall_metal_audio.stop()
		ashfall_metal_timer = 8.0
		return
	ashfall_metal_timer -= maxf(delta,0.0)
	if ashfall_metal_timer<=0.0:
		ashfall_metal_audio.play()
		ashfall_metal_timer = 19.0

func _build_ashfall_archive() -> void:
	var y := ASHFALL_LEVEL
	# Recessed document drawer in a stationary freight records cabinet.
	var cabinet := _box(Vector3(-107.5,y+0.93,31),Vector3(1.0,1.86,1.8),"#676d70",true)
	cabinet.name = "AshfallFreightArchive"
	for h in [0.35,0.73,1.15,1.55]:
		_box(Vector3(-108.02,y+h,31),Vector3(0.045,0.30,1.58),"#85877b")
		_box(Vector3(-108.06,y+h,31),Vector3(0.05,0.07,0.34),"#343b3c")
	# The marked drawer changes state when its manifest is read.
	var tag := _box(Vector3(-108.06,y+1.08,31.48),Vector3(0.035,0.14,0.26),"#b36d39")
	ashfall_archive_indicator = StandardMaterial3D.new()
	ashfall_archive_indicator.emission_enabled = true
	tag.material_override = ashfall_archive_indicator
	_update_ashfall_archive_indicator()
	_box(Vector3(-107.55,y+1.90,30.7),Vector3(0.55,0.07,0.75),"#87715a")
	_box(Vector3(-107.55,y+1.95,30.7),Vector3(0.43,0.025,0.62),"#c9c1a7")
	_sign_text("FREIGHT RECORDS",Vector3(-108.05,y+1.72,31),-PI*0.5,0.0035)

func _update_ashfall_archive_indicator() -> void:
	if is_instance_valid(ashfall_archive_indicator):
		var color := Color("#82d3ad") if ashfall_archive_found else Color("#b36d39")
		ashfall_archive_indicator.albedo_color = color
		ashfall_archive_indicator.emission = color
		ashfall_archive_indicator.emission_energy_multiplier = 0.30

func can_read_ashfall_archive(point: Vector3,on_foot: bool) -> bool:
	return on_foot and blackpine_transmission_found and ASHFALL_DEPOT_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-ASHFALL_LEVEL)<0.6 and point.distance_to(ASHFALL_ARCHIVE)<2.0

func read_ashfall_archive(point: Vector3,on_foot: bool) -> bool:
	if not can_read_ashfall_archive(point,on_foot):
		return false
	ashfall_archive_found = true
	ashfall_archive_remaining = 15.0
	_update_ashfall_archive_indicator()
	return true

func _ashfall_wagon(x: float,z: float,color: String) -> void:
	var y := ASHFALL_LEVEL
	var base := _box(Vector3(x,y+0.65,z),Vector3(2.7,0.65,11.0),"#454b4d",true)
	base.name = "AshfallWagon%d" % ashfall_wagon_count
	_box(Vector3(x,y+1.95,z),Vector3(2.75,2.4,10.6),color,true)
	_box(Vector3(x,y+3.23,z),Vector3(2.9,0.18,10.8),"#454b4d")
	for side in [-1.0,1.0]:
		for dz in [-4.3,-2.15,0.0,2.15,4.3]:
			_box(Vector3(x+side*1.40,y+1.95,z+dz),Vector3(0.075,2.36,0.12),"#676d70")
		for dz in [-3.9,-2.5,2.5,3.9]:
			_yard_cylinder(Vector3(x+side*0.79,y+0.43,z+dz),0.31,0.16,"#292e31",true)
	ashfall_wagon_count += 1

func _build_blackpine_station_details() -> void:
	var y := BLACKPINE_STATION_LEVEL
	# All solid furniture remains outside the central walking aisle.
	var panel := _box(Vector3(-99.0,y+1.15,111.1),Vector3(1.0,2.3,1.8),"#676d70",true)
	panel.name = "BlackpineSwitchgear"
	for z in [110.65,111.55]:
		_box(Vector3(-99.52,y+1.28,z),Vector3(0.06,1.75,0.82),"#85877b")
		_box(Vector3(-99.57,y+1.55,z),Vector3(0.035,0.22,0.45),"#343b3c")
		_box(Vector3(-99.59,y+1.09,z),Vector3(0.04,0.06,0.20),"#343b3c")
		for dz in [-0.20,0.0,0.20]:
			_box(Vector3(-99.59,y+0.78,z+dz),Vector3(0.035,0.10,0.08),"#967846")
	blackpine_equipment_count += 1
	var receiver := _box(Vector3(-99.15,y+0.63,109.0),Vector3(1.1,1.26,1.35),"#454b4d",true)
	receiver.name = "BlackpineReceiver"
	var display := _box(Vector3(-99.72,y+1.05,109),Vector3(0.04,0.32,0.92),"#242d31")
	display.name = "BlackpineReceiverDisplay"
	blackpine_receiver_indicator = StandardMaterial3D.new()
	blackpine_receiver_indicator.emission_enabled = true
	display.material_override = blackpine_receiver_indicator
	_update_blackpine_receiver_indicator()
	blackpine_receiver_audio = AudioStreamPlayer3D.new()
	blackpine_receiver_audio.name = "BlackpineTransmissionAudio"
	blackpine_receiver_audio.position = BLACKPINE_RECEIVER
	blackpine_receiver_audio.stream = _make_blackpine_transmission()
	blackpine_receiver_audio.unit_size = 2.0
	blackpine_receiver_audio.max_distance = 12.0
	blackpine_receiver_audio.volume_db = -20.0
	add_child(blackpine_receiver_audio)
	for z in [108.68,108.90,109.10,109.32]:
		_box(Vector3(-99.75,y+0.80,z),Vector3(0.035,0.08,0.10),"#967846")
	blackpine_equipment_count += 1
	var bench := _box(Vector3(-106.3,y+0.94,104.8),Vector3(3.0,0.14,0.95),"#655645",true)
	bench.name = "BlackpineMaintenanceBench"
	for x in [-107.55,-105.05]:
		_box(Vector3(x,y+0.43,104.8),Vector3(0.14,0.86,0.75),"#676d70",true)
	_box(Vector3(-107.0,y+1.17,104.8),Vector3(0.66,0.32,0.52),"#875c45")
	_box(Vector3(-105.4,y+1.06,104.8),Vector3(0.70,0.08,0.45),"#454b4d")
	blackpine_equipment_count += 1
	var shelf := _box(Vector3(-108.5,y+0.96,112.9),Vector3(1.6,1.92,0.65),"#676d70",true)
	shelf.name = "BlackpinePartsShelf"
	for h in [0.42,0.89,1.36]:
		_box(Vector3(-108.5,y+h,112.55),Vector3(1.4,0.12,0.05),"#454b4d")
		_box(Vector3(-108.7,y+h+0.18,112.52),Vector3(0.42,0.23,0.06),"#87715a")
	blackpine_equipment_count += 1
	# Overhead cable runs are decorative and remain above head height.
	for z in [108.65,109.0,109.35]:
		_yard_bar(Vector3(-98.5,y+2.68,z),Vector3(-105.8,y+2.68,z),0.065,"#343b3c")
		blackpine_cable_count += 1
	for z in [110.65,111.55]:
		_yard_bar(Vector3(-98.48,y+2.35,z),Vector3(-98.48,y+2.68,z),0.08,"#454b4d")
		_yard_bar(Vector3(-98.48,y+2.68,z),Vector3(-98.48,y+2.68,109.35),0.08,"#454b4d")
		blackpine_cable_count += 2
	# Fixed light, no simulated live electrical machinery or flashing.
	_box(Vector3(-104,y+2.83,109),Vector3(1.55,0.13,0.32),"#454b4d")
	var diffuser := _box(Vector3(-104,y+2.75,109),Vector3(1.30,0.04,0.23),"#c9c1a7")
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color("#c9c1a7")
	glow.emission_enabled = true
	glow.emission = Color("#c9c1a7")
	glow.emission_energy_multiplier = 0.5
	diffuser.material_override = glow
	blackpine_station_light = OmniLight3D.new()
	blackpine_station_light.name = "BlackpineStationLight"
	blackpine_station_light.position = Vector3(-104,y+2.68,109)
	blackpine_station_light.light_color = Color("#d6c6a5")
	blackpine_station_light.light_energy = 0.38
	blackpine_station_light.omni_range = 7.0
	blackpine_station_light.shadow_enabled = false
	add_child(blackpine_station_light)

func _make_blackpine_transmission() -> AudioStreamWAV:
	# Original three-second radio-like signal: filtered noise and three soft tones.
	var count := 66150
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var random := RandomNumberGenerator.new()
	random.seed = 85085
	var noise := 0.0
	for i in range(count):
		var t := float(i)/22050.0
		noise = lerpf(noise,random.randf_range(-1.0,1.0),0.18)
		var fade := smoothstep(0.0,0.18,t)*(1.0-smoothstep(2.65,3.0,t))
		var value := noise*0.19
		for start in [0.35,1.15,1.95]:
			var u: float = t-start
			if u>=0.0 and u<0.42:
				value += sin(TAU*(420.0*u+90.0*u*u))*sin(PI*u/0.42)*0.45
		bytes.encode_s16(i*2,roundi(clampf(value*fade,-1.0,1.0)*14000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = bytes
	return stream

func _update_blackpine_receiver_indicator() -> void:
	if is_instance_valid(blackpine_receiver_indicator):
		var color := Color("#82d3ad") if blackpine_transmission_found else Color("#b36d39")
		blackpine_receiver_indicator.albedo_color = color
		blackpine_receiver_indicator.emission = color
		blackpine_receiver_indicator.emission_energy_multiplier = 0.65

func can_inspect_blackpine(point: Vector3,on_foot: bool) -> bool:
	return on_foot and greywater_signal_found and BLACKPINE_STATION_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-BLACKPINE_STATION_LEVEL)<0.6 and point.distance_to(BLACKPINE_RECEIVER)<2.0

func inspect_blackpine(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_blackpine(point,on_foot):
		return false
	var first := not blackpine_transmission_found
	blackpine_transmission_found = true
	blackpine_transmission_remaining = 15.0
	_update_blackpine_receiver_indicator()
	if first and is_instance_valid(blackpine_receiver_audio):
		blackpine_receiver_audio.play()
	return true

func _blackpine_detail_allowed(site: Vector2, clearance: float) -> bool:
	if not BLACKPINE_SITE.grow(-3.0).has_point(site):
		return false
	if absf(site.x-blackpine_road_x(site.y))<5.0+clearance:
		return false
	if BLACKPINE_STATION_SITE.grow(4.0+clearance).has_point(site) or Rect2(-130,106,22,6).grow(clearance).has_point(site) or BLACKPINE_FOOTPATH.grow(clearance+1.0).has_point(site):
		return false
	for tree in blackpine_tree_sites:
		if tree.distance_to(site)<clearance+0.6:
			return false
	return true

func _build_blackpine_atmosphere() -> void:
	# Two-meter footpath uses the same terrain grid, joining the station spur.
	var path := SurfaceTool.new()
	path.begin(Mesh.PRIMITIVE_TRIANGLES)
	path.set_material(world._material(Color("#87715a")))
	for z in range(108,150,2):
		for v in [Vector2(-116,z),Vector2(-114,z),Vector2(-116,z+2),Vector2(-114,z),Vector2(-114,z+2),Vector2(-116,z+2)]:
			path.add_vertex(Vector3(v.x,blackpine_height(v.x,v.y)+0.035,v.y))
	path.generate_normals()
	var track := MeshInstance3D.new()
	track.name = "BlackpineFootpath"
	track.mesh = path.commit()
	add_child(track)
	driving_surfaces.append({"rect":BLACKPINE_FOOTPATH,"kind":"soil"})
	var random := RandomNumberGenerator.new()
	random.seed = 83083
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	var rock := SphereMesh.new()
	rock.radius = 0.5
	rock.height = 1.0
	rock.radial_segments = 7
	rock.rings = 4
	rock.material = world._material(Color("#727269"))
	var wood: Mesh = world.landscape._mesh("bark")
	var sources: Array[Mesh] = [grass.multimesh.mesh,world.landscape._mesh("leaf_dark"),rock,wood,wood]
	var names := ["BlackpineGrass","BlackpineShrubs","BlackpineRocks","BlackpineStumps","BlackpineLogs"]
	var counts := [120,48,24,12,8]
	for kind in range(sources.size()):
		var transforms: Array[Transform3D] = []
		var clearance := 2.6 if kind==4 else 0.6
		for attempt in range(2400):
			if transforms.size()>=counts[kind]:
				break
			var site := Vector2(random.randf_range(-136.0,-84.0),random.randf_range(84.0,155.0))
			if not _blackpine_detail_allowed(site,clearance):
				continue
			var yaw := random.randf_range(0.0,TAU)
			var scale := random.randf_range(0.7,1.3)
			var size := Vector3.ONE*scale
			var lift := 0.02
			var rotation := Basis(Vector3.UP,yaw)
			match kind:
				1:
					size = Vector3(1.0,0.65,0.85)*scale
					lift = size.y*0.38
				2:
					size = Vector3(1.15,0.65,0.90)*scale
					lift = size.y*0.24
				3:
					size = Vector3(0.55,0.60,0.55)*scale
					lift = size.y*0.5
				4:
					size = Vector3(0.46,3.8,0.46)*scale
					lift = size.x*0.4
					rotation = rotation*Basis(Vector3.FORWARD,PI*0.5)
			var at := Vector3(site.x,blackpine_height(site.x,site.y)+lift,site.y)
			transforms.append(Transform3D(Basis(rotation.x*size.x,rotation.y*size.y,rotation.z*size.z),at))
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = sources[kind]
		group.instance_count = transforms.size()
		for i in range(transforms.size()):
			group.set_instance_transform(i,transforms[i])
		var batch := MultiMeshInstance3D.new()
		batch.name = names[kind]
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		blackpine_detail_count += group.instance_count
	# Existing original synthetic audio assets, limited to outdoor forest pedestrians.
	blackpine_wind = AudioStreamPlayer3D.new()
	blackpine_wind.name = "BlackpineWind"
	blackpine_wind.stream = _make_west_wind()
	blackpine_wind.unit_size = 7.0
	blackpine_wind.max_distance = 28.0
	blackpine_wind.volume_db = -29.0
	add_child(blackpine_wind)
	blackpine_bird = AudioStreamPlayer3D.new()
	blackpine_bird.name = "BlackpineBird"
	blackpine_bird.stream = _make_ridge_bird_sound()
	blackpine_bird.unit_size = 3.0
	blackpine_bird.max_distance = 23.0
	blackpine_bird.volume_db = -25.0
	add_child(blackpine_bird)

func _blackpine_audio_allowed(point: Vector3,on_foot: bool) -> bool:
	var site := Vector2(point.x,point.z)
	return on_foot and BLACKPINE_SITE.has_point(site) and not BLACKPINE_STATION_SITE.has_point(site)

func _update_blackpine_audio(delta: float,point: Vector3,on_foot: bool) -> void:
	if not is_instance_valid(blackpine_wind) or not is_instance_valid(blackpine_bird):
		return
	if not _blackpine_audio_allowed(point,on_foot):
		blackpine_wind.stop()
		blackpine_bird.stop()
		blackpine_bird_timer = 5.0
		return
	blackpine_wind.position = Vector3(clampf(point.x+3.0,-136.0,-84.0),point.y+3.0,clampf(point.z-4.0,84.0,156.0))
	if not blackpine_wind.playing:
		blackpine_wind.play()
	if world.world_clock.daylight<0.25:
		blackpine_bird.stop()
		blackpine_bird_timer = 5.0
		return
	blackpine_bird_timer -= maxf(delta,0.0)
	if blackpine_bird_timer<=0.0:
		blackpine_bird.position = Vector3(clampf(point.x+8.0,-136.0,-84.0),point.y+4.0,clampf(point.z-5.0,84.0,156.0))
		blackpine_bird.play()
		blackpine_bird_timer = 14.0

func _build_greywater_nature() -> void:
	# Hand-placed groves on dry ground, clear of the road, basin and facility.
	var sites: Array[Vector2] = [Vector2(-136,166),Vector2(-134,176),Vector2(-136,186),Vector2(-136,196),Vector2(-136,206),Vector2(-134,216),Vector2(-136,226),Vector2(-136,234),Vector2(-113,164),Vector2(-105,164),Vector2(-97,164),Vector2(-89,164),Vector2(-82,178),Vector2(-82,190),Vector2(-82,202),Vector2(-82,214)]
	var random := RandomNumberGenerator.new()
	random.seed = 80080
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = sites.size()
	crowns.instance_count = sites.size()
	for i in range(sites.size()):
		var site: Vector2 = sites[i]
		var at := Vector3(site.x,greywater_height(site.x,site.y),site.y)
		var h := random.randf_range(4.0,6.8)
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
	for spec in [["GreywaterTrunks",trunks],["GreywaterCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	greywater_tree_count = sites.size()
	# Two small decorative batches; no new collision on low ground cover.
	var rock_sites: Array[Vector2] = []
	for z in range(170,230,5):
		rock_sites.append(Vector2(-119,z))
		rock_sites.append(Vector2(-83,z))
	var shrub_sites: Array[Vector2] = []
	for z in range(168,232,4):
		shrub_sites.append(Vector2(-137,z))
		shrub_sites.append(Vector2(-84,z))
	for kind in range(2):
		var points: Array[Vector2] = rock_sites if kind==0 else shrub_sites
		var mesh := SphereMesh.new()
		mesh.radius = 0.5
		mesh.height = 1.0
		mesh.radial_segments = 7
		mesh.rings = 4
		mesh.material = world._material(Color("#79796d") if kind==0 else Color("#526546"))
		var group := MultiMesh.new()
		group.transform_format = MultiMesh.TRANSFORM_3D
		group.mesh = mesh
		group.instance_count = points.size()
		for i in range(points.size()):
			var site: Vector2 = points[i]
			var scale_x := random.randf_range(0.45,1.05)
			var scale_y := random.randf_range(0.30,0.65)
			var at := Vector3(site.x,greywater_height(site.x,site.y)+scale_y*0.22,site.y)
			group.set_instance_transform(i,Transform3D(Basis(Vector3.UP,random.randf_range(0,TAU)).scaled(Vector3(scale_x,scale_y,scale_x*0.78)),at))
		var batch := MultiMeshInstance3D.new()
		batch.name = "GreywaterBankRocks" if kind==0 else "GreywaterShrubs"
		batch.multimesh = group
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
		if kind==0:
			greywater_rock_count = points.size()
		else:
			greywater_shrub_count = points.size()

func _build_greywater_facility() -> void:
	var y := GREYWATER_FACILITY_LEVEL
	_box(Vector3(-105,y+0.025,230),Vector3(12,0.05,8),"#a5a29a")
	# Western doorway opens onto a dry path; structural wall sections remain solid.
	for spec in [[Vector3(-105,y+1.6,226),Vector3(12,3.2,0.25)],[Vector3(-105,y+1.6,234),Vector3(12,3.2,0.25)],[Vector3(-99,y+1.6,230),Vector3(0.25,3.2,8)],[Vector3(-111,y+1.6,227.5),Vector3(0.25,3.2,3)],[Vector3(-111,y+1.6,232.5),Vector3(0.25,3.2,3)],[Vector3(-111,y+2.85,230),Vector3(0.25,0.7,2)]]:
		_box(spec[0],spec[1],"#b1b2a9",true)
		greywater_facility_wall_count += 1
	var roof := _box(Vector3(-105,y+3.38,230),Vector3(12.6,0.34,8.6),"#454b4d",true)
	roof.name = "GreywaterFacilityRoof"
	_box(Vector3(-111.15,y+2.55,230),Vector3(0.10,0.32,2.4),"#36594e")
	_sign_text("GREYWATER CONTROL",Vector3(-111.22,y+2.55,230),-PI*0.5,0.006)
	for z in [227.7,232.3]:
		_box(Vector3(-111.14,y+1.65,z),Vector3(0.04,0.95,1.4),"#43555f")
	# Gravel apron follows the terrain mesh and does not obstruct the door.
	var access := SurfaceTool.new()
	access.begin(Mesh.PRIMITIVE_TRIANGLES)
	access.set_material(world._material(Color("#8c8370")))
	for x in range(-124,-110,2):
		for z in range(228,232,2):
			for point in [Vector2(x,z),Vector2(x+2,z),Vector2(x,z+2),Vector2(x+2,z),Vector2(x+2,z+2),Vector2(x,z+2)]:
				access.add_vertex(Vector3(point.x,greywater_height(point.x,point.y)+0.035,point.y))
	access.generate_normals()
	var path := MeshInstance3D.new()
	path.name = "GreywaterFacilityAccess"
	path.mesh = access.commit()
	add_child(path)
	driving_surfaces.append({"rect":Rect2(-124,228,14,4),"kind":"gravel"})
	# Equipment leaves a clear central aisle and a wide turn near the entrance.
	var console := _box(Vector3(-100.3,y+0.62,230),Vector3(1.3,1.24,2.6),"#676d70",true)
	console.name = "GreywaterControlConsole"
	for z in [229.3,230.0,230.7]:
		_box(Vector3(-100.65,y+1.35,z),Vector3(0.52,0.30,0.5),"#454b4d")
		var screen := _box(Vector3(-100.93,y+1.35,z),Vector3(0.035,0.20,0.36),"#36594e")
		if is_equal_approx(float(z),230.0):
			screen.name = "GreywaterSignalDisplay"
			greywater_signal_indicator = StandardMaterial3D.new()
			greywater_signal_indicator.emission_enabled = true
			screen.material_override = greywater_signal_indicator
			_update_greywater_signal_indicator()
	greywater_facility_equipment_count += 1
	for z in [227.0,233.0]:
		_box(Vector3(-101.5,y+1.05,z),Vector3(1.0,2.1,1.2),"#727779",true)
		for h in [0.55,1.15,1.7]:
			_box(Vector3(-102.02,y+h,z),Vector3(0.04,0.16,0.85),"#454b4d")
		greywater_facility_equipment_count += 1
	_box(Vector3(-106.8,y+0.92,226.65),Vector3(2.5,0.12,0.8),"#655645",true)
	for x in [-107.75,-105.85]:
		_box(Vector3(x,y+0.42,226.65),Vector3(0.12,0.84,0.65),"#676d70",true)
	greywater_facility_equipment_count += 1
	# Decorative pipework is above the walkable floor.
	for z in [227.2,232.8]:
		_yard_cylinder(Vector3(-99.75,y+2.45,z),0.14,2.2,"#875c45")
		_yard_bar(Vector3(-99.75,y+2.85,z),Vector3(-103.0,y+2.85,z),0.23,"#875c45")
	greywater_facility_light = OmniLight3D.new()
	greywater_facility_light.name = "GreywaterFacilityLight"
	greywater_facility_light.position = Vector3(-105,y+2.85,230)
	greywater_facility_light.light_color = Color("#dce6e4")
	greywater_facility_light.light_energy = 0.35
	greywater_facility_light.omni_range = 7.0
	greywater_facility_light.shadow_enabled = false
	add_child(greywater_facility_light)

func _update_greywater_signal_indicator() -> void:
	if is_instance_valid(greywater_signal_indicator):
		var color := Color("#82d3ad") if greywater_signal_found else Color("#b36d39")
		greywater_signal_indicator.albedo_color = color
		greywater_signal_indicator.emission = color
		greywater_signal_indicator.emission_energy_multiplier = 0.65

func can_inspect_greywater(point: Vector3,on_foot: bool) -> bool:
	return on_foot and north_station_found and GREYWATER_FACILITY_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-GREYWATER_FACILITY_LEVEL)<0.6 and point.distance_to(GREYWATER_CONSOLE)<2.0

func inspect_greywater(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_greywater(point,on_foot):
		return false
	greywater_signal_found = true
	greywater_signal_remaining = 15.0
	_update_greywater_signal_indicator()
	return true

func _build_valley_settlement() -> void:
	# Two additional residential shells with contrasting siding and roof profiles.
	for pad in [Vector3(-132,5.4,278),Vector3(-132,8.0,294)]:
		var siding := "#b0a99a" if pad.z<285.0 else "#b8c0ad"
		_box(pad+Vector3(0,1.4,0),Vector3(7,2.8,6),siding,true)
		var roof := SurfaceTool.new()
		roof.begin(Mesh.PRIMITIVE_TRIANGLES)
		roof.set_material(world._material(Color("#56514e")))
		var a: Vector3 = pad+Vector3(-3.85,2.82,-3.35)
		var b: Vector3 = pad+Vector3(3.85,2.82,-3.35)
		var c: Vector3 = pad+Vector3(-3.85,2.82,3.35)
		var d: Vector3 = pad+Vector3(3.85,2.82,3.35)
		var e: Vector3 = pad+Vector3(0,4.0,-3.35)
		var g: Vector3 = pad+Vector3(0,4.0,3.35)
		for vertex in [a,e,c,e,g,c,e,b,g,b,d,g,a,b,e,c,g,d]:
			roof.add_vertex(vertex)
		roof.generate_normals()
		var node := MeshInstance3D.new()
		node.mesh = roof.commit()
		add_child(node)
		_box(pad+Vector3(3.56,1.0,0),Vector3(0.12,2,1.15),"#655645")
		for z in [-1.85,1.85]:
			_box(pad+Vector3(3.56,1.65,z),Vector3(0.12,1.15,1.35),"#43555f")
		_box(pad+Vector3(-1.9,3.72,1.2),Vector3(0.56,1.2,0.58),"#875c45")
		north_valley_house_count += 1
	# Two roadside gardens behind the existing eastern houses.
	for z in [284.0,302.0]:
		var y := north_valley_height(-89.5,z)
		for dz in [-3.0,3.0]:
			_yard_bar(Vector3(-91,north_valley_height(-91,z+dz)+0.48,z+dz),Vector3(-87,north_valley_height(-87,z+dz)+0.48,z+dz),0.11,"#655645",true)
		for dz in [-3.0,0.0,3.0]:
			var p := Vector3(-87,north_valley_height(-87,z+dz),z+dz)
			_box(p+Vector3.UP*0.48,Vector3(0.13,0.96,0.13),"#655645",true)
		_yard_bar(Vector3(-87,north_valley_height(-87,z-3)+0.55,z-3),Vector3(-87,north_valley_height(-87,z+3)+0.55,z+3),0.10,"#655645",true)
		for dz in [-1.6,0.0,1.6]:
			var at := Vector3(-89.3,north_valley_height(-89.3,z+dz)+0.14,z+dz)
			_box(at,Vector3(1.3,0.24,0.85),"#87715a")
			for dx in [-0.40,0.0,0.40]:
				_yard_cylinder(at+Vector3(dx,0.22,0),0.10,0.26,"#596a43")
		valley_garden_count += 1
	# Small accessible general store; exterior and shelves are physical.
	var y := VALLEY_STORE_LEVEL
	_box(Vector3(-106,y+0.025,274),Vector3(8,0.05,6),"#a5a29a")
	for spec in [[Vector3(-106,y+1.4,271),Vector3(8,2.8,0.22)],[Vector3(-106,y+1.4,277),Vector3(8,2.8,0.22)],[Vector3(-102,y+1.4,274),Vector3(0.22,2.8,6)],[Vector3(-110,y+1.4,272),Vector3(0.22,2.8,2)],[Vector3(-110,y+1.4,276),Vector3(0.22,2.8,2)],[Vector3(-110,y+2.55,274),Vector3(0.22,0.5,2)]]:
		_box(spec[0],spec[1],"#d0c8b7",true)
		valley_store_wall_count += 1
	_box(Vector3(-106,y+2.96,274),Vector3(8.5,0.32,6.5),"#454b4d",true)
	_box(Vector3(-110.55,y+2.48,274),Vector3(1.25,0.13,5.5),"#36594e")
	_sign_text("VALLEY GENERAL STORE",Vector3(-111.20,y+2.49,274),-PI*0.5,0.006)
	for z in [272.0,276.0]:
		_box(Vector3(-110.13,y+1.44,z),Vector3(0.04,1.05,1.5),"#43555f")
	_box(Vector3(-103.25,y+0.52,275.8),Vector3(1.7,1.04,0.8),"#655645",true)
	for z in [272.2,274.4]:
		_box(Vector3(-102.65,y+0.82,z),Vector3(0.75,1.64,1.3),"#676d70",true)
		for h in [0.35,0.8,1.25]:
			_box(Vector3(-103.06,y+h,z),Vector3(0.12,0.10,1.3),"#d0cdc1")
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(-106,y+2.5,274)
	lamp.light_color = Color("#ffe1b4")
	lamp.light_energy = 0.18
	lamp.omni_range = 5.0
	lamp.shadow_enabled = false
	add_child(lamp)
	# Bus shelter stands away from the driving lane; no service timetable yet.
	var bx := north_valley_road_x(288.0)+5.7
	var by := north_valley_height(bx,288.0)
	valley_bus_stop = _box(Vector3(bx,by+2.42,288),Vector3(1.8,0.18,3.0),"#454b4d",true)
	for z in [286.7,289.3]:
		_box(Vector3(bx+0.70,by+1.15,z),Vector3(0.12,2.3,0.12),"#676d70",true)
	_box(Vector3(bx+0.76,by+1.18,288),Vector3(0.10,2.36,2.6),"#43555f",true)
	_box(Vector3(bx+0.35,by+0.48,288),Vector3(0.55,0.14,2.1),"#655645")
	_box(Vector3(bx-0.7,by+1.2,290.0),Vector3(0.10,2.4,0.10),"#676d70")
	_box(Vector3(bx-0.7,by+2.25,290.0),Vector3(0.12,0.48,0.55),"#36594e")
	_sign_text("BUS",Vector3(bx-0.78,by+2.25,290),-PI*0.5,0.006)
	# Register lamps in the existing nearest-light budget and day/night cycle.
	for z in [270.0,282.0,294.0]:
		var x := north_valley_road_x(z)+4.8
		var ground := north_valley_height(x,z)
		_box(Vector3(x,ground+2.0,z),Vector3(0.14,4.0,0.14),"#4c5051",true)
		_box(Vector3(x-0.65,ground+3.95,z),Vector3(1.4,0.16,0.22),"#727779")
		_box(Vector3(x-1.25,ground+3.82,z),Vector3(0.45,0.12,0.40),"#ded7c3")
		world.world_clock.register_lamp(Vector3(x-1.25,ground+3.74,z))
		valley_lamp_count += 1

func _build_valley_life_details() -> void:
	# Two roadside benches and two bins, outside the walking and vehicle routes.
	for z in [280.0,292.0]:
		var x := north_valley_road_x(z)+7.3
		var y := north_valley_height(x,z)
		_box(Vector3(x,y+0.46,z),Vector3(0.55,0.12,2.1),"#655645")
		_box(Vector3(x+0.27,y+0.80,z),Vector3(0.10,0.52,2.1),"#655645")
		for dz in [-0.75,0.75]:
			_box(Vector3(x,y+0.20,z+dz),Vector3(0.40,0.40,0.12),"#676d70")
		_box(Vector3(x,y+0.40,z+1.7),Vector3(0.48,0.80,0.48),"#36594e",true)
		_box(Vector3(x,y+0.85,z+1.7),Vector3(0.52,0.10,0.52),"#454b4d")
		valley_street_detail_count += 2
	valley_bird = AudioStreamPlayer3D.new()
	valley_bird.name = "ValleyBirdAmbience"
	valley_bird.stream = _make_ridge_bird_sound()
	valley_bird.max_distance = 23.0
	valley_bird.unit_size = 3.0
	valley_bird.volume_db = -25.0
	add_child(valley_bird)

func _build_valley_landscape_details() -> void:
	# Hand-placed groves outside the settlement pads, paths and road.
	var sites: Array[Vector2] = [Vector2(-93,248),Vector2(-93,255),Vector2(-93,262),Vector2(-86,249),Vector2(-86,257),Vector2(-86,265),Vector2(-131,250),Vector2(-132,257),Vector2(-133,264),Vector2(-135,303),Vector2(-135,309),Vector2(-135,315)]
	var random := RandomNumberGenerator.new()
	random.seed = 76076
	var trunks := MultiMesh.new()
	var crowns := MultiMesh.new()
	trunks.transform_format = MultiMesh.TRANSFORM_3D
	crowns.transform_format = MultiMesh.TRANSFORM_3D
	trunks.mesh = world.landscape._mesh("bark")
	crowns.mesh = world.landscape._horizon_tree_mesh(0)
	trunks.instance_count = sites.size()
	crowns.instance_count = sites.size()
	for i in range(sites.size()):
		var site: Vector2 = sites[i]
		var at := Vector3(site.x,north_valley_height(site.x,site.y),site.y)
		var h := random.randf_range(4.5,7.2)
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
	for spec in [["ValleyTrunks",trunks],["ValleyCrowns",crowns]]:
		var batch := MultiMeshInstance3D.new()
		batch.name = spec[0]
		batch.multimesh = spec[1]
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(batch)
	valley_tree_count = sites.size()
	# Wall-mounted technical equipment, leaving the western entrance and central aisle clear.
	var y := NORTH_STATION_LEVEL
	var rack := _box(Vector3(-101.0,y+1.05,258.2),Vector3(0.9,2.1,1.3),"#454b4d",true)
	rack.name = "ValleyStationRack"
	for h in [0.55,0.9,1.25,1.6]:
		_box(Vector3(-101.47,y+h,258.2),Vector3(0.05,0.23,1.12),"#676d70")
		_box(Vector3(-101.51,y+h,258.54),Vector3(0.03,0.07,0.08),"#967846")
	var workbench := _box(Vector3(-106,y+0.93,256.75),Vector3(2.4,0.12,0.85),"#655645",true)
	workbench.name = "ValleyStationWorkbench"
	for x in [-106.95,-105.05]:
		_box(Vector3(x,y+0.43,256.75),Vector3(0.12,0.86,0.63),"#676d70",true)
	_box(Vector3(-106.3,y+1.18,256.75),Vector3(0.65,0.37,0.48),"#676d70")
	var display := _box(NORTH_STATION_CONSOLE,Vector3(0.48,0.19,0.035),"#454b4d")
	display.name = "ValleyStationSignalDisplay"
	north_station_indicator = StandardMaterial3D.new()
	north_station_indicator.emission_enabled = true
	display.material_override = north_station_indicator
	_update_north_station_indicator()
	var vent := _box(Vector3(-100.15,y+2.35,261),Vector3(0.08,0.42,1.35),"#454b4d")
	vent.name = "ValleyStationVent"
	for z in [260.5,260.75,261.0,261.25,261.5]:
		_box(Vector3(-100.21,y+2.35,z),Vector3(0.04,0.30,0.06),"#727779")
	valley_station_detail_count = 3

func _update_north_station_indicator() -> void:
	if is_instance_valid(north_station_indicator):
		var color := Color("#82d3ad") if north_station_found else Color("#b36d39")
		north_station_indicator.albedo_color = color
		north_station_indicator.emission = color
		north_station_indicator.emission_energy_multiplier = 0.65

func can_inspect_north_station(point: Vector3,on_foot: bool) -> bool:
	return on_foot and west_archive_found and NORTH_STATION_SITE.has_point(Vector2(point.x,point.z)) and absf(point.y-NORTH_STATION_LEVEL)<0.6 and point.distance_to(NORTH_STATION_CONSOLE)<1.9

func inspect_north_station(point: Vector3,on_foot: bool) -> bool:
	if not can_inspect_north_station(point,on_foot):
		return false
	north_station_found = true
	north_station_remaining = 15.0
	_update_north_station_indicator()
	return true

func _update_valley_bird(delta: float,point: Vector3,on_foot: bool) -> void:
	if not is_instance_valid(valley_bird):
		return
	if not on_foot or not NORTH_VALLEY_SITE.has_point(Vector2(point.x,point.z)) or world.world_clock.daylight<0.25:
		if valley_bird.playing:
			valley_bird.stop()
		valley_bird_timer = 6.0
		return
	valley_bird_timer -= maxf(delta,0.0)
	if valley_bird_timer<=0.0:
		valley_bird.position = Vector3(clampf(point.x+8.0,-136.0,-84.0),point.y+4.0,clampf(point.z+5.0,244.0,316.0))
		valley_bird.play()
		valley_bird_timer = 12.0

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
	if west_archive_found:
		entries.append(WEST_ARCHIVE_TEXT)
	if north_station_found:
		entries.append(NORTH_STATION_TEXT)
	if greywater_signal_found:
		entries.append(GREYWATER_SIGNAL_TEXT)
	if blackpine_transmission_found:
		entries.append(BLACKPINE_TRANSMISSION_TEXT)
	if ashfall_archive_found:
		entries.append(ASHFALL_ARCHIVE_TEXT)
	if cinder_cargo_found:
		entries.append(CINDER_CARGO_TEXT)
	if emberwatch_transmission_found:
		entries.append(EMBERWATCH_TRANSMISSION_TEXT)
	if meridian_activated:
		entries.append(MERIDIAN_RETURN_TEXT)
	return entries

func underground_contains(point: Vector2, margin: float = 0.0) -> bool:
	return CELLAR_CUTOUT.grow(margin).has_point(point) or ARCHIVE_CUTOUT.grow(margin).has_point(point) or QUARRY_TUNNEL_CUTOUT.grow(margin).has_point(point) or MINE_GALLERY_CUTOUT.grow(margin).has_point(point) or MINE_TECH_CUTOUT.grow(margin).has_point(point) or SIGNAL_CHAMBER_CUTOUT.grow(margin).has_point(point)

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
	return (absf(p.x)<=78.0 and p.z>=49.0 and p.z<=398.0) or (p.x>=-138.0 and p.x< -78.0 and p.z>=-318.0 and p.z<=398.0)
