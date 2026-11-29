extends Control
## North-up schematic of the public town area, using authored world coordinates.
const BOUNDS := Rect2(-140,-49,220,214)
const MAP_SIZE := Vector2(400,280)
const PICK_RADIUS := 18.0
signal destination_pressed(id: String)
signal waypoint_pressed(point: Vector2)
var world
var font: Font

func configure(game_world) -> void:
	world = game_world
	custom_minimum_size = MAP_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	font = ThemeDB.fallback_font
	queue_redraw()

func map_rect() -> Rect2:
	return _map_rect_for(size)

func _map_rect_for(requested_size: Vector2) -> Rect2:
	var layout_size := Vector2(maxf(requested_size.x,MAP_SIZE.x),maxf(requested_size.y,MAP_SIZE.y))
	var map_scale := minf((layout_size.x-28.0)/BOUNDS.size.x,(layout_size.y-24.0)/BOUNDS.size.y)
	var extent := BOUNDS.size*map_scale
	return Rect2((layout_size-extent)*0.5,extent)

func map_point(point: Vector2) -> Vector2:
	var rect := map_rect()
	return rect.position+(point-BOUNDS.position)/BOUNDS.size*rect.size

func world_point(local_position: Vector2) -> Vector2:
	var rect := map_rect()
	return BOUNDS.position+(local_position-rect.position)/rect.size*BOUNDS.size

func destination_at(local_position: Vector2) -> String:
	if not is_instance_valid(world) or not map_rect().has_point(local_position):
		return ""
	var best := ""
	var best_distance := PICK_RADIUS
	for key in world.PUBLIC_DESTINATIONS:
		var id: String = key
		var point: Vector3 = world.PUBLIC_DESTINATIONS[id].point
		var distance := local_position.distance_to(map_point(Vector2(point.x,point.z)))
		if distance<best_distance:
			best = id
			best_distance = distance
	return best

func _gui_input(event: InputEvent) -> void:
	var at := Vector2.ZERO
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		at = event.position
	elif event is InputEventScreenTouch and event.pressed:
		at = event.position
	else:
		return
	var id := destination_at(at)
	if not id.is_empty():
		destination_pressed.emit(id)
	elif map_rect().has_point(at):
		waypoint_pressed.emit(world_point(at))
	accept_event()

func contains_world(point: Vector3) -> bool:
	return BOUNDS.has_point(Vector2(point.x,point.z))

func _surface(rect: Rect2, color: Color) -> void:
	var visible_rect := BOUNDS.intersection(rect)
	if visible_rect.has_area():
		draw_rect(Rect2(map_point(visible_rect.position),visible_rect.size/BOUNDS.size*map_rect().size),color)

func displayed_route() -> PackedVector2Array:
	if not world.race_active:
		return world.public_road_route()
	var result := PackedVector2Array()
	for point in world.race_navigation_route():
		if BOUNDS.has_point(point):
			result.append(point)
	return result

# Display names from the existing graph; these labels never alter marker hit tests.
const STREET_FONT_SIZE := 11

func _project_to_rect(point: Vector2, rect: Rect2) -> Vector2:
	return rect.position+(point-BOUNDS.position)/BOUNDS.size*rect.size

