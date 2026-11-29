# Public-map street labels (applied in 0.6.9)

Applied on feature/map-street-labels-069 after verified merge #236. Retained for provenance; do not apply again. Source base: #236 68e2276af6038cbfbd195adba03d8bf1ac14cb7a. Guarded literal replacements below, not active source. Apply only after verified merge, check exact contexts and assign next unused version; retain route, destination/waypoint picking and all previous tests/captures. One new layout assertion and required capture 259. Layout prioritizes fixed destination pins, clips to map bounds, rotates vertical names and skips impossible placements rather than overlapping; current player and active route stay above labels. The six-label fit assertion at 400×280 and 680×460 must pass using actual Godot font metrics; if it fails, adjust candidate positions/spacing, not the assertion. Preflight using actual authored destination coordinates and approximate glyph widths of 5–7 px / heights of 13–15 px found that the original greedy placement dropped South Street at 400×280. Revised priority puts South Street first and allows more candidate positions; all six labels fit in the eight sampled approximate layouts at 400×280 and 680×460. Displaced labels receive leader lines to their clamped road span. This is a geometry preflight only; the actual fallback font, engine compilation and rendered readability remain unverified. This source has not run in Godot yet. No changes to minimap, road geometry, save data or controls. Cedar approach anchor follows current authored road. Do not copy historical map bounds.

### scripts/public_map.gd

Replace exactly once:
```gdscript
func map_rect() -> Rect2:
	var layout_size := Vector2(maxf(size.x,MAP_SIZE.x),maxf(size.y,MAP_SIZE.y))
```
with:
```gdscript
func map_rect() -> Rect2:
	return _map_rect_for(size)

func _map_rect_for(requested_size: Vector2) -> Rect2:
	var layout_size := Vector2(maxf(requested_size.x,MAP_SIZE.x),maxf(requested_size.y,MAP_SIZE.y))
```

Replace exactly once:
```gdscript
func _draw() -> void:
```
with:
```gdscript
# Display names from the existing graph; these labels never alter marker hit tests.
const STREET_FONT_SIZE := 11

func _project_to_rect(point: Vector2, rect: Rect2) -> Vector2:
	return rect.position+(point-BOUNDS.position)/BOUNDS.size*rect.size

func street_label_layout(requested_size: Vector2 = Vector2.ZERO) -> Array[Dictionary]:
	var labels: Array[Dictionary] = []
	if not is_instance_valid(world) or font==null:
		return labels
	var rect := _map_rect_for(size if requested_size==Vector2.ZERO else requested_size)
	var roads = world.road_network
	var occupied: Array[Rect2] = []
	for destination in world.PUBLIC_DESTINATIONS.values():
		var p: Vector3 = destination.point
		var at := _project_to_rect(Vector2(p.x,p.z),rect)
		occupied.append(Rect2(at-Vector2(12,12),Vector2(24,24)))
	# Merge collinear graph edges into one span per named street.
	var spans: Dictionary = {}
	for edge in roads.edges:
		var name: String = roads.edge_street_name(edge[0],edge[1])
		var a: Vector2 = roads.junctions[edge[0]]
		var b: Vector2 = roads.junctions[edge[1]]
		var lo := Vector2(minf(a.x,b.x),minf(a.y,b.y))
		var hi := Vector2(maxf(a.x,b.x),maxf(a.y,b.y))
		if spans.has(name):
			var old: Dictionary = spans[name]
			lo = Vector2(minf(lo.x,old.lo.x),minf(lo.y,old.lo.y))
			hi = Vector2(maxf(hi.x,old.hi.x),maxf(hi.y,old.hi.y))
		spans[name] = {"lo":lo,"hi":hi}
	spans[roads.WEST_APPROACH_NAME] = {"lo":Vector2(-80,43),"hi":Vector2(-38,43)}
	# Place the constrained south road first, then the remaining horizontal and vertical names.
	var order: Array[String] = []
	order.assign([roads.HORIZONTAL_STREETS["south"],roads.HORIZONTAL_STREETS["north"],roads.WEST_APPROACH_NAME,roads.VERTICAL_STREETS["west"],roads.VERTICAL_STREETS["main"],roads.VERTICAL_STREETS["east"]])
	for vertical in [false,true]:
		for name in order:
			var span: Dictionary = spans[name]
			var a := _project_to_rect(span.lo,rect)
			var b := _project_to_rect(span.hi,rect)
			var is_vertical := absf(a.x-b.x)<0.01
			if vertical!=is_vertical:
				continue
			var measured := font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,STREET_FONT_SIZE)
			var text_size := measured+Vector2(6,4)
			var extent := Vector2(text_size.y,text_size.x) if is_vertical else text_size
			var normal := Vector2.RIGHT if is_vertical else Vector2.DOWN
			var placed := false
			for fraction in [0.5,0.35,0.65,0.2,0.8,0.05,0.95,0.0,1.0,-0.15,1.15]:
				for offset in [12.0,-12.0,18.0,-18.0,23.0,-23.0,0.0,28.0,-28.0,34.0,-34.0]:
					var center := a.lerp(b,float(fraction))+normal*float(offset)
					var bounds := Rect2(center-extent*0.5,extent)
					if not rect.grow(-2.0).encloses(bounds):
						continue
					var overlaps := false
					for used in occupied:
						if bounds.grow(2.0).intersects(used):
							overlaps = true
							break
					if overlaps:
						continue
					labels.append({"name":name,"center":center,"anchor":a.lerp(b,clampf(float(fraction),0.0,1.0)),"bounds":bounds,"text_size":text_size,"angle":-PI*0.5 if is_vertical else 0.0})
					occupied.append(bounds)
					placed = true
					break
				if placed:
					break
	return labels

func _draw_street_labels() -> void:
	var labels := street_label_layout()
	# Short leaders connect displaced labels to the correct road, below route and pins.
	for entry in labels:
		draw_line(entry.anchor,entry.center,Color("#a6b8ad"),1.0,true)
	for entry in labels:
		var text_size: Vector2 = entry.text_size
		var name: String = entry.name
		var width := font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,STREET_FONT_SIZE).x
		draw_set_transform(entry.center,entry.angle)
		draw_rect(Rect2(-text_size*0.5,text_size),Color(0.06,0.12,0.15,0.88))
		var baseline := (font.get_ascent(STREET_FONT_SIZE)-font.get_descent(STREET_FONT_SIZE))*0.5
		draw_string(font,Vector2(-width*0.5,baseline),name,HORIZONTAL_ALIGNMENT_LEFT,-1,STREET_FONT_SIZE,Color("#dce8df"))
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
```

