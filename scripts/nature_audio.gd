extends Node3D
## Town-edge ambience complements existing rural landmark audio.
const RATE := 16000
const SITES: Array[Vector3] = [Vector3(-25,0,-18),Vector3(25,0,-18),Vector3(-25,0,20),Vector3(25,0,20)]
var wind_voice: AudioStreamPlayer3D
var insect_voice: AudioStreamPlayer3D
var bird_voice: AudioStreamPlayer3D
var bird_samples: Array[AudioStreamWAV] = []
var wind_level := 0.0
var insect_level := 0.0
var bird_timer := 4.0
var bird_count := 0
var active_site := -1

func _ready() -> void:
	wind_voice = _make_voice("TownEdgeWind",_make_sound(0,0),38.0)
	insect_voice = _make_voice("NightInsects",_make_sound(1,0),30.0)
	for variant in range(3):
		bird_samples.append(_make_sound(2,variant))
	bird_voice = _make_voice("DayBirds",bird_samples[0],32.0)

func _make_voice(label: String, stream: AudioStreamWAV, distance: float) -> AudioStreamPlayer3D:
	var voice := AudioStreamPlayer3D.new()
	voice.name = label
	voice.stream = stream
	voice.unit_size = 8.0
	voice.max_distance = distance
	voice.volume_db = -60.0
	add_child(voice)
	return voice

func _make_sound(kind: int, variant: int) -> AudioStreamWAV:
	var random := RandomNumberGenerator.new()
	random.seed = 5729+kind*113+variant*71
	var frames := RATE*4 if kind!=2 else RATE
	var data := PackedByteArray()
	data.resize(frames*2)
	var low := 0.0
	for i in range(frames):
		var time := float(i)/RATE
		var value := 0.0
		if kind==0:
			low = lerpf(low,random.randf_range(-1.0,1.0),0.025)
			value = low*(0.65+0.25*sin(time*TAU*0.75))
		elif kind==1:
			var pulse := pow(maxf(0.0,sin(time*TAU*3.0)),3.0)
			value = (sin(time*TAU*2950.0)+0.4*sin(time*TAU*3180.0))*pulse*0.12
		else:
			var u := fposmod(time,0.31)-0.055
			if u>=0.0 and u<0.16 and time<0.85:
				var frequency := 1450.0+float(variant)*230.0
				value = sin(TAU*(frequency*u+1200.0*u*u))*sin(PI*u/0.16)*0.45
		var fade := minf(1.0,minf(float(i),float(frames-1-i))/80.0)
		data.encode_s16(i*2,roundi(clampf(value*fade,-1.0,1.0)*26000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	if kind!=2:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = frames
	return stream

func nearest_site(point: Vector3) -> int:
	# Do not overlap the authored rural bird, creek and mountain sources.
	if absf(point.x)>65.0 or absf(point.z)>38.0 or point.y< -0.5 or point.y>4.0:
		return -1
	var closest := -1
	var best := 38.0*38.0
	for i in range(SITES.size()):
		var distance := point.distance_squared_to(SITES[i])
		if distance<best:
			best = distance
			closest = i
	return closest

func _loop(voice: AudioStreamPlayer3D, level: float) -> void:
	voice.volume_db = linear_to_db(maxf(level,0.001))
	if level>0.005:
		if not voice.playing:
			voice.play()
	elif voice.playing:
		voice.stop()

func update_ambience(delta: float, point: Vector3, daylight: float, wind_speed: float, rain: float, temperature: float, on_foot: bool) -> void:
	var dt := maxf(delta,0.0)
	var site := nearest_site(point) if on_foot else -1
	if site!=active_site:
		bird_voice.stop()
		bird_timer = 4.0
		active_site = site
		if site>=0:
			wind_voice.position = SITES[site]+Vector3(0,3.5,0)
			insect_voice.position = SITES[site]+Vector3(2,0.5,0)
			bird_voice.position = SITES[site]+Vector3(-2,4.0,1)
	var dry := 1.0-smoothstep(0.15,0.85,rain)
	var night := 1.0-smoothstep(0.08,0.35,daylight)
	var warmth := smoothstep(5.0,16.0,temperature)
	var wind_target := (0.055+0.10*smoothstep(0.4,8.0,wind_speed)) if site>=0 else 0.0
	var insect_target := 0.12*night*warmth*dry if site>=0 else 0.0
	wind_level = move_toward(wind_level,wind_target,dt*0.45)
	insect_level = move_toward(insect_level,insect_target,dt*0.30)
	_loop(wind_voice,wind_level)
	_loop(insect_voice,insect_level)
	if site<0 or daylight<0.35 or rain>0.55:
		bird_voice.stop()
		bird_timer = 4.0
		return
	bird_timer -= dt
	if bird_timer<=0.0:
		bird_voice.stream = bird_samples[bird_count%bird_samples.size()]
		bird_voice.volume_db = -22.0
		bird_voice.pitch_scale = 0.96+0.04*float(bird_count%3)
		bird_voice.play()
		bird_count += 1
		bird_timer = 9.0+float(bird_count%4)*2.5
