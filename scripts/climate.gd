extends Node3D
## Prototype region climate. Other regions can use different profiles later.
const YEAR_DAYS := 360
const SEASON_DAYS := 90
const START_OFFSET := 135
const SEASONS := ["Spring","Summer","Autumn","Winter"]
const MEAN_TEMPERATURES := [12.0,23.0,10.0,-2.0]
const LEAF_COLORS := [Color("#8ca85a"),Color("#55783e"),Color("#c68d43"),Color("#817a65")]
const EVERGREEN_COLORS := [Color("#486440"),Color("#385b35"),Color("#455b36"),Color("#3c5044")]
const GRASS_COLORS := [Color("#90a35c"),Color("#71824b"),Color("#a08b56"),Color("#827c6a")]
var clock
var weather
var landscape
var materials: Dictionary
var running := true
var refresh_timer := 0.0
var year := 1
var day_of_year := START_OFFSET+1
var season_day := 46
var season := "Summer"
var temperature_c := 20.0
var leaf_color := Color("#55783e")
var evergreen_color := Color("#385b35")
var grass_color := Color("#71824b")

func configure(world_clock, world_weather, world_landscape, world_materials: Dictionary) -> void:
	clock = world_clock
	weather = world_weather
	landscape = world_landscape
	materials = world_materials
	refresh()

func refresh() -> void:
	var total: int = maxi(clock.day-1,0)+START_OFFSET
	var index := posmod(total,YEAR_DAYS)
	year = floori(float(total)/YEAR_DAYS)+1
	day_of_year = index+1
	season = SEASONS[floori(float(index)/SEASON_DAYS)]
	season_day = posmod(index,SEASON_DAYS)+1
	# Smoothly interpolate season midpoints; no sudden visual jump at a boundary.
	var phase := fposmod((float(index)+float(clock.hour)/24.0-45.0)/90.0,4.0)
	var a := floori(phase)
	var b := (a+1)%4
	var blend := smoothstep(0.0,1.0,phase-float(a))
	leaf_color = LEAF_COLORS[a].lerp(LEAF_COLORS[b],blend)
	evergreen_color = EVERGREEN_COLORS[a].lerp(EVERGREEN_COLORS[b],blend)
	grass_color = GRASS_COLORS[a].lerp(GRASS_COLORS[b],blend)
	var seasonal_mean := lerpf(MEAN_TEMPERATURES[a],MEAN_TEMPERATURES[b],blend)
	var daily_cycle := cos((float(clock.hour)-15.0)*TAU/24.0)
	var cloud: float = weather.state.x
	var rainfall: float = weather.state.y
	temperature_c = seasonal_mean+daily_cycle*lerpf(6.0,2.0,cloud)-rainfall*2.0
	weather.set_air_temperature(temperature_c)
	var seasonal_sun := cos((float(index)-135.0)*TAU/YEAR_DAYS)
	clock.set_seasonal_sun(12.0+seasonal_sun*3.5,49.0+seasonal_sun*21.0)
	landscape.set_climate_palette(leaf_color,evergreen_color,grass_color)
	for material in materials.values():
		if material is ShaderMaterial and int(material.get_shader_parameter("surface_kind")) in [1,9]:
			material.set_shader_parameter("climate_grass_color",grass_color)
			material.set_shader_parameter("climate_grass_amount",0.48)

func _process(delta: float) -> void:
	if not running:
		return
	refresh_timer += delta
	if refresh_timer>=0.5:
		refresh_timer = 0.0
		refresh()

func summary_text() -> String:
	return "%s %d | %d C" % [season,season_day,roundi(temperature_c)]
