extends Node
## Session controls are always processed; the game world is pausable.
const WorldScene = preload("res://scenes/prototype.tscn")
const PublicMapScript = preload("res://scripts/public_map.gd")
var public_map: PublicMapScript
const AUTOSAVE_SECONDS := 120.0
const LanguageScript = preload("res://scripts/interface_language.gd")
const DeviceSettingsScript = preload("res://scripts/device_settings.gd")
var device_settings := DeviceSettingsScript.new()
var language := LanguageScript.new()
var settings_return := "title"
var footer: Label
var title_camera: Camera3D
var world
var menu_state := "title"
var save_authorized := false
var autosave_elapsed := 0.0
var autosave_enabled := true
var overlay: Control
var heading: Label
var detail: Label
var buttons: VBoxContainer
var pending_load := false
var load_frames := 0
var startup_check := false
var transfer_return := "title"
var transfer_field: TextEdit
var pending_import_code := ""
var pending_vehicle_sale := ""
var import_frames := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	startup_check = "--verify-startup" in OS.get_cmdline_user_args()
	language.load_preferences()
	device_settings.load_preferences(OS.has_feature("android"))
	_make_world()
	device_settings.apply(world)
	_build_menu()
	if startup_check:
		start_new()
	else:
		show_title()

func _make_world() -> void:
	world = WorldScene.instantiate()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	world.session = self
	world.language = language
	add_child(world)
	title_camera = Camera3D.new()
	world.add_child(title_camera)
	title_camera.global_position = Vector3(0,8.5,28)
	title_camera.look_at(Vector3(0,1.8,-10))
	title_camera.fov = 68.0

func _build_menu() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.035,0.055,0.075,0.87)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,36)
	overlay.add_child(margin)
	var center := CenterContainer.new()
	margin.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440,0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#192833")
	style.border_color = Color("#536e77")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_content_margin(side,28)
	panel.add_theme_stylebox_override("panel",style)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",10)
	panel.add_child(content)
	var brand := Label.new()
	brand.text = "ROADS YET UNKNOWN"
	brand.add_theme_font_size_override("font_size",32)
	brand.add_theme_color_override("font_color",Color("#e9e1d0"))
	content.add_child(brand)
	heading = Label.new()
	heading.add_theme_font_size_override("font_size",19)
	heading.add_theme_color_override("font_color",Color("#a8c9c8"))
	content.add_child(heading)
	detail = Label.new()
	detail.custom_minimum_size = Vector2(380,0)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(detail)
	public_map = PublicMapScript.new()
	content.add_child(public_map)
	public_map.configure(world)
	public_map.destination_pressed.connect(select_map_destination)
	public_map.waypoint_pressed.connect(select_map_waypoint)
	public_map.hide()
	buttons = VBoxContainer.new()
	buttons.add_theme_constant_override("separation",8)
	content.add_child(buttons)
	footer = Label.new()
	footer.text = "FOXEY GAMES  /  "+language.label("Personal world").to_upper()+"  /  "+str(ProjectSettings.get_setting("application/config/version"))
	footer.add_theme_font_size_override("font_size",12)
	footer.add_theme_color_override("font_color",Color("#91a3aa"))
	content.add_child(footer)

func _button(label: String, action: Callable, disabled: bool = false) -> Button:
	var button := Button.new()
	button.text = language.label(label)
	button.custom_minimum_size = Vector2(0,40)
	button.disabled = disabled
	button.pressed.connect(action)
	buttons.add_child(button)
	return button

func _clear_buttons() -> void:
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()

func has_save() -> bool:
	return FileAccess.file_exists(world.local_save.path) or FileAccess.file_exists(world.local_save.path+".bak")

func _set_menu(state: String, title: String, description: String) -> void:
	menu_state = state
	public_map.hide()
	world.hud_layer.hide()
	world.refresh_navigation_marker()
	if world.touch_mode():
		world.touch_controls.reset()
	get_tree().paused = true
	overlay.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	heading.text = language.label(title)
	detail.text = language.label(description)
	_clear_buttons()

func show_title(note: String = "") -> void:
	footer.text = "FOXEY GAMES  /  "+language.label("Personal world").to_upper()+"  /  "+str(ProjectSettings.get_setting("application/config/version"))
	title_camera.make_current()
	_set_menu("title","Personal world",note if not note.is_empty() else "Your world. Your choices. Your story.")
	_button("Continue",request_continue,not has_save())
	_button("New game",start_new)
	_button("Save transfer",func(): show_save_transfer("title"))
	_button("Settings",func(): show_settings("title"))
	_button("Quit",func(): get_tree().quit())

func start_new() -> void:
	# Do not delete or overwrite old data on starting a new session.
	save_authorized = not has_save()
	autosave_elapsed = 0.0
	resume_game()

func request_continue() -> void:
	if not has_save():
		show_title("No saved world found.")
		return
	pending_load = true
	load_frames = 3
	menu_state = "loading"
	heading.text = language.label("Loading personal world")
	detail.text = language.label("Checking the saved location...")
	_clear_buttons()
	get_tree().paused = false

func resume_game() -> void:
	menu_state = "playing"
	world.refresh_hud()
	world.hud_layer.show()
	world.refresh_navigation_marker()
	if world.player.driving:
		if world.car.cockpit_view:
			world.car.driver_camera.make_current()
		else:
			world.car.camera.make_current()
	else:
		world.player._apply_camera()
	overlay.hide()
	get_tree().paused = false
	if DisplayServer.get_name()!="headless" and not DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func pause_game() -> void:
	if menu_state!="playing":
		return
	if world.touch_mode():
		world.touch_controls.reset()
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.car.drive_axis = Vector2.ZERO
	world.car.brake = false
	world.car.handbrake = false
	world.move_finger = -1
	world.look_finger = -1
	_show_pause()

