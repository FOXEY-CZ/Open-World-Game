extends RefCounted
## Routing graph for public roads only; never alters NPC traffic graph.
const SNAP_DISTANCE := 5.0
var nodes: Dictionary = {}
var edges: Array = []
var cached_start := Vector2(INF,INF)
var cached_goal := Vector2(INF,INF)
var cached_route := PackedVector2Array()

func configure(world) -> void:
	nodes = world.road_network.junctions.duplicate()
	edges = world.road_network.edges.duplicate(true)
	nodes["north_end"] = Vector2(0,-49)
	nodes["south_end"] = Vector2(0,164)
	nodes["west_link"] = Vector2(-80,43)
	nodes["cedar_link"] = Vector2(world.country.cedar_glen_road_x(43.0),43)
	nodes["cedar_market"] = Vector2(-104,26)
	nodes["cedar_north"] = Vector2(-104,4)
	edges.append_array([["north_main","north_end"],["south_main","south_end"],["south_west","west_link"],["west_link","cedar_link"],["cedar_link","cedar_market"],["cedar_market","cedar_north"]])

func route_for(start: Vector2,goal: Vector2) -> PackedVector2Array:
	if not start.is_finite() or not goal.is_finite():
		return PackedVector2Array()
	if start!=cached_start or goal!=cached_goal:
		cached_start = start
		cached_goal = goal
		cached_route = shortest_path(start,goal)
	return cached_route

func remaining_distance(route: PackedVector2Array) -> float:
	var distance := 0.0
	for i in range(1,route.size()):
		distance += route[i-1].distance_to(route[i])
	return distance

func heading_instruction(route: PackedVector2Array,heading: Vector2) -> Dictionary:
	var instruction := next_instruction(route)
	if instruction.is_empty() or not heading.is_finite() or heading.length_squared()<0.01:
		return instruction
	# Sample the route ahead instead of a near-zero first segment at a junction.
	var lookahead := 8.0
	var sample := route[0]
	for i in range(1,route.size()):
		var length := route[i-1].distance_to(route[i])
		if length<=0.05:
			continue
		if length>=lookahead:
			sample = route[i-1].lerp(route[i],lookahead/length)
			break
		lookahead -= length
		sample = route[i]
	var direction := sample-route[0]
	if direction.length()<4.0:
		return instruction
	if heading.normalized().dot(direction.normalized())< -0.75:
		return {"label":"Turn around","distance":0,"remaining":instruction.remaining}
	return instruction

func next_instruction(route: PackedVector2Array) -> Dictionary:
	var points := PackedVector2Array()
	for point in route:
		if points.is_empty() or points[points.size()-1].distance_to(point)>0.05:
			points.append(point)
	if points.size()<2:
		return {}
	var distance := 0.0
	for i in range(1,points.size()-1):
		var incoming := points[i]-points[i-1]
		var outgoing := points[i+1]-points[i]
		distance += incoming.length()
		var angle := incoming.angle_to(outgoing)
		if absf(angle)>=PI/6.0:
			var label := "Turn right" if angle>0.0 else "Turn left"
			if absf(angle)>=PI*0.8:
				label = "Turn around"
			return {"label":label,"distance":roundi(distance),"remaining":roundi(remaining_distance(points))}
	return {"label":"Continue straight","distance":roundi(remaining_distance(points)),"remaining":roundi(remaining_distance(points))}

func nearest_road(point: Vector2) -> Dictionary:
	if not point.is_finite():
		return {}
	var best := {}
	var distance := SNAP_DISTANCE
	for edge in edges:
		var a: Vector2 = nodes[edge[0]]
		var b: Vector2 = nodes[edge[1]]
		var snapped := Geometry2D.get_closest_point_to_segment(point,a,b)
		var gap := point.distance_to(snapped)
		if gap<=distance:
			distance = gap
			best = {"edge":edge,"point":snapped}
	return best

func shortest_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start := nearest_road(from)
	var finish := nearest_road(to)
	if start.is_empty() or finish.is_empty():
		return PackedVector2Array()
	var points := nodes.duplicate()
	points["start"] = start.point
	points["finish"] = finish.point
	var links := edges.duplicate(true)
	for key in start.edge:
		links.append(["start",key])
	for key in finish.edge:
		links.append(["finish",key])
	if start.edge==finish.edge:
		links.append(["start","finish"])
	var distances: Dictionary = {"start":0.0}
	var previous: Dictionary = {}
	var remaining: Array = points.keys()
	while not remaining.is_empty():
		var current := ""
		var cost := INF
		for key in remaining:
			var candidate: float = distances.get(key,INF)
			if candidate<cost:
				cost = candidate
				current = str(key)
		if current.is_empty():
			break
		remaining.erase(current)
		if current=="finish":
			break
		for edge in links:
			var neighbor := ""
			if edge[0]==current:
				neighbor = str(edge[1])
			elif edge[1]==current:
				neighbor = str(edge[0])
			if neighbor.is_empty() or not remaining.has(neighbor):
				continue
			var a: Vector2 = points[current]
			var b: Vector2 = points[neighbor]
			var next_cost := cost+a.distance_to(b)
			if next_cost<float(distances.get(neighbor,INF)):
				distances[neighbor] = next_cost
				previous[neighbor] = current
	if not previous.has("finish"):
		return PackedVector2Array()
	var result := PackedVector2Array()
	var step := "finish"
	while true:
		result.insert(0,points[step])
		if step=="start":
			break
		step = str(previous[step])
	return result
