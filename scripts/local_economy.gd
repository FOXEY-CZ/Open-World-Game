extends RefCounted
## Local prototype economy. Future multiplayer must validate purchases on the server.
const FARM_REWARD := 40
const RACE_REWARD := 35
var races_completed := 0
var race_best_time := 0.0
var city_races_completed := 0
var city_race_best_time := 0.0

func complete_city_race(elapsed: float) -> bool:
	if not is_finite(elapsed) or elapsed<=0.0 or elapsed>50.0 or city_races_completed>=MAX_DELIVERIES or cash>MAX_CASH-65:
		return false
	city_races_completed += 1
	cash += 65
	city_race_best_time = elapsed if city_race_best_time<=0.0 else minf(city_race_best_time,elapsed)
	return true
const COFFEE_PRICE := 4
const COFFEE_DURATION := 20.0
var farm_step := 0 # 0 idle; 1–3 checkpoints; 4 return to board.
var farm_shifts := 0
const START_CASH := 100
const MAX_CASH := 1000000
const MAX_STACK := 20
const CATALOG := {"water": {"label":"Bottled water","price":3}, "snack":{"label":"Snack bar","price":5}, "flashlight_batteries":{"label":"Spare batteries","price":12}}
const DELIVERY_REWARD := 25
const DELIVERY_JOBS := {"meadows":{"label":"Northstar Meadows","reward":25},"waterworks":{"label":"Old Waterworks","reward":45},"cabin":{"label":"Valley Forest Cabin","reward":60}}
var delivery_id := "meadows"
const MAX_DELIVERIES := 100000
const ITEM_DURATION := {"water":20.0,"snack":40.0,"flashlight_batteries":90.0}
var delivery_active := false
var parcel_in_trunk := false
var deliveries_completed := 0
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
	return DELIVERY_JOBS.has(id) and not delivery_active and farm_step==0 and deliveries_completed<MAX_DELIVERIES and cash<=MAX_CASH-int(DELIVERY_JOBS[id].reward)

func accept_delivery(id: String = "meadows") -> bool:
	if not can_accept_delivery(id):
		return false
	delivery_active = true
	delivery_id = id
	parcel_in_trunk = false
	return true

func can_start_farm() -> bool:
	return farm_step==0 and not delivery_active and farm_shifts<MAX_DELIVERIES and cash<=MAX_CASH-FARM_REWARD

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
	deliveries_completed += 1
	cash += delivery_reward()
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

func snapshot() -> Dictionary:
	return {"city_races_completed":city_races_completed,"city_race_best_time":city_race_best_time,"races_completed":races_completed,"race_best_time":race_best_time,"farm_step":farm_step,"farm_shifts":farm_shifts,"cash":cash,"inventory":inventory.duplicate(true),"delivery_active":delivery_active,"delivery_id":delivery_id,"parcel_in_trunk":parcel_in_trunk,"deliveries_completed":deliveries_completed,"sprint_bonus_remaining":sprint_bonus_remaining,"light_bonus_remaining":light_bonus_remaining}

func restore(data: Dictionary) -> void:
	city_races_completed = int(data.get("city_races_completed",0))
	city_race_best_time = float(data.get("city_race_best_time",0.0))
	races_completed = int(data.get("races_completed",0))
	race_best_time = float(data.get("race_best_time",0.0))
	farm_step = int(data.get("farm_step",0))
	farm_shifts = int(data.get("farm_shifts",0))
	cash = int(data.get("cash",START_CASH))
	delivery_active = bool(data.get("delivery_active",false))
	delivery_id = str(data.get("delivery_id","meadows")) if delivery_active else "meadows"
	parcel_in_trunk = delivery_active and bool(data.get("parcel_in_trunk",false))
	deliveries_completed = int(data.get("deliveries_completed",0))
	sprint_bonus_remaining = float(data.get("sprint_bonus_remaining",0.0))
	light_bonus_remaining = float(data.get("light_bonus_remaining",0.0))
	inventory = {}
	for id in data.get("inventory",{}):
		var amount := int(data.inventory[id])
		if amount>0:
			inventory[id] = amount