func _show_pause(note: String = "") -> void:
	var text := "Simulation paused. Your world is safe."
	if not save_authorized:
		text = "Existing save protected. Saving this new world requires confirmation."
	_set_menu("pause","Paused",note if not note.is_empty() else text)
	_button("Resume",resume_game)
	_button("Save world",request_manual_save)
	_button("Load saved world",request_continue,not has_save())
	_button("Save transfer",func(): show_save_transfer("pause"))
	_button("Autosave: "+("On" if autosave_enabled else "Off"),func():
		autosave_enabled = not autosave_enabled
		_show_pause())
	_button("Journal",show_journal)
	_button("Inventory",show_inventory)
	_button("Settings",func(): show_settings("pause"))
	_button("Return to title",confirm_title)

func show_save_transfer(from: String = "title", note: String = "") -> void:
	transfer_return = from
	_set_menu("save_transfer","Save transfer",note if not note.is_empty() else "Export the last saved world. Import from the title menu.")
	_button("Export save code",show_export_code,not has_save())
	_button("Import save code",show_import_code,from!="title")
	_button("Back",_leave_transfer)

func _code_field(value: String, editable: bool) -> TextEdit:
	var field := TextEdit.new()
	field.custom_minimum_size = Vector2(380,126)
	field.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	field.editable = editable
	field.text = value
	buttons.add_child(field)
	transfer_field = field
	return field

func show_export_code() -> void:
	if menu_state!="save_transfer":
		return
	var code: String = world.local_save.export_portable(world)
	if code.is_empty():
		show_save_transfer(transfer_return,world.local_save.message)
		return
	_set_menu("save_export","Export save code","Copy the entire code to a private text file. It contains the last saved world.")
	_code_field(code,false)
	_button("Copy code",func():
		DisplayServer.clipboard_set(code)
		detail.text = language.label("Save code copied"))
	_button("Back",func(): show_save_transfer(transfer_return))

func show_import_code() -> void:
	if menu_state!="save_transfer" or transfer_return!="title":
		return
	_set_menu("save_import","Import save code","Paste a complete save code. The current save is not replaced until you confirm.")
	var field := _code_field("",true)
	field.placeholder_text = language.label("Paste save code here")
	_button("Paste code",func():
		var clip := DisplayServer.clipboard_get()
		if clip.length()<=world.local_save.MAX_PORTABLE_CHARS:
			field.text = clip
		else:
			detail.text = language.label("Invalid or damaged save code"))
	_button("Check save code",func(): confirm_import_code(field.text))
	_button("Back",func(): show_save_transfer("title"))

func confirm_import_code(code: String) -> bool:
	if menu_state!="save_import" or transfer_return!="title":
		return false
	var decoded: Dictionary = world.local_save.decode_portable(code,world)
	if decoded.is_empty():
		detail.text = language.label("Invalid or damaged save code")
		return false
	_set_menu("confirm_import","Replace saved world?","This will replace the previous personal world. The previous valid snapshot is retained as a backup.")
	_button("Import and replace",func(): request_import_code(code))
	_button("Cancel",func(): show_save_transfer("title"))
	return true

func request_import_code(code: String) -> bool:
	if menu_state!="confirm_import" or transfer_return!="title" or world.local_save.decode_portable(code,world).is_empty():
		return false
	pending_import_code = code
	import_frames = 3
	_set_menu("importing","Import save code","Checking the saved location...")
	# Allow physics bodies to synchronize, like Continue, before spatial validation.
	get_tree().paused = false
	return true

func _leave_transfer() -> void:
	if transfer_return=="pause":
		_show_pause()
	else:
		show_title()

func _inventory_text() -> String:
	var lines: Array[String] = ["%s: $%d" % [language.label("Wallet"),world.economy.cash]]
	for id in world.economy.CATALOG:
		var amount: int = int(world.economy.inventory.get(id,0))
		if amount>0:
			lines.append("%s × %d" % [language.label(world.economy.CATALOG[id].label),amount])
	if lines.size()==1:
		lines.append(language.label("Inventory empty"))
	if world.economy.delivery_active:
		lines.append(language.label("Delivery")+": "+language.label(world.economy.delivery_label()))
		lines.append(language.label("Parcel in trunk" if world.economy.parcel_in_trunk else "Parcel carried"))
	if world.economy.farm_step>0:
		lines.append(world.farm_progress_text())
	return "\n".join(lines)

func show_inventory(note: String = "") -> void:
	_set_menu("inventory","Inventory",_inventory_text()+("\n"+language.label(note) if not note.is_empty() else ""))
	for key in world.economy.CATALOG:
		var id: String = key
		if world.economy.can_use(id):
			_button(language.label("Use")+" "+language.label(world.economy.CATALOG[id].label),func(): use_supply(id),world.player.driving)
	if world.economy.delivery_active:
		_button("Abandon delivery",confirm_abandon_delivery)
	if world.economy.farm_step>0:
		_button("Abandon farm shift",confirm_abandon_farm)
	if world.economy.cleanup_active:
		_button("Abandon cleanup",confirm_abandon_cleanup)
	if world.economy.taxi_stage>0:
		_button("Cancel taxi trip",confirm_cancel_taxi)
	_button("My vehicles",show_my_vehicles)
	_button("Work overview",show_work_overview)
	_button("Navigation",show_navigation)
	_button("Back",_show_pause)

