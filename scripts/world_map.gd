extends Control
## North-up schematic generated from authoritative road and terrain data.
const WORLD_BOUNDS := Rect2(-140,-50,220,450)
const STEP := 2.0
const LOCAL_SPAN := 100.0
# Public locations only; secret story rooms are intentionally omitted.
const PUBLIC_PLACES := [
	{"name":"Cedar Glen Market","point":Vector2(-88,23),"kind":"shop"},
	{"name":"Pineway Service","point":Vector2(27,82),"kind":"service"},
	{"name":"Northstar Meadows","point":Vector2(-126,70),"kind":"nature"},
	{"name":"Alder Farm","point":Vector2(-32,105),"kind":"nature"},
	{"name":"Northstar Reservoir","point":Vector2(-124,165),"kind":"nature"},
	{"name":"Old Waterworks","point":Vector2(-127,222),"kind":"service"},
	{"name":"Southwood Lookout","point":Vector2(32,246),"kind":"nature"},
	{"name":"Abandoned Quarry","point":Vector2(13,293),"kind":"service"},
	{"name":"Valley Forest Cabin","point":Vector2(-126,286),"kind":"nature"},
	{"name":"Northstar Observatory","point":Vector2(28,389),"kind":"service"}
]
var world
var atlas: Texture2D
var miniature := false
var zoomed := false
var redraw_elapsed := 0.0

static func build_atlas(game_world) -> ImageTexture:
	var image := Image.create(110,225,false,Image.FORMAT_RGB8)
	for iy in range(225):
		for ix in range(110):
			var p := WORLD_BOUNDS.position+Vector2(ix+0.5,iy+0.5)*STEP
			var color := Color("#202b30")
			if p.x>=-80.0 or p.y>=0.0:
				color = Color("#405747")
				if p.x>=-80.0 and p.y<50.0:
					color = Color("#59635a")
					if game_world.road_network.is_road(p):
						color = Color("#c1c4c0")
				else:
					var surface: String = game_world.country.driving_surface_at(p)
					match surface:
						"asphalt": color = Color("#c1c4c0") if p.y>=50.0 or game_world.country.CEDAR_GLEN_SITE.has_point(p) else Color("#405747")
						"gravel": color = Color("#b6a17d")
						"concrete": color = Color("#969b9a")
				if game_world.country.RESERVOIR_WATER.has_point(p):
					color = Color("#4c8299")
				for area in [game_world.country.CEDAR_MARKET_SITE,game_world.country.WATERWORKS_SITE,game_world.country.VALLEY_CABIN_SITE,game_world.country.OBSERVATORY_SITE]:
					if area.has_point(p):
						color = Color("#838c89")
			image.set_pixel(ix,iy,color)
	return ImageTexture.create_from_image(image)

func configure(game_world,texture: Texture2D,is_mini: bool) -> void:
	world = game_world
	atlas = texture
	miniature = is_mini
	mouse_filter = Control.MOUSE_FILTER_IGNORE if miniature else Control.MOUSE_FILTER_STOP
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func view_bounds() -> Rect2:
	if miniature or zoomed:
		var actor: Vector3 = world.car.global_position if world.player.driving else world.player.global_position
		var span := Vector2(LOCAL_SPAN,LOCAL_SPAN)
		return Rect2(Vector2(actor.x,actor.z)-span*0.5,span)
	return WORLD_BOUNDS

func map_position(p: Vector2,view: Rect2,screen: Rect2) -> Vector2:
	return screen.position+(p-view.position)*screen.size/view.size

func _process(delta: float) -> void:
	redraw_elapsed += delta
	if redraw_elapsed>=0.15:
		redraw_elapsed = 0.0
		if visible:
			queue_redraw()

func _dot(p: Vector2,view: Rect2,screen: Rect2,color: Color,radius: float) -> void:
	if not view.has_point(p):
		return
	var at := map_position(p,view,screen)
	draw_circle(at,radius+1.5,Color("#182329"))
	draw_circle(at,radius,color)

func map_screen(view: Rect2) -> Rect2:
	var available := size-Vector2(12,12)
	var scale_factor := minf(available.x/view.size.x,available.y/view.size.y)
	return Rect2((size-view.size*scale_factor)*0.5,view.size*scale_factor)

func _gui_input(event: InputEvent) -> void:
	if miniature or not is_instance_valid(world):
		return
	var pressed := false
	var at := Vector2.ZERO
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		pressed = true
		at = event.position
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
		at = event.position
	if not pressed:
		return
	var view := view_bounds()
	var screen := map_screen(view)
	if screen.has_point(at):
		var p := view.position+(at-screen.position)*view.size/screen.size
		if world.gps.set_waypoint(p):
			world.update_gps(true)
			queue_redraw()
		accept_event()

