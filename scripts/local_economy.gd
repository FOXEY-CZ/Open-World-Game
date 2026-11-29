extends RefCounted
## Local prototype economy. Future multiplayer must validate purchases on the server.
const FARM_REWARD := 40
const RACE_REWARD := 35
const CITY_RACE_REWARD := 65
var city_races_completed := 0
var city_race_best_time := 0.0
var races_completed := 0
var race_best_time := 0.0
var race_in_progress := false
const COFFEE_PRICE := 4
const COFFEE_DURATION := 20.0
var farm_step := 0 # 0 idle; 1–3 checkpoints; 4 return to board.
var farm_shifts := 0
const CLEANUP_REWARD := 30
const CLEANUP_ALL := 7
var cleanup_active := false
var cleanup_mask := 0
var cleanup_shifts := 0
const TAXI_REWARD := 55
const TAXI_JOBS := {"rest_town":{"pickup":"Pineway Rest Area","dropoff":"West turnaround","reward":55},"town_service":{"pickup":"West turnaround","dropoff":"Pineway Service","reward":35},"service_rest":{"pickup":"Pineway Service","dropoff":"Pineway Rest Area","reward":25}}
var taxi_id := "rest_town"
var taxi_earnings := 0
const TAXI_CLEAN_BONUS := 10
var taxi_damage := 0.0
var taxi_last_condition := -1.0
var taxi_rated_trips := 0
var taxi_stars_total := 0
var taxi_stage := 0 # 0 idle, 1 pickup, 2 passenger onboard
var taxi_trips := 0
const START_CASH := 100
const MAX_CASH := 1000000
const MAX_STACK := 20
const CATALOG := {"water": {"label":"Bottled water","price":3}, "snack":{"label":"Snack bar","price":5}, "flashlight_batteries":{"label":"Spare batteries","price":12}}
const DELIVERY_REWARD := 25
const DELIVERY_JOBS := {"meadows":{"label":"Northstar Meadows","reward":25},"waterworks":{"label":"Old Waterworks","reward":45},"cabin":{"label":"Valley Forest Cabin","reward":60},"farm_supplies":{"label":"Alder Farm","reward":40},"rest_supplies":{"label":"Pineway Rest Area","reward":35}}
var delivery_id := "meadows"
const MAX_DELIVERIES := 100000
const ITEM_DURATION := {"water":20.0,"snack":40.0,"flashlight_batteries":90.0}
var delivery_active := false
var parcel_in_trunk := false
var deliveries_completed := 0
var recorded_delivery_count := 0
var recorded_delivery_earnings := 0
var sprint_bonus_remaining := 0.0
var light_bonus_remaining := 0.0
var cash := START_CASH
var inventory: Dictionary = {}

func can_buy(id: String) -> bool:
	return CATALOG.has(id) and cash>=int(CATALOG[id].price) and int(inventory.get(id,0))<MAX_STACK

func buy(id: String) -> bool:
	if not can_buy(id):
		return false
	cash -= int(CATALOG[id].price)
	inventory[id] = int(inventory.get(id,0))+1
	return true

func can_buy_coffee() -> bool:
	return cash>=COFFEE_PRICE and sprint_bonus_remaining<=0.0

func buy_coffee() -> bool:
	if not can_buy_coffee():
		return false
	cash -= COFFEE_PRICE
	sprint_bonus_remaining = COFFEE_DURATION
	return true

func can_use(id: String) -> bool:
	return ITEM_DURATION.has(id) and int(inventory.get(id,0))>0

func use(id: String) -> bool:
	if not can_use(id):
		return false
	var count := int(inventory[id])-1
	if count==0:
		inventory.erase(id)
	else:
		inventory[id] = count
	if id=="flashlight_batteries":
		light_bonus_remaining = maxf(light_bonus_remaining,float(ITEM_DURATION[id]))
	else:
		sprint_bonus_remaining = maxf(sprint_bonus_remaining,float(ITEM_DURATION[id]))
	return true

func advance(delta: float) -> void:
	sprint_bonus_remaining = maxf(0.0,sprint_bonus_remaining-maxf(delta,0.0))
	light_bonus_remaining = maxf(0.0,light_bonus_remaining-maxf(delta,0.0))

func delivery_reward() -> int:
	return int(DELIVERY_JOBS[delivery_id].reward)

func delivery_label() -> String:
	return str(DELIVERY_JOBS[delivery_id].label)

func can_accept_delivery(id: String = "meadows") -> bool:
	return not race_in_progress and DELIVERY_JOBS.has(id) and not delivery_active and not cleanup_active and taxi_stage==0 and farm_step==0 and deliveries_completed<MAX_DELIVERIES and cash<=MAX_CASH-int(DELIVERY_JOBS[id].reward)