func work_overview_text() -> String:
	var economy = world.economy
	var lines: Array[String] = ["%s: %d" % [language.label("Completed deliveries"),economy.deliveries_completed],"%s: %d" % [language.label("Completed farm shifts"),economy.farm_shifts],"%s: $%d" % [language.label("Wallet"),economy.cash],""]
	lines.insert(3,"%s: $%d" % [language.label("Recorded delivery earnings"),economy.recorded_delivery_earnings])
	lines.insert(4,"%s: $%d" % [language.label("Farm earnings"),economy.farm_shifts*economy.FARM_REWARD])
	if economy.recorded_delivery_count<economy.deliveries_completed:
		lines.insert(5,"%s: %d / %d" % [language.label("Deliveries with recorded earnings"),economy.recorded_delivery_count,economy.deliveries_completed])
	lines.insert(5,"%s: %d | $%d" % [language.label("Completed cleanup shifts"),economy.cleanup_shifts,economy.cleanup_shifts*economy.CLEANUP_REWARD])
	lines.insert(6,"%s: %d | $%d" % [language.label("Completed taxi trips"),economy.taxi_trips,economy.taxi_earnings])
	lines.append("%s: %d | $%d" % [language.label("Completed time trials"),economy.races_completed,economy.races_completed*economy.RACE_REWARD])
	if economy.race_best_time>0.0:
		lines.append("%s: %.2f s" % [language.label("Personal best"),economy.race_best_time])
	lines.append("%s: %d | $%d" % [language.label("Completed city circuits"),economy.city_races_completed,economy.city_races_completed*economy.CITY_RACE_REWARD])
	if economy.city_race_best_time>0.0:
		lines.append("%s: %.2f s" % [language.label("City personal best"),economy.city_race_best_time])
	if economy.races_completed==0:
		lines.append(language.label("Complete a Pineway time trial to unlock City Circuit."))
	if economy.taxi_rated_trips>0:
		lines.insert(7,"%s: %.1f/5 ★" % [language.label("Taxi rating"),float(economy.taxi_stars_total)/economy.taxi_rated_trips])
	if economy.taxi_stage>0:
		lines.append(world.taxi_progress_text())
		if economy.taxi_stars()>0:
			lines.append("%s: %d/5 ★ | %s: $%d" % [language.label("Taxi rating"),economy.taxi_stars(),language.label("Clean ride bonus"),economy.taxi_bonus()])
		lines.append("%s: $%d" % [language.label("Expected reward"),economy.taxi_reward()])
	elif world.race_active:
		lines.append(world.race_hud())
	elif economy.cleanup_active:
		lines.append(world.cleanup_progress_text())
		lines.append("%s: $%d" % [language.label("Expected reward"),economy.CLEANUP_REWARD])
	elif economy.delivery_active:
		lines.append("%s: %s" % [language.label("Delivery"),language.label(economy.delivery_label())])
		lines.append("%s: $%d" % [language.label("Expected reward"),economy.delivery_reward()])
		lines.append(language.label("Parcel in trunk" if economy.parcel_in_trunk else "Parcel carried"))
		lines.append(world.delivery_navigation())
	elif economy.farm_step>0:
		lines.append(world.farm_progress_text())
		lines.append("%s: $%d" % [language.label("Expected reward"),economy.FARM_REWARD])
	else:
		lines.append(language.label("No active work"))
		lines.append(language.label("Find deliveries at Cedar Glen Market or farm work at Alder Farm."))
	return "\n".join(lines)

func show_work_overview() -> void:
	if not menu_state in ["inventory","work_overview","taxi_jobs"]:
		return
	_set_menu("work_overview","Work overview",work_overview_text())
	_button("Taxi jobs",show_taxi_jobs,not world.can_start_taxi("service_rest"))
	_button("Back",func(): show_inventory())

func show_taxi_jobs() -> void:
	if menu_state!="work_overview":
		return
	_set_menu("taxi_jobs","Taxi jobs","Choose a passenger route.")
	for key in world.economy.TAXI_JOBS:
		var id: String = key
		var job: Dictionary = world.economy.TAXI_JOBS[id]
		_button("%s → %s — $%d" % [language.label(job.pickup),language.label(job.dropoff),job.reward],func(): accept_taxi_trip(id),not world.can_start_taxi(id))
	_button("Back",show_work_overview)

func accept_taxi_trip(id: String = "rest_town") -> bool:
	if menu_state!="taxi_jobs" or not world.can_start_taxi(id) or not world.economy.start_taxi(id):
		return false
	world.reset_taxi_animation()
	world.refresh_taxi_passenger()
	show_work_overview()
	return true

func confirm_cancel_taxi() -> void:
	if menu_state!="inventory" or world.economy.taxi_stage==0:
		return
	_set_menu("confirm_taxi_cancel","Cancel taxi trip?","You will lose this shift's progress and receive no payment.")
	_button("Cancel taxi trip",cancel_taxi_trip)
	_button("Back",func(): show_inventory())

func cancel_taxi_trip() -> bool:
	if menu_state!="confirm_taxi_cancel":
		return false
	var cancelled: bool = world.economy.cancel_taxi()
	world.reset_taxi_animation()
	world.refresh_taxi_passenger()
	show_inventory()
	return cancelled

func show_navigation() -> void:
	if not menu_state in ["inventory","navigation","public_map"]:
		return
	_set_menu("navigation","Navigation","Choose a destination. Blue lines show mapped road approaches; the arrow points directly to the target.")
	for key in world.PUBLIC_DESTINATIONS:
		var id: String = key
		var destination: Dictionary = world.PUBLIC_DESTINATIONS[id]
		var label: String = world.public_destination_label(id)
		if id==world.suggested_place_id:
			label = language.label("NPC recommendation")+": "+label
		var suffix: String = language.label("Selected") if world.tracked_place_id==id else world.navigation_to(destination.point)
		_button("%s — %s" % [label,suffix],func(): select_destination(id),world.race_active or world.tracked_place_id==id)
	_button("Public map",show_public_map)
	_button(language.label("Minimap")+": "+language.label("On" if world.minimap_enabled else "Off"),toggle_minimap)
	if not world.tracked_place_id.is_empty() or world.custom_waypoint_active:
		_button("Clear destination",clear_destination,world.race_active)
	_button("Back",func(): show_inventory())

func toggle_minimap() -> void:
	if menu_state!="navigation":
		return
	world.minimap_enabled = not world.minimap_enabled
	world.refresh_minimap()
	show_navigation()

