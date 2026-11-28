extends RefCounted
## Local prototype economy. Future multiplayer must validate purchases on the server.
const START_CASH := 100
const MAX_CASH := 1000000
const MAX_STACK := 20
const CATALOG := {"water": {"label":"Bottled water","price":3}, "snack":{"label":"Snack bar","price":5}, "flashlight_batteries":{"label":"Spare batteries","price":12}}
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

func snapshot() -> Dictionary:
	return {"cash":cash,"inventory":inventory.duplicate(true)}

func restore(data: Dictionary) -> void:
	cash = int(data.get("cash",START_CASH))
	inventory = {}
	for id in data.get("inventory",{}):
		var amount := int(data.inventory[id])
		if amount>0:
			inventory[id] = amount
