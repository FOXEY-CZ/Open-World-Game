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
var sidewalk_regions: Array[Rect2] = []
var curb_transforms: Array[Transform3D] = []

func build(box: Callable, architecture_material: Callable) -> void:
	for key in junctions:
		var p: Vector2 = junctions[key]
		_asphalt(box,p,Vector2(8,8))
		for sx in [-1.0,1.0]:
			for sz in [-1.0,1.0]:
				_sidewalk(box,p+Vector2(sx,sz)*5.0,Vector2(2,2),0.008)
	for edge in edges:
		_segment(box,junctions[edge[0]],junctions[edge[1]],4.0,4.0)
	# Short main-road approaches retain the existing north/south boundary.
	_segment(box,junctions["north_main"],Vector2(0,-49.0),4.0,0.0)
	_segment(box,junctions["south_main"],Vector2(0,49.0),4.0,0.0)
	_build_curb_batch(architecture_material)

func _sidewalk(box: Callable, center: Vector2, size: Vector2, height: float) -> void:
	sidewalk_regions.append(Rect2(center-size*0.5,size))
	box.call(Vector3(center.x,height,center.y),Vector3(size.x,height*2.0,size.y),Color("#a5a29a"),false,0.0,12)

func _build_curb_batch(architecture_material: Callable) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	mesh.material = architecture_material.call(Color("#b3afa1"),3)
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = curb_transforms.size()
	for i in range(curb_transforms.size()):
		batch.set_instance_transform(i,curb_transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = "StreetCurbs"
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func is_sidewalk(point: Vector2) -> bool:
	for region in sidewalk_regions:
		if region.has_point(point):
			return true
	return false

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
			_sidewalk(box,curb,Vector2(2,walk_length) if vertical else Vector2(walk_length,2),0.006)
			# Keep crossings and corner connections flush, and stay outside asphalt.
			if walk_length>4.0:
				var curb_center := (walk_start+walk_end)*0.5+across*float(side)*4.12
				var curb_size := Vector3(0.20,0.055,walk_length-4.0) if vertical else Vector3(walk_length-4.0,0.055,0.20)
				curb_transforms.append(Transform3D(Basis.IDENTITY.scaled(curb_size),Vector3(curb_center.x,0.0395,curb_center.y)))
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