func show_public_map() -> void:
	if not menu_state in ["navigation","public_map"]:
		return
	var legend: Array[String] = []
	var index := 0
	for key in world.PUBLIC_DESTINATIONS:
		index += 1
		legend.append("%d %s" % [index,world.public_destination_label(key)])
	var origin: Vector3 = world.car.global_position if world.player.driving else world.player.global_position
	var note := language.label("White arrow: your position") if public_map.contains_world(origin) else language.label("You are outside this map area")
	var selection: String = world.race_navigation_hint() if world.race_active else world.tracked_place_navigation()
	if not world.race_active and selection.is_empty() and world.economy.taxi_stage>0 and world.manual_navigation_target().is_empty():
		selection = world.taxi_progress_text()
	_set_menu("public_map","Public map",note+"\n"+language.label("Race route: gold line and next checkpoint." if world.race_active else "Select a numbered destination or tap the map for a custom waypoint.")+"\n"+" | ".join(legend)+("\n"+selection if not selection.is_empty() else ""))
	public_map.show()
	public_map.queue_redraw()
	_button("Resume" if world.race_active else "Start navigation",resume_game,not world.race_active and world.tracked_place_id.is_empty() and not world.custom_waypoint_active and world.economy.taxi_stage==0)
	_button("Back",show_navigation)

func select_map_waypoint(point: Vector2) -> bool:
	if menu_state!="public_map" or world.race_active or not world.track_custom_waypoint(point):
		return false
	show_public_map()
	return true

func select_map_destination(id: String) -> bool:
	if menu_state!="public_map" or world.race_active or not world.PUBLIC_DESTINATIONS.has(id):
		return false
	if world.tracked_place_id==id:
		return true
	if not world.track_place(id):
		return false
	show_public_map()
	return true

func select_destination(id: String) -> bool:
	if menu_state!="navigation" or world.race_active or not world.track_place(id):
		return false
	resume_game()
	return true

func clear_destination() -> void:
	if menu_state!="navigation" or world.race_active:
		return
	world.clear_place_navigation()
	show_navigation()

func show_my_vehicles() -> void:
	if not menu_state in ["inventory","my_vehicles"]:
		return
	var lines: Array[String] = []
	for key in world.fleet:
		var id: String = key
		if not bool(world.owned_vehicles.get(id,false)):
			continue
		var owned = world.fleet[id]
		var status := language.label("Driving" if owned.occupied else ("Tracked vehicle" if world.tracked_vehicle_id==id else "Parked"))
		lines.append("%s — %s\n%s: %d%% | %s: %d%% | %s" % [owned.profile_label(),status,language.label("Fuel"),ceili(owned.fuel),language.label("Condition"),ceili(owned.condition),world.navigation_to(owned.global_position)])
	_set_menu("my_vehicles","My vehicles","\n\n".join(lines))
	for key in world.fleet:
		var id: String = key
		if bool(world.owned_vehicles.get(id,false)):
			_button("%s: %s" % [language.label("Track vehicle"),world.fleet[id].profile_label()],func(): select_tracked_vehicle(id),world.race_active or not world.can_track_vehicle(id))
	if not world.tracked_vehicle_id.is_empty():
		_button("Clear vehicle tracking",clear_vehicle_tracking,world.race_active)
	_button("Back",func(): show_inventory())

func select_tracked_vehicle(id: String) -> bool:
	if menu_state!="my_vehicles" or world.race_active or not world.track_vehicle(id):
		return false
	resume_game()
	return true

func clear_vehicle_tracking() -> void:
	if menu_state!="my_vehicles" or world.race_active:
		return
	world.tracked_vehicle_id = ""
	show_my_vehicles()

func confirm_abandon_cleanup() -> void:
	if menu_state!="inventory" or not world.economy.cleanup_active:
		return
	_set_menu("confirm_cleanup_cancel","Abandon cleanup?","You will lose this shift's progress and receive no payment.")
	_button("Abandon cleanup",abandon_cleanup)
	_button("Cancel",func(): show_inventory())

func abandon_cleanup() -> bool:
	if menu_state!="confirm_cleanup_cancel":
		return false
	var cancelled: bool = world.economy.cancel_cleanup()
	world.country.refresh_cleanup_props(world.economy.cleanup_active,world.economy.cleanup_mask)
	show_inventory()
	return cancelled

func confirm_abandon_farm() -> void:
	if menu_state!="inventory" or world.economy.farm_step==0:
		return
	_set_menu("confirm_farm_cancel","Abandon farm shift?","You will lose this shift's progress and receive no payment.")
	_button("Abandon farm shift",abandon_farm)
	_button("Cancel",func(): show_inventory())

func abandon_farm() -> bool:
	if menu_state!="confirm_farm_cancel":
		return false
	var cancelled: bool = world.economy.cancel_farm()
	show_inventory("Farm shift abandoned" if cancelled else "Item unavailable")
	return cancelled

func confirm_abandon_delivery() -> void:
	if menu_state!="inventory" or not world.economy.delivery_active:
		return
	_set_menu("confirm_delivery_cancel","Abandon delivery?","The parcel will be removed. You will receive no payment and can accept another job.")
	_button("Abandon delivery",abandon_delivery)
	_button("Cancel",func(): show_inventory())

func abandon_delivery() -> bool:
	if menu_state!="confirm_delivery_cancel":
		return false
	var cancelled: bool = world.economy.cancel_delivery()
	world.refresh_parcel_visual()
	show_inventory("Delivery abandoned" if cancelled else "Delivery unavailable")
	return cancelled

func use_supply(id: String) -> bool:
	var used: bool = world.use_inventory_item(id)
	show_inventory("Item used" if used else "Item unavailable")
	return used

func show_surrender() -> void:
	if menu_state!="playing" or not world.can_surrender():
		return
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.car.drive_axis = Vector2.ZERO
	world.move_finger = -1
	world.look_finger = -1
	_set_menu("confirm_surrender","Surrender to police?","%s: $%d\n%s" % [language.label("Fine"),world.surrender_fine(),language.label("Pay the fine and lose access to stolen vehicles. Owned vehicles remain yours.")])
	_button("Surrender",confirm_surrender)
	_button("Cancel",resume_game)

