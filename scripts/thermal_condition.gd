extends RefCounted
## Gameplay comfort meter, not a medical model. No passive death or inventory chores.
const OUTFITS := ["Light","Everyday","Winter"]
const INSULATION := [0.0,7.0,17.0]
var outfit := 1
var exposure := 0.0
var effective_temperature := 20.0
var sheltered := false
var movement_factor := 1.0

func set_outfit(index: int) -> bool:
	if index<0 or index>=OUTFITS.size():
		return false
	outfit = index
	return true

func cycle_outfit() -> void:
	set_outfit((outfit+1)%OUTFITS.size())

func advance(seconds: float, air: float, wind_speed: float, rain: float, in_vehicle: bool, cabin_air: float = 20.0) -> void:
	var dt := maxf(seconds,0.0)
	sheltered = in_vehicle
	# A closed vehicle is a provisional comfortable refuge.
	effective_temperature = cabin_air if sheltered else air-maxf(wind_speed-1.0,0.0)*0.45-clampf(rain,0.0,1.0)*4.0
	var insulation: float = INSULATION[outfit]
	var cold := maxf(10.0-(effective_temperature+insulation),0.0)
	var heat := maxf(effective_temperature+insulation*0.45-31.0,0.0)
	var target := clampf((heat-cold)/24.0,-1.0,1.0)
	var rate := 1.0/90.0 if absf(target)>absf(exposure) and target*exposure>=0.0 else 1.0/35.0
	exposure = move_toward(exposure,target,dt*rate)
	movement_factor = lerpf(1.0,0.78,smoothstep(0.35,1.0,absf(exposure)))

func status_text() -> String:
	if exposure < -0.65:
		return "Very cold"
	if exposure < -0.25:
		return "Cold"
	if exposure > 0.65:
		return "Very hot"
	if exposure > 0.25:
		return "Hot"
	return "Comfortable"

func summary_text() -> String:
	return "%s | %s" % [OUTFITS[outfit],status_text()]
