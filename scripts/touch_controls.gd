extends Control
## Raw screen-touch ownership keeps movement, look and action fingers independent.
var world
var action_fingers: Dictionary = {}
var move_axis := Vector2.ZERO
var last_driving := false
var move_radius := 85.0

func configure(game_world) -> void:
	world = game_world
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	last_driving = world.player.driving
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func layout_scale(view: Vector2) -> float:
	return clampf(minf(view.x/960.0,view.y/540.0),0.35,1.35)

func button_rects(view: Vector2, driving: bool) -> Dictionary:
	var s := layout_scale(view)
	var cell := Vector2(102,58)*s
	var gap := 8.0*s
	var margin := 16.0*s
	var ids := ["jump","run","view","interact","lights","left","right","hazard"] if driving else ["jump","run","view","interact","talk","outfit","flashlight"]
	var result: Dictionary = {}
	for i in range(ids.size()):
		var column := i%4
		var row := floori(float(i)/4.0)
		var at := Vector2(view.x-margin-4.0*cell.x-3.0*gap+column*(cell.x+gap),view.y-margin-2.0*cell.y-gap+row*(cell.y+gap))
		result[ids[i]] = Rect2(at,cell)
	result["menu"] = Rect2(Vector2(view.x-margin-cell.x,margin),Vector2(cell.x,48.0*s))
	return result

func _label(id: String) -> String:
	if id=="interact" and world.can_start_city_race():
		return world.language.label("City Circuit")
	if id=="interact" and world.can_start_race():
		return world.language.label("Time trial")
	if id=="interact" and world.can_interact_taxi():
		return world.language.label("Board passenger" if world.economy.taxi_stage==1 else "Finish taxi trip")
	if id=="interact" and world.cleanup_action()!=-2:
		return world.language.label("Cleanup work")
	if id=="interact" and world.can_transfer_parcel():
		return world.language.label("Retrieve parcel" if world.economy.parcel_in_trunk else "Store parcel")
	if id=="interact" and world.can_deliver_market_package():
		return world.language.label("Deliver package")
	if id=="interact" and world.can_trade_at_market():
		return world.language.label("Shop")
	if id=="interact" and (world.country.can_start_research_analysis(world.player.global_position,not world.player.driving) or world.country.can_open_dam_access(world.player.global_position,not world.player.driving) or world.country.can_inspect_dam_access(world.player.global_position,not world.player.driving) or world.country.can_inspect_reservoir(world.player.global_position,not world.player.driving) or world.country.can_inspect_waterworks(world.player.global_position,not world.player.driving) or world.country.can_inspect_west_relay(world.player.global_position,not world.player.driving) or world.country.can_analyze_observatory(world.player.global_position,not world.player.driving) or world.country.can_activate_signal(world.player.global_position,not world.player.driving) or world.country.can_open_signal_door(world.player.global_position,not world.player.driving) or world.country.can_open_archive_panel(world.player.global_position,not world.player.driving) or world.country.can_open_cellar_door(world.player.global_position,not world.player.driving) or world.country.can_read_cellar(world.player.global_position,not world.player.driving)):
		return world.language.label("Inspect")
	if id=="interact" and (world.country.can_read_valley_camp(world.player.global_position,not world.player.driving) or world.country.can_read_archive(world.player.global_position,not world.player.driving) or world.country.can_read_rock_cave(world.player.global_position,not world.player.driving) or world.country.can_read_quarry_report(world.player.global_position,not world.player.driving) or world.country.can_read_pump_receiver(world.player.global_position,not world.player.driving) or world.country.can_read_mine_report(world.player.global_position,not world.player.driving) or world.country.can_read_signal_record(world.player.global_position,not world.player.driving)):
		return world.language.label("Read log")
	if id=="interact" and world.country.can_read_post(world.player.global_position,not world.player.driving):
		return world.language.label("Inspect")
	if id=="interact" and world.country.can_read_relay(world.player.global_position,not world.player.driving):
		return world.language.label("Inspect")
	if id=="interact" and world.country.can_read_ranger_note(world.player.global_position,not world.player.driving):
		return world.language.label("Read log")
	var keys := {"flashlight":"Flashlight","jump":"Brake" if world.player.driving else "Jump","run":"Handbrake" if world.player.driving else "Run","view":"FPS / TPS","interact":"Exit car" if world.player.driving else "Enter car","lights":"Lights","left":"Left","right":"Right","hazard":"Hazard","talk":"Talk / Mluvit","outfit":"Outfit","menu":"Menu"}
	return world.language.label(str(keys.get(id,id)))

