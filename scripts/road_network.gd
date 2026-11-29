extends Node3D
## Six connected junctions, seven bidirectional edges and two residential loops.
const ROAD_WIDTH := 8.0
const SIDEWALK_WIDTH := 2.0
const X_SIDE := 38.0
const Z_END := 43.0
var junctions: Dictionary = {
	"north_west": Vector2(-X_SIDE,-Z_END), "north_main": Vector2(0,-Z_END), "north_east": Vector2(X_SIDE,-Z_END),
	"south_west": Vector2(-X_SIDE,Z_END), "south_main": Vector2(0,Z_END), "south_east": Vector2(X_SIDE,Z_END)
}
var edges: Array = [
	["north_west","north_main"],["north_main","north_east"],
	["south_west","south_main"],["south_main","south_east"],
	["north_west","south_west"],["north_main","south_main"],["north_east","south_east"]
]
# Names belong to the current authored street graph, not to NPC route direction.
const VERTICAL_STREETS := {"west":"Alder Avenue","main":"Main Street","east":"Pine Avenue"}
const HORIZONTAL_STREETS := {"north":"North Street","south":"South Street"}
const WEST_APPROACH_NAME := "Cedar Road"
var asphalt_regions: Array[Rect2] = []

func junction_street_names(id: String) -> Array[String]:
	var names: Array[String] = []
	if not junctions.has(id):
		return names
	var parts := id.split("_")
	names.assign([VERTICAL_STREETS[parts[1]],HORIZONTAL_STREETS[parts[0]]])
	return names

func edge_street_name(from_id: String,to_id: String) -> String:
	if not edges.has([from_id,to_id]) and not edges.has([to_id,from_id]):
		return ""
	var a := from_id.split("_")
	var b := to_id.split("_")
	return VERTICAL_STREETS[a[1]] if a[1]==b[1] else HORIZONTAL_STREETS[a[0]]

func build(box: Callable) -> void:
	for key in junctions:
		var p: Vector2 = junctions[key]
		_asphalt(box,p,Vector2(8,8))
		for sx in [-1.0,1.0]:
			for sz in [-1.0,1.0]:
				box.call(Vector3(p.x+sx*5.0,0.008,p.y+sz*5.0),Vector3(2,0.016,2),Color("#a5a29a"))
	for edge in edges:
		_segment(box,junctions[edge[0]],junctions[edge[1]],4.0,4.0)
	# Short main-road approaches retain the existing north/south boundary.
	_segment(box,junctions["north_main"],Vector2(0,-49.0),4.0,0.0)
	_segment(box,junctions["south_main"],Vector2(0,49.0),4.0,0.0)
	# Player-driven western approach to Cedar Glen; keep the six-node NPC graph unchanged.
	_segment(box,Vector2(-80.0,43.0),junctions["south_west"],0.0,4.0)
	# Broad paved turnaround before the active city junction.
	asphalt_regions.append(Rect2(-71,37,14,12))
	box.call(Vector3(-64,0.04,43),Vector3(14,0.018,12),Color("#414348"))

func _asphalt(box: Callable,center: Vector2,size: Vector2) -> void:
	asphalt_regions.append(Rect2(center-size*0.5,size))
	box.call(Vector3(center.x,0.005,center.y),Vector3(size.x,0.01,size.y),Color("#414348"))

func _segment(box: Callable,a: Vector2,b: Vector2,trim_a: float,trim_b: float) -> void:
	var axis := (b-a).normalized()
	var across := Vector2(-axis.y,axis.x)
	var start := a+axis*trim_a
	var finish := b-axis*trim_b
	var length := start.distance_to(finish)
	if length <= 0.01:
		return
	var center := (start+finish)*0.5
	var vertical := absf(axis.y)>0.5
	_asphalt(box,center,Vector2(8,length) if vertical else Vector2(length,8))
	for side in [-1.0,1.0]:
		var curb: Vector2 = center+across*float(side)*5.0
		# Sidewalks stop two metres short of junction squares, where corner tiles connect.
		var walk_start := a+axis*(trim_a+2.0 if trim_a>0.0 else 0.0)
		var walk_end := b-axis*(trim_b+2.0 if trim_b>0.0 else 0.0)
		var walk_length := (walk_end-walk_start).dot(axis)
		if walk_length>0.1:
			curb = (walk_start+walk_end)*0.5+across*float(side)*5.0
			box.call(Vector3(curb.x,0.006,curb.y),Vector3(2,0.012,walk_length) if vertical else Vector3(walk_length,0.012,2),Color("#a5a29a"))
		if length>3.0:
			var line: Vector2 = center+across*float(side)*3.75
			box.call(Vector3(line.x,0.016,line.y),Vector3(0.10,0.006,length-1.0) if vertical else Vector3(length-1.0,0.006,0.10),Color("#c2c1b6"))
	for i in range(1,int(length/6.0)+1):
		var distance := float(i)*6.0-3.0
		if distance+1.4>length-0.8:
			continue
		var mark := start+axis*distance
		box.call(Vector3(mark.x,0.025,mark.y),Vector3(0.11,0.015,2.8) if vertical else Vector3(2.8,0.015,0.11),Color("#e5d7a4"))

func is_road(point: Vector2) -> bool:
	for region in asphalt_regions:
		if region.has_point(point):
			return true
	return false

func connected(from_id: String,to_id: String) -> bool:
	if not junctions.has(from_id) or not junctions.has(to_id):
		return false
	var seen: Dictionary = {}
	seen[from_id] = true
	var queue: Array[String] = [from_id]
	while not queue.is_empty():
		var current: String = queue.pop_front()
		if current == to_id:
			return true
		for edge in edges:
			var next_id: String = ""
			if edge[0] == current:
				next_id = edge[1]
			elif edge[1] == current:
				next_id = edge[0]
			if not next_id.is_empty() and not seen.has(next_id):
				seen[next_id] = true
				queue.append(next_id)
	return false

# Closed right-hand lane route. Junction IDs must form a loop of graph edges.
func lane_loop(ids: Array[String]) -> Curve3D:
	var curve := Curve3D.new()
	curve.bake_interval = 0.15
	if ids.size() < 4:
		return curve
	for i in range(ids.size()):
		var a: String = ids[i]
		var b: String = ids[(i+1)%ids.size()]
		if not junctions.has(a) or not junctions.has(b):
			return curve
		if not edges.has([a,b]) and not edges.has([b,a]):
			return curve
	for i in range(ids.size()):
		var previous: Vector2 = junctions[ids[posmod(i-1,ids.size())]]
		var center: Vector2 = junctions[ids[i]]
		var following: Vector2 = junctions[ids[(i+1)%ids.size()]]
		var incoming := (center-previous).normalized()
		var outgoing := (following-center).normalized()
		var right_in := Vector2(-incoming.y,incoming.x)*2.0
		var right_out := Vector2(-outgoing.y,outgoing.x)*2.0
		var corner := center+right_in+right_out
		var entry := corner-incoming*2.7
		var exit := corner+outgoing*2.7
		# Quadratic rounded corner; straight sections connect the corner samples.
		for step in range(9):
			var t := float(step)/8.0
			var p := entry.lerp(corner,t).lerp(corner.lerp(exit,t),t)
			curve.add_point(Vector3(p.x,0.02,p.y))
	curve.add_point(curve.get_point_position(0))
	return curve
