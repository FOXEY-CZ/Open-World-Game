extends "res://scripts/test_vehicle.gd"

var traffic_id := ""
var cruise_speed := 6.5
var lane_x := 2.0
var direction := -1.0
var observer: CharacterBody3D
var blocked := false
var completed_trips := 0
var traffic_active := true

func _ready() -> void:
	traffic_visual = true
	super._ready()
	collision_mask = 3
	rotation.y = 0.0 if direction < 0.0 else PI

func _physics_process(delta: float) -> void:
	if not traffic_active:
		return
	var forward := Vector3(0,0,direction)
	var remaining := (41.0*direction-global_position.z)*direction
	# Sweep the complete car shape ahead, including pedestrian bodies.
	var look_distance := maxf(2.0,speed*0.45+speed*speed/12.0+1.0)
	blocked = test_move(global_transform,forward*look_distance)
	var target := 0.0 if blocked else minf(cruise_speed,sqrt(maxf(0.0,remaining-0.15)*8.0))
	var slowing := target < speed-0.05
	speed = move_toward(speed,target,delta*(7.0 if slowing else 2.6))
	var hit := move_and_collide(forward*speed*delta)
	if hit != null:
		speed = 0.0
		blocked = true
	velocity = forward*speed
	wheel_spin = fposmod(wheel_spin-speed*delta/0.34,TAU)
	for rotor in wheel_rotors:
		rotor.rotation.x = wheel_spin
	_update_signals(blocked or slowing)
	# Prototype road ends at the map boundary. Recycle only away from the player
	# and only if the destination shape is clear; no teleport beside the player.
	if remaining < 0.4 and speed < 0.3:
		_try_recycle()

func _try_recycle() -> void:
	var destination := Vector3(lane_x,0.02,-41.0*direction)
	if not is_instance_valid(observer):
		return
	if observer.global_position.distance_to(global_position) < 18.0 or observer.global_position.distance_to(destination) < 18.0:
		return
	var from := global_transform
	from.origin = destination
	if test_move(from,Vector3.ZERO,null,0.02,true):
		return
	global_position = destination
	completed_trips += 1
	blocked = false