func _held(id: String) -> bool:
	return id in action_fingers.values()

func _draw() -> void:
	if not is_instance_valid(world):
		return
	var view := get_viewport_rect().size
	var s := layout_scale(view)
	var font := ThemeDB.fallback_font
	var font_size := maxi(11,roundi(16.0*s))
	var rects := button_rects(view,world.player.driving)
	for id in rects:
		var rect: Rect2 = rects[id]
		draw_rect(rect,Color(0.13,0.29,0.34,0.85) if _held(id) else Color(0.04,0.07,0.10,0.68))
		draw_rect(rect,Color(0.72,0.82,0.84,0.70),false,1.5)
		var label := _label(id)
		var fs := font_size
		while fs>10 and font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>rect.size.x-6.0:
			fs -= 1
		draw_string(font,Vector2(rect.position.x,rect.get_center().y+fs*0.35),label,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,fs,Color.WHITE)
	var origin: Vector2 = world.move_origin if world.move_finger!=-1 else Vector2(108.0*s,view.y-108.0*s)
	var radius := 72.0*s
	draw_circle(origin,radius,Color(0.04,0.07,0.10,0.40))
	draw_arc(origin,radius,0.0,TAU,48,Color(0.72,0.82,0.84,0.68),2.0,true)
	draw_circle(origin+move_axis*radius*0.65,26.0*s,Color(0.68,0.80,0.83,0.64))

func _process(_delta: float) -> void:
	if not is_instance_valid(world):
		return
	_check_mode()
	queue_redraw()

func _check_mode() -> void:
	if world.player.driving!=last_driving:
		reset()
		last_driving = world.player.driving

func reset() -> void:
	action_fingers.clear()
	move_axis = Vector2.ZERO
	world.move_finger = -1
	world.look_finger = -1
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.car.drive_axis = Vector2.ZERO
	world.car.brake = false
	world.car.handbrake = false
	queue_redraw()

func _press(id: String) -> void:
	match id:
		"jump":
			if world.player.driving:
				world.car.brake = true
			else:
				world.player.jump_requested = true
		"run":
			if world.player.driving:
				world.car.handbrake = true
			else:
				world.player.touch_sprint = true
		"view":
			if world.player.driving:
				world.car.toggle_view()
			else:
				world.player.toggle_camera()
		"interact": world.interaction_requested = true
		"talk": world.greeting_requested = true
		"flashlight": world.player.toggle_flashlight()
		"outfit": world.player.thermal.cycle_outfit()
		"lights": world.car.toggle_headlights()
		"left": world.car.toggle_indicator(-1)
		"right": world.car.toggle_indicator(1)
		"hazard": world.car.toggle_indicator(2)
		"menu":
			if world.session!=null:
				world.session.pause_game()

func _release(id: String) -> void:
	if id=="jump":
		world.car.brake = false
	elif id=="run":
		world.player.touch_sprint = false
		world.car.handbrake = false

func handle(event: InputEvent) -> bool:
	if not is_instance_valid(world):
		return false
	_check_mode()
	var view := get_viewport_rect().size
	if event is InputEventScreenTouch:
		var finger: int = event.index
		if event.pressed and not event.canceled:
			if action_fingers.has(finger) or finger==world.move_finger or finger==world.look_finger:
				return true
			var rects := button_rects(view,world.player.driving)
			for id in rects:
				if rects[id].has_point(event.position):
					if not _held(id):
						action_fingers[finger] = id
						_press(id)
					return true
			if event.position.x<view.x*0.5 and event.position.y>view.y*0.22 and world.move_finger==-1:
				world.move_finger = finger
				world.move_origin = event.position
				move_radius = 85.0*layout_scale(view)
				move_axis = Vector2.ZERO
			elif event.position.x>=view.x*0.5 and world.look_finger==-1:
				world.look_finger = finger
		else:
			if action_fingers.has(finger):
				var id: String = action_fingers[finger]
				action_fingers.erase(finger)
				_release(id)
			if finger==world.move_finger:
				world.move_finger = -1
				move_axis = Vector2.ZERO
				world.player.touch_move = Vector2.ZERO
				world.car.drive_axis = Vector2.ZERO
			if finger==world.look_finger:
				world.look_finger = -1
		return true
	if event is InputEventScreenDrag:
		if event.index==world.move_finger:
			move_axis = ((event.position-world.move_origin)/move_radius).limit_length()
			if world.player.driving:
				world.car.drive_axis = move_axis
			else:
				world.player.touch_move = move_axis
		elif event.index==world.look_finger:
			world.player.look(event.relative)
		return true
	return false
