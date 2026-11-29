extends RefCounted
## Local prototype save only; never trusted by future public servers.
const VERSION := 1
const DEFAULT_PATH := "user://personal_world.json"
const MAX_BYTES := 65536
const PORTABLE_PREFIX := "RYU-SAVE-1\n"
const MAX_PORTABLE_CHARS := 88000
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

func _capture_car(car) -> Dictionary:
	return {"position":_vec(car.global_position),"yaw":wrapf(car.rotation.y,-PI,PI),"lights":car.headlights_on,"fuel":car.fuel,"condition":car.condition,"profile":car.vehicle_profile,"paint":car.paint_id,"engine_upgrade":car.engine_upgrade,"brake_upgrade":car.brake_upgrade,"wheel_style":car.wheel_style,"body_upgrades":car.body_upgrades.duplicate(true)}

func _parked_snapshot(world) -> Dictionary:
	var parked := {}
	for key in world.fleet:
		if key!=world.active_vehicle_id:
			parked[key] = _capture_car(world.fleet[key])
	return parked

func _saved_fleet(data: Dictionary, world) -> Dictionary:
	var active: String = data.get("active_vehicle","starter")
	var cars: Dictionary = data.get("parked_vehicles",{}).duplicate(true)
	# Legacy single-car saves start the two additional vehicles at their home bays.
	if not data.has("parked_vehicles"):
		for key in world.FLEET_SPAWNS:
			if key!=active:
				cars[key] = {"position":_vec(world.FLEET_SPAWNS[key]),"yaw":0.0,"lights":false,"fuel":100.0,"condition":100.0,"profile":world.FLEET_PROFILES[key]}
	cars[active] = data.car
	return cars

func _valid_car(c: Variant, world) -> bool:
	if not c is Dictionary:
		return false
	if not _vector(c.get("position"),Vector3(-138.0,-0.1,-48.0),Vector3(78.0,20.0,398.0)):
		return false
	if (float(c.position[0])< -78.0 and float(c.position[2])<2.0) or (float(c.position[2])<320.0 and float(c.position[0])>=-80.0 and float(c.position[1])>4.0):
		return false
	var profile: Variant = c.get("profile","standard")
	var paint_id: Variant = c.get("paint","factory")
	var body: Variant = c.get("body_upgrades",{"spoiler":false,"bumper":false,"skirts":false})
	if not body is Dictionary or body.size()!=world.car.BODY_PARTS.size():
		return false
	for id in world.car.BODY_PARTS:
		if not body.get(id) is bool:
			return false
	var wheel_style: Variant = c.get("wheel_style","factory")
	return c.get("engine_upgrade",false) is bool and c.get("brake_upgrade",false) is bool and wheel_style is String and world.car.WHEEL_STYLES.has(wheel_style) and paint_id is String and world.car.PAINT_COLORS.has(paint_id) and profile is String and world.car.VEHICLE_PROFILES.has(profile) and c.get("lights") is bool and _number(c.get("yaw"),-PI-0.01,PI+0.01) and _number(c.get("fuel",100.0),0.0,100.0) and _number(c.get("condition",100.0),0.0,100.0)