func confirm_surrender() -> bool:
	if menu_state!="confirm_surrender":
		return false
	var accepted: bool = world.surrender_to_police()
	resume_game()
	return accepted

func show_theft_confirmation(id: String) -> void:
	if menu_state!="playing" or id.is_empty() or world.nearby_sale_vehicle_id()!=id:
		return
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.move_finger = -1
	world.look_finger = -1
	_set_menu("confirm_theft","Take vehicle?",world.fleet[id].profile_label()+"\n"+language.label("Taking this car without buying it is a crime. You will be wanted and will not own it."))
	_button("Take vehicle",func(): confirm_theft(id))
	_button("Cancel",resume_game)

func confirm_theft(id: String) -> bool:
	if menu_state!="confirm_theft":
		return false
	var taken: bool = world.take_unowned_vehicle(id)
	resume_game()
	return taken

func show_dealership(note: String = "") -> void:
	if not menu_state in ["playing","dealership","confirm_vehicle_sale"] or not world.can_trade_at_dealership():
		return
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.move_finger = -1
	world.look_finger = -1
	pending_vehicle_sale = ""
	_set_menu("dealership","Pineway Auto Sales","%s: $%d\n%s" % [language.label("Wallet"),world.economy.cash,language.label("Buy vehicles or return owned cars to their original sales bays to sell.")]+("\n"+language.label(note) if not note.is_empty() else ""))
	for key in world.VEHICLE_PRICES:
		var id: String = key
		var label: String = world.fleet[id].profile_label()
		var price: int = world.VEHICLE_PRICES[id]
		var owned: bool = world.owned_vehicles[id]
		if owned:
			_button("%s: %s — $%d" % [language.label("Sell vehicle"),label,world.resale_quote(id)],func(): show_vehicle_sale(id),not world.can_sell_vehicle(id))
		else:
			_button("%s — $%d" % [label,price],func(): buy_vehicle(id),not world.can_purchase_vehicle(id))
	_button("Close shop",resume_game)

func show_vehicle_sale(id: String) -> void:
	if menu_state!="dealership" or not world.can_sell_vehicle(id):
		return
	pending_vehicle_sale = id
	_set_menu("confirm_vehicle_sale","Sell vehicle?","%s — $%d\n%s" % [world.fleet[id].profile_label(),world.resale_quote(id),language.label("You will lose access to this car until you buy it again. The car keeps its current condition and upgrades.")])
	_button("Confirm sale",func(): confirm_vehicle_sale(id))
	_button("Cancel",func(): show_dealership())

func confirm_vehicle_sale(id: String) -> bool:
	if menu_state!="confirm_vehicle_sale" or id!=pending_vehicle_sale:
		return false
	var sold: bool = world.sell_vehicle(id)
	show_dealership("Vehicle sold" if sold else "Sale unavailable")
	return sold

func buy_vehicle(id: String) -> bool:
	var bought: bool = world.purchase_vehicle(id)
	show_dealership("Vehicle purchased" if bought else "Purchase unavailable")
	return bought

func show_fuel_station(note: String = "") -> void:
	if not menu_state in ["playing","fuel_station","vehicle_profiles"] or not world.can_refuel():
		return
	world.car.drive_axis = Vector2.ZERO
	world.car.brake = false
	world.car.handbrake = false
	_set_menu("fuel_station","Pineway Service","%s: %d%% | %s: %d%%\n%s: $%d" % [language.label("Fuel"),ceili(world.car.fuel),language.label("Condition"),ceili(world.car.condition),language.label("Wallet"),world.economy.cash]+("\n"+language.label(note) if not note.is_empty() else ""))
	for choice in [25.0,100.0]:
		var amount: float = choice
		var price: int = world.fuel_quote(amount)
		var label: String = language.label("Add 25% fuel" if amount==25.0 else "Fill tank")
		_button("%s — $%d" % [label,price],func(): purchase_fuel(amount),price<=0 or world.economy.cash<price)
	var repair_price: int = world.repair_quote()
	_button("%s — $%d" % [language.label("Repair vehicle"),repair_price],purchase_repair,repair_price<=0 or world.economy.cash<repair_price)
	_button("Vehicle variants",show_vehicle_profiles)
	_button("Resume",resume_game)
	_button("Exit vehicle",func():
		resume_game()
		world.interact_vehicle())

func show_vehicle_profiles(note: String = "") -> void:
	if not menu_state in ["fuel_station","vehicle_profiles"] or not world.can_refuel():
		return
	_set_menu("vehicle_profiles","Vehicle variants",world.car.profile_label()+"\n"+language.label("Choose a chassis variant. Fuel, condition and cargo are retained.")+("\n"+language.label(note) if not note.is_empty() else ""))
	for key in world.car.VEHICLE_PROFILES:
		var id: String = key
		var profile: Dictionary = world.car.VEHICLE_PROFILES[id]
		_button("%s — %d km/h" % [profile.label,roundi(float(profile.speed)*3.6)],func(): select_vehicle_profile(id),id==world.car.vehicle_profile or not world.owns_vehicle_profile(id))
	_button("Back",func(): show_fuel_station())

func select_vehicle_profile(id: String) -> bool:
	var changed: bool = world.change_vehicle_profile(id)
	show_vehicle_profiles("Vehicle variant selected" if changed else "Item unavailable")
	return changed

func purchase_repair() -> bool:
	var repaired: bool = world.buy_vehicle_repair()
	show_fuel_station("Vehicle repaired" if repaired else "Repair unavailable")
	return repaired

func purchase_fuel(amount: float) -> bool:
	var bought: bool = world.buy_fuel(amount)
	show_fuel_station("Refuel complete" if bought else "Refuel unavailable")
	return bought

