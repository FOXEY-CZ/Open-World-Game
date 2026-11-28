extends Node
## Original synthesized audio, with two bounded playback voices and no external assets.
const RATE := 16000
const PROFILES := {
	"asphalt":Vector3(0.15,0.42,0.18),
	"concrete":Vector3(0.13,0.54,0.20),
	"gravel":Vector3(0.24,0.88,0.12),
	"soil":Vector3(0.20,0.27,0.26),
	"grass":Vector3(0.22,0.38,0.09),
	"snow":Vector3(0.25,0.66,0.09),
	"water":Vector3(0.28,0.62,0.08)
}
var samples: Dictionary = {}
var step_voice: AudioStreamPlayer
var rain_voice: AudioStreamPlayer
var step_count := 0
var step_distance := 0.0
var last_surface := ""
var last_variant := -1
var rain_level := 0.0

func _ready() -> void:
	for kind in PROFILES:
		var variants: Array[AudioStreamWAV] = []
		for variant in range(3):
			variants.append(_make_step(PROFILES[kind],variant+31*str(kind).length()+int(str(kind).unicode_at(0))))
		samples[kind] = variants
	step_voice = AudioStreamPlayer.new()
	step_voice.name = "Footsteps"
	step_voice.volume_db = -13.0
	add_child(step_voice)
	rain_voice = AudioStreamPlayer.new()
	rain_voice.name = "RainAmbience"
	rain_voice.stream = _make_rain()
	rain_voice.volume_db = -60.0
	add_child(rain_voice)

func _wav(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream

func _make_step(profile: Vector3, seed: int) -> AudioStreamWAV:
	var random := RandomNumberGenerator.new()
	random.seed = seed
	var length := int(profile.x*RATE)
	var data := PackedByteArray()
	data.resize(length*2)
	var low := 0.0
	for i in range(length):
		var time := float(i)/RATE
		var noise := random.randf_range(-1.0,1.0)
		low = lerpf(low,noise,0.08)
		var attack := minf(1.0,time*180.0)
		var envelope := attack*pow(maxf(0.0,1.0-time/profile.x),2.0)
		var texture := 0.75+0.25*sin(time*TAU*(31.0+float(seed%17)))
		var impact := sin(time*TAU*(74.0+float(seed%19)))*exp(-time*38.0)*profile.z
		var value := (noise-low)*profile.y*texture*0.52+low*0.5+impact
		data.encode_s16(i*2,roundi(clampf(value*envelope,-1.0,1.0)*26000.0))
	return _wav(data)

func _make_rain() -> AudioStreamWAV:
	var random := RandomNumberGenerator.new()
	random.seed = 41921
	var frames := RATE*3
	var data := PackedByteArray()
	data.resize(frames*2)
	var low := 0.0
	for i in range(frames):
		var noise := random.randf_range(-1.0,1.0)
		low = lerpf(low,noise,0.16)
		var fade := minf(1.0,minf(float(i),float(frames-1-i))/80.0)
		var value := (noise-low)*0.20+low*0.42
		data.encode_s16(i*2,roundi(value*fade*25000.0))
	var stream := _wav(data)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func update_steps(delta: float,speed: float,grounded: bool,driving: bool,surface: String,water: float,snow: float) -> void:
	if driving or not grounded or speed<0.25:
		step_distance = 0.0
		if driving and step_voice.playing:
			step_voice.stop()
		return
	var kind := "water" if water>0.08 else ("snow" if snow>0.45 else surface)
	if not samples.has(kind):
		kind = "grass"
	var stride := lerpf(0.72,1.05,smoothstep(4.0,7.0,speed))
	step_distance += minf(speed*maxf(delta,0.0),stride)
	if step_distance<stride:
		return
	step_distance = fmod(step_distance,stride)
	last_variant = (last_variant+1)%3
	last_surface = kind
	step_count += 1
	step_voice.stream = samples[kind][last_variant]
	var effort := smoothstep(1.0,7.0,speed)
	step_voice.volume_db = lerpf(-18.0,-10.0,effort)
	step_voice.pitch_scale = 1.0+0.035*float(last_variant-1)+0.04*smoothstep(4.0,7.0,speed)
	step_voice.play()

func update_rain(delta: float,liquid: float,driving: bool) -> void:
	var target := clampf(liquid,0.0,1.0)*(0.42 if driving else 1.0)
	var dt := maxf(delta,0.0)
	rain_level = move_toward(rain_level,target,dt*0.8)
	# A lower pitch approximates rain heard through the cabin, without
	# a separate recording, filter bus or extra playback voice.
	rain_voice.pitch_scale = move_toward(rain_voice.pitch_scale,0.78 if driving else 1.0,dt*0.7)
	if rain_level>0.005:
		rain_voice.volume_db = linear_to_db(maxf(rain_level*0.30,0.001))
		if not rain_voice.playing:
			rain_voice.play()
	elif rain_voice.playing:
		rain_voice.stop()