func capture(world) -> Dictionary:
	return {
		"version": VERSION,
		"economy": world.economy.snapshot(),
		"exploration": {"ranger_discovered":world.country.ranger_discovered,"ranger_note_found":world.country.ranger_note_found,"relay_discovered":world.country.relay_discovered,"relay_note_found":world.country.relay_note_found,"post_discovered":world.country.post_discovered,"post_note_found":world.country.post_note_found,"cellar_note_found":world.country.cellar_note_found,"cellar_door_open":world.country.cellar_door_open,"archive_note_found":world.country.archive_note_found,"archive_panel_open":world.country.archive_panel_open,"lookout_discovered":world.country.lookout_discovered,"cave_note_found":world.country.cave_note_found,"quarry_discovered":world.country.quarry_discovered,"quarry_report_found":world.country.quarry_report_found,"pump_station_seen":world.country.pump_station_seen,"pump_receiver_found":world.country.pump_receiver_found,"mine_report_found":world.country.mine_report_found,"signal_door_open":world.country.signal_door_open,"signal_record_found":world.country.signal_record_found,"signal_event_done":world.country.signal_event_done,"highland_seen":world.country.highland_seen,"observatory_seen":world.country.observatory_seen,"observatory_record_found":world.country.observatory_record_found,"west_relay_found":world.country.west_relay_found,"valley_camp_found":world.country.valley_camp_found,"waterworks_record_found":world.country.waterworks_record_found,"reservoir_record_found":world.country.reservoir_record_found,"dam_access_open":world.country.dam_access_open,"dam_access_found":world.country.dam_access_found,"research_analysis_done":world.country.research_analysis_done},
		"player": {"position":_vec(world.player.global_position),"yaw":wrapf(world.player.rotation.y,-PI,PI),"pitch":world.player.pitch,"first_person":world.player.first_person,"outfit":world.player.thermal.outfit,"exposure":world.player.thermal.exposure},
		"car": _capture_car(world.car),
		"active_vehicle": world.active_vehicle_id,
		"owned_vehicles": world.owned_vehicles.duplicate(true),
		"crime": {"stolen":world.stolen_vehicles.duplicate(true),"wanted_level":world.wanted_level,"remaining":world.wanted_remaining},
		"parked_vehicles": _parked_snapshot(world),
		"clock": {"day":world.world_clock.day,"hour":world.world_clock.hour},
		"weather": {"profile":world.weather.target_name,"state":_vec(world.weather.state),"wetness":world.weather.wetness,"snow":world.weather.snow_cover,"remaining":world.weather.remaining,"wind_time":world.weather.wind_time,"random_state":str(world.weather.random.state)}
	}