func show_race_start() -> void:
	if menu_state!="playing" or not world.can_start_race():
		return
	world.car.drive_axis = Vector2.ZERO
	world.car.brake = false
	world.car.handbrake = false
	var record := language.label("No record yet") if world.economy.race_best_time<=0.0 else "%.2f s" % world.economy.race_best_time
	_set_menu("race_start","Pineway Time Trial",language.label("Pass four checkpoints in 20 seconds. Reward: $35.")+"\n"+language.label("Personal best")+": "+record)
	_button("Start time trial",func():
		if world.start_race():
			resume_game())
	for key in world.DUEL_LEVELS:
		var id: String = key
		var reward: int = world.DUEL_LEVELS[id].reward
		_button("%s — $%d" % [language.label("Duel "+id),reward],func():
			if world.start_race(true,id):
				resume_game()
			else:
				detail.text = language.label("Duel unavailable"),world.economy.cash>world.economy.MAX_CASH-reward)
	_button("Cancel",resume_game)

func show_city_race_start() -> void:
	if menu_state!="playing" or not world.can_start_city_race():
		return
	world.car.drive_axis = Vector2.ZERO
	world.car.brake = false
	world.car.handbrake = false
	var record := language.label("No record yet") if world.economy.city_race_best_time<=0.0 else "%.2f s" % world.economy.city_race_best_time
	_set_menu("city_race_start","City Circuit",language.label("Pass nine checkpoints in 50 seconds. Reward: $65.")+"\n"+language.label("Personal best")+": "+record)
	_button("Start time trial",func():
		if world.start_race(false,"normal",true):
			resume_game())
	if world.economy.city_races_completed>0:
		detail.text += "\n"+(language.label("City duel time limit: %d s") % int(world.CITY_DUEL_LIMIT))
		for key in world.DUEL_LEVELS:
			var id: String = key
			var reward: int = world.DUEL_LEVELS[id].reward
			_button("%s — $%d" % [language.label("Duel "+id),reward],func():
				if world.start_race(true,id,true):
					resume_game()
				else:
					detail.text = language.label("Duel unavailable"),world.economy.cash>world.economy.MAX_CASH-reward)
	else:
		detail.text += "\n"+language.label("Complete a city solo circuit to unlock city duels.")
	_button("Cancel",resume_game)

func show_duel_results() -> void:
	if menu_state!="playing":
		return
	var rival_time := "%.2f s" % world.duel_result_rival_time if world.duel_result_rival_time>0.0 else language.label("Not finished")
	var description := language.label(world.race_result)+"\n"+language.label("Your time")+": %.2f s" % world.duel_result_time+"\n"+language.label("Rival time")+": "+rival_time+"\n"+language.label("Reward")+": $"+str(world.duel_result_reward)
	_set_menu("duel_results","City Duel" if world.duel_result_city else "Pineway Duel",description)
	_button("Resume",resume_game)

func show_workshop(note: String = "") -> void:
	if not menu_state in ["playing","workshop","workshop_paint","workshop_tuning","workshop_body"] or not world.can_use_workshop():
		return
	world.car.drive_axis = Vector2.ZERO
	world.car.brake = false
	world.car.handbrake = false
	_set_menu("workshop","Pineway Workshop",world.car.profile_label()+"\n"+"%s: %d%% | %s: %d%%\n%s: $%d" % [language.label("Condition"),ceili(world.car.condition),language.label("Fuel"),ceili(world.car.fuel),language.label("Wallet"),world.economy.cash]+("\n"+language.label(note) if not note.is_empty() else ""))
	var repair_price: int = world.repair_quote()
	_button("%s — $%d" % [language.label("Repair vehicle"),repair_price],repair_at_workshop,repair_price<=0 or world.economy.cash<repair_price)
	_button("Paint shop",show_workshop_paint)
	_button("Vehicle tuning",show_workshop_tuning)
	_button("Body customization",show_workshop_body)
	_button("Resume",resume_game)

func repair_at_workshop() -> bool:
	if menu_state!="workshop":
		return false
	var repaired: bool = world.buy_vehicle_repair()
	show_workshop("Vehicle repaired" if repaired else "Repair unavailable")
	return repaired

func show_workshop_paint(note: String = "") -> void:
	if not menu_state in ["workshop","workshop_paint"] or not world.can_use_workshop():
		return
	_set_menu("workshop_paint","Paint shop",world.car.profile_label()+"\n"+language.label("Wallet")+": $"+str(world.economy.cash)+("\n"+language.label(note) if not note.is_empty() else ""))
	for key in world.car.PAINT_COLORS:
		var id: String = key
		var selected: bool = id==world.car.paint_id
		var suffix := language.label("Selected") if selected else "$"+str(world.PAINT_PRICE)
		_button("%s — %s" % [language.label("Paint "+id),suffix],func(): buy_paint(id),selected or world.economy.cash<world.PAINT_PRICE)
	_button("Back",func(): show_workshop())

func buy_paint(id: String) -> bool:
	if menu_state!="workshop_paint":
		return false
	var bought: bool = world.buy_vehicle_paint(id)
	show_workshop_paint("Paint applied" if bought else "Purchase unavailable")
	return bought

func show_workshop_tuning(note: String = "") -> void:
	if not menu_state in ["workshop","workshop_tuning"] or not world.can_use_workshop():
		return
	_set_menu("workshop_tuning","Vehicle tuning",world.car.profile_label()+"\n"+language.label("Wallet")+": $"+str(world.economy.cash)+" | "+str(roundi(world.car.profile_max_speed()*3.6))+" km/h\n"+language.label(note))
	if world.car.engine_upgrade:
		_button(language.label("Restore factory engine")+" — $0",restore_engine)
	else:
		_button("%s — $%d" % [language.label("Engine upgrade (+12% speed, +20% acceleration)"),world.ENGINE_PRICE],buy_engine,world.economy.cash<world.ENGINE_PRICE)
	if world.car.brake_upgrade:
		_button(language.label("Restore factory brakes")+" — $0",change_brakes)
	else:
		_button("%s — $%d" % [language.label("Sport brakes (+20% braking)"),world.BRAKE_PRICE],change_brakes,world.economy.cash<world.BRAKE_PRICE)
	for key in world.WHEEL_PRICES:
		var id: String = key
		var price: int = world.WHEEL_PRICES[id]
		var selected: bool = id==world.car.wheel_style
		var suffix := language.label("Selected") if selected else "$"+str(price)
		_button("%s — %s" % [language.label("Wheels "+id),suffix],func(): buy_wheels(id),selected or world.economy.cash<price)
	_button("Back",func(): show_workshop())