func accept_delivery(id: String = "meadows") -> bool:
	if not can_accept_delivery(id):
		return false
	delivery_active = true
	delivery_id = id
	parcel_in_trunk = false
	return true

func can_start_farm() -> bool:
	return not race_in_progress and farm_step==0 and not delivery_active and not cleanup_active and taxi_stage==0 and farm_shifts<MAX_DELIVERIES and cash<=MAX_CASH-FARM_REWARD

func advance_farm(step: int) -> bool:
	if step==0:
		if not can_start_farm():
			return false
		farm_step = 1
		return true
	if step!=farm_step or delivery_active or step<1 or step>4:
		return false
	if step==4:
		if cash>MAX_CASH-FARM_REWARD or farm_shifts>=MAX_DELIVERIES:
			return false
		cash += FARM_REWARD
		farm_shifts += 1
		farm_step = 0
	else:
		farm_step += 1
	return true

func taxi_reward() -> int:
	return int(TAXI_JOBS[taxi_id].reward)

func can_start_taxi(id: String = "rest_town") -> bool:
	return not race_in_progress and TAXI_JOBS.has(id) and taxi_stage==0 and not cleanup_active and not delivery_active and farm_step==0 and taxi_trips<MAX_DELIVERIES and cash<=MAX_CASH-int(TAXI_JOBS[id].reward)

func start_taxi(id: String = "rest_town") -> bool:
	if not can_start_taxi(id):
		return false
	taxi_id = id
	taxi_damage = 0.0
	taxi_last_condition = -1.0
	taxi_stage = 1
	return true

func board_taxi(condition: float = -1.0) -> bool:
	if taxi_stage!=1:
		return false
	taxi_stage = 2
	taxi_damage = 0.0
	taxi_last_condition = condition if is_finite(condition) and condition>=0.0 and condition<=100.0 else -1.0
	return true

func sample_taxi_condition(condition: float) -> void:
	if taxi_stage!=2 or taxi_last_condition<0.0 or not is_finite(condition) or condition<0.0 or condition>100.0:
		return
	taxi_damage = minf(100.0,taxi_damage+maxf(0.0,taxi_last_condition-condition))
	taxi_last_condition = condition

func taxi_stars() -> int:
	if taxi_stage!=2 or taxi_last_condition<0.0:
		return 0
	if taxi_damage<0.01:
		return 5
	if taxi_damage<5.0:
		return 4
	if taxi_damage<15.0:
		return 3
	if taxi_damage<30.0:
		return 2
	return 1

func taxi_bonus() -> int:
	return TAXI_CLEAN_BONUS if taxi_stars()==5 and cash<=MAX_CASH-taxi_reward()-TAXI_CLEAN_BONUS else 0

func finish_taxi() -> bool:
	if taxi_stage!=2 or taxi_trips>=MAX_DELIVERIES or cash>MAX_CASH-taxi_reward():
		return false
	var stars := taxi_stars()
	var reward := taxi_reward()+taxi_bonus()
	if stars>0:
		taxi_rated_trips += 1
		taxi_stars_total += stars
	cash += reward
	taxi_earnings += reward
	taxi_trips += 1
	taxi_stage = 0
	taxi_id = "rest_town"
	taxi_damage = 0.0
	taxi_last_condition = -1.0
	return true

func cancel_taxi() -> bool:
	if taxi_stage==0:
		return false
	taxi_stage = 0
	taxi_id = "rest_town"
	taxi_damage = 0.0
	taxi_last_condition = -1.0
	return true

func can_start_cleanup() -> bool:
	return not race_in_progress and not cleanup_active and not delivery_active and taxi_stage==0 and farm_step==0 and cleanup_shifts<MAX_DELIVERIES and cash<=MAX_CASH-CLEANUP_REWARD

func start_cleanup() -> bool:
	if not can_start_cleanup():
		return false
	cleanup_active = true
	cleanup_mask = 0
	return true

func collect_litter(index: int) -> bool:
	if not cleanup_active or index<0 or index>=3 or (cleanup_mask & (1<<index))!=0:
		return false
	cleanup_mask |= 1<<index
	return true

func cleanup_count() -> int:
	var count := 0
	for index in range(3):
		if (cleanup_mask & (1<<index))!=0:
			count += 1
	return count

func finish_cleanup() -> bool:
	if not cleanup_active or cleanup_mask!=CLEANUP_ALL or cleanup_shifts>=MAX_DELIVERIES or cash>MAX_CASH-CLEANUP_REWARD:
		return false
	cash += CLEANUP_REWARD
	cleanup_shifts += 1
	cancel_cleanup()
	return true

func cancel_cleanup() -> bool:
	if not cleanup_active:
		return false
	cleanup_active = false
	cleanup_mask = 0
	return true

func cancel_farm() -> bool:
	if farm_step==0:
		return false
	farm_step = 0
	return true