func street_label_layout(requested_size: Vector2 = Vector2.ZERO) -> Array[Dictionary]:
	var labels: Array[Dictionary] = []
	if not is_instance_valid(world) or font==null:
		return labels
	var rect := _map_rect_for(size if requested_size==Vector2.ZERO else requested_size)
	var roads = world.road_network
	var occupied: Array[Rect2] = []
	for destination in world.PUBLIC_DESTINATIONS.values():
		var p: Vector3 = destination.point
		var at := _project_to_rect(Vector2(p.x,p.z),rect)
		occupied.append(Rect2(at-Vector2(12,12),Vector2(24,24)))
	# Merge collinear graph edges into one span per named street.
	var spans: Dictionary = {}
	for edge in roads.edges:
		var name: String = roads.edge_street_name(edge[0],edge[1])
		var a: Vector2 = roads.junctions[edge[0]]
		var b: Vector2 = roads.junctions[edge[1]]
		var lo := Vector2(minf(a.x,b.x),minf(a.y,b.y))
		var hi := Vector2(maxf(a.x,b.x),maxf(a.y,b.y))
		if spans.has(name):
			var old: Dictionary = spans[name]
			lo = Vector2(minf(lo.x,old.lo.x),minf(lo.y,old.lo.y))
			hi = Vector2(maxf(hi.x,old.hi.x),maxf(hi.y,old.hi.y))
		spans[name] = {"lo":lo,"hi":hi}
	spans[roads.WEST_APPROACH_NAME] = {"lo":Vector2(-80,43),"hi":Vector2(-38,43)}
	# Place the constrained south road first, then the remaining horizontal and vertical names.
	var order: Array[String] = []
	order.assign([roads.HORIZONTAL_STREETS["south"],roads.HORIZONTAL_STREETS["north"],roads.WEST_APPROACH_NAME,roads.VERTICAL_STREETS["west"],roads.VERTICAL_STREETS["main"],roads.VERTICAL_STREETS["east"]])
	for vertical in [false,true]:
		for name in order:
			var span: Dictionary = spans[name]
			var a := _project_to_rect(span.lo,rect)
			var b := _project_to_rect(span.hi,rect)
			var is_vertical := absf(a.x-b.x)<0.01
			if vertical!=is_vertical:
				continue
			var measured := font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,STREET_FONT_SIZE)
			var text_size := measured+Vector2(6,4)
			var extent := Vector2(text_size.y,text_size.x) if is_vertical else text_size
			var normal := Vector2.RIGHT if is_vertical else Vector2.DOWN
			var placed := false
			for fraction in [0.5,0.35,0.65,0.2,0.8,0.05,0.95,0.0,1.0,-0.15,1.15]:
				for offset in [12.0,-12.0,18.0,-18.0,23.0,-23.0,0.0,28.0,-28.0,34.0,-34.0]:
					var center := a.lerp(b,float(fraction))+normal*float(offset)
					var bounds := Rect2(center-extent*0.5,extent)
					if not rect.grow(-2.0).encloses(bounds):
						continue
					var overlaps := false
					for used in occupied:
						if bounds.grow(2.0).intersects(used):
							overlaps = true
							break
					if overlaps:
						continue
					labels.append({"name":name,"center":center,"anchor":a.lerp(b,clampf(float(fraction),0.0,1.0)),"bounds":bounds,"text_size":text_size,"angle":-PI*0.5 if is_vertical else 0.0})
					occupied.append(bounds)
					placed = true
					break
				if placed:
					break
	return labels

