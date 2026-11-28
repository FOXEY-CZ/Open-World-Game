extends RefCounted
## Local prototype save only; never trusted by future public servers.
const VERSION := 1
const DEFAULT_PATH := "user://personal_world.json"
const MAX_BYTES := 65536
var path := DEFAULT_PATH
var message := ""

func _vec(v: Vector3) -> Array:
	return [v.x,v.y,v.z]

func _number(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value)>=low and float(value)<=high

func _integer(value: Variant, low: int, high: int) -> bool:
	return _number(value,low,high) and float(value)==floor(float(value))

func _vector(value: Variant, lo: Vector3, hi: Vector3) -> bool:
	return value is Array and value.size()==3 and _number(value[0],lo.x,hi.x) and _number(value[1],lo.y,hi.y) and _number(value[2],lo.z,hi.z)

func _to_vec(value: Array) -> Vector3:
	return Vector3(float(value[0]),float(value[1]),float(value[2]))

func capture(world) -> Dictionary:
	return {
		"version": VERSION,
		"map_exploration": world.map_exploration.snapshot(),
		"player_statistics": world.player_statistics.snapshot(),
		"exploration": {"ranger_discovered":world.country.ranger_discovered,"ranger_note_found":world.country.ranger_note_found,"relay_discovered":world.country.relay_discovered,"relay_note_found":world.country.relay_note_found,"post_discovered":world.country.post_discovered,"post_note_found":world.country.post_note_found,"cellar_note_found":world.country.cellar_note_found,"cellar_door_open":world.country.cellar_door_open,"archive_note_found":world.country.archive_note_found,"archive_panel_open":world.country.archive_panel_open,"lookout_discovered":world.country.lookout_discovered,"cave_note_found":world.country.cave_note_found,"quarry_discovered":world.country.quarry_discovered,"quarry_report_found":world.country.quarry_report_found,"pump_station_seen":world.country.pump_station_seen,"pump_receiver_found":world.country.pump_receiver_found,"mine_report_found":world.country.mine_report_found,"signal_door_open":world.country.signal_door_open,"signal_record_found":world.country.signal_record_found,"signal_event_done":world.country.signal_event_done,"highland_seen":world.country.highland_seen,"observatory_seen":world.country.observatory_seen,"observatory_record_found":world.country.observatory_record_found,"west_relay_found":world.country.west_relay_found,"west_archive_found":world.country.west_archive_found,"west_lookout_seen":world.country.west_lookout_seen,"north_valley_seen":world.country.north_valley_seen,"north_station_found":world.country.north_station_found,"greywater_seen":world.country.greywater_seen,"greywater_signal_found":world.country.greywater_signal_found,"blackpine_seen":world.country.blackpine_seen,"blackpine_transmission_found":world.country.blackpine_transmission_found,"ashfall_seen":world.country.ashfall_seen,"ashfall_archive_found":world.country.ashfall_archive_found,"cinder_seen":world.country.cinder_seen,"cinder_gate_open":world.country.cinder_gate_open,"cinder_cargo_found":world.country.cinder_cargo_found,"emberwatch_seen":world.country.emberwatch_seen,"emberwatch_transmission_found":world.country.emberwatch_transmission_found,"meridian_seen":world.country.meridian_seen,"meridian_activated":world.country.meridian_activated,"silvercrest_seen":world.country.silvercrest_seen},
		"player": {"position":_vec(world.player.global_position),"yaw":wrapf(world.player.rotation.y,-PI,PI),"pitch":world.player.pitch,"first_person":world.player.first_person,"outfit":world.player.thermal.outfit,"exposure":world.player.thermal.exposure},
		"car": {"position":_vec(world.car.global_position),"yaw":wrapf(world.car.rotation.y,-PI,PI),"lights":world.car.headlights_on},
		"clock": {"day":world.world_clock.day,"hour":world.world_clock.hour},
		"weather": {"profile":world.weather.target_name,"state":_vec(world.weather.state),"wetness":world.weather.wetness,"snow":world.weather.snow_cover,"remaining":world.weather.remaining,"wind_time":world.weather.wind_time,"random_state":str(world.weather.random.state)}
	}

