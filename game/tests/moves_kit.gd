class_name MovesKit
extends SceneTree
## Shared helpers for the movement and class tests. A test extends this and lists its tests in tests().

var passed := 0
var failed := 0
var main: Node
var player: Player
var fastest := ""  ## the bone jump() saw turn most


func tests() -> Array[String]:
	return []


func _initialize() -> void:
	for t in tests():
		seed(7)
		main = load("res://main.tscn").instantiate()
		root.add_child(main)
		await process_frame
		player = main.player
		if await call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish" % t)
		for action: StringName in [&"attack", &"sprint", &"walk", &"move_forward", &"move_back", &"move_left", &"move_right", &"lock_on", &"dodge"]:
			Input.action_release(action)
		main.free()
		await process_frame
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func ok(good: bool, label: String) -> void:
	if good:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + label)


func ticks(n: int) -> void:
	for i in n:
		await physics_frame


func tap(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)
	await physics_frame


## A target that stands still and never dies.
func post(at: Vector3) -> Hollow:
	var h: Hollow = load("res://hollow.tscn").instantiate()
	h.dummy = true
	h.position = at
	main.add_child(h)
	return h


## Alone on the sand, facing the sea, as this class.
func stage(cls: String, level := 10) -> void:
	main.get_node("Dummy").free()
	player.cls = cls
	player.level = level
	player.revive(Vector3(0, 0.05, 6))
	player._yaw = 0.0
	await ticks(30)


var _seen: Array[Transform3D] = []
var _turns: Array[Quaternion] = []
var _watched: Skeleton3D


## Where a bone is drawn. Skeleton3D forgets what its modifiers did after each update, so the pose is
## copied while it is valid. The first call starts watching; wait a frame after it.
func bone(n: StringName) -> Transform3D:
	_watch()
	var s := player.human.skeleton
	var i := s.find_bone(n)
	return s.global_transform * (_seen[i] if i < _seen.size() else s.get_bone_global_pose(i))


func _watch() -> void:
	var s := player.human.skeleton
	if _watched == s:
		return
	_watched = s
	_seen.clear()
	_turns.clear()
	s.skeleton_updated.connect(func() -> void:
		_seen.resize(s.get_bone_count())
		_turns.resize(s.get_bone_count())
		for i in s.get_bone_count():
			_seen[i] = s.get_bone_global_pose(i)
			_turns[i] = s.get_bone_pose_rotation(i))


## Largest turn of any arm, leg or spine bone against its parent between two frames, in degrees.
## Call once per frame with the same dictionary.
func jump(memory: Dictionary) -> float:
	_watch()
	var most := 0.0
	for i in _turns.size():
		var now := _turns[i]
		if memory.has(i):
			var turn := rad_to_deg(memory[i].angle_to(now))
			if turn > most:
				most = turn
				fastest = _watched.get_bone_name(i)
		memory[i] = now
	return most


## Checks that the fist is closed round the middle of the weapon in every frame of every clip.
func check_grip(outfit: PackedScene, label: String) -> void:
	var model := outfit.instantiate()
	root.add_child(model)
	var s: Skeleton3D = model.find_children("*", "Skeleton3D")[0]
	var clips: AnimationPlayer = model.find_children("*", "AnimationPlayer")[0]
	for clip in clips.get_animation_list():
		if clip in ["LieUp", "SitDown", "Sit", "StandUp", "Talk", "Take", "Eat"]:
			continue  # played only with an empty, open hand
		var worst := 0.0
		var length := clips.get_animation(clip).length
		clips.play(clip)
		for f in int(length * 30.0) + 1:
			clips.seek(minf(f / 30.0, length * 0.999), true)
			var grip := s.get_bone_global_pose(s.find_bone("weapon_r"))
			for finger: String in ["index", "middle", "ring", "pinky"]:
				for k: String in ["02", "03"]:
					var at := grip.affine_inverse() * s.get_bone_global_pose(s.find_bone("%s_%s_r" % [finger, k])).origin
					worst = maxf(worst, Vector2(at.x, at.z).length())
		ok(worst < 0.04, "%s, clip %s: fingers stay on the handle (%.3f m)" % [label, clip, worst])
	model.free()