func _draw_street_labels() -> void:
	var labels := street_label_layout()
	# Short leaders connect displaced labels to the correct road, below route and pins.
	for entry in labels:
		draw_line(entry.anchor,entry.center,Color("#a6b8ad"),1.0,true)
	for entry in labels:
		var text_size: Vector2 = entry.text_size
		var name: String = entry.name
		var width := font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,STREET_FONT_SIZE).x
		draw_set_transform(entry.center,entry.angle)
		draw_rect(Rect2(-text_size*0.5,text_size),Color(0.06,0.12,0.15,0.88))
		var baseline := (font.get_ascent(STREET_FONT_SIZE)-font.get_descent(STREET_FONT_SIZE))*0.5
		draw_string(font,Vector2(-width*0.5,baseline),name,HORIZONTAL_ALIGNMENT_LEFT,-1,STREET_FONT_SIZE,Color("#dce8df"))
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if not is_instance_valid(world) or font==null:
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101e26"))
	draw_rect(map_rect(),Color("#34483e"))
	for region in world.road_network.asphalt_regions:
		_surface(region,Color("#a1a8a5"))
	for surface in world.country.driving_surfaces:
		if surface.kind in ["asphalt","gravel","concrete"]:
			_surface(surface.rect,Color("#8b938b") if surface.kind=="asphalt" else Color("#817c65"))
	_surface(world.country.CEDAR_TOWN_LINK,Color("#a1a8a5"))
	# Draw the authored Cedar Glen road and meadow approach, clipped to public map.
	var path := PackedVector2Array()
	for z in range(4,51,2):
		path.append(map_point(Vector2(world.country.cedar_glen_road_x(float(z)),float(z))))
	draw_polyline(path,Color("#a1a8a5"),6.0,true)
	_draw_street_labels()
	var route: PackedVector2Array = displayed_route()
	if route.size()>=2:
		var line := PackedVector2Array()
		for point in route:
			line.append(map_point(point))
		draw_polyline(line,Color("#14232b"),6.0,true)
		draw_polyline(line,Color("#ffc96c") if world.race_active else Color("#72d7ff"),3.0,true)
	draw_rect(map_rect(),Color("#536e77"),false,1.0)
	draw_string(font,Vector2(7,18),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
	var index := 0
	for id in world.PUBLIC_DESTINATIONS:
		index += 1
		var point: Vector3 = world.PUBLIC_DESTINATIONS[id].point
		var at := map_point(Vector2(point.x,point.z))
		draw_circle(at,10.0,Color("#24343a"))
		var marker_color := Color("#ffc96c") if world.tracked_place_id==id and not world.race_active else Color("#a1ffe3")
		if id=="race_city" and world.economy.races_completed==0:
			marker_color = Color("#a0a9ad")
		draw_circle(at,9.0,marker_color)
		draw_string(font,at+Vector2(-8,5),str(index),HORIZONTAL_ALIGNMENT_CENTER,16,13,Color("#142a31"))
	if world.race_active:
		var target: Dictionary = world.race_navigation_target()
		if not target.is_empty() and contains_world(target.point):
			var point: Vector3 = target.point
			var pin := map_point(Vector2(point.x,point.z))
			draw_circle(pin,8.0,Color("#24343a"))
			draw_colored_polygon(PackedVector2Array([pin+Vector2(0,-6),pin+Vector2(6,0),pin+Vector2(0,6),pin+Vector2(-6,0)]),Color("#ffc96c"))
	elif world.custom_waypoint_active:
		var pin := map_point(world.custom_waypoint)
		draw_circle(pin,11.0,Color("#24343a"))
		draw_colored_polygon(PackedVector2Array([pin+Vector2(0,-9),pin+Vector2(9,0),pin+Vector2(0,9),pin+Vector2(-9,0)]),Color("#ffc96c"))
	if not world.race_active and world.economy.taxi_stage>0 and not world.custom_waypoint_active and world.manual_navigation_target().is_empty():
		var target: Vector3 = world.taxi_target()
		var pin := map_point(Vector2(target.x,target.z))
		draw_circle(pin,9.0,Color("#24343a"))
		draw_circle(pin,7.0,Color("#ffc96c"))
		draw_string(font,pin+Vector2(-6,4),"T",HORIZONTAL_ALIGNMENT_CENTER,12,11,Color("#142a31"))
	var origin: Vector3 = world.car.global_position if world.player.driving else world.player.global_position
	if contains_world(origin):
		var at := map_point(Vector2(origin.x,origin.z))
		var yaw: float = world.car.rotation.y if world.player.driving else world.player.rotation.y
		var forward := Vector2(-sin(yaw),-cos(yaw))
		var right := Vector2(-forward.y,forward.x)
		draw_circle(at,8,Color("#142a31"))
		draw_colored_polygon(PackedVector2Array([at+forward*11,at-forward*6+right*6,at-forward*6-right*6]),Color("#ffffff"))
