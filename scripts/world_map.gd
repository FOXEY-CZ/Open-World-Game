extends Control
## North-up schematic using authored road regions and rural road centerlines.
const WORLD_BOUNDS := Rect2(-145,-245,230,650)
signal target_changed
const TARGET_COLOR := Color("#efbd6b")
const MAP_COLOR := Color("#14262d")
const LAND_COLOR := Color("#425649")
const WOOD_COLOR := Color("#304b3d")
const ROCK_COLOR := Color("#656961")
const BUILDING_COLOR := Color("#b2ad9b")
const WATER_COLOR := Color("#437e91")
const YARD_COLOR := Color("#777b6e")
const LAND_AREAS: Array[Rect2] = [Rect2(-80,-50,160,450),Rect2(-140,-240,60,640)]
var forest_regions: Array[Rect2] = []
var rocky_regions: Array[Rect2] = []
var building_regions: Array[Rect2] = []
var yard_regions: Array[Rect2] = []
var water_regions: Array[Rect2] = []
const ROAD_COLOR := Color("#829c9a")
const TRAIL_COLOR := Color("#a49b7d")
var world
var overview := false
var overview_center := WORLD_BOUNDS.get_center()
var overview_zoom := 1.0
var pointer_start := Vector2.ZERO
var pointer_last := Vector2.ZERO
var pointer_dragged := false
var pointer_mouse := false
var pointer_touch := -1
const DRAG_THRESHOLD := 8.0
const MAX_ZOOM := 5.0
var road_regions: Array[Rect2] = []
var road_lines: Array[PackedVector2Array] = []
var road_line_bounds: Array[Rect2] = []
var markers: Array[Dictionary] = []

func configure(game_world, full_map: bool) -> void:
	world = game_world
	overview = full_map
	mouse_filter = Control.MOUSE_FILTER_STOP if overview else Control.MOUSE_FILTER_IGNORE
	mouse_force_pass_scroll_events = false
	clip_contents = true
	custom_minimum_size = Vector2(380,420) if overview else Vector2(160,136)
	size = custom_minimum_size
	for region in world.road_network.asphalt_regions:
		road_regions.append(region)
	for surface in world.country.driving_surfaces:
		if surface.kind in ["asphalt","gravel","concrete"]:
			road_regions.append(surface.rect)
	var country = world.country
	# Broad vegetation/rock zones are schematic; building and water footprints
	# are derived from the actual authored geometry, not an external map.
	forest_regions.assign([Rect2(-80,140,68,120),Rect2(18,140,62,120),country.BLACKPINE_SITE])
	rocky_regions.assign([country.QUARRY_SITE,country.WEST_RIDGE_SITE,Rect2(-80,320,160,80),country.EMBERWATCH_SITE])
	building_regions.assign(world.residential_footprints)
	for footprint in [country.PROCESSING_HALL_SITE,country.QUARRY_OFFICE_SITE,country.OBSERVATORY_BUILDING,country.WEST_RELAY_SITE,country.MERIDIAN_CONTROL_SITE,country.EMBERWATCH_RELAY_SITE,country.ASHFALL_DEPOT_SITE,country.BLACKPINE_STATION_SITE,country.GREYWATER_FACILITY_SITE,country.NORTH_STATION_SITE,country.VALLEY_STORE_SITE,country.SHELTER_SITE]:
		building_regions.append(footprint)
	yard_regions.assign([country.ASHFALL_YARD,country.MERIDIAN_YARD,country.OBSERVATORY_PARKING,country.VALLEY_STORE_APRON])
	water_regions.assign([country.POND_CUTOUT,country.GREYWATER_BASIN])
	for spec in [["meridian_road_x",-240,-160],["emberwatch_road_x",-160,-80],["cinder_road_x",-80,0],["ashfall_road_x",0,80],["blackpine_road_x",80,160],["greywater_road_x",160,240],["north_valley_road_x",240,320],["north_ridge_access_x",320,372],["highland_road_x",320,400]]:
		var line := PackedVector2Array()
		for z in range(int(spec[1]),int(spec[2])+1,4):
			line.append(Vector2(float(country.call(spec[0],float(z))),float(z)))
		road_lines.append(line)
	var ridge := PackedVector2Array()
	for x in range(-130,15,4):
		ridge.append(Vector2(x,country.west_ridge_trail_z(float(x))))
	ridge.append(Vector2(country.highland_road_x(360.0),360.0))
	road_lines.append(ridge)
	for line in road_lines:
		var bounds := Rect2(line[0],Vector2.ZERO)
		for point in line:
			bounds = bounds.expand(point)
		road_line_bounds.append(bounds.grow(4.0))
	# Only existing saved discovery flags authorize the location labels.
	for entry in [
		["ranger_discovered","Old Pine Ranger Station",country.RANGER_SITE],
		["relay_discovered","Old Pine Relay",country.RELAY_SITE],
		["post_discovered","Southwood Listening Post",country.POST_SITE],
		["lookout_discovered","Southwood Lookout",country.LOOKOUT_SITE],
		["quarry_discovered","Abandoned Quarry",country.QUARRY_SITE],
		["pump_station_seen","Old Pumping Station",country.PUMP_STATION_SITE],
		["highland_seen","Northstar Highlands",Rect2(0,346,10,10)],
		["observatory_seen","Northstar Observatory",country.OBSERVATORY_SITE],
		["west_lookout_seen","Westwind Lookout",country.WEST_LOOKOUT],
		["north_valley_seen","Northern Valley",country.NORTH_VALLEY_SITE],
		["greywater_seen","Greywater Reservoir",country.GREYWATER_SITE],
		["blackpine_seen","Blackpine Forest",country.BLACKPINE_SITE],
		["ashfall_seen","Ashfall Rail Depot",country.ASHFALL_SITE],
		["cinder_seen","Cinder Junction",country.CINDER_SITE],
		["emberwatch_seen","Emberwatch Highlands",country.EMBERWATCH_SITE],
		["meridian_seen","Meridian Array",country.MERIDIAN_SITE]]:
		var area: Rect2 = entry[2]
		markers.append({"flag":entry[0],"name":entry[1],"point":area.get_center()})

