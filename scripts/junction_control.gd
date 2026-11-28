extends Node3D
## Prototype reservation controller: one NPC at a shared junction at a time.
const REQUEST_RANGE := 12.0
const CLEARANCE := 8.0
var centers: Dictionary = {}
var owners: Dictionary = {}

func configure(junctions: Dictionary) -> void:
	for id in ["north_main","south_main"]:
		var p: Vector2 = junctions[id]
		centers[id] = Vector3(p.x,0.02,p.y)

func _offsets(vehicle, center: Vector3) -> Vector2:
	var length: float = vehicle.route.get_baked_length()
	var crossing: float = vehicle.route.get_closest_offset(center)
	return Vector2(fposmod(crossing-vehicle.route_distance,length),fposmod(vehicle.route_distance-crossing,length))

func _priority(id: String, vehicle) -> int:
	# The northbound main approach has priority at the north junction;
	# the southbound main approach at the south junction.
	return 1 if (id=="north_main" and vehicle.traffic_id=="t001") or (id=="south_main" and vehicle.traffic_id=="t002") else 0

func update_traffic(vehicles: Array) -> void:
	for vehicle in vehicles:
		vehicle.yielding = false
		vehicle.junction_owner = ""
	for id in centers:
		var center: Vector3 = centers[id]
		var candidates: Array = []
		var owner = owners.get(id)
		for vehicle in vehicles:
			if not vehicle.traffic_active or not vehicle.uses_city_junctions or vehicle.route == null or vehicle.route.get_baked_length() <= 0.0:
				continue
			var distances := _offsets(vehicle,center)
			if distances.x <= REQUEST_RANGE or distances.y <= CLEARANCE:
				candidates.append(vehicle)
		if not candidates.has(owner):
			owner = null
		if owner == null:
			for vehicle in candidates:
				if owner == null:
					owner = vehicle
					continue
				var a := _offsets(vehicle,center)
				var b := _offsets(owner,center)
				# A car already inside wins over any approaching car.
				var a_inside := a.y<=CLEARANCE or a.x<4.0
				var b_inside := b.y<=CLEARANCE or b.x<4.0
				if (a_inside and not b_inside) or (a_inside==b_inside and _priority(id,vehicle)>_priority(id,owner)):
					owner = vehicle
		if owner == null:
			owners.erase(id)
		else:
			owners[id] = owner
			owner.junction_owner = id
		for vehicle in candidates:
			if vehicle != owner:
				var distances := _offsets(vehicle,center)
				# Only stop before entering. Never freeze a car clearing the junction.
				if distances.x <= REQUEST_RANGE and distances.x > 3.5:
					vehicle.yielding = true