func validate(data: Variant, world) -> bool:
	if not data is Dictionary or not _integer(data.get("version"),VERSION,VERSION):
		return false
	for key in ["player","car","clock","weather"]:
		if not data.get(key) is Dictionary:
			return false
	if not world.player_statistics.valid_snapshot(data.get("player_statistics",{})):
		return false
	if not world.map_exploration.valid_snapshot(data.get("map_exploration",[])):
		return false
	var exploration: Variant = data.get("exploration",{})
	if not exploration is Dictionary or not exploration.get("ranger_discovered",false) is bool or not exploration.get("ranger_note_found",false) is bool:
		return false
	if not exploration.get("relay_discovered",false) is bool or not exploration.get("relay_note_found",false) is bool:
		return false
	if not exploration.get("post_discovered",false) is bool or not exploration.get("post_note_found",false) is bool:
		return false
	if not exploration.get("cellar_note_found",false) is bool or not exploration.get("cellar_door_open",false) is bool or not exploration.get("archive_note_found",false) is bool or not exploration.get("archive_panel_open",false) is bool or not exploration.get("lookout_discovered",false) is bool or not exploration.get("cave_note_found",false) is bool or not exploration.get("quarry_discovered",false) is bool or not exploration.get("quarry_report_found",false) is bool or not exploration.get("pump_station_seen",false) is bool or not exploration.get("pump_receiver_found",false) is bool or not exploration.get("mine_report_found",false) is bool or not exploration.get("signal_door_open",false) is bool or not exploration.get("signal_record_found",false) is bool or not exploration.get("signal_event_done",false) is bool or not exploration.get("highland_seen",false) is bool or not exploration.get("observatory_seen",false) is bool or not exploration.get("observatory_record_found",false) is bool or not exploration.get("west_relay_found",false) is bool or not exploration.get("west_archive_found",false) is bool or not exploration.get("west_lookout_seen",false) is bool or not exploration.get("north_valley_seen",false) is bool:
		return false
	if not exploration.get("greywater_signal_found",false) is bool or (exploration.get("greywater_signal_found",false) and not exploration.get("north_station_found",false)):
		return false
	if not exploration.get("blackpine_transmission_found",false) is bool or (exploration.get("blackpine_transmission_found",false) and not exploration.get("greywater_signal_found",false)):
		return false
	if not exploration.get("ashfall_archive_found",false) is bool or (exploration.get("ashfall_archive_found",false) and not exploration.get("blackpine_transmission_found",false)):
		return false
	if not exploration.get("cinder_gate_open",false) is bool or (exploration.get("cinder_gate_open",false) and not exploration.get("ashfall_archive_found",false)):
		return false
	if not exploration.get("cinder_cargo_found",false) is bool or (exploration.get("cinder_cargo_found",false) and not exploration.get("cinder_gate_open",false)):
		return false
	if not exploration.get("emberwatch_transmission_found",false) is bool or (exploration.get("emberwatch_transmission_found",false) and not exploration.get("cinder_cargo_found",false)):
		return false
	if not exploration.get("meridian_activated",false) is bool or (exploration.get("meridian_activated",false) and not exploration.get("emberwatch_transmission_found",false)):
		return false
	if not exploration.get("meridian_seen",false) is bool or not exploration.get("silvercrest_seen",false) is bool:
		return false
	if not exploration.get("emberwatch_seen",false) is bool:
		return false
	if not exploration.get("cinder_seen",false) is bool:
		return false
	if not exploration.get("ashfall_seen",false) is bool:
		return false
	if not exploration.get("blackpine_seen",false) is bool:
		return false
	if not exploration.get("greywater_seen",false) is bool:
		return false
	if not exploration.get("north_station_found",false) is bool or (exploration.get("north_station_found",false) and not exploration.get("west_archive_found",false)):
		return false
	if exploration.get("west_archive_found",false) and not exploration.get("west_relay_found",false):
		return false
	if exploration.get("west_relay_found",false) and not exploration.get("observatory_record_found",false):
		return false
	if exploration.get("observatory_record_found",false) and (not exploration.get("signal_event_done",false) or not exploration.get("observatory_seen",false)):
		return false
	if exploration.get("signal_event_done",false) and not exploration.get("signal_record_found",false):
		return false
	if exploration.get("signal_door_open",false) and not exploration.get("mine_report_found",false):
		return false
	if exploration.get("signal_record_found",false) and not exploration.get("signal_door_open",false):
		return false
	if exploration.get("post_note_found",false) and not exploration.get("post_discovered",false):
		return false
	if exploration.get("relay_note_found",false) and not exploration.get("relay_discovered",false):
		return false
	if exploration.get("ranger_note_found",false) and not exploration.get("ranger_discovered",false):
		return false
	var p: Dictionary = data.player
	var c: Dictionary = data.car
	var t: Dictionary = data.clock
	var w: Dictionary = data.weather
	var low := Vector3(-138.0,-0.1,-318.0)
	var player_low := Vector3(-138.0,-3.15,-318.0)
	var high := Vector3(78.0,20.0,398.0)
	var player_high := Vector3(78.0,20.0,398.0)
	if not _vector(p.get("position"),player_low,player_high) or not _vector(c.get("position"),low,high):
		return false
	if (float(p.position[0])>=-78.0 and float(p.position[2])< -48.0) or (float(c.position[0])>=-78.0 and float(c.position[2])< -48.0):
		return false
	if (float(p.position[0])>=-78.0 and float(p.position[2])<320.0 and float(p.position[1])>4.0) or (float(c.position[0])>=-78.0 and float(c.position[2])<320.0 and float(c.position[1])>4.0):
		return false
	if float(p.position[1])< -0.75 and not world.country.underground_contains(Vector2(float(p.position[0]),float(p.position[2]))):
		return false
	if not _number(p.get("yaw"),-PI-0.01,PI+0.01) or not _number(c.get("yaw"),-PI-0.01,PI+0.01) or not _number(p.get("pitch"),-1.25,1.1):
		return false
	if not p.get("first_person") is bool or not c.get("lights") is bool or not _integer(p.get("outfit"),0,2) or not _number(p.get("exposure"),-1.0,1.0):
		return false
	if not _integer(t.get("day"),1,10000000) or not _number(t.get("hour"),0.0,24.0) or float(t.hour)>=24.0:
		return false
	if not w.get("profile") is String or not world.weather.PROFILES.has(w.profile):
		return false
	if not _vector(w.get("state"),Vector3.ZERO,Vector3.ONE) or not _number(w.get("wetness"),0.0,1.0) or not _number(w.get("snow"),0.0,1.0):
		return false
	if not _number(w.get("remaining"),0.0,360.0) or not _number(w.get("wind_time"),0.0,1000000000.0):
		return false
	return w.get("random_state") is String and w.random_state.length()<=20 and w.random_state.is_valid_int() and str(w.random_state.to_int())==w.random_state