func player_point() -> Vector2:
	var actor: Node3D = world.car if world.player.driving else world.player
	return Vector2(actor.global_position.x,actor.global_position.z)

func player_heading() -> Vector2:
	var actor: Node3D = world.car if world.player.driving else world.player
	var forward := -actor.global_transform.basis.z
	return Vector2(forward.x,forward.z).normalized()

func discovered_markers() -> Array[Dictionary]:
	var visible_markers: Array[Dictionary] = []
	for marker in markers:
		if bool(world.country.get(marker.flag)):
			visible_markers.append(marker)
	return visible_markers

func map_scale() -> float:
	return maxf(0.001,minf((size.x-28.0)/WORLD_BOUNDS.size.x,(size.y-28.0)/WORLD_BOUNDS.size.y))*overview_zoom if overview else 1.45

func map_point(point: Vector2) -> Vector2:
	var center := overview_center if overview else player_point()
	return size*0.5+(point-center)*map_scale()

func world_point(screen_point: Vector2) -> Vector2:
	var center := overview_center if overview else player_point()
	return center+(screen_point-size*0.5)/maxf(map_scale(),0.001)

func _clamp_center(point: Vector2) -> Vector2:
	return point.clamp(WORLD_BOUNDS.position,WORLD_BOUNDS.end)

func reset_view() -> void:
	overview_center = WORLD_BOUNDS.get_center()
	overview_zoom = 1.0
	cancel_pointer()
	queue_redraw()

func center_on_player() -> void:
	if not overview:
		return
	overview_zoom = maxf(2.0,overview_zoom)
	overview_center = _clamp_center(player_point())
	queue_redraw()

