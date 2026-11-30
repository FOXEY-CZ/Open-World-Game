# Staged rendered-frame performance diagnostic (not applied)

Source reference #238 ea3e25d75ec411d79327b87b1b9caf23cd3f955a. Independent diagnostic for after verified garden integration. Create tests/render_profile.gd from the code below; first run on a verified baseline and then the candidate in the same runner, same resolution, rendering method, camera and quality. Actual frame intervals (not simulated delta), 30 warmup and 90 measured frames for two views and three quality settings. Report mean FPS, frame time p50/p95, render draw calls, primitives and objects, adapter, resolution and game version. No save/preferences writes (only user://render_profile.json). Do not use fixed-fps, headless or disable-render-loop; use same driver/resolution and --disable-vsync for reproducibility. Example Linux: `timeout 240s xvfb-run -a "$GODOT" --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 960x540 --disable-vsync --script res://tests/render_profile.gd`. Verify engine API, output and sample integrity before adding optional diagnostic job; don't substitute this for existing smoke/race/capture gates. No absolute FPS assertion on a shared software-rendered CI host. Dynamic actors/weather and runner load can vary, so run repeated samples; PC/Android physical-device performance still needs actual device measurements. This script has not run in Godot yet.

```gdscript
extends SceneTree
# Diagnostic only: real rendered frames, no fixed FPS or disabled render loop.
const DeviceSettings = preload("res://scripts/device_settings.gd")
const WARMUP := 30
const SAMPLES := 90

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := load("res://scenes/prototype.tscn") as PackedScene
	if scene==null or DisplayServer.get_name()=="headless":
		push_error("Performance sample requires a rendering display")
		quit(1)
		return
	var world := scene.instantiate()
	root.add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	var settings := DeviceSettings.new()
	var report: Array[Dictionary] = []
	var views := [
		{"id":"city_overview","eye":Vector3(27,14,23),"target":Vector3(0,1,-8)},
		{"id":"east_residential","eye":Vector3(38,5.4,32),"target":Vector3(26.5,2.4,5)}
	]
	for quality in range(3):
		# Never persist benchmark options to player preferences.
		if not settings.set_options(quality,2,1,false):
			quit(1)
			return
		settings.apply(world)
		for view in views:
			camera.global_position = view.eye
			camera.look_at(view.target)
			camera.fov = 70.0
			camera.make_current()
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
				calls += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
				primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
				objects += Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)
			timings.sort()
			var total := 0.0
			for ms in timings:
				total += ms
			if total<=0.0 or calls<=0.0 or primitives<=0.0:
				push_error("Performance sample did not render valid frames")
				quit(1)
				return
			var entry := {
				"view":view.id,"quality":quality,"frames":SAMPLES,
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
	var output := FileAccess.open("user://render_profile.json",FileAccess.WRITE)
	if output==null:
		push_error("Cannot write performance report")
		quit(1)
		return
	output.store_string(JSON.stringify({"version":ProjectSettings.get_setting("application/config/version"),"resolution":str(root.size),"renderer":RenderingServer.get_current_rendering_method(),"adapter":RenderingServer.get_video_adapter_name(),"samples":report},"\t"))
	output.close()
	print("PERF_REPORT ",ProjectSettings.globalize_path("user://render_profile.json"))
	quit(0)
```
