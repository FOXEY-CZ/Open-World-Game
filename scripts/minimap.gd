extends Control
## Lightweight north-up local map. No extra 3D viewport or camera.
const PublicMap = preload("res://scripts/public_map.gd")
const RADIUS := 45.0
const UPDATE_INTERVAL := 0.1
var world
var surfaces: Array[Dictionary] = []
var elapsed := 0.0
var font: Font

func configure(game_world) -> void:
	world = game_world
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	font = ThemeDB.fallback_font
	for region in world.road_network.asphalt_regions:
		_add_surface(region,Color("#9da9a8"))
	for surface in world.country.driving_surfaces:
		if surface.kind in ["asphalt","gravel","concrete"]:
			_add_surface(surface.rect,Color("#929b92") if surface.kind=="asphalt" else Color("#817c65"))
	_add_surface(world.country.CEDAR_TOWN_LINK,Color("#9da9a8"))
	for z in range(4,51,2):
		_add_surface(Rect2(world.country.cedar_glen_road_x(float(z))-3.0,float(z)-1.0,6.0,2.0),Color("#9da9a8"))
	queue_redraw()

func _add_surface(rect: Rect2, color: Color) -> void:
	var area := rect.intersection(PublicMap.BOUNDS)
	if area.has_area():
		surfaces.append({"rect":area,"color":color})

func origin() -> Vector2:
	var point: Vector3 = world.car.global_position if world.player.driving else world.player.global_position
	return Vector2(point.x,point.z)

func local_bounds() -> Rect2:
	return Rect2(origin()-Vector2.ONE*RADIUS,Vector2.ONE*RADIUS*2.0)

func project(point: Vector2) -> Vector2:
	var bounds := local_bounds()
	return (point-bounds.position)/bounds.size*size

func tracked_point() -> Dictionary:
	if world.custom_waypoint_active and not world.race_active:
		return {"point":world.custom_waypoint}
	var target: Dictionary = world.active_navigation_target()
	if target.is_empty():
		return {}
	var point: Vector3 = target.point
	return {"point":Vector2(point.x,point.z)}

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	elapsed += delta
	if elapsed>=UPDATE_INTERVAL:
		elapsed = 0.0
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(world) or font==null:
		return
	var bounds := local_bounds()
	draw_rect(Rect2(Vector2.ZERO,size),Color("#14232b"))
	var known := bounds.intersection(PublicMap.BOUNDS)
	if known.has_area():
		draw_rect(Rect2(project(known.position),known.size/bounds.size*size),Color("#34483e"))
	for surface in surfaces:
		var region: Rect2 = bounds.intersection(surface.rect)
		if region.has_area():
			draw_rect(Rect2(project(region.position),region.size/bounds.size*size),surface.color)
	var route: PackedVector2Array = world.race_navigation_route() if world.race_active else world.public_road_route()
	if route.size()>=2:
		var line := PackedVector2Array()
		for point in route:
			line.append(project(point))
		draw_polyline(line,Color("#14232b"),5.0,true)
		draw_polyline(line,Color("#ffc96c") if world.race_active else Color("#72d7ff"),2.5,true)
	for key in world.PUBLIC_DESTINATIONS:
		var point: Vector3 = world.PUBLIC_DESTINATIONS[key].point
		var p := Vector2(point.x,point.z)
		if bounds.grow(-3.0).has_point(p):
			draw_circle(project(p),3.5,Color("#a1ffe3"))
	var target := tracked_point()
	if not target.is_empty():
		var p: Vector2 = target.point
		var offset := p-origin()
		var maximum := maxf(absf(offset.x),absf(offset.y))
		if maximum>RADIUS-5.0:
			offset *= (RADIUS-5.0)/maximum
		var at := project(origin()+offset)
		draw_circle(at,7.0,Color("#14232b"))
		draw_colored_polygon(PackedVector2Array([at+Vector2(0,-5),at+Vector2(5,0),at+Vector2(0,5),at+Vector2(-5,0)]),Color("#ffc96c"))
	var center := size*0.5
	var yaw: float = world.car.rotation.y if world.player.driving else world.player.rotation.y
	var forward := Vector2(-sin(yaw),-cos(yaw))
	var right := Vector2(-forward.y,forward.x)
	draw_circle(center,7.0,Color("#14232b"))
	draw_colored_polygon(PackedVector2Array([center+forward*9,center-forward*5+right*5,center-forward*5-right*5]),Color.WHITE)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#82c8bc"),false,1.5)
	draw_string(font,Vector2(6,15),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
