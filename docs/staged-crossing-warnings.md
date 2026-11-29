# Crossing-warning implementation (applied in 0.6.8)

Applied on feature/crossing-warnings-068 following verified merge #235. Retained below for provenance only; do not apply again. Exact source base: #235 / 924d7f2508d81cbce87cae8402a55ad9e5cf0e10. This is a reviewable zero-context patch, not active Godot source. Apply only after #235 passes both platform workflows and merges; verify exact source matches, run `git apply --check --unidiff-zero` then `git apply --unidiff-zero` or port the changes with guarded replacements. Assign the next unused version at that time, update DEVELOPMENT_STATUS.md, retain all existing checks, and verify both CI runs. Two new smoke checks and required capture 258; no version bump in this patch. Warning posts are decorative, not a new pedestrian right-of-way mechanic. Actual capture and static furniture clearance still need review.

```diff
diff --git a/scripts/traffic_signs.gd b/scripts/traffic_signs.gd
--- a/scripts/traffic_signs.gd
+++ b/scripts/traffic_signs.gd
@@ -4,1 +4,3 @@
-var speed_limit_count := 0
+var speed_limit_count := 0
+var crossing_count := 0
+var crossing_posts: Array[Node3D] = []
@@ -14,3 +16,31 @@
-	_sign(Vector3(-5.5,0,31.0),PI,false)
-
-func _sign
+	_sign(Vector3(-5.5,0,31.0),PI,false)
+	_crossing_warning(Vector3(5.4,0.016,-28.5),0.0)
+	_crossing_warning(Vector3(-5.4,0.016,28.5),PI)
+
+func _crossing_warning(at: Vector3, yaw: float) -> void:
+	var post := Node3D.new()
+	post.name = "CrossingWarning_%d" % crossing_count
+	post.position = at
+	post.rotation.y = yaw
+	add_child(post)
+	var pole := CylinderMesh.new()
+	pole.top_radius = 0.035
+	pole.bottom_radius = 0.035
+	pole.height = 2.45
+	pole.radial_segments = 8
+	var metal := StandardMaterial3D.new()
+	metal.albedo_color = Color("#858b8e")
+	pole.material = metal
+	var shaft := MeshInstance3D.new()
+	shaft.mesh = pole
+	shaft.position.y = 1.225
+	post.add_child(shaft)
+	_face(post,[Vector2(0,0.46),Vector2(0.46,0),Vector2(0,-0.46),Vector2(-0.46,0)],Color("#242729"),0.0)
+	_face(post,[Vector2(0,0.43),Vector2(0.43,0),Vector2(0,-0.43),Vector2(-0.43,0)],Color("#e8bf57"),0.006)
+	_text(post,"PED",0.018,0.10,0.0025,Color("#242729"),48)
+	_text(post,"XING",0.018,-0.08,0.0023,Color("#242729"),48)
+	crossing_posts.append(post)
+	crossing_count += 1
+	sign_count += 1
+
+func _sign
diff --git a/tests/prototype_smoke.gd b/tests/prototype_smoke.gd
--- a/tests/prototype_smoke.gd
+++ b/tests/prototype_smoke.gd
@@ -47,1 +47,1 @@
-	_check(world.traffic_signs.sign_count == 4, "Four US-inspired road signs constructed")
+	_check(world.traffic_signs.sign_count == 6, "Six US-inspired road signs constructed")
@@ -55,1 +55,13 @@
-	var roads = world.get_node_or_null("RoadNetwork")
+	_check(world.traffic_signs.crossing_count==2 and world.traffic_signs.crossing_posts.size()==2 and sign_texts.count("PED")==2 and sign_texts.count("XING")==2, "Two pedestrian crossing warning signs with English lettering")
+	var crossing_placement_ok := true
+	for warning in world.traffic_signs.crossing_posts:
+		var approach: Vector3 = -warning.transform.basis.z
+		var crossing_z := -36.5 if warning.position.z<0.0 else 36.5
+		var crossing := Vector3(warning.position.x,warning.position.y,crossing_z)
+		var ahead := (crossing-warning.position).dot(approach)
+		crossing_placement_ok = crossing_placement_ok and is_equal_approx(ahead,8.0) and not world.road_network.is_road(Vector2(warning.position.x,warning.position.z)) and warning.find_children("*","CollisionObject3D",true,false).is_empty()
+		for other in world.traffic_signs.get_children():
+			if other!=warning:
+				crossing_placement_ok = crossing_placement_ok and warning.position.distance_to(other.position)>1.5
+	_check(crossing_placement_ok, "Crossing warnings face approaching drivers and stay clear of existing signs and road")
+	var roads = world.get_node_or_null("RoadNetwork")
diff --git a/tests/visual_capture.gd b/tests/visual_capture.gd
--- a/tests/visual_capture.gd
+++ b/tests/visual_capture.gd
@@ -108,1 +108,9 @@
-	# Capture an actual AI-driven turn, using a deterministic initial placement.
+	var warning_post: Node3D = world.traffic_signs.crossing_posts[0]
+	camera.global_position = warning_post.global_position+Vector3(-3.2,1.9,6.0)
+	camera.look_at(warning_post.global_position+Vector3(-0.5,1.5,-2.0))
+	camera.fov = 55.0
+	camera.make_current()
+	if not await _save_frame(folder.path_join("258-crossing-warning.png")):
+		quit(1)
+		return
+	# Capture an actual AI-driven turn, using a deterministic initial placement.
diff --git a/.github/workflows/windows-build.yml b/.github/workflows/windows-build.yml
--- a/.github/workflows/windows-build.yml
+++ b/.github/workflows/windows-build.yml
@@ -334,1 +334,2 @@
-          test -s visual-capture/257-street-name-post.png
+          test -s visual-capture/257-street-name-post.png
+          test -s visual-capture/258-crossing-warning.png
```
