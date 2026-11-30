extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var scene := load("res://scenes/prototype.tscn") as PackedScene
	if scene == null:
		quit(1)
		return
	var world := scene.instantiate()
	root.add_child(world)
	var player = world.get_node("Player")
	var folder := ProjectSettings.globalize_path("res://visual-capture")
	DirAccess.make_dir_recursive_absolute(folder)
	for i in range(90):
		await physics_frame
	if not await _save_frame(folder.path_join("01-third-person.png")):
		quit(1)
		return
	player.toggle_camera()
	player.rotation.y = -0.65
	if not await _save_frame(folder.path_join("02-first-person.png")):
		quit(1)
		return
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.global_position = Vector3(27, 14, 23)
	camera.look_at(Vector3(0, 1, -8))
	camera.make_current()
	if not await _save_frame(folder.path_join("03-overview.png")):
		quit(1)
		return
	player.toggle_camera()
	player.rotation.y = 0.0
	camera.global_position = player.global_position + Vector3(1.15, 1.35, -2.8)
	camera.look_at(player.global_position + Vector3(0, 0.92, 0))
	camera.make_current()
	if not await _save_frame(folder.path_join("04-character.png")):
		quit(1)
		return
	var car = world.get_node("TestCar")
	player.global_position = car.to_global(Vector3(-1.65, 0.05, 0))
	player.velocity = Vector3.ZERO
	for i in range(8):
		await physics_frame
	if not world.interact_vehicle():
		push_error("Vehicle capture entry failed")
		quit(1)
		return
	if not await _save_frame(folder.path_join("05-driving.png")):
		quit(1)
		return
	car.toggle_view()
	if not await _save_frame(folder.path_join("06-cockpit.png")):
		quit(1)
		return
	if not world.interact_vehicle():
		push_error("Pedestrian capture exit failed")
		quit(1)
		return
	var npc = world.pedestrians[0]
	player.global_position = npc.global_position + Vector3(1.3,0.04,0)
	player.velocity = Vector3.ZERO
	for i in range(3):
		await physics_frame
	if not world.greet_pedestrian():
		push_error("Pedestrian capture greeting failed")
		quit(1)
		return
	camera.global_position = npc.global_position + Vector3(3.0,1.8,-3.0)
	camera.look_at(npc.global_position+Vector3(0.5,0.9,0))
	camera.make_current()
	if not await _save_frame(folder.path_join("07-pedestrians.png")):
		quit(1)
		return
	npc.pause_remaining = 0.0
	if not world.greet_pedestrian() or not world.dialogue_panel.visible or not await _save_frame(folder.path_join("247-contextual-dialogue.png")):
		quit(1)
		return
	npc.greeting_count = 4
	npc.pause_remaining = 0.0
	if not world.greet_pedestrian() or world.suggested_place_id!="workshop" or not world.dialogue_label.text.contains(world.language.label("NPC recommendation")) or not await _save_frame(folder.path_join("248-npc-local-tip.png")):
		quit(1)
		return
	var traffic_car = world.traffic[1]
	camera.global_position = traffic_car.global_position + Vector3(7,4.2,-7)
	camera.look_at(traffic_car.global_position + Vector3(0,0.6,1.5))
	camera.make_current()
	if not await _save_frame(folder.path_join("08-traffic.png")):
		quit(1)
		return
	camera.global_position = Vector3(85,65,75)
	camera.look_at(Vector3(0,0,0))
	camera.fov = 78.0
	camera.make_current()
	if not await _save_frame(folder.path_join("09-road-network.png")):
		quit(1)
		return
	var street_post: Node3D = world.traffic_signs.street_posts["south_main"]
	camera.global_position = street_post.global_position+Vector3(4.5,2.7,-6.0)
	camera.look_at(street_post.global_position+Vector3(0,2.75,0))
	camera.fov = 48.0
	camera.make_current()
	if not await _save_frame(folder.path_join("257-street-name-post.png")):
		quit(1)
		return
	var warning_post: Node3D = world.traffic_signs.crossing_posts[0]
	camera.global_position = warning_post.global_position+Vector3(-3.2,1.9,6.0)
	camera.look_at(warning_post.global_position+Vector3(-0.5,1.5,-2.0))
	camera.fov = 55.0
	camera.make_current()
	if not await _save_frame(folder.path_join("258-crossing-warning.png")):
		quit(1)
		return
	# Actual infill neighborhood from each side street.
	camera.global_position = Vector3(38,5.4,32)
	camera.look_at(Vector3(26.5,2.4,5))
	camera.fov = 70.0
	camera.make_current()
	if not await _save_frame(folder.path_join("260-east-residential-infill.png")):
		quit(1)
		return
	camera.global_position = Vector3(-38,5.4,-32)
	camera.look_at(Vector3(-26.5,2.4,-5))
	camera.make_current()
	if not await _save_frame(folder.path_join("261-west-residential-infill.png")):
		quit(1)
		return
	camera.global_position = Vector3(34,2.4,30)
	camera.look_at(Vector3(29.6,0.55,28))
	camera.fov = 58.0
	camera.make_current()
	if not await _save_frame(folder.path_join("262-residential-garden.png")):
		quit(1)
		return
	camera.global_position = Vector3(5.1,2.1,-22.0)
	camera.look_at(Vector3(8.75,0.6,-23.6))
	camera.fov = 58.0
	camera.make_current()
	if not await _save_frame(folder.path_join("263-main-street-gardens.png")):
		quit(1)
		return
	# Capture an actual AI-driven turn, using a deterministic initial placement.
	var turning_car = world.traffic[0]
	turning_car.reset_route_position(Vector3(2,0.02,-35.0))
	for i in range(175):
		await physics_frame
	camera.global_position = Vector3(12,9,-30)
	camera.look_at(Vector3(3,0.7,-40))
	camera.fov = 70.0
	camera.make_current()
	if not await _save_frame(folder.path_join("10-traffic-turn.png")):
		quit(1)
		return
	world.junction_control.owners.clear()
	world.traffic[0].reset_route_position(Vector3(2,0.02,-33.5))
	world.traffic[1].reset_route_position(Vector3(-11,0.02,-41))
	camera.global_position = Vector3(-13,6,-32)
	camera.look_at(Vector3(-2,1,-41))
	camera.fov = 70.0
	camera.make_current()
	if not await _save_frame(folder.path_join("11-junction-priority.png")):
		quit(1)
		return
	world.world_clock.running = false
	camera.global_position = Vector3(8,5,21)
	camera.look_at(Vector3(-2,1,-17))
	camera.fov = 70.0
	camera.make_current()
	for sample in [[world.world_clock.sunset_hour()-0.2,"12-sunset.png"],[0.0,"13-night.png"],[world.world_clock.sunrise_hour()+1.0,"14-sunrise.png"]]:
		world.world_clock.set_hour(float(sample[0]))
		if not await _save_frame(folder.path_join(str(sample[1]))):
			quit(1)
			return
	world.world_clock.set_hour(world.world_clock.sunset_hour()+1.3)
	camera.global_position = Vector3(3,3,28)
	camera.look_at(Vector3(-2,3,-20))
	camera.fov = 78.0
	camera.make_current()
	if not await _save_frame(folder.path_join("15-night-windows.png")):
		quit(1)
		return
	world.world_clock.set_hour(0.0)
	var night_car = world.traffic[0]
	night_car.reset_route_position(Vector3(40,0.02,4))
	camera.global_position = night_car.global_position+Vector3(-6,4,-8)
	camera.look_at(night_car.global_position+Vector3(0,1,4))
	camera.make_current()
	if not await _save_frame(folder.path_join("16-night-traffic.png")):
		quit(1)
		return
	world.weather.running = false
	world.weather.automatic = false
	world.world_clock.set_hour(12.0)
	camera.global_position = Vector3(3,3,28)
	camera.look_at(Vector3(-2,1,-20))
	camera.fov = 70.0
	camera.make_current()
	for sample in [["Overcast","17-overcast.png"],["Rain","18-rain.png"],["Fog","19-fog.png"],["Clear","20-after-rain.png"]]:
		world.weather.set_weather(str(sample[0]),true)
		if sample[0]=="Rain":
			world.weather.advance(40.0)
			world.weather._apply()
		for i in range(65):
			await physics_frame
		if not await _save_frame(folder.path_join(str(sample[1]))):
			quit(1)
			return
	world.weather.set_weather("Rain",true)
	world.weather.advance(40.0)
	world.weather._apply()
	var wet_car = world.traffic[0]
	wet_car.reset_route_position(Vector3(2,0.02,12))
	camera.global_position = Vector3(-3.5,2.4,2)
	camera.look_at(Vector3(2,0.8,12))
	camera.fov = 70.0
	camera.make_current()
	for i in range(90):
		await physics_frame
	if not await _save_frame(folder.path_join("21-windy-rain.png")):
		quit(1)
		return
	world.weather.set_weather("Clear",true)
	world.weather.wetness = 0.0
	world.weather._apply()
	camera.global_position = Vector3(59.0,1.4,22.0)
	camera.look_at(Vector3(66.0,2.1,3.0))
	camera.fov = 70.0
	camera.make_current()
	if not await _save_frame(folder.path_join("22-verge-grass.png")):
		quit(1)
		return
	world.weather.set_weather("Rain",true)
	world.weather.advance(40.0)
	world.weather._apply()
	for i in range(90):
		await physics_frame
	if not await _save_frame(folder.path_join("23-wind-vegetation.png")):
		quit(1)
		return
	world.climate.running = false
	world.weather.set_weather("Clear",true)
	world.weather.wetness = 0.0
	world.weather._apply()
	world.world_clock.set_hour(15.0)
	camera.global_position = Vector3(58.5,2.1,22.0)
	camera.look_at(Vector3(67.0,2.2,-4.0))
	camera.fov = 70.0
	camera.make_current()
	for sample in [[271,"24-spring.png"],[1,"25-summer.png"],[91,"26-autumn.png"],[181,"27-winter.png"]]:
		world.world_clock.day = int(sample[0])
		world.climate.refresh()
		if not await _save_frame(folder.path_join(str(sample[1]))):
			quit(1)
			return
	world.world_clock.day = 181
	world.world_clock.set_hour(10.0)
	world.weather.set_weather("Rain",true)
	world.climate.refresh()
	world.weather.advance(200.0)
	world.weather._apply()
	camera.global_position = Vector3(3,3,28)
	camera.look_at(Vector3(-2,1,-20))
	camera.fov = 70.0
	camera.make_current()
	for i in range(90):
		await physics_frame
	if not await _save_frame(folder.path_join("28-snowfall.png")):
		quit(1)
		return
	world.weather.set_weather("Clear",true)
	world.world_clock.set_hour(12.0)
	world.climate.refresh()
	world.weather._apply()
	camera.global_position = Vector3(58.5,2.1,22.0)
	camera.look_at(Vector3(67.0,2.2,-4.0))
	camera.make_current()
	if not await _save_frame(folder.path_join("29-snowy-woodland.png")):
		quit(1)
		return
	world.world_clock.day = 1
	world.world_clock.set_hour(15.0)
	world.climate.refresh()
	world.weather.advance(60.0)
	world.weather._apply()
	camera.global_position = Vector3(3,3,28)
	camera.look_at(Vector3(-2,1,-20))
	camera.make_current()
	if not await _save_frame(folder.path_join("30-thaw.png")):
		quit(1)
		return
	world.weather.set_weather("Clear",true)
	world.weather.snow_cover = 0.0
	world.weather.wetness = 0.0
	world.weather._apply()
	camera.global_position = Vector3(3,3,28)
	camera.look_at(Vector3(-2,1,-20))
	camera.fov = 70.0
	camera.make_current()
	for sample in [[1,"31-summer-evening.png"],[181,"32-winter-evening.png"]]:
		world.world_clock.day = int(sample[0])
		world.world_clock.set_hour(19.0)
		world.climate.refresh()
		if not await _save_frame(folder.path_join(str(sample[1]))):
			quit(1)
			return
	world.queue_free()
	await process_frame
	var session_scene := load("res://scenes/session.tscn") as PackedScene
	var session = session_scene.instantiate()
	root.add_child(session)
	session.world.local_save.path = "user://ryu_capture_unused_%d.json" % Time.get_ticks_usec()
	session.show_title()
	if not await _save_frame(folder.path_join("33-main-menu.png")):
		quit(1)
		return
	session.start_new()
	for i in range(30):
		await physics_frame
	session.pause_game()
	if not await _save_frame(folder.path_join("34-pause-menu.png")):
		quit(1)
		return
	session.language.set_locale("cs",false)
	session.show_title()
	if not await _save_frame(folder.path_join("35-czech-menu.png")):
		quit(1)
		return
	session.show_settings("title")
	if not await _save_frame(folder.path_join("36-language-settings.png")):
		quit(1)
		return
	session.show_device_settings()
	if not await _save_frame(folder.path_join("37-graphics-settings.png")):
		quit(1)
		return
	session.device_settings.set_options(0,2,1,false)
	session.device_settings.apply(session.world)
	session.start_new()
	var quality_camera := Camera3D.new()
	session.world.add_child(quality_camera)
	quality_camera.global_position = Vector3(3,3,28)
	quality_camera.look_at(Vector3(-2,1,-20))
	quality_camera.make_current()
	if not await _save_frame(folder.path_join("38-low-quality.png")):
		quit(1)
		return
	session.device_settings.set_options(2,2,1,false)
	session.device_settings.apply(session.world)
	if not await _save_frame(folder.path_join("39-high-quality.png")):
		quit(1)
		return
	session.world.build_touch_overlay()
	session.world.player._apply_camera()
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("40-mobile-walking.png")):
		quit(1)
		return
	session.world.player.set_driving(true)
	session.world.car.set_occupied(true)
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("41-mobile-driving.png")):
		quit(1)
		return
	session.world.car.set_occupied(false)
	session.world.player.set_driving(false)
	session.world.touch_controls.hide()
	session.world.hud_layer.hide()
	session.world.weather.set_weather("Clear",true)
	session.world.world_clock.set_hour(11.0)
	session.world.climate.refresh()
	quality_camera.global_position = Vector3(10,12,56)
	quality_camera.look_at(Vector3(0,1.5,120))
	quality_camera.make_current()
	if not await _save_frame(folder.path_join("42-country-road.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(3.0,3.8,66.0)
	quality_camera.look_at(Vector3(24,2.1,82))
	if not await _save_frame(folder.path_join("43-service-stop.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-3.5,9.0,120)
	quality_camera.look_at(Vector3(-32,1.8,82))
	if not await _save_frame(folder.path_join("44-alder-farm.png")):
		quit(1)
		return
	# Fixed viewpoint and clock for comparable low/high forest density renders.
	quality_camera.global_position = Vector3(12,5,131)
	quality_camera.look_at(Vector3(0,8,198))
	session.world.world_clock.set_hour(11.0)
	session.world.landscape.set_horizon_quality(0)
	if not await _save_frame(folder.path_join("45-horizon-low.png")):
		quit(1)
		return
	session.world.landscape.set_horizon_quality(2)
	if not await _save_frame(folder.path_join("46-horizon-high.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(40,2.1,100)
	quality_camera.look_at(Vector3(55,0.5,118))
	if not await _save_frame(folder.path_join("47-meadow-detail.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-12,2.4,74)
	quality_camera.look_at(Vector3(-37,0.5,77.4))
	if not await _save_frame(folder.path_join("48-farm-track.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(40,2.1,94)
	quality_camera.look_at(Vector3(50,0.8,102))
	if not await _save_frame(folder.path_join("49-meadow-mound.png")):
		quit(1)
		return
	var near_bark := session.world.landscape.get_node("bark_near") as MultiMeshInstance3D
	var tree_origin := near_bark.multimesh.get_instance_transform(1).origin
	quality_camera.global_position = Vector3(tree_origin.x-4.0,2.4,tree_origin.z+5.0)
	quality_camera.look_at(tree_origin+Vector3.UP*0.9)
	if not await _save_frame(folder.path_join("50-tree-closeup.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(tree_origin.x-2.4,1.3,tree_origin.z+2.6)
	quality_camera.look_at(Vector3(tree_origin.x,0.28,tree_origin.z))
	if not await _save_frame(folder.path_join("51-woodland-floor.png")):
		quit(1)
		return
	var fungi_batch := session.world.landscape.get_node("WoodlandMushrooms") as MultiMeshInstance3D
	var fungi_origin := fungi_batch.multimesh.get_instance_transform(3).origin
	quality_camera.global_position = fungi_origin+Vector3(-1.1,0.65,1.2)
	quality_camera.look_at(fungi_origin+Vector3.UP*0.1)
	if not await _save_frame(folder.path_join("52-woodland-mushrooms.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(44,2.8,120)
	quality_camera.look_at(Vector3(51,0.12,126))
	if not await _save_frame(folder.path_join("53-meadow-pond.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(45.0,0.95,123.0)
	quality_camera.look_at(Vector3(51.0,0.35,126.0))
	if not await _save_frame(folder.path_join("54-pond-shore.png")):
		quit(1)
		return
	# Actual shallow-water scene with a player and active surface ring.
	session.world.player.global_position = Vector3(51,-0.60,126)
	session.world.country.update_pond_ripples(0.0,session.world.player.global_position,true)
	quality_camera.global_position = Vector3(46,2.4,122)
	quality_camera.look_at(Vector3(51,0.3,126))
	if not await _save_frame(folder.path_join("55-pond-wading.png")):
		quit(1)
		return
	# Explicitly advance the existing splash event into its ballistic arc.
	session.world.country.update_pond_ripples(0.13,session.world.player.global_position,true)
	quality_camera.global_position = Vector3(49.2,0.65,124.8)
	quality_camera.look_at(Vector3(51,0.24,126))
	if not await _save_frame(folder.path_join("56-pond-splash.png")):
		quit(1)
		return
	var spray_batch := session.world.landscape.get_node("CanopyLeafSprays") as MultiMeshInstance3D
	var spray_origin := spray_batch.multimesh.get_instance_transform(1).origin
	quality_camera.global_position = spray_origin+Vector3(-1.0,-0.6,1.3)
	quality_camera.look_at(spray_origin)
	if not await _save_frame(folder.path_join("57-canopy-leaves.png")):
		quit(1)
		return
	var pine_batch := session.world.landscape.get_node("pine_near") as MultiMeshInstance3D
	var pine_origin := pine_batch.multimesh.get_instance_transform(0).origin
	quality_camera.global_position = pine_origin+Vector3(-4.0,-0.5,5.0)
	quality_camera.look_at(pine_origin+Vector3.UP*1.1)
	if not await _save_frame(folder.path_join("58-conifer-crown.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(12,5,131)
	quality_camera.look_at(Vector3(0,40,198))
	session.world.world_clock.set_cloud_quality(2)
	session.world.world_clock.cloud_dome.global_position = quality_camera.global_position
	session.world.world_clock.cloud_cover = 0.35
	session.world.world_clock.set_hour(12.0)
	if not await _save_frame(folder.path_join("59-clouds-day.png")):
		quit(1)
		return
	session.world.world_clock.cloud_cover = 0.48
	session.world.world_clock.set_hour(session.world.world_clock.sunset_hour()-0.20)
	if not await _save_frame(folder.path_join("60-clouds-twilight.png")):
		quit(1)
		return
	quality_camera.look_at(Vector3(0,8,198))
	session.world.world_clock.cloud_cover = 0.0
	session.world.world_clock.weather_fog = 0.0
	session.world.world_clock.set_hour(session.world.world_clock.sunrise_hour()+0.2)
	if not await _save_frame(folder.path_join("61-morning-mist.png")):
		quit(1)
		return
	var night_clock = session.world.world_clock
	night_clock.day = 1
	night_clock.cloud_cover = 0.0
	night_clock.set_hour(0.0)
	night_clock.celestial.global_position = quality_camera.global_position
	quality_camera.look_at(night_clock.moon.global_position)
	if not await _save_frame(folder.path_join("62-full-moon.png")):
		quit(1)
		return
	night_clock.day = 8
	night_clock.set_hour(0.0)
	quality_camera.look_at(night_clock.moon.global_position)
	if not await _save_frame(folder.path_join("63-quarter-moon.png")):
		quit(1)
		return
	quality_camera.look_at(Vector3(0,8,198))
	night_clock.set_hour(16.0)
	session.world.weather.automatic = false
	session.world.weather.set_air_temperature(20.0)
	session.world.weather.set_weather("Storm",true)
	session.world.weather.advance(23.0)
	if not await _save_frame(folder.path_join("64-storm-flash.png")):
		quit(1)
		return
	quality_camera.look_at(session.world.weather.lightning_bolt.global_position+Vector3.UP*55.0)
	if not await _save_frame(folder.path_join("65-branching-lightning.png")):
		quit(1)
		return
	session.world.weather.wetness = 1.0
	session.world.weather.set_weather("Overcast",true)
	night_clock.set_hour(12.0)
	quality_camera.global_position = Vector3(2.4,1.1,83)
	quality_camera.look_at(Vector3(1.2,0.01,95))
	if not await _save_frame(folder.path_join("66-wet-road-puddles.png")):
		quit(1)
		return
	var rain_car = session.world.car
	rain_car.global_position = Vector3(1.8,0.02,94)
	rain_car.rotation.y = 0.0
	rain_car.speed = 12.0
	rain_car.set_spray_quality(2)
	rain_car.set_road_conditions(1.0,0.0,0.0,"asphalt")
	rain_car.set_rain_visuals(1.0,8.0)
	quality_camera.global_position = rain_car.global_position+Vector3(3.0,1.9,4.0)
	quality_camera.look_at(rain_car.global_position+Vector3.UP*0.65)
	if not await _save_frame(folder.path_join("67-wet-vehicle.png")):
		quit(1)
		return
	rain_car.speed = 0.0
	rain_car.set_rain_visuals(1.0,0.25)
	rain_car.driver_camera.make_current()
	if not await _save_frame(folder.path_join("68-rainy-windshield.png")):
		quit(1)
		return
	rain_car.set_rain_visuals(0.0,90.0)
	rain_car.set_rain_visuals(0.0,0.1)
	quality_camera.make_current()
	session.world.weather.wetness = 0.0
	session.world.weather.set_weather("Clear",true)
	night_clock.set_hour(11.0)
	quality_camera.global_position = Vector3(40,2.4,79)
	quality_camera.look_at(Vector3(49,1.9,64))
	if not await _save_frame(folder.path_join("69-ranger-station.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(49,1.65,66.8)
	quality_camera.look_at(Vector3(48,1.0,61))
	if not await _save_frame(folder.path_join("70-ranger-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(46.4,1.48,62.2)
	quality_camera.look_at(Vector3(46,0.86,61.1))
	if not await _save_frame(folder.path_join("71-ranger-log.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(43,3.8,71)
	quality_camera.look_at(Vector3(50,4.2,81))
	if not await _save_frame(folder.path_join("72-old-pine-relay.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(51.5,3.25,84)
	quality_camera.look_at(Vector3(50,2.52,82))
	if not await _save_frame(folder.path_join("73-relay-panel.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(6,5.0,143)
	quality_camera.look_at(Vector3(24,2.0,180))
	if not await _save_frame(folder.path_join("74-southwood-overview.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(30,1.8,165)
	quality_camera.look_at(Vector3(31,1.2,182))
	if not await _save_frame(folder.path_join("75-southwood-trail.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(27,2.1,171)
	quality_camera.look_at(Vector3(30,1.7,180))
	if not await _save_frame(folder.path_join("76-listening-post.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(30,1.65,178.5)
	quality_camera.look_at(Vector3(30,1.1,182.1))
	if not await _save_frame(folder.path_join("77-receiver-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-21,2.4,166)
	quality_camera.look_at(Vector3(-24,1.4,174))
	if not await _save_frame(folder.path_join("78-southwood-shelter.png")):
		quit(1)
		return
	var shelter_player = session.world.player
	shelter_player.global_position = Vector3(-22,0.05,180)
	shelter_player.rotation.y = PI
	shelter_player.pitch = -0.12
	shelter_player.first_person = true
	shelter_player._apply_camera()
	if shelter_player.flashlight_on:
		shelter_player.toggle_flashlight()
	if not await _save_frame(folder.path_join("79-shelter-dark.png")):
		quit(1)
		return
	shelter_player.toggle_flashlight()
	if not await _save_frame(folder.path_join("80-shelter-flashlight.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-11,2.1,173)
	quality_camera.look_at(Vector3(-11,-1.0,182))
	if not await _save_frame(folder.path_join("81-cellar-entrance.png")):
		quit(1)
		return
	shelter_player.global_position = Vector3(-11,-2.95,186)
	shelter_player.rotation.y = PI
	shelter_player._apply_camera()
	if not await _save_frame(folder.path_join("82-cellar-interior.png")):
		quit(1)
		return
	shelter_player.global_position = Vector3(-11,-2.95,186.8)
	shelter_player.rotation.y = PI
	shelter_player.pitch = 0.0
	shelter_player._apply_camera()
	if not await _save_frame(folder.path_join("84-radio-room-closed.png")):
		quit(1)
		return
	session.world.country.open_cellar_door(Vector3(-11,-2.95,188),true)
	# Capture script pauses gameplay: advance the actual animation explicitly.
	session.world.country.advance_cellar_door(0.50)
	if not await _save_frame(folder.path_join("86-radio-room-opening.png")):
		quit(1)
		return
	session.world.country.advance_cellar_door(1.0)
	if not await _save_frame(folder.path_join("85-radio-room-open.png")):
		quit(1)
		return
	shelter_player.global_position = Vector3(-9,-2.95,190.6)
	shelter_player.rotation.y = PI
	shelter_player.pitch = -0.22
	shelter_player._apply_camera()
	session.world.country.read_cellar(shelter_player.global_position,true)
	if not await _save_frame(folder.path_join("83-cellar-transmitter.png")):
		quit(1)
		return
	if shelter_player.flashlight_on:
		shelter_player.toggle_flashlight()
	if not await _save_frame(folder.path_join("87-cellar-emergency-light.png")):
		quit(1)
		return
	if not shelter_player.flashlight_on:
		shelter_player.toggle_flashlight()
	shelter_player.global_position = Vector3(-8,-2.95,191)
	shelter_player.rotation.y = -PI/2.0
	shelter_player.pitch = 0.0
	shelter_player._apply_camera()
	if not await _save_frame(folder.path_join("90-secret-panel.png")):
		quit(1)
		return
	session.world.country.open_archive_panel(Vector3(-7,-2.95,191),true)
	if not await _save_frame(folder.path_join("88-hidden-corridor.png")):
		quit(1)
		return
	shelter_player.global_position = Vector3(7.5,-2.95,190.8)
	shelter_player.rotation.y = PI
	shelter_player.pitch = -0.22
	shelter_player._apply_camera()
	session.world.country.read_archive(shelter_player.global_position,true)
	if not await _save_frame(folder.path_join("89-underground-archive.png")):
		quit(1)
		return
	session.show_journal(0)
	if not await _save_frame(folder.path_join("91-story-journal.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	quality_camera.make_current()
	quality_camera.global_position = Vector3(14,9,204)
	quality_camera.look_at(Vector3(14,1.5,240))
	if not await _save_frame(folder.path_join("92-southwood-ridge.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(14,1.8,225)
	quality_camera.look_at(Vector3(14,1.4,245))
	if not await _save_frame(folder.path_join("93-ridge-trail.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(23,4.0,240)
	quality_camera.look_at(Vector3(32,3.0,246))
	if not await _save_frame(folder.path_join("94-southwood-lookout.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(30,3.2,246)
	quality_camera.look_at(Vector3(33,2.8,252))
	if not await _save_frame(folder.path_join("95-lookout-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-18,3.2,221)
	quality_camera.look_at(Vector3(-32,2.0,237))
	if not await _save_frame(folder.path_join("96-ridge-mixed-forest.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-18,1.2,230)
	quality_camera.look_at(Vector3(-23,0.9,235))
	if not await _save_frame(folder.path_join("97-ridge-understory.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-20,4.0,220)
	quality_camera.look_at(Vector3(-26,0.7,231))
	if not await _save_frame(folder.path_join("98-ridge-creek.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-20,2.6,230)
	quality_camera.look_at(Vector3(-30,1.1,230))
	if not await _save_frame(folder.path_join("99-creek-bridge.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-21,3.8,243)
	quality_camera.look_at(Vector3(-26,0.55,239))
	if not await _save_frame(folder.path_join("100-ridge-cascade.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-33,2.5,246)
	quality_camera.look_at(Vector3(-26,0.3,246))
	if not await _save_frame(folder.path_join("101-creek-pool.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-33,2.5,246)
	quality_camera.look_at(Vector3(-40,2.0,246))
	if not await _save_frame(folder.path_join("102-rock-shelter-entrance.png")):
		quit(1)
		return
	shelter_player.global_position = Vector3(-40,0.85,246)
	shelter_player.rotation.y = PI/2.0
	shelter_player.pitch = 0.0
	if not shelter_player.flashlight_on:
		shelter_player.toggle_flashlight()
	shelter_player._apply_camera()
	if not await _save_frame(folder.path_join("103-rock-shelter-interior.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(14,9,269)
	quality_camera.look_at(Vector3(14,0.8,299))
	if not await _save_frame(folder.path_join("104-abandoned-quarry.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(13,2.2,280)
	quality_camera.look_at(Vector3(24,1.4,286))
	if not await _save_frame(folder.path_join("105-quarry-weigh-station.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(14,5.4,285)
	quality_camera.look_at(Vector3(2,2.5,300))
	if not await _save_frame(folder.path_join("106-quarry-processing-hall.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(4,1.75,296)
	quality_camera.look_at(Vector3(-1,1.4,303))
	if not await _save_frame(folder.path_join("107-processing-hall-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(19,3.2,294)
	quality_camera.look_at(Vector3(26,2.2,306))
	if not await _save_frame(folder.path_join("108-quarry-conveyor.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-10,3.5,292)
	quality_camera.look_at(Vector3(-16,1.6,286))
	if not await _save_frame(folder.path_join("109-quarry-excavator.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(19,3.2,270)
	quality_camera.look_at(Vector3(25,1.4,274))
	if not await _save_frame(folder.path_join("110-quarry-dump-truck.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-1,2.2,279)
	quality_camera.look_at(Vector3(-7,1.4,281))
	if not await _save_frame(folder.path_join("111-quarry-crew-room.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(12,2.4,277)
	quality_camera.look_at(Vector3(3,1.5,281))
	if not await _save_frame(folder.path_join("112-quarry-office.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(4.5,1.8,281.5)
	quality_camera.look_at(Vector3(1,0.95,279))
	if not await _save_frame(folder.path_join("113-quarry-supervisor-log.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(0,3.8,262)
	quality_camera.look_at(Vector3(-12,1.6,268))
	if not await _save_frame(folder.path_join("114-old-pumping-station.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-8,1.8,269)
	quality_camera.look_at(Vector3(-16,1.1,268))
	if not await _save_frame(folder.path_join("115-pump-flooded-bay.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-8,1.7,267.4)
	quality_camera.look_at(Vector3(-9,1.0,265.25))
	if not await _save_frame(folder.path_join("116-pump-receiver.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(49,3.1,290)
	quality_camera.look_at(Vector3(49,-0.4,303))
	if not await _save_frame(folder.path_join("117-lower-quarry-access.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(49,-0.35,306)
	quality_camera.look_at(Vector3(49,-0.6,313))
	if not await _save_frame(folder.path_join("118-lower-quarry-interior.png")):
		quit(1)
		return
	shelter_player.global_position = Vector3(49,-1.95,307)
	shelter_player.rotation.y = PI
	shelter_player.pitch = 0.0
	if not shelter_player.flashlight_on:
		shelter_player.toggle_flashlight()
	shelter_player._apply_camera()
	if not await _save_frame(folder.path_join("119-lower-quarry-flashlight.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(55.8,-0.3,310)
	quality_camera.look_at(Vector3(66,-0.7,310))
	if not await _save_frame(folder.path_join("120-mine-gallery.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(63,-0.3,309)
	quality_camera.look_at(Vector3(59.5,-1.1,306.2))
	if not await _save_frame(folder.path_join("121-mine-ore-cart.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(66,-0.3,300.5)
	quality_camera.look_at(Vector3(68,-1.1,296.5))
	if not await _save_frame(folder.path_join("122-mine-inspection-room.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(66,-0.3,298.2)
	quality_camera.look_at(Vector3(66,-0.6,294.15))
	if not await _save_frame(folder.path_join("123-sealed-signal-door.png")):
		quit(1)
		return
	session.world.country.mine_report_found = true
	session.world.country.open_signal_door(Vector3(66,-1.95,295.3),true)
	session.world.country.advance_signal_door(0.55)
	if not await _save_frame(folder.path_join("126-signal-door-opening.png")):
		quit(1)
		return
	session.world.country.advance_signal_door(1.0)
	quality_camera.global_position = Vector3(66,-0.3,292.2)
	quality_camera.look_at(Vector3(65,-0.7,288))
	if not await _save_frame(folder.path_join("124-signal-installation.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(63.6,-0.3,286.5)
	quality_camera.look_at(Vector3(62,-1.0,285))
	if not await _save_frame(folder.path_join("125-signal-record.png")):
		quit(1)
		return
	session.world.country.read_signal_record(Vector3(62,-1.95,286.3),true)
	session.world.country.activate_signal(Vector3(67,-1.95,290.25),true)
	session.world.country.advance_signal_event(3.0)
	quality_camera.global_position = Vector3(68,-0.2,291)
	quality_camera.look_at(Vector3(65,-0.7,288))
	if not await _save_frame(folder.path_join("127-signal-event.png")):
		quit(1)
		return
	session.world.country.advance_signal_event(3.0)
	quality_camera.make_current()
	quality_camera.global_position = Vector3(14,10,321)
	quality_camera.look_at(Vector3(10,7,376))
	if not await _save_frame(folder.path_join("128-northstar-highlands.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(28,8.2,344)
	quality_camera.look_at(Vector3(12,6,368))
	if not await _save_frame(folder.path_join("129-mountain-road.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(35,12.8,393)
	quality_camera.look_at(Vector3(14,3,325))
	if not await _save_frame(folder.path_join("130-northstar-view.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(10,13,370)
	quality_camera.look_at(Vector3(28,12,389))
	if not await _save_frame(folder.path_join("131-northstar-observatory.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(34,12.8,370)
	quality_camera.look_at(Vector3(44,11.4,376))
	if not await _save_frame(folder.path_join("132-northstar-radio-dish.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-12,13,377)
	quality_camera.look_at(Vector3(-48,11,365))
	if not await _save_frame(folder.path_join("133-highland-conifers.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(28,10.05,385.5)
	quality_camera.look_at(Vector3(32.7,9.55,387.2))
	if not await _save_frame(folder.path_join("134-observatory-control-room.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(28,10.05,390.3)
	quality_camera.look_at(Vector3(23.2,9.5,392.2))
	if not await _save_frame(folder.path_join("135-observatory-lab.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(36.8,10.2,390)
	quality_camera.look_at(Vector3(43.0,9.2,387))
	if not await _save_frame(folder.path_join("136-observatory-terrace.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-76,14,353)
	quality_camera.look_at(Vector3(-120,12,372))
	if not await _save_frame(folder.path_join("137-western-ridge.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-116,16.5,384)
	quality_camera.look_at(Vector3(-128,19,379))
	if not await _save_frame(folder.path_join("138-western-relay-tower.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-127,13.0,373.2)
	quality_camera.look_at(Vector3(-129.4,12.55,371.5))
	if not await _save_frame(folder.path_join("139-western-relay-console.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-110,16,321)
	quality_camera.look_at(Vector3(-107,5,280))
	if not await _save_frame(folder.path_join("140-northern-valley.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-108,8,300)
	quality_camera.look_at(Vector3(-104,4,270))
	if not await _save_frame(folder.path_join("141-valley-track.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-96,10,318)
	quality_camera.look_at(Vector3(-62,3.4,314))
	if not await _save_frame(folder.path_join("142-valley-quarry-link.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-35,8,316)
	quality_camera.look_at(Vector3(12,1,314))
	if not await _save_frame(folder.path_join("143-quarry-link-road.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-115,7,280)
	quality_camera.look_at(Vector3(-126,5.8,286))
	if not await _save_frame(folder.path_join("144-valley-cabin.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-123,5.65,286)
	quality_camera.look_at(Vector3(-129,5.0,285))
	if not await _save_frame(folder.path_join("145-valley-cabin-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-105,6,275)
	quality_camera.look_at(Vector3(-114,3.8,269))
	if not await _save_frame(folder.path_join("146-valley-understory.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-106,7,277)
	quality_camera.look_at(Vector3(-94,4.1,273))
	if not await _save_frame(folder.path_join("147-valley-camp.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-94,5.1,274.2)
	quality_camera.look_at(Vector3(-94,4.0,276))
	if not await _save_frame(folder.path_join("148-valley-camp-log.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-112,10,244)
	quality_camera.look_at(Vector3(-126,4,222))
	if not await _save_frame(folder.path_join("149-waterworks-district.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-115,5.8,228)
	quality_camera.look_at(Vector3(-127,4.5,222))
	if not await _save_frame(folder.path_join("150-old-waterworks.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-122.4,4.0,222)
	quality_camera.look_at(Vector3(-131,3.7,222))
	if not await _save_frame(folder.path_join("151-waterworks-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-125,4.2,221.8)
	quality_camera.look_at(Vector3(-127.5,3.3,218.6))
	if not await _save_frame(folder.path_join("152-waterworks-pumps.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-100,9,184)
	quality_camera.look_at(Vector3(-124,1.2,164))
	if not await _save_frame(folder.path_join("153-northstar-reservoir.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-104,5.5,145)
	quality_camera.look_at(Vector3(-124,3,148))
	if not await _save_frame(folder.path_join("154-reservoir-dam.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-105,5.6,178)
	quality_camera.look_at(Vector3(-118,2.6,174))
	if not await _save_frame(folder.path_join("155-reservoir-pier.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-97,4.4,192)
	quality_camera.look_at(Vector3(-89,3.6,189))
	if not await _save_frame(folder.path_join("156-reservoir-service.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-91,3.9,189)
	quality_camera.look_at(Vector3(-86.4,3.4,189))
	if not await _save_frame(folder.path_join("157-reservoir-console.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-108,6.2,142)
	quality_camera.look_at(Vector3(-124,3.1,145))
	if not await _save_frame(folder.path_join("158-dam-equipment.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-117,6.6,138)
	quality_camera.look_at(Vector3(-124,3.8,133))
	if not await _save_frame(folder.path_join("159-dam-inspection-portal.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-124,3.9,132)
	quality_camera.look_at(Vector3(-124,3.4,112))
	if not await _save_frame(folder.path_join("160-dam-inspection-gallery.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-124,3.95,115)
	quality_camera.look_at(Vector3(-124,3.65,112))
	if not await _save_frame(folder.path_join("161-dam-access-gate.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-124,3.95,110)
	quality_camera.look_at(Vector3(-124,3.5,104.5))
	if not await _save_frame(folder.path_join("162-dam-access-chamber.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-119,3.5,107)
	quality_camera.look_at(Vector3(-109,0.0,107))
	if not await _save_frame(folder.path_join("163-research-access-ramp.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-107,0.15,107)
	quality_camera.look_at(Vector3(-101,-0.5,107))
	if not await _save_frame(folder.path_join("164-research-station.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-104.5,0.1,107)
	quality_camera.look_at(Vector3(-101.2,-0.2,107))
	if not await _save_frame(folder.path_join("165-research-console.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-104.2,0.3,106)
	quality_camera.look_at(Vector3(-101,-0.45,104.9))
	if not await _save_frame(folder.path_join("166-research-equipment.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-104,9,90)
	quality_camera.look_at(Vector3(-124,3.8,70))
	if not await _save_frame(folder.path_join("167-northstar-meadows.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-119,5.5,76)
	quality_camera.look_at(Vector3(-126,4.2,70))
	if not await _save_frame(folder.path_join("168-meadow-picnic.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-104,10,42)
	quality_camera.look_at(Vector3(-108,4,16))
	if not await _save_frame(folder.path_join("169-cedar-glen.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-111,4.7,17)
	quality_camera.look_at(Vector3(-125,4.4,12))
	if not await _save_frame(folder.path_join("170-cedar-residence.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-98,8,39)
	quality_camera.look_at(Vector3(-72,0.5,43))
	if not await _save_frame(folder.path_join("171-cedar-town-link.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-62,4.7,43)
	quality_camera.look_at(Vector3(-95,3.0,43))
	if not await _save_frame(folder.path_join("172-town-west-approach.png")):
		quit(1)
		return
	session.world.traffic[2].reset_route_position(Vector3(-102.5,2.47,24))
	session.world.traffic[2].show()
	quality_camera.global_position = Vector3(-96,6,27)
	quality_camera.look_at(Vector3(-103,3.3,23))
	if not await _save_frame(folder.path_join("173-cedar-traffic.png")):
		quit(1)
		return
	session.world.traffic[2].reset_route_position(Vector3(-87,0.8,44.5))
	quality_camera.global_position = Vector3(-78,5,39)
	quality_camera.look_at(Vector3(-88,1.8,44.5))
	if not await _save_frame(folder.path_join("174-cedar-traffic-slope.png")):
		quit(1)
		return
	session.world.pedestrians[4].global_position = Vector3(-113.5,2.45,18)
	session.world.pedestrians[5].global_position = Vector3(-96.5,2.45,22)
	quality_camera.global_position = Vector3(-109,4.4,21)
	quality_camera.look_at(Vector3(-113.5,3.3,18))
	if not await _save_frame(folder.path_join("175-cedar-resident-west.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-101,4.4,25)
	quality_camera.look_at(Vector3(-96.5,3.3,22))
	if not await _save_frame(folder.path_join("176-cedar-resident-east.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-96,5.3,25.6)
	quality_camera.look_at(Vector3(-92,4.0,23))
	if not await _save_frame(folder.path_join("177-cedar-market-exterior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-91,4.1,23)
	quality_camera.look_at(Vector3(-85.5,3.7,23))
	if not await _save_frame(folder.path_join("178-cedar-market-interior.png")):
		quit(1)
		return
	session.world.player.global_position = Vector3(-87.15,2.45,23)
	session.resume_game()
	session.show_market()
	if not await _save_frame(folder.path_join("179-cedar-market-menu.png")):
		quit(1)
		return
	session.buy_market("water")
	if not await _save_frame(folder.path_join("180-cedar-market-purchase.png")):
		quit(1)
		return
	session.accept_delivery()
	if not await _save_frame(folder.path_join("181-market-delivery-menu.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-118,5.6,74)
	quality_camera.look_at(Vector3(-121,4.4,72))
	if not await _save_frame(folder.path_join("182-market-parcel-drop.png")):
		quit(1)
		return
	session.world.player.global_position = Vector3(-120,3.85,70)
	session.world.player.rotation.y = 0.0
	session.world.player.first_person = false
	session.world.player._apply_camera()
	session.world.refresh_parcel_visual()
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-118.4,5.1,67.8)
	quality_camera.look_at(Vector3(-120,5.0,70))
	if not await _save_frame(folder.path_join("183-carried-parcel.png")):
		quit(1)
		return
	session.world.player.first_person = true
	session.world.player.pitch = -0.3
	session.world.player._apply_camera()
	if not await _save_frame(folder.path_join("184-first-person-parcel.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-114,5.5,225)
	quality_camera.look_at(session.world.country.delivery_point("waterworks")+Vector3(0,0.7,2))
	if not await _save_frame(folder.path_join("185-waterworks-parcel-drop.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-116,6.0,291)
	quality_camera.look_at(session.world.country.delivery_point("cabin")+Vector3(0,0.7,2))
	if not await _save_frame(folder.path_join("186-cabin-parcel-drop.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-15,3.7,79)
	quality_camera.look_at(Vector3(-21,1.3,76))
	if not await _save_frame(folder.path_join("187-alder-farm-work.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(8,4.6,72)
	quality_camera.look_at(Vector3(12.5,1.5,80))
	if not await _save_frame(folder.path_join("188-pineway-fuel-bays.png")):
		quit(1)
		return
	session.world.car.global_position = Vector3(10.4,0.02,80)
	session.world.car.rotation.y = 0.0
	session.world.car.speed = 0.0
	session.world.car.condition = 35.0
	session.world.car.set_occupied(true)
	session.world.player.set_driving(true)
	session.resume_game()
	session.show_fuel_station()
	if not await _save_frame(folder.path_join("189-pineway-service-menu.png")):
		quit(1)
		return
	session.world.owned_vehicles.sport = true
	session.world.owned_vehicles.trail = true
	session.show_vehicle_profiles()
	session.select_vehicle_profile("sport")
	if not await _save_frame(folder.path_join("190-vehicle-variants-menu.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	quality_camera.make_current()
	quality_camera.global_position = Vector3(6.8,3.8,75)
	quality_camera.look_at(Vector3(10.4,0.9,80))
	if not await _save_frame(folder.path_join("191-sport-vehicle.png")):
		quit(1)
		return
	session.world.car.set_vehicle_profile("trail")
	if not await _save_frame(folder.path_join("192-trail-vehicle.png")):
		quit(1)
		return
	session.world.car.set_occupied(false)
	session.world.player.set_driving(false)
	quality_camera.make_current()
	quality_camera.global_position = Vector3(26.0,5.5,62.5)
	quality_camera.look_at(Vector3(26.0,0.9,70.0))
	if not await _save_frame(folder.path_join("193-owned-vehicle-fleet.png")):
		quit(1)
		return
	session.world.owned_vehicles.sport = false
	session.world.owned_vehicles.trail = false
	session.world.player.global_position = session.world.country.DEALER_POINT+Vector3.UP*0.05
	session.world.economy.cash = 300
	session.resume_game()
	session.show_dealership()
	if not await _save_frame(folder.path_join("194-pineway-auto-sales.png")):
		quit(1)
		return
	session.resume_game()
	session.world.economy.cancel_delivery()
	session.world.economy.cancel_farm()
	session.world.refresh_parcel_visual()
	session.world.player.global_position = session.world.fleet.sport.to_global(Vector3(-1.65,0.05,0))
	session.world.player.velocity = Vector3.ZERO
	if not session.world.open_theft_confirmation():
		push_error("Theft capture could not open confirmation")
		quit(1)
		return
	if not await _save_frame(folder.path_join("195-vehicle-theft-confirmation.png")):
		quit(1)
		return
	if not session.confirm_theft("sport"):
		push_error("Theft capture could not enter stolen car")
		quit(1)
		return
	paused = true
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("196-wanted-driving.png")):
		quit(1)
		return
	session.world.update_police(0.0)
	if not session.world.police.pursuit_active:
		push_error("Police capture could not deploy unit")
		quit(1)
		return
	quality_camera.make_current()
	var police_at: Vector3 = session.world.police.global_position
	quality_camera.global_position = police_at+Vector3(5,3.8,5)
	quality_camera.look_at(police_at+Vector3.UP)
	session.world.police.update_beacons(0.1)
	if not await _save_frame(folder.path_join("197-pineway-police-red.png")):
		quit(1)
		return
	session.world.police.update_beacons(0.4)
	if not await _save_frame(folder.path_join("198-pineway-police-blue.png")):
		quit(1)
		return
	session.world.car.set_occupied(false)
	session.world.player.set_driving(false)
	session.world.player.global_position = police_at+Vector3(0,0.05,7.0)
	session.world.police.speed = 0.0
	session.resume_game()
	if not session.world.open_surrender():
		push_error("Surrender capture could not open confirmation")
		quit(1)
		return
	if not await _save_frame(folder.path_join("199-police-surrender.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.police.observe_target(session.world.player.global_position,true,1,0.0)
	session.world.advance_arrest(2.0)
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("200-police-arrest-countdown.png")):
		quit(1)
		return
	session.world.police.observe_target(Vector3(65,0.05,130),false,1,0.2)
	session.world.arrest_progress = 0.0
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("201-police-search-hud.png")):
		quit(1)
		return
	session.world.retire_police()
	quality_camera.make_current()
	quality_camera.global_position = Vector3(6,5.2,92)
	quality_camera.look_at(Vector3(18,1.8,100))
	if not await _save_frame(folder.path_join("202-pineway-police-station.png")):
		quit(1)
		return
	session.world.player.global_position = Vector3(2,0.05,12)
	session.world.wanted_level = 2
	session.world.wanted_remaining = 90.0
	session.world.update_police(0.0)
	if not session.world.city_police.pursuit_active:
		push_error("City police capture could not deploy unit")
		quit(1)
		return
	var city_at: Vector3 = session.world.city_police.global_position
	quality_camera.global_position = city_at+Vector3(5,3.8,5)
	quality_camera.look_at(city_at+Vector3.UP)
	session.world.city_police.update_beacons(0.1)
	if not await _save_frame(folder.path_join("203-city-police-response.png")):
		quit(1)
		return
	var city_officer = session.world.officers[1]
	session.world.city_police.speed = 0.0
	if not session.world.deploy_officer(city_officer,city_at+Vector3(0,0.05,7.0)):
		push_error("Officer capture could not deploy")
		quit(1)
		return
	var officer_at: Vector3 = city_officer.global_position
	quality_camera.global_position = officer_at+Vector3(3,2.1,3)
	quality_camera.look_at(officer_at+Vector3(0,0.95,0))
	if not await _save_frame(folder.path_join("204-uniformed-police-officer.png")):
		quit(1)
		return
	var navigation_fixture = load("res://scripts/pedestrian.gd").new()
	navigation_fixture.position = Vector3(0,0.05,110)
	navigation_fixture.route.assign([Vector3(0,0.05,110),Vector3(0,0.05,118)])
	session.world.add_child(navigation_fixture)
	var navigation_wall := StaticBody3D.new()
	navigation_wall.collision_layer = 1
	navigation_wall.position = Vector3(0,0.8,112)
	var navigation_box := BoxMesh.new()
	navigation_box.size = Vector3(1,1.6,0.6)
	var navigation_mesh := MeshInstance3D.new()
	navigation_mesh.mesh = navigation_box
	navigation_wall.add_child(navigation_mesh)
	var navigation_collider := CollisionShape3D.new()
	var navigation_shape := BoxShape3D.new()
	navigation_shape.size = navigation_box.size
	navigation_collider.shape = navigation_shape
	navigation_wall.add_child(navigation_collider)
	session.world.add_child(navigation_wall)
	paused = false
	await physics_frame
	await physics_frame
	quality_camera.make_current()
	quality_camera.global_position = Vector3(4,4.0,108)
	quality_camera.look_at(Vector3(0,0.8,112))
	if not await _save_frame(folder.path_join("205-npc-obstacle-navigation.png")):
		quit(1)
		return
	paused = true
	session.world.retire_police()
	var resident_at: Vector3 = session.world.pedestrians[7].global_position
	quality_camera.global_position = resident_at+Vector3(4,2.8,5)
	quality_camera.look_at(resident_at+Vector3.UP)
	if not await _save_frame(folder.path_join("206-outer-street-resident.png")):
		quit(1)
		return
	var jogger_at: Vector3 = session.world.pedestrians[11].global_position
	quality_camera.global_position = jogger_at+Vector3(3,2.2,-4)
	quality_camera.look_at(jogger_at+Vector3.UP)
	if not await _save_frame(folder.path_join("207-urban-jogger.png")):
		quit(1)
		return
	session.show_title()
	session.show_save_transfer("title")
	session.show_import_code()
	if not await _save_frame(folder.path_join("208-portable-save-import.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	quality_camera.make_current()
	quality_camera.global_position = Vector3(27,2.5,79.2)
	quality_camera.look_at(Vector3(27,1.15,84.4))
	if not await _save_frame(folder.path_join("209-pineway-service-interior.png")):
		quit(1)
		return
	session.world.player.global_position = Vector3(27,0.05,83)
	session.world.player.velocity = Vector3.ZERO
	session.world.economy.sprint_bonus_remaining = 0.0
	if not session.world.open_service_shop():
		push_error("Pineway service shop capture could not open menu")
		quit(1)
		return
	if not await _save_frame(folder.path_join("210-pineway-service-shop.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	quality_camera.make_current()
	quality_camera.global_position = Vector3(26.0,1.8,82.5)
	quality_camera.look_at(Vector3(27,1.35,85.38))
	if not await _save_frame(folder.path_join("211-pineway-service-clerk.png")):
		quit(1)
		return
	# Isolate the workshop scenario from the earlier stolen-car/police captures.
	session.world.car.set_occupied(false)
	session.world.player.set_driving(false)
	session.world.active_vehicle_id = "starter"
	session.world.car = session.world.fleet.starter
	session.world.wanted_level = 0
	session.world.wanted_remaining = 0.0
	session.world.car.global_position = Vector3(44,0.02,90.5)
	session.world.car.rotation.y = 0.0
	session.world.car.speed = 0.0
	session.world.car.set_paint("red")
	quality_camera.global_position = Vector3(44,2.7,85.0)
	quality_camera.look_at(Vector3(44,0.8,90.5))
	if not await _save_frame(folder.path_join("212-pineway-workshop.png")):
		quit(1)
		return
	session.world.car.set_wheel_style("sport")
	quality_camera.global_position = Vector3(40.9,1.3,88.5)
	quality_camera.look_at(Vector3(43.2,0.55,89.3))
	if not await _save_frame(folder.path_join("213-sport-wheel-detail.png")):
		quit(1)
		return
	for id in session.world.car.BODY_PARTS:
		session.world.car.set_body_part(id,true)
	quality_camera.global_position = Vector3(46.5,2.1,94.0)
	quality_camera.look_at(Vector3(44,0.85,90.5))
	if not await _save_frame(folder.path_join("214-custom-body-kit.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(45.8,1.8,88.0)
	quality_camera.look_at(Vector3(47,1.1,89.8))
	if not await _save_frame(folder.path_join("215-workshop-mechanic.png")):
		quit(1)
		return
	session.world.player.set_driving(true)
	session.world.car.set_occupied(true)
	session.world.car.condition = 64.0
	session.world.economy.cash = 100
	if not session.world.open_workshop():
		push_error("Workshop menu capture could not open: state=%s active=%s owned=%s position=%s speed=%s driving=%s" % [session.menu_state,session.world.active_vehicle_id,str(session.world.owned_vehicles.get(session.world.active_vehicle_id,false)),str(session.world.car.global_position),str(session.world.car.speed),str(session.world.player.driving)])
		quit(1)
		return
	if not await _save_frame(folder.path_join("216-workshop-menu.png")):
		quit(1)
		return
	session.show_workshop_paint()
	if not await _save_frame(folder.path_join("217-paint-shop-menu.png")):
		quit(1)
		return
	session.show_workshop()
	session.show_workshop_tuning()
	if not await _save_frame(folder.path_join("218-sport-brakes-menu.png")):
		quit(1)
		return
	session.world.car.set_occupied(false)
	session.world.player.set_driving(false)
	session.world.player.global_position = session.world.country.DEALER_POINT+Vector3.UP*0.05
	session.world.owned_vehicles.sport = true
	session.world.stolen_vehicles.sport = false
	session.world.fleet.sport.global_position = session.world.FLEET_SPAWNS.sport
	session.world.fleet.sport.speed = 0.0
	session.world.fleet.sport.set_occupied(false)
	session.world.fleet.sport.condition = 75.0
	session.resume_game()
	session.show_dealership()
	session.show_vehicle_sale("sport")
	if session.menu_state!="confirm_vehicle_sale":
		push_error("Vehicle resale capture could not open confirmation")
		quit(1)
		return
	if not await _save_frame(folder.path_join("219-vehicle-resale.png")):
		quit(1)
		return
	session.resume_game()
	session.pause_game()
	session.show_inventory()
	session.show_my_vehicles()
	if not await _save_frame(folder.path_join("220-my-vehicles-menu.png")):
		quit(1)
		return
	if not session.select_tracked_vehicle("sport"):
		push_error("Vehicle locator capture could not track parked sport car")
		quit(1)
		return
	paused = true
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("221-vehicle-locator-hud.png")):
		quit(1)
		return
	session.pause_game()
	session.show_inventory()
	session.show_navigation()
	if session.menu_state!="navigation" or not await _save_frame(folder.path_join("222-public-navigation-menu.png")):
		quit(1)
		return
	if not session.select_destination("market"):
		push_error("Public navigation capture could not select market")
		quit(1)
		return
	paused = true
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("223-public-navigation-hud.png")):
		quit(1)
		return
	session.world.build_touch_overlay()
	session.world.refresh_hud()
	if not session.world.navigation_panel.visible or not await _save_frame(folder.path_join("224-mobile-navigation-panel.png")):
		quit(1)
		return
	session.world.track_place("workshop")
	session.world.player.global_position = Vector3(44,0.05,82)
	quality_camera.make_current()
	quality_camera.global_position = Vector3(44,2.4,81)
	quality_camera.look_at(Vector3(44,2.4,90.5))
	session.world.refresh_hud()
	if not session.world.navigation_marker.visible or not await _save_frame(folder.path_join("225-world-waypoint.png")):
		push_error("Nearby world waypoint capture failed")
		quit(1)
		return
	session.pause_game()
	session.show_inventory()
	session.show_navigation()
	session.show_public_map()
	if session.menu_state!="public_map" or not await _save_frame(folder.path_join("226-public-map.png")):
		quit(1)
		return
	if session.public_map.street_label_layout().size()!=6 or not await _save_frame(folder.path_join("259-map-street-names.png")):
		quit(1)
		return
	if not session.select_map_destination("market") or not await _save_frame(folder.path_join("227-interactive-map-selected.png")):
		quit(1)
		return
	if not session.select_map_waypoint(Vector2(-60,43)) or not await _save_frame(folder.path_join("228-custom-map-waypoint.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.refresh_hud()
	if not session.world.navigation_panel.visible or not await _save_frame(folder.path_join("229-custom-waypoint-hud.png")):
		quit(1)
		return
	session.world.player.global_position = Vector3(0,0.05,43)
	session.world.refresh_hud()
	session.world.minimap.queue_redraw()
	if not session.world.minimap.visible or not await _save_frame(folder.path_join("230-minimap-mobile.png")):
		push_error("Minimap capture unavailable in public district")
		quit(1)
		return
	session.world.track_place("market")
	session.world.refresh_hud()
	session.world.minimap.queue_redraw()
	if session.world.public_road_route().size()<2 or not await _save_frame(folder.path_join("231-road-route-minimap.png")):
		quit(1)
		return
	session.pause_game()
	session.show_inventory()
	session.show_navigation()
	session.show_public_map()
	if session.menu_state!="public_map" or not await _save_frame(folder.path_join("232-road-route-map.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.car.global_position = Vector3(0,0.05,15)
	session.world.car.speed = 0.0
	session.world.car.set_occupied(true)
	session.world.player.set_driving(true)
	session.world.refresh_hud()
	if session.world.driving_route_hint().is_empty() or not await _save_frame(folder.path_join("233-driving-route-guidance.png")):
		push_error("Driving route guidance capture unavailable")
		quit(1)
		return
	session.world.car.rotation.y = 0.0
	session.world.refresh_hud()
	if not session.world.driving_route_hint().contains(session.world.language.label("Turn around")) or not await _save_frame(folder.path_join("234-opposite-heading-guidance.png")):
		push_error("Opposite heading guidance capture unavailable")
		quit(1)
		return
	if not session.world.track_custom_waypoint(Vector2(0,15)):
		quit(1)
		return
	session.world.update_destination_arrival(1.0)
	session.world.refresh_hud()
	if session.world.custom_waypoint_active or session.world.arrival_notice_remaining<=0.0 or not await _save_frame(folder.path_join("235-destination-reached.png")):
		push_error("Destination arrival capture unavailable")
		quit(1)
		return
	session.world.economy.cancel_farm()
	session.world.economy.cancel_delivery()
	session.world.economy.accept_delivery("cabin")
	session.pause_game()
	session.show_inventory()
	session.show_work_overview()
	if session.menu_state!="work_overview" or not await _save_frame(folder.path_join("236-work-overview.png")):
		quit(1)
		return
	session.world.economy.cancel_delivery()
	session.world.economy.deliveries_completed = 3
	session.world.economy.recorded_delivery_count = 2
	session.world.economy.recorded_delivery_earnings = 85
	session.world.economy.farm_shifts = 2
	session.show_work_overview()
	if not await _save_frame(folder.path_join("237-work-earnings.png")):
		quit(1)
		return
	if not session.world.economy.accept_delivery("rest_supplies"):
		quit(1)
		return
	session.show_work_overview()
	if not await _save_frame(folder.path_join("238-rest-area-delivery.png")):
		quit(1)
		return
	session.world.economy.cancel_delivery()
	if not session.world.economy.start_cleanup():
		quit(1)
		return
	session.world.economy.collect_litter(0)
	session.world.country.refresh_cleanup_props(true,session.world.economy.cleanup_mask)
	session.show_work_overview()
	if not await _save_frame(folder.path_join("239-cleanup-job.png")):
		quit(1)
		return
	session.world.economy.cancel_cleanup()
	session.show_taxi_jobs()
	if not await _save_frame(folder.path_join("242-taxi-route-selection.png")):
		quit(1)
		return
	if not session.accept_taxi_trip() or not await _save_frame(folder.path_join("240-taxi-contract.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.car.global_position = session.world.TAXI_PICKUP
	session.world.car.speed = 0.0
	session.world.car.set_occupied(true)
	session.world.player.set_driving(true)
	session.world.refresh_hud()
	if not session.world.can_interact_taxi() or not await _save_frame(folder.path_join("241-taxi-pickup.png")):
		quit(1)
		return
	if not session.world.interact_taxi():
		quit(1)
		return
	session.world.advance_taxi_animation(0.7)
	if session.world.taxi_animation_kind!=1 or not await _save_frame(folder.path_join("244-taxi-boarding.png")):
		quit(1)
		return
	session.world.advance_taxi_animation(0.7)
	session.world.car.global_position = Vector3(0,0.05,100)
	session.world.car.rotation.y = 0.0
	session.world.refresh_hud()
	session.world.minimap.queue_redraw()
	if session.world.public_road_route().size()<2 or not await _save_frame(folder.path_join("243-taxi-gps.png")):
		quit(1)
		return
	session.world.car.global_position = session.world.TAXI_DROPOFF
	session.world.car.speed = 0.0
	if not session.world.interact_taxi():
		quit(1)
		return
	session.world.advance_taxi_animation(0.7)
	if session.world.taxi_animation_kind!=2 or not await _save_frame(folder.path_join("245-taxi-exiting.png")):
		quit(1)
		return
	session.world.advance_taxi_animation(0.7)
	session.pause_game()
	session.show_inventory()
	session.show_work_overview()
	if not await _save_frame(folder.path_join("246-taxi-rating.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.car.global_position = session.world.country.RACE_START
	session.world.car.speed = 0.0
	session.world.car.fuel = 100.0
	session.world.car.rotation.y = PI
	session.world.wanted_level = 0
	if not session.world.open_race() or not session.world.start_race():
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.refresh_hud()
	if not session.world.country.race_markers[0].visible or not await _save_frame(folder.path_join("249-pineway-time-trial.png")):
		quit(1)
		return
	session.world.reset_race()
	session.world.car.global_position = session.world.country.RACE_START
	if not session.world.open_race() or not await _save_frame(folder.path_join("251-duel-difficulty.png")) or not session.world.start_race(true):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.refresh_hud()
	if not session.world.race_rival.visible or not await _save_frame(folder.path_join("250-pineway-duel.png")):
		quit(1)
		return
	session.world.reset_race()
	session.world.economy.races_completed = 1
	session.world.economy.race_best_time = 15.0
	session.world.car.global_position = session.world.country.CITY_RACE_START
	if not session.world.open_city_race() or not session.world.start_race(false,"normal",true):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.refresh_hud()
	if not session.world.country.city_race_markers[0].visible or not await _save_frame(folder.path_join("252-city-circuit.png")):
		quit(1)
		return
	session.world.reset_race()
	session.world.economy.city_races_completed = 1
	session.world.economy.city_race_best_time = 30.0
	for city_duel_traffic in session.world.traffic:
		city_duel_traffic.collision_layer = 0
	session.world.car.global_position = session.world.country.CITY_RACE_START
	if not session.world.open_city_race() or not session.world.start_race(true,"normal",true):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.refresh_hud()
	if not session.world.race_rival.visible or not await _save_frame(folder.path_join("253-city-duel.png")):
		quit(1)
		return
	session.world.advance_race(3.0)
	session.world.refresh_hud()
	if not session.world.navigation_panel.visible or not session.world.navigation_label.text.contains(session.world.language.label("Next checkpoint")) or not await _save_frame(folder.path_join("254-race-navigation.png")):
		quit(1)
		return
	session.show_inventory()
	session.show_navigation()
	session.show_public_map()
	if not session.public_map.visible or session.public_map.displayed_route().size()<2 or not await _save_frame(folder.path_join("255-race-public-map.png")):
		quit(1)
		return
	session.show_inventory()
	session.show_my_vehicles()
	var race_vehicle_button_count := 0
	for race_vehicle_button in session.buttons.get_children():
		if race_vehicle_button.text.begins_with(session.language.label("Track vehicle")+":") and race_vehicle_button.disabled:
			race_vehicle_button_count += 1
	if race_vehicle_button_count==0 or not await _save_frame(folder.path_join("256-race-vehicle-tracking-lock.png")):
		quit(1)
		return
	session.resume_game()
	session.world.reset_race()
	paused = false
	quit(0)

func _save_frame(path: String) -> bool:
	for i in range(10):
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("No rendered image: " + path)
		return false
	var result := image.save_png(path)
	print("Capture: ", path, " result: ", result)
	return result == OK
