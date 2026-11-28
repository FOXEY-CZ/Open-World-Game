extends RefCounted
## Stable ten-metre grid for the current 110400 square metre authored world.
const ORIGIN := Vector2(-140,-240)
const CELL := 10.0
const WIDTH := 22
const HEIGHT := 64
const TOTAL := 1104
const REVEAL_RADIUS := 20.0
var visited: Dictionary = {}
var valid_cells: Array[int] = []

func _init() -> void:
	for id in range(WIDTH*HEIGHT):
		if valid_id(id):
			valid_cells.append(id)

func valid_id(id: int) -> bool:
	if id<0 or id>=WIDTH*HEIGHT:
		return false
	var x := id%WIDTH
	var z := floori(float(id)/WIDTH)
	return x<6 or z>=19

func cell_rect(id: int) -> Rect2:
	return Rect2(ORIGIN+Vector2(id%WIDTH,floori(float(id)/WIDTH))*CELL,Vector2.ONE*CELL)

func reveal(point: Vector2) -> void:
	if not point.is_finite():
		return
	var grid := (point-ORIGIN)/CELL
	var x := floori(grid.x)
	var z := floori(grid.y)
	if x<0 or x>=WIDTH or z<0 or z>=HEIGHT or not valid_id(z*WIDTH+x):
		return
	for row in range(maxi(0,z-2),mini(HEIGHT,z+3)):
		for column in range(maxi(0,x-2),mini(WIDTH,x+3)):
			var id := row*WIDTH+column
			if valid_id(id) and cell_rect(id).get_center().distance_squared_to(point)<=REVEAL_RADIUS*REVEAL_RADIUS:
				visited[id] = true
	visited[z*WIDTH+x] = true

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
		if not is_finite(float(item)) or float(item)<0.0 or float(item)>=WIDTH*HEIGHT or float(item)!=floor(float(item)):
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

# Merge contiguous unvisited cells in each row. Rectangles never overlap,
# cross a visited cell, or extend beyond the authored L-shaped world.
func unvisited_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for row in range(HEIGHT):
		var run_start := -1
		var columns := 6 if row<19 else WIDTH
		for column in range(columns+1):
			var hidden := column<columns and not visited.has(row*WIDTH+column)
			if hidden:
				if run_start<0:
					run_start = column
			elif run_start>=0:
				result.append(Rect2(ORIGIN+Vector2(run_start,row)*CELL,Vector2((column-run_start)*CELL,CELL)))
				run_start = -1
	return result
