extends Control
## North-up schematic based on actual world coordinates and authored road geometry.
const WORLD_RECT := Rect2(-80,-50,160,250)
var world
var waypoint_id := ""
var markers: Array[Dictionary] = []
var map_area := Rect2()
func configure(game_world) -> void:
	world = game_world
	custom_minimum_size = Vector2(420,360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	refresh()
func refresh() -> void:
	if not is_instance_valid(world):
		return
	var c = world.country
	markers = [
		{"id":"service","name":"Pineway Service","point":Vector2(21,80)},
		{"id":"farm","name":"Alder Farm","point":Vector2(-29,68)},
		{"id":"rest","name":"Pineway Rest Area","point":Vector2(17,120)}
	]
	if c.ranger_discovered:
		markers.append({"id":"ranger","name":"Old Pine Ranger Station","point":Vector2(49,64)})
	if c.relay_discovered:
		markers.append({"id":"relay","name":"Old Pine Relay","point":Vector2(50,82)})
	if c.post_discovered:
		markers.append({"id":"post","name":"Southwood Listening Post","point":Vector2(30,180)})
	if c.post_note_found or c.cellar_door_open:
		markers.append({"id":"shelter","name":"Southwood Shelter","point":Vector2(-24,180)})
	if not waypoint_id.is_empty() and not has_marker(waypoint_id):
		waypoint_id = ""
	queue_redraw()
func has_marker(id: String) -> bool:
	for marker in markers:
		if marker.id==id:
			return true
	return false
func select_waypoint(id: String) -> bool:
	if not has_marker(id):
		return false
	waypoint_id = id
	queue_redraw()
	return true
func clear_waypoint() -> void:
	waypoint_id = ""
	queue_redraw()
func waypoint() -> Dictionary:
	for marker in markers:
		if marker.id==waypoint_id:
			return marker
	return {}
func project_point(point: Vector2) -> Vector2:
	return map_area.position+(point-WORLD_RECT.position)/WORLD_RECT.size*map_area.size
func _draw_world_rect(rect: Rect2,color: Color) -> void:
	draw_rect(Rect2(project_point(rect.position),rect.size/WORLD_RECT.size*map_area.size),color)
func _draw() -> void:
	if not is_instance_valid(world):
		return
	var scale_factor := minf((size.x-32.0)/WORLD_RECT.size.x,(size.y-24.0)/WORLD_RECT.size.y)
	var dimensions := WORLD_RECT.size*scale_factor
	map_area = Rect2((size-dimensions)*0.5,dimensions)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101b23"))
	draw_rect(map_area,Color("#415645"))
	_draw_world_rect(Rect2(-80,-50,160,100),Color("#657269"))
	_draw_world_rect(Rect2(-54,80,44,49),Color("#847854"))
	_draw_world_rect(Rect2(-80,140,160,60),Color("#354d3d"))
	for region in world.road_network.asphalt_regions:
		_draw_world_rect(region,Color("#a1a5a1"))
	for region in world.country.driving_surfaces:
		if region.kind=="gravel" or region.kind=="concrete":
			if region.rect.size.x>1.0 and region.rect.size.y>1.0:
				_draw_world_rect(region.rect,Color("#9a907a"))
	draw_circle(project_point(Vector2(51,126)),5.0*scale_factor,Color("#6696aa"))
	var font := ThemeDB.fallback_font
	for marker in markers:
		var at := project_point(marker.point)
		draw_circle(at,5.0,Color("#e2ba78") if marker.id==waypoint_id else Color("#e8e0cd"))
		draw_arc(at,6.0,0.0,TAU,20,Color("#192833"),1.5,true)
		var short_name := str(marker.name).replace("Old Pine ","").replace("Southwood ","").replace("Pineway ","")
		var text_at := at+Vector2(8,-5)
		if marker.id in ["service","farm","rest","shelter"]:
			text_at = at+Vector2(-font.get_string_size(short_name,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x-8,-5)
		draw_string(font,text_at,short_name,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#fff5e3"))
	var car_at := project_point(Vector2(world.car.global_position.x,world.car.global_position.z))
	var player_at := car_at if world.player.driving else project_point(Vector2(world.player.global_position.x,world.player.global_position.z))
	draw_rect(Rect2(car_at-Vector2(4,4),Vector2(8,8)),Color("#f0b963"))
	var facing: Vector3 = -world.player.global_transform.basis.z
	if world.player.driving:
		facing = -world.car.global_transform.basis.z
	var direction := Vector2(facing.x,facing.z).normalized()
	var side := Vector2(-direction.y,direction.x)
	draw_colored_polygon(PackedVector2Array([player_at+direction*9,player_at-direction*5+side*5,player_at-direction*5-side*5]),Color("#71e4ef"))
	var selected := waypoint()
	if not selected.is_empty():
		var target := project_point(selected.point)
		draw_line(player_at,target,Color("#e2ba78"),1.5,true)
		draw_arc(target,9.0,0.0,TAU,24,Color("#e2ba78"),2.0,true)
	draw_string(font,Vector2(12,18),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
	draw_rect(map_area,Color("#a9b5a7"),false,1.0)
func _gui_input(event: InputEvent) -> void:
	var pressed_at := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		pressed_at = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed_at = event.position
	else:
		return
	var nearest := ""
	var distance := 20.0
	for marker in markers:
		var d := pressed_at.distance_to(project_point(marker.point))
		if d<distance:
			distance = d
			nearest = marker.id
	if not nearest.is_empty():
		select_waypoint(nearest)
		accept_event()