func zoom_at(factor: float, anchor: Vector2) -> void:
	if not overview or not is_finite(factor) or factor<=0.0:
		return
	var before := world_point(anchor)
	overview_zoom = clampf(overview_zoom*factor,1.0,MAX_ZOOM)
	overview_center = _clamp_center(before-(anchor-size*0.5)/map_scale())
	queue_redraw()

func pan_by(delta: Vector2) -> void:
	if not overview:
		return
	overview_center = _clamp_center(overview_center-delta/map_scale())
	queue_redraw()

func cancel_pointer() -> void:
	pointer_mouse = false
	pointer_touch = -1
	pointer_dragged = false

func _begin_pointer(at: Vector2) -> void:
	pointer_start = at
	pointer_last = at
	pointer_dragged = false

func _move_pointer(at: Vector2) -> void:
	if not pointer_dragged and at.distance_to(pointer_start)>=DRAG_THRESHOLD:
		pointer_dragged = true
		pan_by(at-pointer_start)
	elif pointer_dragged:
		pan_by(at-pointer_last)
	pointer_last = at

func _end_pointer(at: Vector2) -> void:
	_move_pointer(at)
	if not pointer_dragged:
		select_target(at)
	cancel_pointer()

func select_target(screen_point: Vector2) -> bool:
	if not overview or not Rect2(Vector2.ZERO,size).has_point(screen_point):
		return false
	if not world.set_waypoint(world_point(screen_point)):
		return false
	queue_redraw()
	target_changed.emit()
	return true

func _gui_input(event: InputEvent) -> void:
	if not overview:
		return
	if event is InputEventMouseButton:
		if event.device==-1 or pointer_touch>=0:
			return
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom_at(1.25 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 0.8,event.position)
			accept_event()
		elif event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				pointer_mouse = true
				_begin_pointer(event.position)
			elif pointer_mouse:
				_end_pointer(event.position)
			accept_event()
	elif event is InputEventMouseMotion and pointer_mouse:
		_move_pointer(event.position)
		accept_event()
	elif event is InputEventScreenTouch:
		if event.pressed and pointer_touch<0 and not pointer_mouse:
			pointer_touch = event.index
			_begin_pointer(event.position)
		elif not event.pressed and event.index==pointer_touch:
			if event.canceled:
				cancel_pointer()
			else:
				_end_pointer(event.position)
		accept_event()
	elif event is InputEventScreenDrag and event.index==pointer_touch:
		_move_pointer(event.position)
		accept_event()

func waypoint_screen_point() -> Vector2:
	var destination := map_point(world.waypoint_position)
	if overview:
		return destination
	var center := size*0.5
	var offset := destination-center
	var extent := size*0.5-Vector2(12,12)
	var scale_factor := maxf(absf(offset.x)/maxf(extent.x,1.0),absf(offset.y)/maxf(extent.y,1.0))
	return center+offset/maxf(scale_factor,1.0)

func visible_world_rect() -> Rect2:
	return Rect2(world_point(Vector2.ZERO),size/map_scale())

func visible_road_lines() -> Array[int]:
	var result: Array[int] = []
	var visible_world := visible_world_rect()
	for i in range(road_line_bounds.size()):
		if road_line_bounds[i].intersects(visible_world):
			result.append(i)
	return result

func _draw_regions(regions: Array[Rect2], color: Color) -> void:
	var scale_factor := map_scale()
	for region in regions:
		var screen_rect := Rect2(map_point(region.position),region.size*scale_factor)
		if screen_rect.intersects(Rect2(Vector2.ZERO,size)):
			draw_rect(screen_rect,color)