func validate(data: Variant, world) -> bool:
	if not data is Dictionary or not _integer(data.get("version"),VERSION,VERSION):
		return false
	for key in ["player","car","clock","weather"]:
		if not data.get(key) is Dictionary:
			return false
	var economy: Variant = data.get("economy",{"cash":world.economy.START_CASH,"inventory":{}})
	if not economy is Dictionary or not _integer(economy.get("cash"),0,world.economy.MAX_CASH) or not economy.get("inventory") is Dictionary:
		return false
	if economy.has("city_races_completed")!=economy.has("city_race_best_time"):
		return false
	if not _integer(economy.get("city_races_completed",0),0,world.economy.MAX_DELIVERIES) or not _number(economy.get("city_race_best_time",0.0),0.0,50.0):
		return false
	if (int(economy.get("city_races_completed",0))==0)!=(float(economy.get("city_race_best_time",0.0))==0.0):
		return false
	if int(economy.get("city_races_completed",0))>0 and int(economy.get("races_completed",0))==0:
		return false
	if economy.has("races_completed")!=economy.has("race_best_time"):
		return false
	if not _integer(economy.get("races_completed",0),0,world.economy.MAX_DELIVERIES) or not _number(economy.get("race_best_time",0.0),0.0,20.0):
		return false
	if (int(economy.get("races_completed",0))==0)!=(float(economy.get("race_best_time",0.0))==0.0):
		return false
	if not economy.get("delivery_active",false) is bool or not _integer(economy.get("deliveries_completed",0),0,world.economy.MAX_DELIVERIES):
		return false
	if economy.has("recorded_delivery_count")!=economy.has("recorded_delivery_earnings"):
		return false
	if not _integer(economy.get("recorded_delivery_count",0),0,int(economy.get("deliveries_completed",0))):
		return false
	var recorded_count := int(economy.get("recorded_delivery_count",0))
	if not _integer(economy.get("recorded_delivery_earnings",0),recorded_count*25,recorded_count*60):
		return false
	if int(economy.get("recorded_delivery_earnings",0))%5!=0:
		return false
	if not _integer(economy.get("farm_step",0),0,4) or not _integer(economy.get("farm_shifts",0),0,world.economy.MAX_DELIVERIES):
		return false
	if int(economy.get("farm_step",0))>0 and (economy.get("delivery_active",false) or int(economy.get("farm_shifts",0))>=world.economy.MAX_DELIVERIES):
		return false
	if not economy.get("cleanup_active",false) is bool or not _integer(economy.get("cleanup_mask",0),0,7) or not _integer(economy.get("cleanup_shifts",0),0,world.economy.MAX_DELIVERIES):
		return false
	if economy.get("cleanup_active",false):
		if economy.get("delivery_active",false) or int(economy.get("farm_step",0))>0 or int(economy.get("cleanup_shifts",0))>=world.economy.MAX_DELIVERIES:
			return false
	elif int(economy.get("cleanup_mask",0))!=0:
		return false
	if not _integer(economy.get("taxi_stage",0),0,2) or not _integer(economy.get("taxi_trips",0),0,world.economy.MAX_DELIVERIES):
		return false
	if int(economy.get("taxi_stage",0))>0 and (economy.get("delivery_active",false) or economy.get("cleanup_active",false) or int(economy.get("farm_step",0))>0 or int(economy.get("taxi_trips",0))>=world.economy.MAX_DELIVERIES):
		return false
	var taxi_id: Variant = economy.get("taxi_id","rest_town")
	if not taxi_id is String or not world.economy.TAXI_JOBS.has(taxi_id) or (int(economy.get("taxi_stage",0))==0 and taxi_id!="rest_town"):
		return false
	var trip_count := int(economy.get("taxi_trips",0))
	if not _integer(economy.get("taxi_earnings",trip_count*55),trip_count*25,trip_count*65) or int(economy.get("taxi_earnings",trip_count*55))%5!=0:
		return false
	if not _integer(economy.get("taxi_rated_trips",0),0,trip_count):
		return false
	var rated := int(economy.get("taxi_rated_trips",0))
	if not _integer(economy.get("taxi_stars_total",0),rated,rated*5):
		return false
	if not _number(economy.get("taxi_damage",0.0),0.0,100.0) or not _number(economy.get("taxi_last_condition",-1.0),-1.0,100.0):
		return false
	var last_condition := float(economy.get("taxi_last_condition",-1.0))
	var damage := float(economy.get("taxi_damage",0.0))
	if (last_condition<0.0 and last_condition!=-1.0) or (last_condition==-1.0 and damage!=0.0) or (int(economy.get("taxi_stage",0))!=2 and (last_condition!=-1.0 or damage!=0.0)):
		return false
	var delivery_id: Variant = economy.get("delivery_id","meadows")
	if not delivery_id is String or not world.economy.DELIVERY_JOBS.has(delivery_id) or (not economy.get("delivery_active",false) and delivery_id!="meadows"):
		return false
	if not economy.get("parcel_in_trunk",false) is bool or (economy.get("parcel_in_trunk",false) and not economy.get("delivery_active",false)):
		return false
	if economy.get("delivery_active",false) and int(economy.get("deliveries_completed",0))>=world.economy.MAX_DELIVERIES:
		return false
	if not _number(economy.get("sprint_bonus_remaining",0.0),0.0,40.0) or not _number(economy.get("light_bonus_remaining",0.0),0.0,90.0):
		return false
	for id in economy.inventory:
		if not id is String or not world.economy.CATALOG.has(id) or not _integer(economy.inventory[id],0,world.economy.MAX_STACK):
			return false
	var exploration: Variant = data.get("exploration",{})
	if not exploration is Dictionary or not exploration.get("ranger_discovered",false) is bool or not exploration.get("ranger_note_found",false) is bool:
		return false
	if not exploration.get("relay_discovered",false) is bool or not exploration.get("relay_note_found",false) is bool:
		return false
	if not exploration.get("post_discovered",false) is bool or not exploration.get("post_note_found",false) is bool:
		return false
	if not exploration.get("cellar_note_found",false) is bool or not exploration.get("cellar_door_open",false) is bool or not exploration.get("archive_note_found",false) is bool or not exploration.get("archive_panel_open",false) is bool or not exploration.get("lookout_discovered",false) is bool or not exploration.get("cave_note_found",false) is bool or not exploration.get("quarry_discovered",false) is bool or not exploration.get("quarry_report_found",false) is bool or not exploration.get("pump_station_seen",false) is bool or not exploration.get("pump_receiver_found",false) is bool or not exploration.get("mine_report_found",false) is bool or not exploration.get("signal_door_open",false) is bool or not exploration.get("signal_record_found",false) is bool or not exploration.get("signal_event_done",false) is bool or not exploration.get("highland_seen",false) is bool or not exploration.get("observatory_seen",false) is bool or not exploration.get("observatory_record_found",false) is bool or not exploration.get("west_relay_found",false) is bool or not exploration.get("valley_camp_found",false) is bool or not exploration.get("waterworks_record_found",false) is bool or not exploration.get("reservoir_record_found",false) is bool or not exploration.get("dam_access_open",false) is bool or not exploration.get("dam_access_found",false) is bool or not exploration.get("research_analysis_done",false) is bool:
		return false
	if exploration.get("research_analysis_done",false) and not exploration.get("dam_access_found",false):
		return false
	if exploration.get("dam_access_found",false) and not exploration.get("dam_access_open",false):
		return false
	if exploration.get("dam_access_open",false) and not exploration.get("reservoir_record_found",false):
		return false
	if exploration.get("reservoir_record_found",false) and not exploration.get("waterworks_record_found",false):
		return false
	if exploration.get("waterworks_record_found",false) and not exploration.get("valley_camp_found",false):
		return false
	if exploration.get("valley_camp_found",false) and not exploration.get("west_relay_found",false):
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
	var active: Variant = data.get("active_vehicle","starter")
	if not active is String or not world.fleet.has(active):
		return false
	var crime: Variant = data.get("crime",{"stolen":{"sport":false,"trail":false},"wanted_level":0,"remaining":0.0})
	if not crime is Dictionary or not _integer(crime.get("wanted_level"),0,3) or not _number(crime.get("remaining"),0.0,135.0):
		return false
	var level := int(crime.wanted_level)
	var remaining := float(crime.remaining)
	if (level==0 and remaining!=0.0) or (level>0 and (remaining<=0.0 or remaining>float(level)*45.0)):
		return false
	var stolen: Variant = crime.get("stolen")
	if not stolen is Dictionary or stolen.size()!=2 or not stolen.get("sport") is bool or not stolen.get("trail") is bool:
		return false
	if not data.has("owned_vehicles") and (stolen.sport or stolen.trail or level>0):
		return false
	if data.has("owned_vehicles"):
		var ownership: Variant = data.owned_vehicles
		if not ownership is Dictionary or ownership.size()!=world.fleet.size():
			return false
		for key in world.fleet:
			if not ownership.has(key) or not ownership[key] is bool:
				return false
		if not ownership.starter or not data.has("parked_vehicles"):
			return false
		for key in stolen:
			if stolen[key] and ownership[key]:
				return false
		if not ownership[active] and not bool(stolen.get(active,false)):
			return false
		if data.get("economy",{}).get("parcel_in_trunk",false) and not ownership[active]:
			return false
	if data.has("parked_vehicles")!=data.has("active_vehicle"):
		return false
	if data.has("parked_vehicles"):
		var parked: Variant = data.parked_vehicles
		if not parked is Dictionary or parked.size()!=world.fleet.size()-1 or parked.has(active):
			return false
		for key in parked:
			if not world.fleet.has(key) or not _valid_car(parked[key],world):
				return false
	if not _valid_car(data.car,world):
		return false
	var p: Dictionary = data.player
	var c: Dictionary = data.car
	if not _number(c.get("fuel",100.0),0.0,100.0) or not _number(c.get("condition",100.0),0.0,100.0):
		return false
	var profile: Variant = c.get("profile","standard")
	if not profile is String or not world.car.VEHICLE_PROFILES.has(profile):
		return false
	var t: Dictionary = data.clock
	var w: Dictionary = data.weather
	var low := Vector3(-138.0,-0.1,-48.0)
	var player_low := Vector3(-138.0,-3.15,-48.0)
	var high := Vector3(78.0,20.0,398.0)
	var player_high := Vector3(78.0,20.0,398.0)
	if not _vector(p.get("position"),player_low,player_high) or not _vector(c.get("position"),low,high):
		return false
	if (float(p.position[0])< -78.0 and float(p.position[2])<2.0) or (float(c.position[0])< -78.0 and float(c.position[2])<2.0):
		return false
	if (float(p.position[2])<320.0 and float(p.position[0])>=-80.0 and float(p.position[1])>4.0) or (float(c.position[2])<320.0 and float(c.position[0])>=-80.0 and float(c.position[1])>4.0):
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
	var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x,24.0 if p.z>=320.0 or (p.x< -80.0 and p.z>=0.0) else 5.0,p.z),Vector3(p.x,-4.0 if world.country.underground_contains(Vector2(p.x,p.z)) else -1.0,p.z),4)
	var hit := space.intersect_ray(ray)
	p.y = 0.05 if hit.is_empty() else float(hit.position.y)+0.05
	return p