func _read(file_path: String, world) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		return {}
	var file := FileAccess.open(file_path,FileAccess.READ)
	if file==null or file.get_length()>MAX_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text())!=OK:
		return {}
	var data: Variant = parser.data
	return data if validate(data,world) else {}

func _player_ground_position(p: Vector3, world) -> Vector3:
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x,24.0 if p.z>=320.0 or (p.x< -78.0 and p.z>=-320.0) else 5.0,p.z),Vector3(p.x,-4.0 if world.country.underground_contains(Vector2(p.x,p.z)) else -1.0,p.z),4)
	var hit := space.intersect_ray(ray)
	p.y = 0.05 if hit.is_empty() else float(hit.position.y)+0.05
	return p

func _safe_positions(data: Dictionary, world) -> bool:
	var p := _to_vec(data.player.position)
	var c := _to_vec(data.car.position)
	# The fenced reservoir is scenery; reject saved positions in its basin.
	if world.country.GREYWATER_BASIN.grow(0.6).has_point(Vector2(p.x,p.z)) or world.country.GREYWATER_BASIN.grow(1.0).has_point(Vector2(c.x,c.z)):
		return false
	# No saved vehicles inside the reserved pond patch.
	if world.country.POND_CUTOUT.grow(0.1).has_point(Vector2(c.x,c.z)) or world.country.underground_contains(Vector2(c.x,c.z),0.1) or world.country.ROCK_CAVE_SITE.grow(1.0).has_point(Vector2(c.x,c.z)) or world.country.PUMP_FLOODED_BAY.grow(0.1).has_point(Vector2(c.x,c.z)):
		return false
	var grounded := _player_ground_position(p,world)
	if (world.country.underground_contains(Vector2(p.x,p.z)) or world.country.ROCK_CAVE_SITE.has_point(Vector2(p.x,p.z))) and absf(grounded.y-p.y)>0.6:
		return false
	p = grounded
	c.y = world.car.sample_terrain_pose(c,float(data.car.yaw)).x+0.02
	var car_basis := Basis(Vector3.UP,float(data.car.yaw))
	var relative := car_basis.inverse()*(p-c)
	if absf(relative.x)<1.25 and absf(relative.z)<2.52:
		return false
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	# Validate against the saved door state, not the current scene state.
	var saved_door_open: bool = data.get("exploration",{}).get("cellar_door_open",false)
	var excluded: Array[RID] = [world.player.get_rid(),world.car.get_rid()]
	if is_instance_valid(world.country.cellar_door_body):
		excluded.append(world.country.cellar_door_body.get_rid())
	if not saved_door_open and p.y < -2.5 and absf(p.x+11.0)<1.22 and absf(p.z-189.0)<0.42:
		return false
	var saved_panel_open: bool = data.get("exploration",{}).get("archive_panel_open",data.get("exploration",{}).get("archive_note_found",false))
	if is_instance_valid(world.country.archive_panel_body):
		excluded.append(world.country.archive_panel_body.get_rid())
	if not saved_panel_open and p.y < -2.5 and absf(p.x+5.85)<0.42 and absf(p.z-191.0)<1.32:
		return false
	var saved_signal_open: bool = data.get("exploration",{}).get("signal_door_open",false)
	if is_instance_valid(world.country.signal_door_body):
		excluded.append(world.country.signal_door_body.get_rid())
	if not saved_signal_open and p.y< -1.5 and absf(p.x-66.0)<1.53 and absf(p.z-294.15)<0.43:
		return false
	if not saved_signal_open and p.y< -1.5 and world.country.SIGNAL_CHAMBER_CUTOUT.has_point(Vector2(p.x,p.z)):
		return false
	var saved_cinder_gate: bool = data.get("exploration",{}).get("cinder_gate_open",false)
	# Gate leaves move into fixed solid piers when open; validate the saved state.
	for gate_body in world.country.cinder_gate_bodies:
		if is_instance_valid(gate_body):
			excluded.append(gate_body.get_rid())
	if not saved_cinder_gate and (world.country.CINDER_TUNNEL_SITE.grow(0.45).has_point(Vector2(p.x,p.z)) or world.country.CINDER_TUNNEL_SITE.grow(2.3).has_point(Vector2(c.x,c.z)) or world.country.CINDER_FACILITY_SITE.grow(0.45).has_point(Vector2(p.x,p.z)) or world.country.CINDER_FACILITY_SITE.grow(2.3).has_point(Vector2(c.x,c.z))):
		return false
	query.exclude = excluded
	query.collision_mask = 7
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.32
	capsule.height = 1.8
	query.shape = capsule
	query.transform = Transform3D(Basis.IDENTITY,p+Vector3(0,0.93,0))
	if not space.intersect_shape(query,1).is_empty():
		return false
	var box := BoxShape3D.new()
	box.size = Vector3(1.82,1.35,4.35)
	query.shape = box
	query.collision_mask = 11
	query.transform = Transform3D(car_basis,c+Vector3(0,0.70,0))
	return space.intersect_shape(query,1).is_empty()

