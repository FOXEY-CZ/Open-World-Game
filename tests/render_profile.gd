extends SceneTree
# Diagnostic only: real rendered frames, no fixed FPS or disabled render loop.
const DeviceSettings = preload("res://scripts/device_settings.gd")
const WARMUP := 30
const SAMPLES := 90
const SETTLE_PHYSICS := 90

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/prototype.tscn") as PackedScene
	if scene==null or DisplayServer.get_name()=="headless":
		push_error("Performance sample requires a rendering display")
		quit(1)
		return
	# Godot 4.3 has no get_current_rendering_method(). Require the explicit
	# Compatibility command-line selection and check that no RD backend exists.
	var args := OS.get_cmdline_user_args()
	if not "--profile-compatibility" in args or RenderingServer.get_rendering_device()!=null:
		push_error("Performance profile requires Compatibility renderer and --profile-compatibility user argument")
		quit(1)
		return
	var settings := DeviceSettings.new()
	var report: Array[Dictionary] = []
	var views := [
		{"id":"city_overview","eye":Vector3(27,14,23),"target":Vector3(0,1,-8)},
		{"id":"east_residential","eye":Vector3(38,5.4,32),"target":Vector3(26.5,2.4,5)}
	]
	for mode in ["frozen","live"]:
		for quality in range(3):
			for view in views:
				paused = false
				var world := scene.instantiate()
				root.add_child(world)
				var camera := Camera3D.new()
				world.add_child(camera)
				# Never persist benchmark options to player preferences.
				if not settings.set_options(quality,2,1,false):
					quit(1)
					return
				settings.apply(world)
				camera.global_position = view.eye
				camera.look_at(view.target)
				camera.fov = 70.0
				camera.make_current()
				for i in range(SETTLE_PHYSICS):
					await physics_frame
				paused = mode=="frozen"
				for i in range(WARMUP):
					await RenderingServer.frame_post_draw
				var timings: Array[float] = []
				var calls := 0.0
				var primitives := 0.0
				var objects := 0.0
				var previous := Time.get_ticks_usec()
				for i in range(SAMPLES):
					await RenderingServer.frame_post_draw
					var now := Time.get_ticks_usec()
					timings.append(float(now-previous)/1000.0)
					previous = now
					calls += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
					primitives += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
					objects += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
				timings.sort()
				var total := 0.0
				for ms in timings:
					total += ms
				if total<=0.0 or calls<=0.0 or primitives<=0.0 or objects<=0.0:
					push_error("Performance sample did not render valid frames")
					quit(1)
					return
				var entry := {
					"mode":mode,"view":view.id,"quality":quality,"frames":SAMPLES,
					"mean_ms":total/float(SAMPLES),
					"p50_ms":timings[ceili(SAMPLES*0.50)-1],
					"p95_ms":timings[ceili(SAMPLES*0.95)-1],
					"mean_fps":1000.0*float(SAMPLES)/total,
					"mean_draw_calls":calls/float(SAMPLES),
					"mean_primitives":primitives/float(SAMPLES),
					"mean_objects":objects/float(SAMPLES)
				}
				report.append(entry)
				print("PERF ",JSON.stringify(entry))
				paused = false
				world.queue_free()
				await process_frame
				await process_frame
	if report.size()!=12:
		push_error("Incomplete performance sample matrix")
		quit(1)
		return
	var output := FileAccess.open("user://render_profile.json",FileAccess.WRITE)
	if output==null:
		push_error("Cannot write performance report")
		quit(1)
		return
	output.store_string(JSON.stringify({"version":ProjectSettings.get_setting("application/config/version"),"resolution":str(root.size),"renderer":"gl_compatibility","adapter":RenderingServer.get_video_adapter_name(),"adapter_api":RenderingServer.get_video_adapter_api_version(),"engine":str(Engine.get_version_info()["string"]),"samples":report},"\t"))
	output.close()
	print("PERF_REPORT ",ProjectSettings.globalize_path("user://render_profile.json"))
	quit(0)
