extends Node3D
## Shared synthesized loops; only nearby active vehicles use spatial voices.
const RATE := 16000
const MAX_DISTANCE := 35.0
var engine_stream: AudioStreamWAV
var tire_stream: AudioStreamWAV
var brake_stream: AudioStreamWAV
var voices: Dictionary = {}

func _ready() -> void:
	engine_stream = _make_loop(0)
	tire_stream = _make_loop(1)
	brake_stream = _make_loop(2)

func _make_loop(kind: int) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8701+kind*113
	var frames := RATE*2
	var data := PackedByteArray()
	data.resize(frames*2)
	var low := 0.0
	for i in range(frames):
		var time := float(i)/RATE
		var noise := rng.randf_range(-1.0,1.0)
		low = lerpf(low,noise,0.07 if kind==0 else 0.22)
		var value := 0.0
		match kind:
			0:
				var phase := time*TAU*40.0
				value = 0.40*sin(phase)+0.23*sin(phase*2.0)+0.10*sin(phase*3.0)+0.06*sin(phase*5.0)+low*0.18
			1:
				value = (noise-low)*0.20+low*0.40
			2:
				value = (sin(time*TAU*720.0)+0.35*sin(time*TAU*1080.0))*0.16+(noise-low)*0.12
		var fade := minf(1.0,minf(float(i),float(frames-1-i))/80.0)
		data.encode_s16(i*2,roundi(clampf(value*fade,-1.0,1.0)*26000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _voice(parent: Node3D, label: String, stream: AudioStreamWAV) -> AudioStreamPlayer3D:
	var voice := AudioStreamPlayer3D.new()
	voice.name = label
	voice.stream = stream
	voice.unit_size = 3.0
	voice.max_distance = MAX_DISTANCE
	voice.volume_db = -60.0
	parent.add_child(voice)
	return voice

func register_vehicle(vehicle: Node3D, player_owned: bool) -> void:
	if voices.has(vehicle):
		return
	var engine := _voice(vehicle,"EngineAudio",engine_stream)
	var tires := _voice(vehicle,"TireAudio",tire_stream)
	var brake: AudioStreamPlayer3D = _voice(vehicle,"BrakeAudio",brake_stream) if player_owned else null
	voices[vehicle] = {"engine":engine,"tires":tires,"brake":brake,"player":player_owned,"engine_level":0.0,"tire_level":0.0,"brake_level":0.0,"previous_speed":0.0,"engine_load":0.0,"engine_pitch":0.85}

func _apply_voice(voice: AudioStreamPlayer3D, level: float, pitch: float) -> void:
	if voice==null:
		return
	voice.pitch_scale = pitch
	voice.volume_db = linear_to_db(maxf(level,0.001))
	if level>0.005:
		if not voice.playing:
			voice.play()
	elif voice.playing:
		voice.stop()

func update_vehicle(vehicle: Node3D, delta: float, speed: float, active: bool, braking: bool, surface: String, wetness: float, listener: Vector3) -> void:
	if not voices.has(vehicle):
		return
	var state: Dictionary = voices[vehicle]
	var dt := maxf(delta,0.0)
	var motion := absf(speed)
	var near := active and vehicle.global_position.distance_squared_to(listener)<MAX_DISTANCE*MAX_DISTANCE
	var ratio := clampf(motion/15.0,0.0,1.0)
	var target_load := clampf((motion-float(state["previous_speed"]))/maxf(dt,0.001)/5.0,0.0,1.0) if near else 0.0
	var load := move_toward(float(state["engine_load"]),target_load,dt*3.0)
	state["engine_load"] = load
	var rough := 1.0 if surface in ["gravel","soil","grass"] else 0.45
	var engine_target := (0.18+0.20*ratio+0.09*load) if near else 0.0
	var tire_target := smoothstep(0.5,12.0,motion)*(0.10+0.12*rough+0.06*clampf(wetness,0.0,1.0)) if near else 0.0
	var brake_target := smoothstep(2.0,9.0,motion)*0.13 if near and braking and state["player"] else 0.0
	state["engine_level"] = move_toward(float(state["engine_level"]),engine_target,dt*1.6)
	state["tire_level"] = move_toward(float(state["tire_level"]),tire_target,dt*1.8)
	state["brake_level"] = move_toward(float(state["brake_level"]),brake_target,dt*2.0)
	state["previous_speed"] = motion
	# Smooth transient engine pitch; preserve speed-driven target and voice budget.
	state["engine_pitch"] = move_toward(float(state["engine_pitch"]),0.85+1.35*ratio+0.20*load,dt*2.4) if near else 0.85
	_apply_voice(state["engine"],state["engine_level"],state["engine_pitch"])
	_apply_voice(state["tires"],state["tire_level"],0.70+0.65*ratio)
	_apply_voice(state["brake"],state["brake_level"],0.85+0.30*ratio)