func buy_engine() -> bool:
	var bought: bool = world.buy_engine_upgrade()
	show_workshop_tuning("Upgrade installed" if bought else "Purchase unavailable")
	return bought

func restore_engine() -> bool:
	var restored: bool = world.restore_factory_engine()
	show_workshop_tuning("Factory engine restored" if restored else "Purchase unavailable")
	return restored

func change_brakes() -> bool:
	var changed: bool = world.toggle_vehicle_brakes()
	show_workshop_tuning(("Upgrade installed" if world.car.brake_upgrade else "Factory brakes restored") if changed else "Purchase unavailable")
	return changed

func buy_wheels(id: String) -> bool:
	var bought: bool = world.buy_vehicle_wheels(id)
	show_workshop_tuning("Upgrade installed" if bought else "Purchase unavailable")
	return bought

func show_workshop_body(note: String = "") -> void:
	if not menu_state in ["workshop","workshop_body"] or not world.can_use_workshop():
		return
	_set_menu("workshop_body","Body customization",world.car.profile_label()+"\n"+language.label("Wallet")+": $"+str(world.economy.cash)+"\n"+language.label(note))
	for key in world.BODY_PRICES:
		var id: String = key
		var installed: bool = world.car.body_upgrades[id]
		var price: int = world.BODY_PRICES[id]
		var action := language.label("Remove") if installed else language.label("Install")
		_button("%s: %s — $%d" % [action,language.label("Body "+id),0 if installed else price],func(): change_body_part(id),not installed and world.economy.cash<price)
	_button("Back",func(): show_workshop())

func change_body_part(id: String) -> bool:
	var changed: bool = world.toggle_vehicle_body_part(id)
	show_workshop_body("Body updated" if changed else "Purchase unavailable")
	return changed

func show_service_shop(note: String = "") -> void:
	if not world.can_trade_at_service_shop() or not menu_state in ["playing","service_shop"]:
		return
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.move_finger = -1
	world.look_finger = -1
	_set_menu("service_shop","Pineway Service Shop",_inventory_text()+("\n"+language.label(note) if not note.is_empty() else ""))
	for key in world.economy.CATALOG:
		var id: String = key
		var product: Dictionary = world.economy.CATALOG[id]
		_button("%s — $%d" % [language.label(product.label),product.price],func(): buy_service_item(id),not world.economy.can_buy(id))
	_button("%s — $%d" % [language.label("Coffee (20 s sprint boost)"),world.economy.COFFEE_PRICE],buy_service_coffee,not world.economy.can_buy_coffee())
	_button("Close shop",resume_game)

func buy_service_item(id: String) -> bool:
	if menu_state!="service_shop":
		return false
	var bought: bool = world.purchase_service_item(id)
	show_service_shop("Purchase complete" if bought else "Purchase unavailable")
	return bought

func buy_service_coffee() -> bool:
	if menu_state!="service_shop":
		return false
	var bought: bool = world.purchase_service_coffee()
	show_service_shop("Purchase complete" if bought else "Purchase unavailable")
	return bought

func show_market(note: String = "") -> void:
	if not world.can_trade_at_market() or not menu_state in ["playing","market","delivery_jobs"]:
		return
	world.player.touch_move = Vector2.ZERO
	world.player.touch_sprint = false
	world.player.jump_requested = false
	world.move_finger = -1
	world.look_finger = -1
	_set_menu("market","Cedar Glen Market",_inventory_text()+("\n"+language.label(note) if not note.is_empty() else ""))
	for key in world.economy.CATALOG:
		var id: String = key
		var product: Dictionary = world.economy.CATALOG[id]
		_button("%s — $%d" % [language.label(product.label),product.price],func(): buy_market(id),not world.economy.can_buy(id))
	_button("Delivery jobs",show_delivery_jobs,not world.economy.can_accept_delivery())
	_button("Close shop",resume_game)

func show_delivery_jobs() -> void:
	if not world.can_trade_at_market() or menu_state!="market":
		return
	_set_menu("delivery_jobs","Delivery jobs",language.label("Choose a destination."))
	for key in world.economy.DELIVERY_JOBS:
		var id: String = key
		var job: Dictionary = world.economy.DELIVERY_JOBS[id]
		_button("%s — $%d" % [language.label(job.label),job.reward],func(): accept_delivery(id),not world.economy.can_accept_delivery(id))
	_button("Back",func(): show_market())

func accept_delivery(id: String = "meadows") -> bool:
	var accepted: bool = world.accept_market_delivery(id)
	show_market("Delivery accepted" if accepted else "Delivery unavailable")
	return accepted

func buy_market(id: String) -> bool:
	if menu_state!="market":
		return false
	var bought: bool = world.purchase_market_item(id)
	show_market("Purchase complete" if bought else "Purchase unavailable")
	return bought

func show_journal(index: int = 0) -> void:
	var entries: Array[String] = world.country.journal_entries()
	if entries.is_empty():
		_set_menu("journal","Journal","No clues discovered yet.")
	else:
		var page := clampi(index,0,entries.size()-1)
		_set_menu("journal","Journal","%s %d / %d\n\n%s" % [language.label("Clue"),page+1,entries.size(),language.label(entries[page])])
		_button("Previous clue",func(): show_journal(page-1),page==0)
		_button("Next clue",func(): show_journal(page+1),page==entries.size()-1)
	_button("Back",_show_pause)