func _safe_positions(data: Dictionary, world) -> bool:
	var cars := _saved_fleet(data,world)
	var ids := cars.keys()
	for i in range(ids.size()):
		var first: Dictionary = cars[ids[i]]
		if not _safe_single_position(data,world,first):
			return false
		for j in range(i+1,ids.size()):
			if _cars_overlap(first,cars[ids[j]],world):
				return false
	return true

func _cars_overlap(a: Dictionary,b: Dictionary,world) -> bool:
	var pa := _to_vec(a.position)
	var pb := _to_vec(b.position)
	if Vector2(pa.x-pb.x,pa.z-pb.z).length()>4.9:
		return false
	pa.y = world.car.sample_terrain_pose(pa,float(a.yaw)).x
	pb.y = world.car.sample_terrain_pose(pb,float(b.yaw)).x
	if absf(pa.y-pb.y)>1.4:
		return false
	var basis_a := Basis(Vector3.UP,float(a.yaw))
	var basis_b := Basis(Vector3.UP,float(b.yaw))
	for axis in [basis_a.x,basis_a.z,basis_b.x,basis_b.z]:
		var radius_a := absf(axis.dot(basis_a.x))*0.92+absf(axis.dot(basis_a.z))*2.18
		var radius_b := absf(axis.dot(basis_b.x))*0.92+absf(axis.dot(basis_b.z))*2.18
		if absf(axis.dot(pa-pb))>radius_a+radius_b:
			return false
	return true