# Existence is intentionally conservative: even damaged files require
# explicit permission before replacing a previous personal world.
func has_save_files() -> bool:
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):
			return true
	return false

func _read_safe(file_path: String, world) -> Dictionary:
	var data := _read(file_path,world)
	return data if not data.is_empty() and _safe_positions(data,world) else {}

func save_world(world) -> bool:
	if world.country.signal_event_running or world.country.emberwatch_sequence_running or world.country.meridian_activation_running:
		message = "Wait for signal decoding to finish"
		return false
	if world.player.driving or not world.player.is_on_floor() or absf(world.car.speed)>0.1:
		message = "Stop and stand on solid ground before saving"
		return false
	var data := capture(world)
	if not validate(data,world) or not _safe_positions(data,world):
		message = "Cannot save here; move to an open area"
		return false
	var temp := path+".tmp"
	var previous := _read_safe(path,world)
	# If an interrupted write is the only recoverable snapshot, move it
	# to the backup before opening the temporary file for truncation.
	if previous.is_empty() and _read_safe(path+".bak",world).is_empty() and not _read_safe(temp,world).is_empty():
		if DirAccess.rename_absolute(temp,path+".bak")!=OK:
			message = "Backup failed; previous save retained"
			return false
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file==null:
		message = "Save could not be opened"
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error!=OK or _read_safe(temp,world).is_empty():
		message = "Save write failed"
		return false
	# Stage and verify the backup before replacing the previous backup.
	# An incomplete copy must not truncate the last valid backup.
	if not previous.is_empty():
		var backup_temp := path+".bak.tmp"
		if DirAccess.copy_absolute(path,backup_temp)!=OK or _read_safe(backup_temp,world).is_empty():
			message = "Backup failed; previous save retained"
			return false
		if DirAccess.rename_absolute(backup_temp,path+".bak")!=OK:
			message = "Backup failed; previous save retained"
			return false
	if DirAccess.rename_absolute(temp,path)!=OK:
		message = "Save replacement failed"
		return false
	message = "Personal world saved"
	return true

