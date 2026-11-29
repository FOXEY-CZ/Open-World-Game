extends "res://scripts/traffic_vehicle.gd"
## First road-constrained pursuit unit; no off-road navigation or arrest yet.
var pursuit_active := false
var target_offset := 0.0
var beacon_phase := 0.0
var red_beacon: StandardMaterial3D
var blue_beacon: StandardMaterial3D
var siren: AudioStreamPlayer3D
var target_near_road := false
var has_contact := false
var last_seen := Vector3.ZERO
var response_state := "idle"
var search_elapsed := 0.0
var dispatch_points: Array[Vector3] = [Vector3(2,0.02,112),Vector3(-2,0.02,150),Vector3(2,0.02,56)]

func _ready() -> void:
	body_color = Color("#283c55")
	super._ready()
	_box(self,Vector3(0,1.52,0.28),Vector3(0.94,0.08,0.24),Color("#20272d"))
	red_beacon = _lamp_material(Color("#ff3030"))
	blue_beacon = _lamp_material(Color("#347aff"))
	_lamp(Vector3(-0.25,1.60,0.28),Vector3(0.40,0.10,0.21),red_beacon)
	_lamp(Vector3(0.25,1.60,0.28),Vector3(0.40,0.10,0.21),blue_beacon)
	for side in [-1.0,1.0]:
		_box(self,Vector3(side*0.895,0.73,0.15),Vector3(0.018,0.30,1.35),Color("#dedfd7"))
		var badge := Label3D.new()
		badge.text = "POLICE"
		badge.font_size = 48
		badge.pixel_size = 0.0026
		badge.modulate = Color("#203145")
		badge.outline_size = 0
		badge.position = Vector3(side*0.91,0.75,0.15)
		badge.rotation.y = side*PI/2.0
		add_child(badge)
	siren = AudioStreamPlayer3D.new()
	siren.name = "PoliceSiren"
	siren.stream = _make_siren()
	siren.volume_db = -17.0
	siren.max_distance = 55.0
	add_child(siren)
	deactivate()

func _make_siren() -> AudioStreamWAV:
	var rate := 22050
	var frames := rate*2
	var pcm := PackedByteArray()
	pcm.resize(frames*2)
	var phase := 0.0
	for i in range(frames):
		var t := float(i)/float(rate)
		var frequency := 650.0+350.0*(0.5-0.5*cos(TAU*t/2.0))
		phase += TAU*frequency/float(rate)
		var envelope := minf(1.0,minf(float(i),float(frames-1-i))/100.0)
		pcm.encode_s16(i*2,roundi(sin(phase)*envelope*16000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = pcm
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	return stream

func deactivate() -> void:
	pursuit_active = false
	traffic_active = false
	collision_layer = 0
	collision_mask = 0
	speed = 0.0
	velocity = Vector3.ZERO
	target_near_road = false
	has_contact = false
	response_state = "idle"
	search_elapsed = 0.0
	hide()
	red_beacon.emission_energy_multiplier = 0.0
	blue_beacon.emission_energy_multiplier = 0.0
	siren.stop()

func deploy(target: Vector3) -> bool:
	if pursuit_active:
		return true
	collision_mask = 11 # Include deployed race rival in dispatch clearance and driving.
	for point in dispatch_points:
		reset_route_position(point)
		if global_position.distance_to(target)<22.0 or test_move(global_transform,Vector3.ZERO,null,0.001,true):
			continue
		collision_layer = 1
		pursuit_active = true
		traffic_active = true
		show()
		beacon_phase = 0.0
		last_seen = target
		response_state = "search"
		has_contact = false
		search_elapsed = 0.0
		siren.play()
		return true
	collision_mask = 0
	return false

func follow_target(target: Vector3, level: int) -> void:
	if not pursuit_active:
		return
	target_offset = route.get_closest_offset(target)
	var projected := route.sample_baked(target_offset)
	target_near_road = target.distance_to(projected)<12.0
	var gap := fposmod(target_offset-route_distance,route.get_baked_length())
	var separation := global_position.distance_to(projected)
	# Pursue the projected target along the road, stopping short of its position.
	cruise_speed = 0.0 if gap<6.0 or separation<5.0 else 12.0+float(clampi(level,1,3))*1.5

func observe_target(target: Vector3, visible_target: bool, level: int, delta: float) -> void:
	if not pursuit_active:
		return
	has_contact = visible_target
	if has_contact:
		last_seen = target
		response_state = "pursuit"
		search_elapsed = 0.0
		follow_target(target,level)
	else:
		response_state = "search"
		search_elapsed += maxf(delta,0.0)
		follow_target(last_seen,level)
		if search_elapsed>5.0 and is_zero_approx(cruise_speed):
			# Continue a slow road sweep once the last known point is reached.
			cruise_speed = 5.0
		else:
			cruise_speed = minf(cruise_speed,8.0)

func update_beacons(delta: float) -> void:
	if not pursuit_active:
		return
	beacon_phase = fposmod(beacon_phase+maxf(delta,0.0),0.8)
	red_beacon.emission_energy_multiplier = 4.0 if beacon_phase<0.4 else 0.2
	blue_beacon.emission_energy_multiplier = 0.2 if beacon_phase<0.4 else 4.0

func _physics_process(delta: float) -> void:
	if not pursuit_active:
		return
	super._physics_process(delta)
	update_beacons(delta)