func _safe_single_position(data: Dictionary, world, vehicle: Dictionary) -> bool:
	var p := _to_vec(data.player.position)
	var c := _to_vec(vehicle.position)
	# The reservoir is not playable until water traversal is implemented.
	var player_xz := Vector2(p.x,p.z)
	var car_xz := Vector2(c.x,c.z)
	if world.country.DAM_PASSAGE.grow(1.0).has_point(car_xz) or world.country.DAM_ACCESS_ROOM.grow(1.0).has_point(car_xz):
		return false
	if (world.country.DAM_PASSAGE.has_point(player_xz) or world.country.DAM_ACCESS_ROOM.has_point(player_xz)) and absf(p.y-world.country.DAM_PASSAGE_LEVEL)>0.6:
		return false
	if world.country.RESERVOIR_FENCE.grow(0.2).has_point(car_xz) or world.country.RESERVOIR_PIER.grow(1.0).has_point(car_xz):
		return false
	if world.country.RESERVOIR_FENCE.grow(0.2).has_point(player_xz) and (not world.country.RESERVOIR_PIER.grow(-0.4).has_point(player_xz) or absf(p.y-world.country.RESERVOIR_PIER_LEVEL)>0.6):
		return false
	# No saved vehicles inside the reserved pond patch.
	if world.country.POND_CUTOUT.grow(0.1).has_point(Vector2(c.x,c.z)) or world.country.underground_contains(Vector2(c.x,c.z),0.1) or world.country.ROCK_CAVE_SITE.grow(1.0).has_point(Vector2(c.x,c.z)) or world.country.PUMP_FLOODED_BAY.grow(0.1).has_point(Vector2(c.x,c.z)):
		return false
	var grounded := _player_ground_position(p,world)
	if (world.country.underground_contains(Vector2(p.x,p.z)) or world.country.ROCK_CAVE_SITE.has_point(Vector2(p.x,p.z))) and absf(grounded.y-p.y)>0.6:
		return false
	p = grounded
	c.y = world.car.sample_terrain_pose(c,float(vehicle.yaw)).x+0.02
	var car_basis := Basis(Vector3.UP,float(vehicle.yaw))
	var relative := car_basis.inverse()*(p-c)
	if absf(relative.x)<1.25 and absf(relative.z)<2.52:
		return false
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	# Validate against the saved door state, not the current scene state.
	var saved_door_open: bool = data.get("exploration",{}).get("cellar_door_open",false)
	var excluded: Array[RID] = [world.player.get_rid()]
	for key in world.fleet:
		excluded.append(world.fleet[key].get_rid())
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
	var saved_dam_open: bool = data.get("exploration",{}).get("dam_access_open",false)
	if is_instance_valid(world.country.dam_gate_body):
		excluded.append(world.country.dam_gate_body.get_rid())
	if not saved_dam_open and (world.country.research_contains(player_xz) or world.country.DAM_ACCESS_ROOM.has_point(player_xz) or (absf(p.x+124.0)<1.55 and absf(p.z-112.0)<0.5)):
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

