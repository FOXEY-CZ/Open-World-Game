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
var asphalt_regions: Array[Rect2] = []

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
