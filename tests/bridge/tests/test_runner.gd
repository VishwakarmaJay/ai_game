# Checks that Blender assets arrive in Godot as game-asset-contract promises.
extends SceneTree

var passed := 0
var failed := 0


func _initialize() -> void:
	await process_frame
	for t: String in ["test_crate", "test_human", "test_clip"]:
		if call(t) != true:
			check(false, "%s did not finish" % t)
	if "--break" in OS.get_cmdline_user_args():
		check(false, "deliberate failure")
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + label)


func add(path: String) -> Node:
	var node: Node = load(path).instantiate()
	root.add_child(node)
	return node


func test_crate() -> bool:
	var crate := add("res://assets/crate.glb")
	var meshes := crate.find_children("*", "MeshInstance3D", true, false)
	check(meshes.size() == 1, "crate has one visible mesh, collision mesh hidden")
	var box: AABB = meshes[0].global_transform * meshes[0].get_aabb()
	check(box.size.is_equal_approx(Vector3.ONE), "crate is 1 m: %s" % box.size)
	check(is_zero_approx(box.position.y), "crate stands on its origin")
	check(meshes[0].mesh.surface_get_material(0) != null, "crate has a material")
	var shapes := crate.find_children("*", "CollisionShape3D", true, false)
	check(shapes.size() == 1 and shapes[0].shape is ConvexPolygonShape3D, "crate has one convex collider")
	return true


func test_human() -> bool:
	var human := add("res://assets/human.glb")
	var skeletons := human.find_children("*", "Skeleton3D", true, false)
	check(skeletons.size() == 1, "human has one skeleton")
	var s: Skeleton3D = skeletons[0]
	check(s.get_parentless_bones().size() == 1, "human has one root bone")
	check(s.get_bone_count() <= 80, "human has at most 80 bones")
	var mesh: MeshInstance3D = human.find_children("*", "MeshInstance3D", true, false)[0]
	var height := (mesh.global_transform * mesh.get_aabb()).size.y
	check(height > 1.4 and height < 2.1, "human is life-sized: %.2f m" % height)
	var foot := s.get_bone_global_rest(s.find_bone("foot_l")).origin
	var ball := s.get_bone_global_rest(s.find_bone("ball_l")).origin
	check((s.global_basis * (ball - foot)).z > 0.05, "human faces +Z")
	return true


func test_clip() -> bool:
	# make_rigify.py swings each thigh from -0.5 to 0.5 rad while the torso turns 0.2 rad.
	return check_walk("res://assets/rigify.glb", "DEF-thigh.L") and check_walk("res://assets/human_walk.glb", "thigh_l")


func check_walk(path: String, thigh: String) -> bool:
	var rig := add(path)
	var s: Skeleton3D = rig.find_children("*", "Skeleton3D", true, false)[0]
	check(s.get_parentless_bones().size() == 1, path + " has one root bone")
	var player: AnimationPlayer = rig.find_children("*", "AnimationPlayer", true, false)[0]
	check(player.has_animation("Walk"), "clip name: %s" % player.get_animation_list())
	check(player.get_animation("Walk").loop_mode == Animation.LOOP_LINEAR, path + " clip loops")
	var bone := s.find_bone(thigh)
	player.play("Walk")
	player.seek(0.0, true)
	var a := s.get_bone_global_pose(bone).basis.get_rotation_quaternion()
	player.seek(0.5, true)
	var turn := a.angle_to(s.get_bone_global_pose(bone).basis.get_rotation_quaternion())
	check(turn > 0.95 and turn < 1.1, "%s thigh turns about 1 rad: %.3f" % [path, turn])
	return true