func save_world(world) -> bool:
	if world.country.signal_event_running:
		message = "Wait for signal decoding to finish"
		return false
	if world.player.driving or not world.player.is_on_floor() or absf(world.car.speed)>0.1:
		message = "Stop and stand on solid ground before saving"
		return false
	var data := capture(world)
	if not validate(data,world) or not _safe_positions(data,world):
		message = "Cannot save here; move to an open area"
		return false
	return _write_snapshot(data,world)

func _write_snapshot(data: Dictionary, world) -> bool:
	var temp := path+".tmp"
	var file := FileAccess.open(temp,FileAccess.WRITE)
	if file==null:
		message = "Save could not be opened"
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error!=OK or _read(temp,world).is_empty():
		message = "Save write failed"
		return false
	# Keep the last valid snapshot, never replace it with a malformed primary.
	if not _read(path,world).is_empty():
		if DirAccess.copy_absolute(path,path+".bak")!=OK:
			message = "Backup failed; previous save retained"
			return false
	if DirAccess.rename_absolute(temp,path)!=OK:
		message = "Save replacement failed"
		return false
	message = "Personal world saved"
	return true

func encode_portable(data: Dictionary, world) -> String:
	if not validate(data,world):
		return ""
	var payload := JSON.stringify(data)
	if payload.to_utf8_buffer().size()>MAX_BYTES:
		return ""
	return PORTABLE_PREFIX+payload.sha256_text()+"\n"+Marshalls.utf8_to_base64(payload)

func export_portable(world) -> String:
	var data := _read(path,world)
	if data.is_empty():
		data = _read(path+".bak",world)
	if data.is_empty():
		message = "No valid personal world save"
		return ""
	var code := encode_portable(data,world)
	message = "Save code ready" if not code.is_empty() else "Save export failed"
	return code

func decode_portable(code: String, world) -> Dictionary:
	if code.length()>MAX_PORTABLE_CHARS:
		return {}
	var cleaned := code.strip_edges().replace("\r\n","\n")
	if not cleaned.begins_with(PORTABLE_PREFIX):
		return {}
	var parts := cleaned.split("\n",false)
	if parts.size()!=3 or parts[1].length()!=64 or parts[2].length()>87384:
		return {}
	var raw := Marshalls.base64_to_raw(parts[2])
	if raw.is_empty() or raw.size()>MAX_BYTES:
		return {}
	var payload := raw.get_string_from_utf8()
	if payload.sha256_text()!=parts[1]:
		return {}
	var parser := JSON.new()
	if parser.parse(payload)!=OK or not validate(parser.data,world):
		return {}
	return parser.data

func import_portable(code: String, world) -> bool:
	var data := decode_portable(code,world)
	if data.is_empty():
		message = "Invalid or damaged save code"
		return false
	if not _safe_positions(data,world):
		message = "Saved position is blocked; load not applied"
		return false
	if not _write_snapshot(data,world):
		return false
	message = "Save imported. Select Continue."
	return true

