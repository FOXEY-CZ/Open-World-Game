extends RefCounted
## Low-cost road-cell routing. No simulated traffic or off-road shortcuts.
const BOUNDS := Rect2(-140,-50,220,450)
const STEP := 2.0
const GRID_SIZE := Vector2i(110,225)
var grid := AStarGrid2D.new()
var ready := false
var route := PackedVector2Array()
var route_length := 0.0
var waypoint_active := false
var waypoint := Vector2.ZERO
var last_origin := Vector2(9999,9999)
var last_target := Vector2(9999,9999)

func cell_center(cell: Vector2i) -> Vector2:
	return BOUNDS.position+(Vector2(cell)+Vector2(0.5,0.5))*STEP

func build(atlas: Texture2D) -> void:
	var image := atlas.get_image()
	grid.region = Rect2i(Vector2i.ZERO,GRID_SIZE)
	grid.cell_size = Vector2(STEP,STEP)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for y in range(GRID_SIZE.y):
		for x in range(GRID_SIZE.x):
			var cell := Vector2i(x,y)
			var color := image.get_pixel(x,y)
			var road := color.is_equal_approx(Color.html("#c1c4c0")) or color.is_equal_approx(Color.html("#b6a17d"))
			# RGB8 comparison uses quantized channels; explicit 1-byte tolerance.
			road = road or (absf(color.r-193.0/255.0)<0.004 and absf(color.g-196.0/255.0)<0.004 and absf(color.b-192.0/255.0)<0.004) or (absf(color.r-182.0/255.0)<0.004 and absf(color.g-161.0/255.0)<0.004 and absf(color.b-125.0/255.0)<0.004)
			var p := cell_center(cell)
			# Retain the west boundary except at known road connections.
			if absf(p.x+80.0)<1.1 and p.y>=48.0 and p.y<308.0:
				road = false
			grid.set_point_solid(cell,not road)
	ready = true

func nearest_road(p: Vector2) -> Vector2i:
	var cell := Vector2i(floori((p.x-BOUNDS.position.x)/STEP),floori((p.y-BOUNDS.position.y)/STEP))
	var best := Vector2i(-1,-1)
	var distance := 32.0*32.0
	for y in range(maxi(0,cell.y-16),mini(GRID_SIZE.y,cell.y+17)):
		for x in range(maxi(0,cell.x-16),mini(GRID_SIZE.x,cell.x+17)):
			var candidate := Vector2i(x,y)
			if not grid.is_point_solid(candidate):
				var d := cell_center(candidate).distance_squared_to(p)
				if d<distance:
					distance = d
					best = candidate
	return best

func set_waypoint(p: Vector2) -> bool:
	if not BOUNDS.has_point(p) or (p.x< -80.0 and p.y<0.0):
		return false
	waypoint = p
	waypoint_active = true
	last_target = Vector2(9999,9999)
	return true

func clear_waypoint() -> void:
	waypoint_active = false
	last_target = Vector2(9999,9999)

func clear_route() -> void:
	route = PackedVector2Array()
	route_length = 0.0
	last_origin = Vector2(9999,9999)
	last_target = Vector2(9999,9999)

func update_route(origin: Vector2,target: Vector2,force: bool=false) -> void:
	if not ready or (not force and origin.distance_squared_to(last_origin)<16.0 and target.is_equal_approx(last_target)):
		return
	last_origin = origin
	last_target = target
	route = PackedVector2Array()
	route_length = 0.0
	var a := nearest_road(origin)
	var b := nearest_road(target)
	if a.x<0 or b.x<0:
		return
	var cells := grid.get_id_path(a,b)
	for cell in cells:
		var p := cell_center(cell)
		if not route.is_empty():
			route_length += route[route.size()-1].distance_to(p)
		route.append(p)

func next_guidance() -> Dictionary:
	# Ignore single-cell zigzags by comparing sustained 6 m segments.
	if route.is_empty():
		return {"key":"No connected road route","distance":0}
	if route_length<=6.0:
		return {"key":"Road endpoint ahead","distance":roundi(route_length)}
	var distance := 0.0
	for i in range(1,route.size()-3):
		distance += route[i-1].distance_to(route[i])
		if i<3:
			continue
		var incoming := route[i]-route[i-3]
		var outgoing := route[i+3]-route[i]
		if incoming.length()<5.9 or outgoing.length()<5.9:
			continue
		var turn := incoming.normalized().cross(outgoing.normalized())
		if absf(turn)>0.8:
			return {"key":"Turn right" if turn>0.0 else "Turn left","distance":roundi(distance)}
	return {"key":"Continue ahead","distance":roundi(route_length)}