func cancel_delivery() -> bool:
	if not delivery_active:
		return false
	delivery_active = false
	parcel_in_trunk = false
	delivery_id = "meadows"
	return true

func transfer_parcel() -> bool:
	if not delivery_active:
		return false
	parcel_in_trunk = not parcel_in_trunk
	return true

func complete_delivery() -> bool:
	if not delivery_active or parcel_in_trunk or deliveries_completed>=MAX_DELIVERIES or cash>MAX_CASH-delivery_reward():
		return false
	delivery_active = false
	parcel_in_trunk = false
	var reward := delivery_reward()
	deliveries_completed += 1
	recorded_delivery_count += 1
	recorded_delivery_earnings += reward
	cash += reward
	delivery_id = "meadows"
	return true

func complete_race(elapsed: float) -> bool:
	if not is_finite(elapsed) or elapsed<=0.0 or elapsed>20.0 or races_completed>=MAX_DELIVERIES or cash>MAX_CASH-RACE_REWARD:
		return false
	races_completed += 1
	cash += RACE_REWARD
	if race_best_time<=0.0 or elapsed<race_best_time:
		race_best_time = elapsed
	return true

func complete_city_race(elapsed: float) -> bool:
	if races_completed<=0 or not is_finite(elapsed) or elapsed<=0.0 or elapsed>50.0 or city_races_completed>=MAX_DELIVERIES or cash>MAX_CASH-CITY_RACE_REWARD:
		return false
	city_races_completed += 1
	cash += CITY_RACE_REWARD
	city_race_best_time = elapsed if city_race_best_time<=0.0 else minf(city_race_best_time,elapsed)
	return true

func snapshot() -> Dictionary:
	return {"city_races_completed":city_races_completed,"city_race_best_time":city_race_best_time,"races_completed":races_completed,"race_best_time":race_best_time,"farm_step":farm_step,"farm_shifts":farm_shifts,"cleanup_active":cleanup_active,"cleanup_mask":cleanup_mask,"cleanup_shifts":cleanup_shifts,"taxi_stage":taxi_stage,"taxi_trips":taxi_trips,"taxi_id":taxi_id,"taxi_earnings":taxi_earnings,"taxi_damage":taxi_damage,"taxi_last_condition":taxi_last_condition,"taxi_rated_trips":taxi_rated_trips,"taxi_stars_total":taxi_stars_total,"cash":cash,"inventory":inventory.duplicate(true),"delivery_active":delivery_active,"delivery_id":delivery_id,"parcel_in_trunk":parcel_in_trunk,"deliveries_completed":deliveries_completed,"recorded_delivery_count":recorded_delivery_count,"recorded_delivery_earnings":recorded_delivery_earnings,"sprint_bonus_remaining":sprint_bonus_remaining,"light_bonus_remaining":light_bonus_remaining}

func restore(data: Dictionary) -> void:
	race_in_progress = false
	city_races_completed = int(data.get("city_races_completed",0))
	city_race_best_time = float(data.get("city_race_best_time",0.0))
	races_completed = int(data.get("races_completed",0))
	race_best_time = float(data.get("race_best_time",0.0))
	farm_step = int(data.get("farm_step",0))
	farm_shifts = int(data.get("farm_shifts",0))
	cleanup_active = bool(data.get("cleanup_active",false))
	cleanup_mask = int(data.get("cleanup_mask",0))
	cleanup_shifts = int(data.get("cleanup_shifts",0))
	taxi_stage = int(data.get("taxi_stage",0))
	taxi_trips = int(data.get("taxi_trips",0))
	taxi_id = str(data.get("taxi_id","rest_town")) if taxi_stage>0 else "rest_town"
	taxi_earnings = int(data.get("taxi_earnings",taxi_trips*TAXI_REWARD))
	taxi_damage = float(data.get("taxi_damage",0.0))
	taxi_last_condition = float(data.get("taxi_last_condition",-1.0))
	taxi_rated_trips = int(data.get("taxi_rated_trips",0))
	taxi_stars_total = int(data.get("taxi_stars_total",0))
	cash = int(data.get("cash",START_CASH))
	delivery_active = bool(data.get("delivery_active",false))
	delivery_id = str(data.get("delivery_id","meadows")) if delivery_active else "meadows"
	parcel_in_trunk = delivery_active and bool(data.get("parcel_in_trunk",false))
	deliveries_completed = int(data.get("deliveries_completed",0))
	recorded_delivery_count = int(data.get("recorded_delivery_count",0))
	recorded_delivery_earnings = int(data.get("recorded_delivery_earnings",0))
	sprint_bonus_remaining = float(data.get("sprint_bonus_remaining",0.0))
	light_bonus_remaining = float(data.get("light_bonus_remaining",0.0))
	inventory = {}
	for id in data.get("inventory",{}):
		var amount := int(data.inventory[id])
		if amount>0:
			inventory[id] = amount