func request_manual_save() -> void:
	if not save_authorized and has_save():
		_set_menu("confirm_save","Replace saved world?","This will replace the previous personal world. The previous valid snapshot is retained as a backup.")
		_button("Replace and save",func(): 
			save_authorized = true
			world.save_request = 1
			resume_game())
		_button("Cancel",_show_pause)
		return
	save_authorized = true
	world.save_request = 1
	resume_game()

func confirm_title() -> void:
	_set_menu("confirm_title","Return to title?","Unsaved changes will be lost. Your existing save will remain untouched.")
	_button("Return to title",func():
		get_tree().paused = false
		get_tree().reload_current_scene())
	_button("Cancel",_show_pause)

func can_save() -> bool:
	return save_authorized or not has_save()

func _go_back() -> void:
	if menu_state=="playing":
		pause_game()
	elif menu_state=="pause":
		resume_game()
	elif menu_state=="device_settings":
		show_settings(settings_return)
	elif menu_state=="settings":
		_leave_settings()
	elif menu_state in ["market","service_shop","workshop","fuel_station","dealership","confirm_theft","confirm_surrender","race_start","city_race_start","duel_results"]:
		resume_game()
	elif menu_state=="confirm_vehicle_sale":
		show_dealership()
	elif menu_state in ["workshop_paint","workshop_tuning","workshop_body"]:
		show_workshop()
	elif menu_state=="vehicle_profiles":
		show_fuel_station()
	elif menu_state=="delivery_jobs":
		show_market()
	elif menu_state=="taxi_jobs":
		show_work_overview()
	elif menu_state=="public_map":
		show_navigation()
	elif menu_state in ["confirm_delivery_cancel","confirm_farm_cancel","confirm_cleanup_cancel","confirm_taxi_cancel","my_vehicles","navigation","work_overview"]:
		show_inventory()
	elif menu_state in ["save_export","save_import","confirm_import"]:
		show_save_transfer(transfer_return)
	elif menu_state=="save_transfer":
		_leave_transfer()
	elif menu_state in ["confirm_save","confirm_title","journal","inventory"]:
		_show_pause()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_ESCAPE:
		_go_back()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()
	elif what==NOTIFICATION_APPLICATION_PAUSED and OS.has_feature("android") and menu_state=="playing":
		pause_game()

func _physics_process(delta: float) -> void:
	if not pending_import_code.is_empty():
		import_frames -= 1
		if import_frames<=0:
			var code := pending_import_code
			pending_import_code = ""
			world.local_save.import_portable(code,world)
			save_authorized = false
			autosave_elapsed = 0.0
			show_title(world.local_save.message)
		return
	if pending_load:
		load_frames -= 1
		if load_frames<=0:
			pending_load = false
			if world.local_save.load_world(world):
				save_authorized = true
				autosave_elapsed = 0.0
				resume_game()
			else:
				_show_pause(world.local_save.message)
		return
	if menu_state!="playing" or startup_check or not autosave_enabled or not save_authorized:
		return
	autosave_elapsed += delta
	if autosave_elapsed>=AUTOSAVE_SECONDS:
		# Retry at a later safe point rather than forcing a save while driving.
		if not world.player.driving and world.player.is_on_floor() and absf(world.car.speed)<0.1 and world.local_save.save_world(world):
			autosave_elapsed = 0.0
			world.save_feedback = 5.0
		else:
			autosave_elapsed = AUTOSAVE_SECONDS-10.0

func show_settings(from: String = "title", note: String = "") -> void:
	settings_return = from
	_set_menu("settings","Settings",note if not note.is_empty() else "Choose interface language.")
	_button("English" + (" ✓" if language.locale=="en" else ""),func(): change_language("en"))
	_button("Čeština" + (" ✓" if language.locale=="cs" else ""),func(): change_language("cs"))
	_button("Graphics and controls",show_device_settings)
	_button("Back",_leave_settings)

func change_language(value: String) -> void:
	if not language.set_locale(value):
		show_settings(settings_return,"Settings could not be saved.")
		return
	footer.text = "FOXEY GAMES  /  "+language.label("Personal world").to_upper()+"  /  "+str(ProjectSettings.get_setting("application/config/version"))
	world.refresh_touch_labels()
	world.refresh_hud()
	show_settings(settings_return)

func _leave_settings() -> void:
	if settings_return=="pause":
		_show_pause()
	else:
		show_title()

func show_device_settings(note: String = "") -> void:
	_set_menu("device_settings","Graphics and controls",note if not note.is_empty() else "Changes apply immediately. Lower quality reduces visual detail, not world simulation.")
	var quality_name := language.label(device_settings.QUALITY_NAMES[device_settings.quality])
	var fps_name := str(device_settings.FPS_LIMITS[device_settings.fps_option]) if device_settings.fps_option!=2 else language.label("Unlimited")
	var sensitivity_name := language.label(device_settings.SENSITIVITY_NAMES[device_settings.sensitivity])
	_button(language.label("Quality")+": "+quality_name,func(): change_device_options((device_settings.quality+1)%3,device_settings.fps_option,device_settings.sensitivity))
	_button(language.label("FPS limit")+": "+fps_name,func(): change_device_options(device_settings.quality,(device_settings.fps_option+1)%3,device_settings.sensitivity))
	_button(language.label("Look sensitivity")+": "+sensitivity_name,func(): change_device_options(device_settings.quality,device_settings.fps_option,(device_settings.sensitivity+1)%3))
	_button("Restore defaults",func(): change_device_options(2,2,1))
	_button("Back",func(): show_settings(settings_return))

func change_device_options(q: int, f: int, s: int) -> void:
	if not device_settings.set_options(q,f,s):
		show_device_settings("Settings could not be saved.")
		return
	device_settings.apply(world)
	show_device_settings()