func _draw_legend(font: Font) -> void:
	# The legend occupies the unused upper-right part of the L-shaped overview.
	var origin := Vector2(size.x-104.0,32.0)
	var entries := [[WOOD_COLOR,"Forest"],[WATER_COLOR,"Water"],[BUILDING_COLOR,"Buildings"],[ROAD_COLOR,"Roads"],[ROCK_COLOR,"Rocky terrain"]]
	for i in range(entries.size()):
		var at := origin+Vector2(0,i*17.0)
		draw_rect(Rect2(at,Vector2(9,9)),entries[i][0])
		draw_string(font,at+Vector2(14,9),world.language.label(entries[i][1]),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#dceee7"))

func _draw() -> void:
	if not is_instance_valid(world) or size.x<30.0 or size.y<30.0:
		return
	draw_rect(Rect2(Vector2.ZERO,size),MAP_COLOR)
	_draw_regions(LAND_AREAS,LAND_COLOR)
	_draw_regions(forest_regions,WOOD_COLOR)
	_draw_regions(rocky_regions,ROCK_COLOR)
	_draw_regions(yard_regions,YARD_COLOR)
	_draw_regions(water_regions,WATER_COLOR)
	var scale_factor := map_scale()
	for region in road_regions:
		var screen_rect := Rect2(map_point(region.position),region.size*scale_factor)
		if screen_rect.intersects(Rect2(Vector2.ZERO,size)):
			draw_rect(screen_rect,ROAD_COLOR)
	for index in visible_road_lines():
		var line := road_lines[index]
		var points := PackedVector2Array()
		for point in line:
			points.append(map_point(point))
		if points.size()>1:
			draw_polyline(points,TRAIL_COLOR,maxf(2.0,scale_factor*4.0),true)
	_draw_regions(building_regions,BUILDING_COLOR)
	# Dim unvisited land without hiding the roads completely. Labels and route
	# remain legible above the discovery overlay.
	if overview:
		var exploration = world.map_exploration
		var view_rect := Rect2(Vector2.ZERO,size)
		for id in exploration.valid_cells:
			if exploration.visited.has(id):
				continue
			var tile: Rect2 = exploration.cell_rect(id)
			var screen_tile := Rect2(map_point(tile.position),tile.size*scale_factor)
			if screen_tile.intersects(view_rect):
				draw_rect(screen_tile,Color(0.035,0.065,0.08,0.62))
	var font := ThemeDB.fallback_font
	if overview and is_equal_approx(overview_zoom,1.0) and overview_center.distance_to(WORLD_BOUNDS.get_center())<1.0:
		_draw_legend(font)
	for marker in discovered_markers():
		var at := map_point(marker.point)
		if not Rect2(Vector2.ZERO,size).has_point(at):
			continue
		draw_circle(at,3.8,Color("#e0c58d"))
		if overview:
			draw_string(font,at+Vector2(7,3),world.language.label(marker.name),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#e8dec9"))
	var at := map_point(player_point())
	if world.waypoint_active:
		var target := waypoint_screen_point()
		var route: PackedVector2Array = world.road_navigation.route
		if route.size()>1:
			var route_pixels := PackedVector2Array()
			for point in route:
				route_pixels.append(map_point(point))
			draw_polyline(route_pixels,TARGET_COLOR,3.0,true)
			# Only dashed segments represent the unsnapped start or destination.
			draw_dashed_line(at,route_pixels[0],TARGET_COLOR,1.5,5.0)
			if overview:
				draw_dashed_line(route_pixels[-1],target,TARGET_COLOR,1.5,5.0)
		else:
			draw_dashed_line(at,target,TARGET_COLOR,1.5,5.0)
		var diamond := PackedVector2Array([target+Vector2(0,-6),target+Vector2(6,0),target+Vector2(0,6),target+Vector2(-6,0)])
		draw_colored_polygon(diamond,TARGET_COLOR)
	var forward := player_heading()
	var side := Vector2(-forward.y,forward.x)
	draw_colored_polygon(PackedVector2Array([at+forward*9.0,at-forward*6.0+side*5.0,at-forward*6.0-side*5.0]),Color("#81dfc7"))
	draw_rect(Rect2(Vector2.ZERO,size),Color("#55777c"),false,1.0)
	draw_string(font,Vector2(8,16),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#dceee7"))