func load_world(world) -> bool:
	var data: Dictionary = {}
	var recovery_message := "Personal world loaded"
	var blocked := false
	# Prefer committed data. An uncommitted but complete temporary save
	# is a last resort, never preferred to a valid primary or backup.
	for suffix in ["",".bak",".tmp"]:
		var candidate := _read(path+suffix,world)
		if candidate.is_empty():
			continue
		if not _safe_positions(candidate,world):
			blocked = true
			continue
		data = candidate
		if suffix==".bak":
			recovery_message = "Backup restored"
		elif suffix==".tmp":
			recovery_message = "Interrupted save recovered"
		break
	if data.is_empty():
		message = "Saved position is blocked; load not applied" if blocked else "No valid personal world save"
		return false
	# Validate everything before changing the live world. Never restore motion.
	world.car.set_occupied(false)
	world.player.set_driving(false)
	world.player.global_position = _player_ground_position(_to_vec(data.player.position),world)
	world.player.rotation.y = float(data.player.yaw)
	world.player.pitch = float(data.player.pitch)
	world.player.first_person = data.player.first_person
	world.player.velocity = Vector3.ZERO
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.player._apply_camera()
	world.player.thermal.set_outfit(int(data.player.outfit))
	world.player.thermal.exposure = float(data.player.exposure)
	world.car.global_position = _to_vec(data.car.position)
	world.car.global_position.y = world.car.sample_terrain_pose(world.car.global_position,float(data.car.yaw)).x+0.02
	world.car.rotation.y = float(data.car.yaw)
	world.car.speed = 0.0
	world.car.velocity = Vector3.ZERO
	world.car.set_headlights(data.car.lights)
	world.car.set_indicator(0)
	world.world_clock.day = int(data.clock.day)
	world.world_clock.hour = float(data.clock.hour)
	world.weather.target_name = data.weather.profile
	world.weather.state = _to_vec(data.weather.state)
	world.weather.wetness = float(data.weather.wetness)
	world.weather.snow_cover = float(data.weather.snow)
	world.weather.remaining = float(data.weather.remaining)
	world.weather.wind_time = float(data.weather.wind_time)
	world.weather.random.state = data.weather.random_state.to_int()
	world.climate.refresh()
	world.weather._apply()
	world.landscape.set_snow_cover(world.weather.snow_cover)
	world.player.thermal.advance(0.0,world.climate.temperature_c,world.weather.wind.length(),world.weather.rain_intensity(),false)
	var exploration: Dictionary = data.get("exploration",{})
	world.country.restore_exploration(exploration.get("ranger_discovered",false),exploration.get("ranger_note_found",false),exploration.get("relay_discovered",false),exploration.get("relay_note_found",false),exploration.get("post_discovered",false),exploration.get("post_note_found",false),exploration.get("cellar_note_found",false),exploration.get("cellar_door_open",false),exploration.get("archive_note_found",false),exploration.get("archive_panel_open",exploration.get("archive_note_found",false)),exploration.get("lookout_discovered",false),exploration.get("cave_note_found",false),exploration.get("quarry_discovered",false),exploration.get("quarry_report_found",false),exploration.get("pump_station_seen",false),exploration.get("pump_receiver_found",false),exploration.get("mine_report_found",false),exploration.get("signal_door_open",false),exploration.get("signal_record_found",false),exploration.get("signal_event_done",false),exploration.get("highland_seen",false),exploration.get("observatory_seen",false),exploration.get("observatory_record_found",false),exploration.get("west_relay_found",false),exploration.get("west_archive_found",false),exploration.get("west_lookout_seen",false),exploration.get("north_valley_seen",false),exploration.get("north_station_found",false),exploration.get("greywater_seen",false),exploration.get("greywater_signal_found",false),exploration.get("blackpine_seen",false),exploration.get("blackpine_transmission_found",false),exploration.get("ashfall_seen",false),exploration.get("ashfall_archive_found",false),exploration.get("cinder_seen",false),exploration.get("cinder_gate_open",false),exploration.get("cinder_cargo_found",false),exploration.get("emberwatch_seen",false),exploration.get("emberwatch_transmission_found",false),exploration.get("meridian_seen",false),exploration.get("meridian_activated",false),exploration.get("silvercrest_seen",false))
	world.player_statistics.restore(data.get("player_statistics",{}))
	world.map_exploration.restore(data.get("map_exploration",[]))
	# Restore modern snapshots exactly. Legacy saves have no recorded grid.
	if not data.has("map_exploration"):
		world.map_exploration.reveal(world.minimap.player_point())
	world.clear_waypoint()
	message = recovery_message
	return true
