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
var pending_load := false
var load_frames := 0
var startup_check := false
var journal_page := 0
var journal_return := "pause"
const WorldMapScript = preload("res://scripts/world_map.gd")
var world_map: WorldMapScript
var map_return := "pause"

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
	world_map = WorldMapScript.new()
	content.add_child(world_map)
	world_map.configure(world)
	world_map.hide()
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
	world_map.visible = state=="map"
	world.hud_layer.hide()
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
	world_map.hide()
	world_map.refresh()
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
	_button("Journal",func(): show_journal("pause"))
	_button("World map",func(): show_map("pause"))
	_button("Save world",request_manual_save)
	_button("Load saved world",request_continue,not has_save())
	_button("Autosave: "+("On" if autosave_enabled else "Off"),func():
		autosave_enabled = not autosave_enabled
		_show_pause())
	_button("Settings",func(): show_settings("pause"))
	_button("Return to title",confirm_title)

func show_map(from: String = "pause") -> void:
	map_return = from
	_set_menu("map","World map","")
	detail.text = language.label("Select a known location to set a waypoint.")+"\n"+language.label("Blue: player | Gold square: car")
	world_map.refresh()
	_button("Clear waypoint",world_map.clear_waypoint)
	_button("Back",_leave_map)

func _leave_map() -> void:
	if map_return=="playing":
		resume_game()
	else:
		_show_pause()

func journal_clues() -> Array[String]:
	var clues: Array[String] = []
	var country = world.country
	if country.ranger_note_found:
		clues.append(language.label(country.RANGER_NOTE_TEXT))
	if country.relay_note_found:
		clues.append(language.label(country.RELAY_TEXT))
	if country.post_note_found:
		clues.append(language.label(country.POST_TEXT))
	if country.transmitter_found:
		clues.append(language.label(country.TRANSMITTER_TEXT))
	return clues

func journal_objective() -> String:
	var country = world.country
	if country.transmitter_found:
		return "Investigate the coordinates (future chapter)"
	if country.post_note_found:
		return "Search the lower access near Shelter 07"
	if country.relay_note_found:
		return "Follow the southern road to the Southwood listening post"
	if country.ranger_note_found:
		return "Investigate Old Pine Relay south of the ranger station"
	return "Explore the Old Pine ranger station near Pineway Service"

func show_journal(from: String = "pause", page: int = 0) -> void:
	journal_return = from
	var clues := journal_clues()
	journal_page = clampi(page,0,maxi(0,clues.size()-1))
	_set_menu("journal","Journal","")
	var objective := language.label(journal_objective())
	detail.text = language.label("The silent signal")+"\n"+language.label("Clues found")+": %d / 4" % clues.size()+"\n\n"+language.label("Next objective")+": "+objective+"\n\n"
	if clues.is_empty():
		detail.text += language.label("No clues found yet.")
	else:
		detail.text += "%d / %d\n" % [journal_page+1,clues.size()]+clues[journal_page]
		_button("Previous clue",func(): show_journal(journal_return,journal_page-1),journal_page==0)
		_button("Next clue",func(): show_journal(journal_return,journal_page+1),journal_page>=clues.size()-1)
	_button("Back",_leave_journal)

func _leave_journal() -> void:
	if journal_return=="playing":
		resume_game()
	else:
		_show_pause()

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
	elif menu_state=="journal":
		_leave_journal()
	elif menu_state=="device_settings":
		show_settings(settings_return)
	elif menu_state=="settings":
		_leave_settings()
	elif menu_state in ["confirm_save","confirm_title"]:
		_show_pause()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_M:
		if menu_state=="playing":
			pause_game()
			show_map("playing")
		elif menu_state=="map":
			_leave_map()
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_J:
		if menu_state=="playing":
			pause_game()
			show_journal("playing")
		elif menu_state=="journal":
			_leave_journal()
		else:
			return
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
	elif what==NOTIFICATION_APPLICATION_PAUSED and OS.has_feature("android") and menu_state=="playing":
		pause_game()

func _physics_process(delta: float) -> void:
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
