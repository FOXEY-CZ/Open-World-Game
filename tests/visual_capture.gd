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
	if "--silvercrest-only" in OS.get_cmdline_user_args():
		var preview_camera := Camera3D.new()
		world.add_child(preview_camera)
		preview_camera.make_current()
		var preview_ok: bool = await _capture_silvercrest(world,preview_camera,folder)
		if preview_ok:
			print("RYU_SILVERCREST_CAPTURE_COMPLETE")
		quit(0 if preview_ok else 1)
		return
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
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-110,15,350)
	quality_camera.look_at(Vector3(-112,12,336))
	if not await _save_frame(folder.path_join("140-westwind-lookout.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-116,15,353)
	quality_camera.look_at(Vector3(-132,13,342))
	if not await _save_frame(folder.path_join("141-western-conifers.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-127.2,13,373.0)
	quality_camera.look_at(Vector3(-125.2,12.48,371.1))
	if not await _save_frame(folder.path_join("142-western-archive.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-126,17,319)
	quality_camera.look_at(Vector3(-118,4,263))
	if not await _save_frame(folder.path_join("143-northern-valley.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-118,10,295)
	quality_camera.look_at(Vector3(-97,6,284))
	if not await _save_frame(folder.path_join("144-valley-settlement.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-119,5.5,260)
	quality_camera.look_at(Vector3(-106,4.6,261))
	if not await _save_frame(folder.path_join("145-forwarding-station.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-121,9.5,284)
	quality_camera.look_at(Vector3(-105,6,274))
	if not await _save_frame(folder.path_join("146-valley-general-store.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-113,10.5,294)
	quality_camera.look_at(Vector3(-132,8,294))
	if not await _save_frame(folder.path_join("147-valley-houses.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-123,10,291)
	quality_camera.look_at(Vector3(-113,8,288))
	if not await _save_frame(folder.path_join("148-valley-bus-stop.png")):
		quit(1)
		return
	quality_camera.make_current()
	quality_camera.global_position = Vector3(-122,10,280)
	quality_camera.look_at(Vector3(-115,6,274))
	if not await _save_frame(folder.path_join("149-valley-residents.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-116,11,293)
	quality_camera.look_at(Vector3(-122,7,280))
	if not await _save_frame(folder.path_join("150-valley-traffic.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-113,9,277)
	quality_camera.look_at(Vector3(-112.7,5.1,271.5))
	if not await _save_frame(folder.path_join("151-valley-parked-car.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-118,10,268)
	quality_camera.look_at(Vector3(-91,5,257))
	if not await _save_frame(folder.path_join("152-valley-grove.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-110,5.2,261)
	quality_camera.look_at(Vector3(-102,4.4,258.2))
	if not await _save_frame(folder.path_join("153-valley-station-equipment.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-105.4,5.05,259.4)
	quality_camera.look_at(Vector3(-106.3,4.38,257.02))
	if not await _save_frame(folder.path_join("154-forwarding-signal-console.png")):
		quit(1)
		return
	session.world.country.west_archive_found = true
	if not session.world.country.inspect_north_station(Vector3(-106.3,3.25,258.1),true):
		push_error("Forwarding station capture interaction failed")
		quit(1)
		return
	if not await _save_frame(folder.path_join("155-forwarding-signal-decoded.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-130,14,235)
	quality_camera.look_at(Vector3(-101,1.2,195))
	if not await _save_frame(folder.path_join("156-greywater-overview.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-125,5.5,230)
	quality_camera.look_at(Vector3(-101,3,220))
	if not await _save_frame(folder.path_join("157-greywater-dam.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-130,5.5,207)
	quality_camera.look_at(Vector3(-127,2.4,180))
	if not await _save_frame(folder.path_join("158-greywater-approach.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-121,6.6,233)
	quality_camera.look_at(Vector3(-105,4.6,230))
	if not await _save_frame(folder.path_join("159-greywater-facility-exterior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-109.4,4.65,230)
	quality_camera.look_at(Vector3(-100.5,4.0,230))
	if not await _save_frame(folder.path_join("160-greywater-control-room.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-105.4,4.7,232.3)
	quality_camera.look_at(Vector3(-106.8,3.8,226.65))
	if not await _save_frame(folder.path_join("161-greywater-maintenance-bench.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-124,9.0,181)
	quality_camera.look_at(Vector3(-101,1.3,198))
	if not await _save_frame(folder.path_join("162-greywater-water-and-shore.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-131,5.7,218)
	quality_camera.look_at(Vector3(-135,3.8,194))
	if not await _save_frame(folder.path_join("163-greywater-roadside-grove.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-104,4.9,230.5)
	quality_camera.look_at(session.world.country.GREYWATER_CONSOLE)
	if not await _save_frame(folder.path_join("164-greywater-signal-console.png")):
		quit(1)
		return
	if not session.world.country.inspect_greywater(Vector3(-102.15,2.85,230),true):
		push_error("Greywater signal capture interaction failed")
		quit(1)
		return
	if not await _save_frame(folder.path_join("165-greywater-signal-decoded.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-129,13,151)
	quality_camera.look_at(Vector3(-110,4,112))
	if not await _save_frame(folder.path_join("166-blackpine-forest.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-127,6,137)
	quality_camera.look_at(Vector3(-125,3.8,103))
	if not await _save_frame(folder.path_join("167-blackpine-road.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-119,7,111)
	quality_camera.look_at(Vector3(-104,5.5,109))
	if not await _save_frame(folder.path_join("168-blackpine-service-station.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-115,5.5,145)
	quality_camera.look_at(Vector3(-115,4.0,120))
	if not await _save_frame(folder.path_join("169-blackpine-footpath.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-102,5.3,141)
	quality_camera.look_at(Vector3(-96,3.5,130))
	if not await _save_frame(folder.path_join("170-blackpine-forest-floor.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-108.8,5.8,109)
	quality_camera.look_at(Vector3(-99.2,5.4,110))
	if not await _save_frame(folder.path_join("171-blackpine-station-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-102.5,6.1,108.4)
	quality_camera.look_at(Vector3(-99.1,5.5,111.1))
	if not await _save_frame(folder.path_join("172-blackpine-switchgear.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-103.3,6.0,108.0)
	quality_camera.look_at(Vector3(-106.3,5.3,104.8))
	if not await _save_frame(folder.path_join("173-blackpine-maintenance-bench.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-102.4,6.0,109.3)
	quality_camera.look_at(session.world.country.BLACKPINE_RECEIVER)
	if not await _save_frame(folder.path_join("174-blackpine-receiver.png")):
		quit(1)
		return
	if not session.world.country.inspect_blackpine(Vector3(-101.1,4.25,109),true):
		push_error("Blackpine transmission capture interaction failed")
		quit(1)
		return
	if not await _save_frame(folder.path_join("175-blackpine-transmission.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-129,17,65)
	quality_camera.look_at(Vector3(-103,5,30))
	if not await _save_frame(folder.path_join("176-ashfall-overview.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-126,7.1,33)
	quality_camera.look_at(Vector3(-112,6.2,31))
	if not await _save_frame(folder.path_join("177-ashfall-depot.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-95,8.5,58)
	quality_camera.look_at(Vector3(-101,6.5,33))
	if not await _save_frame(folder.path_join("178-ashfall-freight-wagons.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-125,8.5,63)
	quality_camera.look_at(Vector3(-112,5.8,59))
	if not await _save_frame(folder.path_join("179-ashfall-containers.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-121,7.8,46)
	quality_camera.look_at(Vector3(-112,5.1,49))
	if not await _save_frame(folder.path_join("180-ashfall-loading-platform.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-96,7.8,64)
	quality_camera.look_at(Vector3(-87,6.1,60))
	if not await _save_frame(folder.path_join("181-ashfall-rail-signals.png")):
		quit(1)
		return
	session.world.world_clock.set_hour(1.0)
	quality_camera.global_position = Vector3(-126,8.0,40)
	quality_camera.look_at(Vector3(-114,5.5,34))
	session.world.country._update_ashfall_nightfall(0.0,quality_camera.global_position,false,0.0,1.0)
	if not await _save_frame(folder.path_join("182-ashfall-night-depot.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-95,8.0,61)
	quality_camera.look_at(Vector3(-88,7.5,61))
	session.world.country._update_ashfall_nightfall(0.0,quality_camera.global_position,false,0.0,1.0)
	if not await _save_frame(folder.path_join("183-ashfall-midnight-beacon.png")):
		quit(1)
		return
	session.world.world_clock.set_hour(12.0)
	session.world.country._update_ashfall_nightfall(0.0,Vector3(-112,4.45,31),false,1.0,12.0)
	quality_camera.global_position = Vector3(-111.2,6.1,31.5)
	quality_camera.look_at(session.world.country.ASHFALL_ARCHIVE)
	if not await _save_frame(folder.path_join("184-ashfall-hidden-archive.png")):
		quit(1)
		return
	if not session.world.country.read_ashfall_archive(Vector3(-109.45,4.45,31),true):
		push_error("Ashfall archive capture interaction failed")
		quit(1)
		return
	if not await _save_frame(folder.path_join("185-ashfall-manifest.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-130,18,-8)
	quality_camera.look_at(Vector3(-106,5,-45))
	if not await _save_frame(folder.path_join("186-cinder-junction.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-120,8,-49)
	quality_camera.look_at(Vector3(-106,7,-61))
	if not await _save_frame(folder.path_join("187-cinder-transfer-portal.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-94,9,-15)
	quality_camera.look_at(Vector3(-101,5,-42))
	if not await _save_frame(folder.path_join("188-cinder-sidings.png")):
		quit(1)
		return
	if not session.world.country.open_cinder_gate(Vector3(-106,4.85,-59.6),true):
		push_error("Cinder gate capture interaction failed")
		quit(1)
		return
	session.world.country.advance_cinder_gate(1.6)
	quality_camera.global_position = Vector3(-106,6.7,-57.7)
	quality_camera.look_at(Vector3(-106,6.6,-70))
	if not await _save_frame(folder.path_join("189-cinder-open-portal.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-106,6.5,-64)
	quality_camera.look_at(Vector3(-106,6.5,-75))
	if not await _save_frame(folder.path_join("190-cinder-tunnel-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-106,6.5,-75)
	quality_camera.look_at(Vector3(-106,6.5,-64))
	if not await _save_frame(folder.path_join("191-cinder-tunnel-service.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-110.5,6.5,-72)
	quality_camera.look_at(Vector3(-115,6,-74))
	if not await _save_frame(folder.path_join("192-cinder-facility.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-114.8,6.6,-72)
	quality_camera.look_at(Vector3(-113.8,5.7,-69.1))
	if not await _save_frame(folder.path_join("193-cinder-sealed-cargo.png")):
		quit(1)
		return
	if not session.world.country.read_cinder_cargo(Vector3(-115.8,4.85,-73.5),true):
		push_error("Cinder cargo capture interaction failed")
		quit(1)
		return
	quality_camera.global_position = Vector3(-114.8,6.2,-73.5)
	quality_camera.look_at(session.world.country.CINDER_CARGO_RECORD)
	if not await _save_frame(folder.path_join("194-cinder-cargo-record.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-133,24,-97)
	quality_camera.look_at(Vector3(-105,14,-138))
	if not await _save_frame(folder.path_join("195-emberwatch-highlands.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-129,14,-130)
	quality_camera.look_at(Vector3(-105,14,-138))
	if not await _save_frame(folder.path_join("196-emberwatch-relay.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-110,17,-151)
	quality_camera.look_at(Vector3(-94,20,-138))
	if not await _save_frame(folder.path_join("197-emberwatch-mast.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-115,session.world.country.emberwatch_height(-115,-120)+1.8,-120)
	quality_camera.look_at(Vector3(-115,session.world.country.emberwatch_height(-115,-134)+1.0,-134))
	if not await _save_frame(folder.path_join("198-emberwatch-footpath.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-124,16.0,-147)
	quality_camera.look_at(Vector3(-116,13.1,-153))
	if not await _save_frame(folder.path_join("199-emberwatch-lookout.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-114.8,14.2,-153)
	quality_camera.look_at(Vector3(-86,10,-112))
	if not await _save_frame(folder.path_join("200-emberwatch-panorama.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-109.5,13.8,-138)
	quality_camera.look_at(Vector3(-100.3,13.4,-138))
	if not await _save_frame(folder.path_join("201-emberwatch-relay-interior.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-103.5,13.8,-139.8)
	quality_camera.look_at(session.world.country.EMBERWATCH_CONSOLE)
	if not await _save_frame(folder.path_join("202-emberwatch-control-console.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-106.2,13.8,-140.0)
	quality_camera.look_at(Vector3(-108,13.2,-142))
	if not await _save_frame(folder.path_join("203-emberwatch-maintenance-desk.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-103.3,13.8,-138)
	quality_camera.look_at(session.world.country.EMBERWATCH_CONSOLE)
	if not session.world.country.activate_emberwatch(Vector3(-101.8,12.05,-138),true):
		push_error("Emberwatch sequence capture interaction failed")
		quit(1)
		return
	session.world.country.advance_emberwatch_sequence(2.0)
	if not await _save_frame(folder.path_join("204-emberwatch-decoding.png")):
		quit(1)
		return
	session.world.country.advance_emberwatch_sequence(2.0)
	if not await _save_frame(folder.path_join("205-emberwatch-transmission.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-133,23,-173)
	quality_camera.look_at(Vector3(-99,18,-205))
	if not await _save_frame(folder.path_join("206-meridian-array.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-109,19,-189)
	quality_camera.look_at(Vector3(-96,20,-185))
	if not await _save_frame(folder.path_join("207-meridian-parabolic-dish.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-129,16,-219)
	quality_camera.look_at(Vector3(-110,15,-225))
	if not await _save_frame(folder.path_join("208-meridian-control-center.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-115.5,14.85,-225)
	quality_camera.look_at(Vector3(-104.3,14.5,-225))
	if not await _save_frame(folder.path_join("209-meridian-research-center.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-110,14.9,-225.8)
	quality_camera.look_at(Vector3(-107,14.3,-229))
	if not await _save_frame(folder.path_join("210-meridian-server-racks.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-112.8,14.8,-224)
	quality_camera.look_at(Vector3(-110.5,14.4,-221.5))
	if not await _save_frame(folder.path_join("211-meridian-research-sample.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-107.3,14.85,-225)
	quality_camera.look_at(session.world.country.MERIDIAN_TERMINAL)
	if not session.world.country.activate_meridian(Vector3(-105.75,13.05,-225),true):
		push_error("Meridian activation capture interaction failed")
		quit(1)
		return
	session.world.country.advance_meridian_activation(3.0)
	if not await _save_frame(folder.path_join("212-meridian-aligning.png")):
		quit(1)
		return
	session.world.country.advance_meridian_activation(3.0)
	if not await _save_frame(folder.path_join("213-meridian-return-channel.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-119,23,-195)
	quality_camera.look_at(Vector3(-96,20,-196))
	if not await _save_frame(folder.path_join("214-meridian-aligned-array.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-115.5,14.85,-225)
	quality_camera.look_at(Vector3(-104.3,14.5,-225))
	session.device_settings.set_options(0,2,1,false)
	session.device_settings.apply(session.world)
	if not await _save_frame(folder.path_join("215-meridian-performance-low.png")):
		quit(1)
		return
	session.device_settings.set_options(2,2,1,false)
	session.device_settings.apply(session.world)
	if not await _save_frame(folder.path_join("216-meridian-performance-high.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.world_clock.set_hour(12.0)
	quality_camera.global_position = Vector3(-124,18,-148)
	quality_camera.look_at(Vector3(-96,12,-125))
	if not await _save_frame(folder.path_join("217-emberwatch-neutral-daylight.png")):
		quit(1)
		return
	session.world.world_clock.set_hour(session.world.world_clock.sunset_hour()-0.5)
	if not await _save_frame(folder.path_join("218-emberwatch-golden-hour.png")):
		quit(1)
		return
	session.world.weather.set_weather("Fog",true)
	if not await _save_frame(folder.path_join("219-emberwatch-atmospheric-fog.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.world_clock.set_hour(12.0)
	var terrain_x: float = session.world.country.meridian_road_x(-180.0)
	quality_camera.global_position = Vector3(terrain_x,session.world.country.meridian_height(terrain_x,-180)+1.55,-180)
	quality_camera.look_at(Vector3(terrain_x+3.0,session.world.country.meridian_height(terrain_x+3.0,-185),-185))
	if not await _save_frame(folder.path_join("220-meridian-terrain-dry.png")):
		quit(1)
		return
	session.world.weather.set_weather("Rain",true)
	session.world.weather.wetness = 1.0
	session.world.weather._apply()
	if not await _save_frame(folder.path_join("221-meridian-terrain-wet.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.world_clock.set_hour(12.0)
	quality_camera.global_position = Vector3(-115.5,14.85,-225)
	quality_camera.look_at(Vector3(-104.3,14.5,-225))
	if not await _save_frame(folder.path_join("222-meridian-material-detail.png")):
		quit(1)
		return
	session.world.weather.wetness = 0.0
	session.world.weather._apply()
	quality_camera.global_position = Vector3(-132,22,-210)
	quality_camera.look_at(Vector3(-185,15,-247))
	if not await _save_frame(folder.path_join("223-meridian-western-horizon.png")):
		quit(1)
		return
	var final_pine := session.world.landscape.get_node("pine_near") as MultiMeshInstance3D
	var crown_center := final_pine.multimesh.get_instance_transform(0).origin
	quality_camera.global_position = crown_center+Vector3(-4.0,-0.5,5.0)
	quality_camera.look_at(crown_center+Vector3.UP*1.1)
	session.world.landscape.set_woodland_quality(0)
	if not await _save_frame(folder.path_join("224-foliage-low.png")):
		quit(1)
		return
	session.world.landscape.set_woodland_quality(2)
	if not await _save_frame(folder.path_join("225-foliage-high.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.world_clock.set_hour(14.0)
	quality_camera.global_position = Vector3(6.8,2.6,-12.0)
	quality_camera.look_at(Vector3(15,2.8,-8.0))
	if not await _save_frame(folder.path_join("226-residential-siding.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-6.8,2.2,-28.0)
	quality_camera.look_at(Vector3(-15,2.8,-31.0))
	if not await _save_frame(folder.path_join("227-residential-plaster.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-10.2,6.6,-35.0)
	quality_camera.look_at(Vector3(-13.7,5.4,-34.1))
	if not await _save_frame(folder.path_join("228-residential-brick-chimney.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-8.1,1.9,-27.1)
	quality_camera.look_at(Vector3(-9.85,1.85,-27.4))
	if not await _save_frame(folder.path_join("229-residential-window-seals.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-7.3,1.55,-30.3)
	quality_camera.look_at(Vector3(-9.8,1.2,-31))
	if not await _save_frame(folder.path_join("230-residential-door-panels.png")):
		quit(1)
		return
	quality_camera.global_position = Vector3(-8.4,5.9,-22.3)
	quality_camera.look_at(Vector3(-12.4,4.35,-24.66))
	if not await _save_frame(folder.path_join("231-residential-roof-fascia.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.weather.wetness = 0.0
	session.world.weather._apply()
	quality_camera.global_position = Vector3(3.0,1.65,-9.0)
	quality_camera.look_at(Vector3(5.1,0.02,-4.0))
	if not await _save_frame(folder.path_join("232-street-curbs-and-slabs.png")):
		quit(1)
		return
	session.world.weather.set_weather("Rain",true)
	session.world.weather.wetness = 1.0
	session.world.weather._apply()
	if not await _save_frame(folder.path_join("233-street-wet-surface.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.weather.wetness = 0.0
	session.world.weather._apply()
	session.world.world_clock.set_hour(14.0)
	var display_car = session.world.car
	display_car.global_position = Vector3(2.0,0.02,12.0)
	display_car.rotation.y = 0.0
	display_car.terrain_visual.rotation = Vector3.ZERO
	display_car.set_rain_visuals(0.0,90.0)
	quality_camera.global_position = display_car.to_global(Vector3(3.2,1.7,-4.1))
	quality_camera.look_at(display_car.to_global(Vector3(0,0.8,-0.5)))
	if not await _save_frame(folder.path_join("234-vehicle-metallic-paint.png")):
		quit(1)
		return
	quality_camera.global_position = display_car.to_global(Vector3(2.2,0.63,-1.60))
	quality_camera.look_at(display_car.to_global(Vector3(0.87,0.34,-1.30)))
	if not await _save_frame(folder.path_join("235-vehicle-alloy-wheel.png")):
		quit(1)
		return
	session.world.world_clock.set_hour(22.0)
	display_car.set_headlights(true)
	quality_camera.global_position = display_car.to_global(Vector3(2.6,1.4,-3.7))
	quality_camera.look_at(display_car.to_global(Vector3(0,0.74,-2.15)))
	if not await _save_frame(folder.path_join("236-vehicle-lamp-housings.png")):
		quit(1)
		return
	display_car.driver_camera.make_current()
	display_car.set_headlights(false)
	session.world.world_clock.set_hour(14.0)
	if not await _save_frame(folder.path_join("237-cockpit-day-detail.png")):
		quit(1)
		return
	session.world.world_clock.set_hour(22.0)
	display_car.set_headlights(true)
	if not await _save_frame(folder.path_join("238-cockpit-night-detail.png")):
		quit(1)
		return
	session.world.world_clock.set_hour(14.0)
	display_car.set_headlights(false)
	var display_player = session.world.player
	display_player.global_position = Vector3(5.2,0.02,12.0)
	display_player.rotation.y = 0.0
	display_player.avatar.show()
	quality_camera.make_current()
	quality_camera.global_position = display_player.global_position+Vector3(0.85,1.30,-2.15)
	quality_camera.look_at(display_player.global_position+Vector3(0,1.05,0))
	if not await _save_frame(folder.path_join("239-character-clothing.png")):
		quit(1)
		return
	quality_camera.global_position = display_player.global_position+Vector3(0.45,0.60,-1.35)
	quality_camera.look_at(display_player.global_position+Vector3(0,0.44,0))
	if not await _save_frame(folder.path_join("240-character-denim-and-shoes.png")):
		quit(1)
		return
	quality_camera.global_position = display_player.avatar.head.global_position+Vector3(0.16,0.02,-0.59)
	quality_camera.look_at(display_player.avatar.head.global_position+Vector3(0,0.025,0))
	if not await _save_frame(folder.path_join("241-character-face.png")):
		quit(1)
		return
	var face_npc = session.world.pedestrians[1]
	var face_npc_target: Vector3 = face_npc.avatar.head.global_position
	quality_camera.global_position = face_npc_target+face_npc.global_transform.basis*Vector3(0.20,0.04,-0.70)
	quality_camera.look_at(face_npc_target+Vector3(0,0.03,0))
	if not await _save_frame(folder.path_join("242-resident-face.png")):
		quit(1)
		return
	quality_camera.global_position = display_player.global_position+Vector3(2.4,1.45,-2.8)
	quality_camera.look_at(display_player.global_position+Vector3(0,0.95,0))
	for pose_frame in range(60):
		display_player.avatar.update_pose(1.0/60.0,Vector3(0,0,-7.0),true)
	if not await _save_frame(folder.path_join("243-character-running-pose.png")):
		quit(1)
		return
	for pose_frame in range(60):
		display_player.avatar.update_pose(1.0/60.0,Vector3(4.2,0,0),true)
	if not await _save_frame(folder.path_join("244-character-strafe-pose.png")):
		quit(1)
		return
	face_npc.greeting_active = true
	face_npc.pause_remaining = 2.45
	face_npc.update_social_pose(0.0)
	for pose_frame in range(60):
		face_npc.avatar.update_pose(1.0/60.0,Vector3.ZERO,true)
	quality_camera.global_position = face_npc.global_position+face_npc.global_transform.basis*Vector3(1.4,1.35,-2.7)
	quality_camera.look_at(face_npc.global_position+Vector3(0,1.0,0))
	if not await _save_frame(folder.path_join("245-resident-greeting-wave.png")):
		quit(1)
		return
	face_npc.greeting_active = false
	face_npc.pause_remaining = 0.0
	face_npc.social_clock = fposmod(0.85-face_npc.social_offset,8.0)
	face_npc.update_social_pose(0.0)
	for pose_frame in range(60):
		face_npc.avatar.update_pose(1.0/60.0,Vector3.ZERO,true)
	if not await _save_frame(folder.path_join("246-resident-ambient-glance.png")):
		quit(1)
		return
	var grade_clock = session.world.world_clock
	grade_clock.set_atmosphere_quality(2)
	session.world.weather.set_weather("Clear",true)
	session.world.weather._apply()
	quality_camera.global_position = Vector3(12.0,4.2,-19.0)
	quality_camera.look_at(Vector3(-3.0,1.6,6.0))
	grade_clock.set_hour(12.0)
	if not await _save_frame(folder.path_join("247-color-grade-day.png")):
		quit(1)
		return
	grade_clock.set_hour(grade_clock.sunset_hour()-0.5)
	if not await _save_frame(folder.path_join("248-color-grade-golden-hour.png")):
		quit(1)
		return
	grade_clock.set_hour(0.0)
	if not await _save_frame(folder.path_join("249-color-grade-night.png")):
		quit(1)
		return
	grade_clock.set_hour(12.0)
	session.world.weather.set_weather("Fog",true)
	session.world.weather._apply()
	if not await _save_frame(folder.path_join("250-color-grade-fog.png")):
		quit(1)
		return
	session.world.weather.set_weather("Clear",true)
	session.world.weather._apply()
	grade_clock.set_hour(grade_clock.sunset_hour()-0.5)
	session.show_title()
	if not await _save_frame(folder.path_join("251-menu-title-polish.png")):
		quit(1)
		return
	session._show_loading()
	if not await _save_frame(folder.path_join("252-menu-loading-polish.png")):
		quit(1)
		return
	session.show_settings("title")
	if not await _save_frame(folder.path_join("253-menu-settings-polish.png")):
		quit(1)
		return
	session.resume_game()
	session.world.touch_controls.show()
	session.world.player.set_driving(false)
	session.world.car.set_occupied(false)
	session.world.player._apply_camera()
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("254-hud-walking.png")):
		quit(1)
		return
	session.world.player.set_driving(true)
	session.world.car.set_occupied(true)
	session.world.car.speed = 10.0
	session.world.car.set_headlights(true)
	session.world.car.set_indicator(2)
	session.world.refresh_hud()
	paused = true
	if not await _save_frame(folder.path_join("255-hud-driving.png")):
		quit(1)
		return
	session.world.car.set_occupied(false)
	session.world.player.set_driving(false)
	session.world.player._apply_camera()
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("256-local-minimap.png")):
		quit(1)
		return
	session.pause_game()
	session.show_map("pause")
	if not await _save_frame(folder.path_join("257-world-map.png")):
		quit(1)
		return
	session.world.set_waypoint(Vector2(0,120))
	session._refresh_map_description()
	session.overview_map.queue_redraw()
	if not await _save_frame(folder.path_join("258-map-destination.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("259-minimap-destination.png")):
		quit(1)
		return
	session.world.player.global_position = Vector3(0,0.05,16)
	session.world.set_waypoint(Vector2(38,-43))
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("260-road-route-minimap.png")):
		quit(1)
		return
	session.show_map("playing")
	if not await _save_frame(folder.path_join("261-road-route-overview.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.player.global_position = Vector3(0,0.05,16)
	session.world.player.rotation.y = 0.0
	session.world.set_waypoint(Vector2(38,-43))
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("262-navigation-turn-guidance.png")):
		quit(1)
		return
	session.world.clear_waypoint()
	session.world.set_waypoint(Vector2(25,10))
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("263-navigation-direct-guidance.png")):
		quit(1)
		return
	session.show_map("playing")
	if not await _save_frame(folder.path_join("264-map-cartography-overview.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	session.world.player.global_position = Vector3(15,0.05,16)
	session.world.refresh_hud()
	if not await _save_frame(folder.path_join("265-map-cartography-local.png")):
		quit(1)
		return
	session.show_map("playing")
	session.overview_map.center_on_player()
	session.overview_map.zoom_at(1.75,session.overview_map.size*0.5)
	if not await _save_frame(folder.path_join("266-map-zoom-player.png")):
		quit(1)
		return
	session.overview_map.pan_by(Vector2(35,-20))
	if not await _save_frame(folder.path_join("267-map-pan.png")):
		quit(1)
		return
	session.world.map_exploration.restore([])
	for z in range(-40,125,8):
		session.world.map_exploration.reveal(Vector2(0,z))
	session.world.map_exploration.reveal(Vector2(-38,0))
	session.overview_map.reset_view()
	session.show_map("playing")
	if not await _save_frame(folder.path_join("268-map-exploration-overview.png")):
		quit(1)
		return
	session.overview_map.center_on_player()
	if not await _save_frame(folder.path_join("269-map-exploration-detail.png")):
		quit(1)
		return
	session.world.player_statistics.restore({"active_seconds":5420.0,"walking_metres":1650.0,"driving_metres":4380.0})
	session.show_statistics()
	if not await _save_frame(folder.path_join("270-player-statistics.png")):
		quit(1)
		return
	session.resume_game()
	paused = true
	quality_camera.make_current()
	if not await _capture_silvercrest(session.world,quality_camera,folder):
		quit(1)
		return
	print("RYU_CAPTURE_COMPLETE")
	paused = false
	quit(0)

func _capture_silvercrest(world, camera: Camera3D, folder: String) -> bool:
	world.hud_layer.hide()
	world.world_clock.running = false
	world.weather.running = false
	world.weather.automatic = false
	world.weather.set_weather("Clear",true)
	world.weather.wetness = 0.0
	world.weather.snow_cover = 0.0
	world.weather._apply()
	world.world_clock.set_hour(12.0)
	camera.fov = 70.0
	for shot in [
		[Vector3(-119,23,-259),Vector3(-106,14,-286),"271-silvercrest-pass.png"],
		[Vector3(-113,16.3,-282),Vector3(-100,15.0,-287),"272-silvercrest-rest-area.png"],
		[Vector3(-112,17.0,-299),Vector3(-126,14.0,-310),"273-silvercrest-road-and-rocks.png"]]:
		camera.global_position = shot[0]
		camera.look_at(shot[1])
		camera.make_current()
		if not await _save_frame(folder.path_join(shot[2])):
			return false
	return true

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