func _draw_places(view: Rect2,screen: Rect2) -> void:
	var font := ThemeDB.fallback_font
	var used: Array[Rect2] = []
	for place in PUBLIC_PLACES:
		var p: Vector2 = place.point
		if not view.has_point(p):
			continue
		var at := map_position(p,view,screen)
		var color := Color("#e5c27b") if place.kind=="shop" else (Color("#b8e4ba") if place.kind=="nature" else Color("#b7c8df"))
		draw_rect(Rect2(at-Vector2(3.5,3.5),Vector2(7,7)),Color("#182329"))
		draw_rect(Rect2(at-Vector2(2.5,2.5),Vector2(5,5)),color)
		if miniature:
			continue
		var label: String = world.language.label(place.name)
		var font_size := 11
		var label_width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var label_at := at+Vector2(6,-6)
		if label_at.x+label_width>screen.end.x:
			label_at.x = at.x-label_width-6.0
		var bounds := Rect2(label_at-Vector2(1,11),Vector2(label_width+2,14))
		var overlaps := not screen.encloses(bounds)
		for other in used:
			if other.intersects(bounds):
				overlaps = true
		if not overlaps:
			draw_rect(bounds,Color(0.08,0.14,0.16,0.84))
			draw_string(font,label_at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)
			used.append(bounds)
	if not miniature and zoomed:
		for street in world.road_network.STREET_LABELS:
			var point: Vector2 = street.point
			if not view.has_point(point):
				continue
			var at := map_position(point,view,screen)
			var label: String = street.name
			var width := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x
			var label_at := at+Vector2(-width*0.5,-5.0)
			var bounds := Rect2(label_at-Vector2(1,10),Vector2(width+2,12))
			var overlaps := not screen.encloses(bounds)
			for other in used:
				if other.intersects(bounds):
					overlaps = true
			if not overlaps:
				draw_rect(bounds,Color(0.08,0.14,0.16,0.8))
				draw_string(font,label_at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#dce8df"))
				used.append(bounds)

func _draw() -> void:
	if not is_instance_valid(world) or atlas==null:
		return
	var view := view_bounds()
	var available := size-Vector2(12,12)
	if available.x<=0 or available.y<=0:
		return
	var scale_factor := minf(available.x/view.size.x,available.y/view.size.y)
	var screen := Rect2((size-view.size*scale_factor)*0.5,view.size*scale_factor)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#142328"))
	var clipped := view.intersection(WORLD_BOUNDS)
	if clipped.has_area():
		var dest := Rect2(map_position(clipped.position,view,screen),clipped.size*scale_factor)
		var src := Rect2((clipped.position-WORLD_BOUNDS.position)/STEP,clipped.size/STEP)
		draw_texture_rect_region(atlas,dest,src)
	draw_rect(screen,Color("#90a39e"),false,1.0)
	for i in range(1,world.gps.route.size()):
		var a: Vector2 = world.gps.route[i-1]
		var b: Vector2 = world.gps.route[i]
		if view.has_point(a) and view.has_point(b):
			draw_line(map_position(a,view,screen),map_position(b,view,screen),Color("#a1dfb8"),2.5,true)
	_draw_places(view,screen)
	if world.gps.waypoint_active:
		_dot(world.gps.waypoint,view,screen,Color("#d49cf1"),4.0 if miniature else 5.0)
	var car_at: Vector3 = world.car.global_position
	_dot(Vector2(car_at.x,car_at.z),view,screen,Color("#8bc8ef"),3.0 if miniature else 4.0)
	if world.economy.delivery_active:
		var target: Vector3 = world.delivery_target()
		_dot(Vector2(target.x,target.z),view,screen,Color("#f1c35b"),4.0 if miniature else 5.0)
	var actor: Vector3 = car_at if world.player.driving else world.player.global_position
	var yaw: float = world.car.rotation.y if world.player.driving else world.player.rotation.y
	var at := map_position(Vector2(actor.x,actor.z),view,screen)
	var direction := Vector2(-sin(yaw),-cos(yaw))
	var across := Vector2(-direction.y,direction.x)
	draw_colored_polygon(PackedVector2Array([at+direction*7.0,at-direction*4.0+across*4.5,at-direction*4.0-across*4.5]),Color("#f2f5ee"))
	draw_string(ThemeDB.fallback_font,Vector2(8,16),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#dce8df"))
	if not miniature:
		var legend_x := screen.end.x+10.0
		if legend_x+105.0>size.x:
			legend_x = 8.0
		var labels := [[Color("#f2f5ee"),"Player"],[Color("#8bc8ef"),"Car"],[Color("#f1c35b"),"Delivery"],[Color("#d49cf1"),"Waypoint"],[Color("#a1dfb8"),"GPS route"]]
		for i in range(labels.size()):
			var y := 38.0+float(i)*22.0
			draw_circle(Vector2(legend_x+5.0,y-4.0),4.0,labels[i][0])
			draw_string(ThemeDB.fallback_font,Vector2(legend_x+15.0,y),world.language.label(labels[i][1]),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#dce8df"))
