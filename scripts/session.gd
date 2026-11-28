extends Node
## Session controls are always processed; the game world is pausable.
const WorldScene = preload("res://scenes/prototype.tscn")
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
var menu_shade: ColorRect
var menu_scroll: ScrollContainer
var loading_progress: ProgressBar
var overview_map: Control
var map_toolbar: HBoxContainer
var map_center_button: Button
var map_reset_button: Button
var map_return := "pause"
var menu_button_styles: Dictionary = {}
var pending_load := false
var mobile_suspended := false
var load_frames := 0
var startup_check := false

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
	menu_shade = ColorRect.new()
	menu_shade.color = Color(0.035,0.055,0.075,0.76)
	menu_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(menu_shade)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.025,0.04,0.06,0.16),Color(0.025,0.04,0.06,0.64)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.0,0.0)
	texture.fill_to = Vector2(0.0,1.0)
	texture.width = 4
	texture.height = 128
	var vignette := TextureRect.new()
	vignette.texture = texture
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(vignette)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,36)
	overlay.add_child(margin)
	menu_scroll = ScrollContainer.new()
	menu_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	menu_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	menu_scroll.follow_focus = true
	margin.add_child(menu_scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_scroll.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440,0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#14232e")
	style.border_color = Color("#405963")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.shadow_color = Color(0,0,0,0.28)
	style.shadow_size = 8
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
	var accent := ColorRect.new()
	accent.color = Color("#75b5ac")
	accent.custom_minimum_size = Vector2(0,3)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(accent)
	heading = Label.new()
	heading.add_theme_font_size_override("font_size",19)
	heading.add_theme_color_override("font_color",Color("#a8c9c8"))
	content.add_child(heading)
	detail = Label.new()
	detail.custom_minimum_size = Vector2(380,0)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(detail)
	loading_progress = ProgressBar.new()
	loading_progress.min_value = 0.0
	loading_progress.max_value = 3.0
	loading_progress.step = 1.0
	loading_progress.show_percentage = false
	loading_progress.custom_minimum_size = Vector2(0,8)
	loading_progress.add_theme_stylebox_override("background",_menu_style(Color("#233943"),Color("#233943")))
	loading_progress.add_theme_stylebox_override("fill",_menu_style(Color("#75b5ac"),Color("#75b5ac")))
	content.add_child(loading_progress)
	loading_progress.hide()
	map_toolbar = HBoxContainer.new()
	map_toolbar.add_theme_constant_override("separation",6)
	content.add_child(map_toolbar)
	map_toolbar.hide()
	overview_map = world.WorldMapScript.new()
	overview_map.name = "WorldMap"
	overview_map.configure(world,true)
	content.add_child(overview_map)
	overview_map.target_changed.connect(_refresh_map_description)
	overview_map.hide()
	buttons = VBoxContainer.new()
	buttons.add_theme_constant_override("separation",8)
	content.add_child(buttons)
	footer = Label.new()
	footer.text = "FOXEY GAMES  /  "+language.label("Alpha candidate").to_upper()+"  /  "+str(ProjectSettings.get_setting("application/config/version"))
	footer.add_theme_font_size_override("font_size",12)
	footer.add_theme_color_override("font_color",Color("#91a3aa"))
	content.add_child(footer)
	menu_button_styles = {
		"normal":_menu_style(Color("#203640"),Color("#3d5962")),
		"hover":_menu_style(Color("#2e4b54"),Color("#76aaa9")),
		"pressed":_menu_style(Color("#365c61"),Color("#a1cfc7")),
		"disabled":_menu_style(Color("#192a33"),Color("#2b3c44")),
		"focus":_menu_style(Color.TRANSPARENT,Color("#a1cfc7"))
	}
	menu_button_styles["focus"].draw_center = false
	_map_tool("−",func(): overview_map.zoom_at(0.8,overview_map.size*0.5))
	_map_tool("+",func(): overview_map.zoom_at(1.25,overview_map.size*0.5))
	map_center_button = _map_tool("Player",func(): overview_map.center_on_player())
	map_reset_button = _map_tool("Overview",func(): overview_map.reset_view())

func _map_tool(label: String, action: Callable) -> Button:
	var button := _button(label,action)
	button.reparent(map_toolbar,false)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",15)
	return button

func _menu_style(background: Color, outline: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = outline
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style

func _button(label: String, action: Callable, disabled: bool = false) -> Button:
	var button := Button.new()
	button.text = language.label(label)
	button.custom_minimum_size = Vector2(0,44)
	button.add_theme_font_size_override("font_size",18)
	button.add_theme_color_override("font_color",Color("#edf1ed"))
	button.add_theme_color_override("font_disabled_color",Color("#758992"))
	button.add_theme_color_override("font_hover_color",Color("#ffffff"))
	for state in menu_button_styles:
		button.add_theme_stylebox_override(state,menu_button_styles[state])
	button.disabled = disabled
	button.pressed.connect(action)
	buttons.add_child(button)
	return button

func _clear_buttons() -> void:
	for child in buttons.get_children():
		buttons.remove_child(child)
		child.queue_free()

func has_save() -> bool:
	return world.local_save.has_save_files()

func _set_menu(state: String, title: String, description: String) -> void:
	menu_state = state
	loading_progress.hide()
	overview_map.cancel_pointer()
	overview_map.hide()
	map_toolbar.hide()
	menu_scroll.scroll_vertical = 0
	menu_shade.color = Color(0.035,0.055,0.075,0.38 if state=="title" else 0.76)
	world.hud_layer.hide()
	world.player_statistics.reset_sample()
	if world.touch_mode():
		world.touch_controls.reset()
	get_tree().paused = true
	overlay.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	heading.text = language.label(title)
	detail.text = language.label(description)
	_clear_buttons()

func show_title(note: String = "") -> void:
	footer.text = "FOXEY GAMES  /  "+language.label("Alpha candidate").to_upper()+"  /  "+str(ProjectSettings.get_setting("application/config/version"))
	title_camera.make_current()
	_set_menu("title","Personal world",note if not note.is_empty() else "Your world. Your choices. Your story.")
	_button("Continue",request_continue,not has_save())
	_button("New game",start_new)
	_button("Settings",func(): show_settings("title"))
	_button("Quit",func(): get_tree().quit())

func start_new() -> void:
	# Do not delete or overwrite old data on starting a new session.
	world.clear_waypoint()
	save_authorized = not has_save()
	autosave_elapsed = 0.0
	resume_game()

# Title Continue has no current world to discard. In-game loads require confirmation.
func request_load_from_game() -> void:
	if mobile_suspended or menu_state not in ["playing","pause"]:
		return
	if not has_save():
		if menu_state=="playing":
			world.local_save.message = "No saved world found."
			world.save_feedback = 5.0
			world.refresh_hud()
		else:
			_show_pause("No saved world found.")
		return
	if menu_state=="playing":
		pause_game()
	_set_menu("confirm_load","Load saved world?","Unsaved changes will be lost. Load the last saved world?")
	_button("Load saved world",request_continue)
	_button("Cancel",_show_pause)

func request_continue() -> void:
	if not has_save():
		if menu_state=="title":
			show_title("No saved world found.")
		else:
			_show_pause("No saved world found.")
		return
	# A pending quick-save must not write over the selected snapshot during load.
	world.save_request = 0
	pending_load = true
	load_frames = 3
	_show_loading()
	get_tree().paused = false

func _show_loading() -> void:
	_set_menu("loading","Loading personal world","Checking the saved location...")
	loading_progress.value = 0.0
	loading_progress.show()

func resume_game() -> void:
	if mobile_suspended:
		return
	menu_state = "playing"
	loading_progress.hide()
	world.refresh_hud()
	world.hud_layer.show()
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
	_clear_gameplay_input()
	_show_pause()

func _clear_gameplay_input() -> void:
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
	world.interaction_requested = false
	world.greeting_requested = false

func _show_pause(note: String = "") -> void:
	var text := "Simulation paused. Your world is safe."
	if not save_authorized:
		text = "Existing save protected. Saving this new world requires confirmation."
	_set_menu("pause","Paused",note if not note.is_empty() else text)
	_button("Resume",resume_game)
	_button("Save world",request_manual_save)
	_button("Load saved world",request_load_from_game,not has_save())
	_button("Autosave: "+("On" if autosave_enabled else "Off"),func():
		autosave_enabled = not autosave_enabled
		_show_pause())
	_button("Journal",func(): show_journal(-1))
	_button("Map",func(): show_map("pause"))
	_button("Statistics",show_statistics)
	_button("Settings",func(): show_settings("pause"))
	_button("Return to title",confirm_title)

func show_statistics() -> void:
	var stats = world.player_statistics
	var lines: Array[String] = [
		language.label("Play time: %s") % stats.time_text(),
		language.label("On foot: %.2f km") % (stats.walking_metres/1000.0),
		language.label("Driving: %.2f km") % (stats.driving_metres/1000.0),
		language.label("Total distance: %.2f km") % ((stats.walking_metres+stats.driving_metres)/1000.0),
		"",
		language.label("Explored: %.1f%% (%d / %d)") % [world.map_exploration.percent(),world.map_exploration.visited.size(),world.map_exploration.TOTAL],
		language.label("Discovered locations: %d / %d") % [overview_map.discovered_markers().size(),overview_map.markers.size()],
		language.label("Story clues: %d / %d") % [world.country.journal_entries().size(),21]
	]
	_set_menu("statistics","Statistics","")
	detail.text = "\n".join(lines)
	_button("Back",_show_pause)

func show_map(from: String = "pause") -> void:
	map_return = from
	_set_menu("map","Map","Select a location on the map to set a destination.")
	map_center_button.text = language.label("Player")
	map_reset_button.text = language.label("Overview")
	map_toolbar.show()
	overview_map.show()
	_refresh_map_description()
	overview_map.queue_redraw()
	_button("Clear destination",func():
		world.clear_waypoint()
		_refresh_map_description()
		overview_map.queue_redraw())
	_button("Back",_leave_map)

func _refresh_map_description() -> void:
	detail.text = language.label("Select a location on the map to set a destination.")
	detail.text += "\n"+(language.label("Explored: %.1f%% (%d / %d)") % [world.map_exploration.percent(),world.map_exploration.visited.size(),world.map_exploration.TOTAL])
	if world.waypoint_active:
		detail.text += "\n"+(language.label("Destination: %d m") % roundi(world.waypoint_distance()))
		if world.road_navigation.route.size()>1:
			detail.text += " | "+(language.label("Road route: %d m") % roundi(world.road_navigation.route_length))

func _leave_map() -> void:
	if map_return=="playing":
		resume_game()
	else:
		_show_pause()

func show_journal(index: int = 0) -> void:
	var entries: Array[String] = world.country.journal_entries()
	if entries.is_empty():
		_set_menu("journal","Journal","No clues discovered yet.")
	else:
		var page := entries.size()-1 if index<0 else clampi(index,0,entries.size()-1)
		_set_menu("journal","Journal","%s %d / %d\n\n%s" % [language.label("Clue"),page+1,entries.size(),language.label(entries[page])])
		if world.country.meridian_activated:
			detail.text += "\n\n"+language.label("Current alpha story milestone reached. You can continue exploring.")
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
	elif menu_state=="map":
		_leave_map()
	elif menu_state=="device_settings":
		show_settings(settings_return)
	elif menu_state=="settings":
		_leave_settings()
	elif menu_state in ["confirm_save","confirm_load","confirm_title","journal","statistics"]:
		_show_pause()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_M:
		if menu_state=="playing":
			pause_game()
			show_map("playing")
		elif menu_state=="map":
			_leave_map()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_ESCAPE:
		_go_back()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()
	elif OS.has_feature("android"):
		if what==NOTIFICATION_APPLICATION_PAUSED:
			_set_mobile_suspended(true)
		elif what==NOTIFICATION_APPLICATION_RESUMED:
			_set_mobile_suspended(false)
		elif what==NOTIFICATION_APPLICATION_FOCUS_OUT:
			_interrupt_mobile_input()

func _interrupt_mobile_input() -> void:
	_clear_gameplay_input()
	overview_map.cancel_pointer()
	if menu_state=="playing":
		pause_game()

# No automatic resume of interrupted gameplay. A user-requested load
# may finish after foreground return, never while the app is suspended.
func _set_mobile_suspended(value: bool) -> void:
	mobile_suspended = value
	_interrupt_mobile_input()
	if pending_load:
		get_tree().paused = value

func _physics_process(delta: float) -> void:
	if mobile_suspended:
		return
	if pending_load:
		load_frames -= 1
		# Indicates the existing short preparation phase, not byte-level I/O progress.
		loading_progress.value = clampi(3-load_frames,0,3)
		if load_frames<=0:
			pending_load = false
			if world.local_save.load_world(world):
				save_authorized = true
				autosave_elapsed = 0.0
				world.save_feedback = 5.0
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
	footer.text = "FOXEY GAMES  /  "+language.label("Alpha candidate").to_upper()+"  /  "+str(ProjectSettings.get_setting("application/config/version"))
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
