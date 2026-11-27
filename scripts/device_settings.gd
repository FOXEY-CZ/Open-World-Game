extends RefCounted
## Visual budgets only. Simulation and saved-world data are unaffected.
const DEFAULT_PATH := "user://device_settings.cfg"
const QUALITY_NAMES := ["Low","Balanced","High"]
const FPS_LIMITS := [30,60,0]
const SENSITIVITIES := [0.65,1.0,1.5]
const SENSITIVITY_NAMES := ["Slow","Normal","Fast"]
var path := DEFAULT_PATH
var quality := 2
var fps_option := 2
var sensitivity := 1

func _valid(value: Variant) -> bool:
	return value is int and value>=0 and value<3

func load_preferences() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(path)!=OK:
		return
	var q: Variant = cfg.get_value("graphics","quality",2)
	var f: Variant = cfg.get_value("graphics","fps_option",2)
	var s: Variant = cfg.get_value("controls","sensitivity",1)
	quality = int(q) if _valid(q) else 2
	fps_option = int(f) if _valid(f) else 2
	sensitivity = int(s) if _valid(s) else 1

func set_options(q: int, f: int, s: int, persist: bool = true) -> bool:
	if not _valid(q) or not _valid(f) or not _valid(s):
		return false
	if persist:
		var cfg := ConfigFile.new()
		cfg.set_value("graphics","quality",q)
		cfg.set_value("graphics","fps_option",f)
		cfg.set_value("controls","sensitivity",s)
		if cfg.save(path)!=OK:
			return false
	quality = q
	fps_option = f
	sensitivity = s
	return true

func apply(world) -> void:
	var sun: DirectionalLight3D = world.get_node("Sun")
	sun.shadow_enabled = quality!=0
	sun.directional_shadow_max_distance = [35.0,55.0,85.0][quality]
	world.world_clock.active_lamp_budget = [3,5,8][quality]
	world.world_clock._update_lamp_budget()
	var grass := world.landscape.get_node("VergeGrass") as MultiMeshInstance3D
	grass.multimesh.visible_instance_count = [120,280,480][quality]
	world.weather.rain.amount = [100,200,320][quality]
	world.weather.snow.amount = [60,120,180][quality]
	world.player.look_sensitivity = SENSITIVITIES[sensitivity]
	Engine.max_fps = FPS_LIMITS[fps_option]
