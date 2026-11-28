extends RefCounted
## AStar on authored centerlines only. No off-road shortcuts or autonomous driving.
const SNAP_DISTANCE := 7.0
const STEP := 4.0
var graph := AStar2D.new()
var ids: Dictionary = {}
var route := PackedVector2Array()
var route_length := 0.0
var last_start := -1
var last_end := -1
var query_count := 0

func _node(point: Vector2) -> int:
	var key := Vector2(roundf(point.x*1000.0),roundf(point.y*1000.0))
	if ids.has(key):
		return int(ids[key])
	var id := graph.get_available_point_id()
	graph.add_point(id,point)
	ids[key] = id
	return id

func _segment(a: Vector2,b: Vector2) -> void:
	var count := maxi(1,ceili(a.distance_to(b)/STEP))
	var previous := _node(a)
	for i in range(1,count+1):
		var next := _node(a.lerp(b,float(i)/float(count)))
		if next!=previous and not graph.are_points_connected(previous,next):
			graph.connect_points(previous,next)
		previous = next

func _curve(country: Node, method: String, start: int, finish: int) -> void:
	var previous := Vector2(float(country.call(method,float(start))),float(start))
	for z in range(start+4,finish+1,4):
		var next := Vector2(float(country.call(method,float(z))),float(z))
		_segment(previous,next)
		previous = next
	var endpoint := Vector2(float(country.call(method,float(finish))),float(finish))
	if not previous.is_equal_approx(endpoint):
		_segment(previous,endpoint)

func build(world) -> void:
	graph.clear()
	ids.clear()
	clear_route()
	var roads = world.road_network
	var country: Node = world.country
	for edge in roads.edges:
		_segment(roads.junctions[edge[0]],roads.junctions[edge[1]])
	for pair in [[Vector2(0,-43),Vector2(0,-49)],[Vector2(0,43),Vector2(0,49)],[Vector2(0,49),Vector2(0,164)],[Vector2(0,164),Vector2(14,164)],[Vector2(14,164),Vector2(14,260)],[Vector2(14,260),Vector2(14,320)]]:
		_segment(pair[0],pair[1])
	for spec in [["silvercrest_road_x",-320,-240],["meridian_road_x",-240,-160],["emberwatch_road_x",-160,-80],["cinder_road_x",-80,0],["ashfall_road_x",0,80],["blackpine_road_x",80,160],["greywater_road_x",160,240],["north_valley_road_x",240,320],["north_ridge_access_x",320,368],["highland_road_x",320,400]]:
		_curve(country,str(spec[0]),int(spec[1]),int(spec[2]))
	# Existing west-ridge route connects the mountain road to the valley access.
	var junction := Vector2(float(country.call("highland_road_x",360.0)),360.0)
	var previous := junction
	for x in [8,4,0,-4,-8,-12,-16,-20,-24,-28,-32,-36,-40,-44,-48,-52,-56,-60,-64,-68,-72,-76,-80,-84,-88,-92,-96,-100,-104,-108,-112,-116,-120,-124,-128]:
		var next := Vector2(float(x),float(country.call("west_ridge_trail_z",float(x))))
		_segment(previous,next)
		previous = next
	var access := Vector2(float(country.call("north_ridge_access_x",368.0)),368.0)
	_segment(access,Vector2(-120,float(country.call("west_ridge_trail_z",-120.0))))

func clear_route() -> void:
	route = PackedVector2Array()
	route_length = 0.0
	last_start = -1
	last_end = -1

func _nearest(point: Vector2) -> int:
	if graph.get_point_count()==0 or not point.is_finite():
		return -1
	var id := graph.get_closest_point(point)
	if graph.get_point_position(id).distance_to(point)>SNAP_DISTANCE:
		return -1
	return id

func update_route(start: Vector2, destination: Vector2) -> bool:
	var start_id := _nearest(start)
	var end_id := _nearest(destination)
	if start_id==last_start and end_id==last_end:
		return not route.is_empty()
	last_start = start_id
	last_end = end_id
	route = PackedVector2Array()
	route_length = 0.0
	if start_id<0 or end_id<0:
		return false
	query_count += 1
	route = graph.get_point_path(start_id,end_id)
	for i in range(1,route.size()):
		route_length += route[i-1].distance_to(route[i])
	return not route.is_empty()

func next_maneuver(start: Vector2, heading: Vector2, destination: Vector2) -> Dictionary:
	# Positive cross product is a right turn in the north-up X/Z map.
	if start.distance_to(destination)<=3.0:
		return {"kind":"arrived","distance":0.0}
	if route.size()<2:
		return {"kind":"direct","distance":start.distance_to(destination)}
	var first := (route[1]-route[0]).normalized()
	var along := clampf((start-route[0]).dot(first),0.0,route[0].distance_to(route[1]))
	var offset := start.distance_to(route[0]+first*along)
	if offset<=4.0 and heading.length_squared()>0.5 and heading.normalized().dot(first)< -0.65:
		return {"kind":"uturn","distance":0.0}
	var distance := offset-along
	for i in range(1,route.size()-1):
		distance += route[i-1].distance_to(route[i])
		var incoming := (route[i]-route[i-1]).normalized()
		var outgoing := (route[i+1]-route[i]).normalized()
		if incoming.is_zero_approx() or outgoing.is_zero_approx():
			continue
		var angle := rad_to_deg(atan2(incoming.cross(outgoing),incoming.dot(outgoing)))
		if absf(angle)>=35.0:
			return {"kind":"uturn" if absf(angle)>150.0 else ("right" if angle>0.0 else "left"),"distance":maxf(0.0,distance)}
	return {"kind":"straight","distance":maxf(0.0,offset+route_length-along)}
