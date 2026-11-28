extends RefCounted
## Legacy IDs stay fixed; the new north strip is appended after the old grid.
const ORIGIN := Vector2(-140,-240)
const CELL := 10.0
const WIDTH := 22
const HEIGHT := 64
const NORTH_ROWS := 8
const LEGACY_LIMIT := WIDTH*HEIGHT
const ID_LIMIT := LEGACY_LIMIT+NORTH_ROWS*6
const TOTAL := 1152
const REVEAL_RADIUS := 20.0
var visited: Dictionary = {}
var valid_cells: Array[int] = []

func _init() -> void:
	for id in range(ID_LIMIT):
		if valid_id(id):
			valid_cells.append(id)

func _cell_id(x: int,z: int) -> int:
	if z<0:
		return LEGACY_LIMIT+(z+NORTH_ROWS)*6+x if z>=-NORTH_ROWS and x>=0 and x<6 else -1
	if x<0 or x>=WIDTH or z>=HEIGHT:
		return -1
	return z*WIDTH+x if x<6 or z>=19 else -1

func valid_id(id: int) -> bool:
	if id<0 or id>=ID_LIMIT:
		return false
	if id>=LEGACY_LIMIT:
		return true
	return id%WIDTH<6 or floori(float(id)/WIDTH)>=19

func cell_rect(id: int) -> Rect2:
	if id>=LEGACY_LIMIT:
		var offset := id-LEGACY_LIMIT
		return Rect2(ORIGIN+Vector2(offset%6,floori(float(offset)/6.0)-NORTH_ROWS)*CELL,Vector2.ONE*CELL)
	return Rect2(ORIGIN+Vector2(id%WIDTH,floori(float(id)/WIDTH))*CELL,Vector2.ONE*CELL)

func reveal(point: Vector2) -> void:
	if not point.is_finite():
		return
	var grid := (point-ORIGIN)/CELL
	var x := floori(grid.x)
	var z := floori(grid.y)
	var current := _cell_id(x,z)
	if current<0:
		return
	for row in range(maxi(-NORTH_ROWS,z-2),mini(HEIGHT,z+3)):
		for column in range(maxi(0,x-2),mini(WIDTH,x+3)):
			var id := _cell_id(column,row)
			if id>=0 and cell_rect(id).get_center().distance_squared_to(point)<=REVEAL_RADIUS*REVEAL_RADIUS:
				visited[id] = true
	visited[current] = true

func percent() -> float:
	return 100.0*float(visited.size())/TOTAL

func snapshot() -> Array:
	var result := visited.keys()
	result.sort()
	return result

func valid_snapshot(value: Variant) -> bool:
	if not value is Array or value.size()>TOTAL:
		return false
	var unique := {}
	for item in value:
		if not (item is int or item is float):
			return false
		if not is_finite(float(item)) or float(item)<0.0 or float(item)>=ID_LIMIT or float(item)!=floor(float(item)):
			return false
		var id := int(item)
		if not valid_id(id) or unique.has(id):
			return false
		unique[id] = true
	return true

func restore(value: Array) -> void:
	if not valid_snapshot(value):
		return
	visited.clear()
	for item in value:
		visited[int(item)] = true

func unvisited_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for row in range(-NORTH_ROWS,HEIGHT):
		var run_start := -1
		var columns := 6 if row<19 else WIDTH
		for column in range(columns+1):
			var hidden := column<columns and not visited.has(_cell_id(column,row))
			if hidden:
				if run_start<0:
					run_start = column
			elif run_start>=0:
				result.append(Rect2(ORIGIN+Vector2(run_start,row)*CELL,Vector2((column-run_start)*CELL,CELL)))
				run_start = -1
	return result