func load_world(world) -> bool:
	var data := _read(path,world)
	var recovered := false
	if data.is_empty():
		data = _read(path+".bak",world)
		recovered = not data.is_empty()
	if data.is_empty():
		message = "No valid personal world save"
		return false
	if not _safe_positions(data,world):
		message = "Saved position is blocked; load not applied"
		return false
	# Validate everything before changing the live world. Never restore motion.
	world.economy.restore(data.get("economy",{}))
	world.apply_supply_bonuses()
	for key in world.fleet:
		world.fleet[key].set_occupied(false)
	# Grandfather existing fleet saves; pre-fleet saves own only the starter.
	world.tracked_vehicle_id = ""
	world.clear_place_navigation()
	world.owned_vehicles = data.get("owned_vehicles",{"starter":true,"sport":data.has("parked_vehicles"),"trail":data.has("parked_vehicles")}).duplicate(true)
	var crime: Dictionary = data.get("crime",{})
	world.stolen_vehicles = crime.get("stolen",{"sport":false,"trail":false}).duplicate(true)
	world.wanted_level = int(crime.get("wanted_level",0))
	world.wanted_remaining = float(crime.get("remaining",0.0))
	# Recreate transient police response from the loaded wanted state.
	world.retire_police()
	world.arrest_progress = 0.0
	world.active_vehicle_id = str(data.get("active_vehicle","starter"))
	world.car = world.fleet[world.active_vehicle_id]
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
	var cars := _saved_fleet(data,world)
	for key in cars:
		var owned = world.fleet[key]
		var state: Dictionary = cars[key]
		owned.global_position = _to_vec(state.position)
		owned.global_position.y = owned.sample_terrain_pose(owned.global_position,float(state.yaw)).x+0.02
		owned.rotation.y = float(state.yaw)
		owned.speed = 0.0
		owned.velocity = Vector3.ZERO
		owned.fuel = float(state.get("fuel",100.0))
		owned.condition = float(state.get("condition",100.0))
		owned.set_vehicle_profile(str(state.get("profile","standard")))
		owned.set_paint(str(state.get("paint","factory")))
		owned.set_engine_upgrade(bool(state.get("engine_upgrade",false)))
		owned.set_brake_upgrade(bool(state.get("brake_upgrade",false)))
		owned.set_wheel_style(str(state.get("wheel_style","factory")))
		for id in owned.BODY_PARTS:
			owned.set_body_part(id,bool(state.get("body_upgrades",{}).get(id,false)))
		owned.set_headlights(state.lights)
		owned.set_indicator(0)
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
	world.country.restore_exploration(exploration.get("ranger_discovered",false),exploration.get("ranger_note_found",false),exploration.get("relay_discovered",false),exploration.get("relay_note_found",false),exploration.get("post_discovered",false),exploration.get("post_note_found",false),exploration.get("cellar_note_found",false),exploration.get("cellar_door_open",false),exploration.get("archive_note_found",false),exploration.get("archive_panel_open",exploration.get("archive_note_found",false)),exploration.get("lookout_discovered",false),exploration.get("cave_note_found",false),exploration.get("quarry_discovered",false),exploration.get("quarry_report_found",false),exploration.get("pump_station_seen",false),exploration.get("pump_receiver_found",false),exploration.get("mine_report_found",false),exploration.get("signal_door_open",false),exploration.get("signal_record_found",false),exploration.get("signal_event_done",false),exploration.get("highland_seen",false),exploration.get("observatory_seen",false),exploration.get("observatory_record_found",false),exploration.get("west_relay_found",false),exploration.get("valley_camp_found",false),exploration.get("waterworks_record_found",false),exploration.get("reservoir_record_found",false),exploration.get("dam_access_open",false),exploration.get("dam_access_found",false),exploration.get("research_analysis_done",false))
	world.clear_dialogue()
	world.suggested_place_id = ""
	world.refresh_parcel_visual()
	world.reset_race()
	world.reset_taxi_animation()
	world.refresh_taxi_passenger()
	message = "Backup restored" if recovered else "Personal world loaded"
	return true