Replace exactly once:
```gdscript
	draw_polyline(path,Color("#a1a8a5"),6.0,true)
	var route: PackedVector2Array = displayed_route()
```
with:
```gdscript
	draw_polyline(path,Color("#a1a8a5"),6.0,true)
	_draw_street_labels()
	var route: PackedVector2Array = displayed_route()
```

### tests/prototype_smoke.gd

Replace exactly once:
```gdscript
	var map_north: Vector2 = session.public_map.map_point(Vector2(0,-40))
```
with:
```gdscript
	var map_labels_valid := true
	for label_size in [Vector2(400,280),Vector2(680,460)]:
		var street_labels: Array[Dictionary] = session.public_map.street_label_layout(label_size)
		var label_names: Array[String] = []
		var label_bounds: Array[Rect2] = []
		var frame: Rect2 = session.public_map._map_rect_for(label_size)
		for entry in street_labels:
			label_names.append(entry.name)
			var bounds: Rect2 = entry.bounds
			map_labels_valid = map_labels_valid and frame.encloses(bounds)
			for other in label_bounds:
				map_labels_valid = map_labels_valid and not bounds.intersects(other)
			for destination in session_world.PUBLIC_DESTINATIONS.values():
				var p: Vector3 = destination.point
				var at: Vector2 = session.public_map._project_to_rect(Vector2(p.x,p.z),frame)
				map_labels_valid = map_labels_valid and not bounds.intersects(Rect2(at-Vector2(12,12),Vector2(24,24)))
			label_bounds.append(bounds)
		label_names.sort()
		map_labels_valid = map_labels_valid and label_names==["Alder Avenue","Cedar Road","Main Street","North Street","Pine Avenue","South Street"]
	_check(map_labels_valid, "Six graph-backed street names fit minimum and expanded maps without covering destination pins")
	var map_north: Vector2 = session.public_map.map_point(Vector2(0,-40))
```

### tests/visual_capture.gd

Replace exactly once:
```gdscript
	if not session.select_map_destination("market") or not await _save_frame(folder.path_join("227-interactive-map-selected.png")):
```
with:
```gdscript
	if session.public_map.street_label_layout().size()!=6 or not await _save_frame(folder.path_join("259-map-street-names.png")):
		quit(1)
		return
	if not session.select_map_destination("market") or not await _save_frame(folder.path_join("227-interactive-map-selected.png")):
```

### .github/workflows/windows-build.yml

Replace exactly once:
```gdscript
          test -s visual-capture/258-crossing-warning.png
```
with:
```gdscript
          test -s visual-capture/258-crossing-warning.png
          test -s visual-capture/259-map-street-names.png
```

