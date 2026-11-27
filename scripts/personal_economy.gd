extends RefCounted
## Local prototype only. Never accepted as authority by public servers.
## Currency: provisional Waymark (WM); store amounts as hundredths.
const START_CASH := 25000
const MAX_CASH := 100000000
const FUEL_PRICE := 160
const DELIVERY_PAY := 3500
const PICKUP := Vector3(27,0.05,75)
const DROPOFF := Vector3(-29,0.05,76)
var cash := START_CASH
var delivery_active := false
var last_delivery_day := 0

func money_text() -> String:
	return "WM %.2f" % (float(cash)/100.0)

func fuel_quote(current: float,capacity: float) -> Dictionary:
	if not is_finite(current) or not is_finite(capacity) or capacity<=0.0 or current<0.0 or current>=capacity:
		return {"liters":0.0,"cost":0}
	var missing := capacity-current
	var affordable := float(cash)/float(FUEL_PRICE)
	var liters := minf(missing,affordable)
	var cost := mini(cash,ceili(liters*FUEL_PRICE-0.000001))
	if cost<=0 or liters<=0.0:
		return {"liters":0.0,"cost":0}
	return {"liters":liters,"cost":cost}

func buy_fuel(vehicle) -> Dictionary:
	var quote := fuel_quote(vehicle.fuel_liters,vehicle.TANK_CAPACITY)
	if quote.cost>0:
		cash -= int(quote.cost)
		vehicle.fuel_liters = minf(vehicle.TANK_CAPACITY,vehicle.fuel_liters+float(quote.liters))
	return quote

func near_pickup(position: Vector3) -> bool:
	return position.distance_to(PICKUP)<=3.0

func near_dropoff(position: Vector3) -> bool:
	return position.distance_to(DROPOFF)<=3.0

func delivery_action(position: Vector3,driving: bool,day: int) -> String:
	if driving:
		return "Leave the vehicle to handle the delivery"
	if delivery_active:
		if not near_dropoff(position):
			return "Deliver the parcel to Alder Farm"
		if day<=last_delivery_day:
			return "Delivery already completed today"
		if cash>MAX_CASH-DELIVERY_PAY:
			return "Wallet is full"
		cash += DELIVERY_PAY
		delivery_active = false
		last_delivery_day = day
		return "Delivery completed"
	if not near_pickup(position):
		return "Collect a parcel at Pineway Service"
	if day<=last_delivery_day:
		return "Delivery already completed today"
	delivery_active = true
	return "Parcel collected"
