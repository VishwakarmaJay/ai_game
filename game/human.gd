class_name Human
extends Node3D
## An animated human body. move() walks, runs and sprints without sliding feet; act() plays one clip
## on top, on the whole body or only above the hips so the legs keep running.

const LEGS := 0.9632

@export var model: PackedScene
## For each clip, slowest first: the speed at which it plays alone, and the metres one cycle covers.
## The clips start on the same foot, so they blend step for step.
@export var gaits: Array[Vector2] = []
@export var gait_clips: Array[StringName] = []

var skeleton: Skeleton3D
var player: AnimationPlayer
var pose: HumanPose

var _legs := 1.0  ## length of the legs against the man for whom `gaits` was measured
var _body: Node3D
var _tree: AnimationTree
var _idle: AnimationNodeAnimation
var _act: AnimationNodeAnimation
var _shot: AnimationNodeOneShot
var _item: Node3D
var _speed := 0.0
var _angle := 0.0
var _backward := false
var _step := 0.0  ## place in the walking cycle, 0 to 1
var _stand := &"Idle"
var _rate := 1.0
var _hold := 0.0


func _ready() -> void:
	_build()


## Another outfit on the same skeleton. What the hand holds stays in the hand.
func wear(outfit: PackedScene) -> void:
	if outfit == model:
		return
	if _item:
		_item.get_parent().remove_child(_item)
	model = outfit
	_tree.free()
	remove_child(_body)
	# One frame later: the renderer may still have to read its new materials.
	get_tree().process_frame.connect(_body.queue_free, CONNECT_ONE_SHOT)
	_build()
	if _item:
		hold(_item)


func _build() -> void:
	_body = model.instantiate()
	_body.rotation.y = PI  # models face +Z, the game faces -Z
	add_child(_body)
	skeleton = _body.find_children("*", "Skeleton3D")[0]
	player = _body.find_children("*", "AnimationPlayer")[0]
	for mesh: MeshInstance3D in meshes():
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if mat and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR  # hair: no sorting faults
				mat.alpha_scissor_threshold = 0.4
	pose = HumanPose.new()
	pose.open_hand = _item == null
	skeleton.add_child(pose)
	_legs = skeleton.get_bone_global_rest(skeleton.find_bone("pelvis")).origin.y / LEGS

	var graph := AnimationNodeBlendTree.new()
	_idle = AnimationNodeAnimation.new()
	_idle.animation = _stand
	graph.add_node(&"idle", _idle)
	var last := &"idle"
	for i in gaits.size():
		var clip := AnimationNodeAnimation.new()
		clip.animation = gait_clips[i]
		graph.add_node(StringName("gait%d" % i), clip)
		graph.add_node(StringName("seek%d" % i), AnimationNodeTimeSeek.new())
		graph.add_node(StringName("mix%d" % i), AnimationNodeBlend2.new())
		graph.connect_node(StringName("seek%d" % i), 0, StringName("gait%d" % i))
		graph.connect_node(StringName("mix%d" % i), 0, last)
		graph.connect_node(StringName("mix%d" % i), 1, StringName("seek%d" % i))
		last = StringName("mix%d" % i)
	_act = AnimationNodeAnimation.new()
	_act.animation = _stand
	_shot = AnimationNodeOneShot.new()
	_shot.fadein_time = 0.0  # HumanPose does it better
	_shot.fadeout_time = 0.25
	graph.add_node(&"act", _act)
	graph.add_node(&"act_seek", AnimationNodeTimeSeek.new())
	graph.add_node(&"act_scale", AnimationNodeTimeScale.new())
	graph.add_node(&"shot", _shot)
	graph.connect_node(&"act_seek", 0, &"act")
	graph.connect_node(&"act_scale", 0, &"act_seek")
	graph.connect_node(&"shot", 0, last)
	graph.connect_node(&"shot", 1, &"act_scale")
	graph.connect_node(&"output", 0, &"shot")
	_tree = AnimationTree.new()
	_tree.tree_root = graph
	var path := player.get_node(player.root_node).get_path_to(skeleton)
	for i in skeleton.get_bone_count():
		var bone := skeleton.get_bone_name(i)
		if not (bone in ["Root", "pelvis"] or bone.begins_with("thigh") or bone.begins_with("calf") or bone.begins_with("foot") or bone.begins_with("ball")):
			_shot.set_filter_path(NodePath("%s:%s" % [path, bone]), true)
	add_child(_tree)
	_tree.anim_player = _tree.get_path_to(player)
	_tree.active = true


func meshes() -> Array:
	return _body.find_children("*", "MeshInstance3D", true, false)


## Puts an item in the right fist. Its +Y leaves on the thumb side, its origin is the middle of the fist.
## null empties the hand, and the fist opens.
func hold(item: Node3D) -> void:
	if _item and _item != item:
		_item.get_parent().remove_child(_item)
	_item = item
	pose.open_hand = item == null
	if item == null:
		return
	var hand := skeleton.get_node_or_null(^"Grip") as BoneAttachment3D
	if hand == null:
		hand = BoneAttachment3D.new()
		hand.name = "Grip"
		skeleton.add_child(hand)
		hand.bone_name = &"weapon_r"
	if item.get_parent():
		item.get_parent().remove_child(item)
	item.transform = Transform3D.IDENTITY
	hand.add_child(item)


func stand(clip: StringName) -> void:
	if _stand != clip:
		_stand = clip
		_idle.animation = clip
		pose.smooth(0.25)


## angle: where the feet go, seen from the chest. 0 is forward, PI/2 is left.
func move(speed: float, angle := 0.0) -> void:
	_speed = speed
	_angle = angle


func _process(delta: float) -> void:
	if not _tree.active or _tree.process_mode == PROCESS_MODE_DISABLED:
		return
	if _hold > 0.0:
		_hold -= delta
		if _hold <= 0.0:
			_tree.set("parameters/act_scale/scale", _rate)
	if gaits.is_empty():
		return
	# Past the side, walk backwards with the legs turned the other way. The gap stops flicker at 90 degrees.
	if absf(_angle) > PI * 0.58:
		_backward = true
	elif absf(_angle) < PI * 0.46:
		_backward = false
	var turn := wrapf(_angle + PI, -PI, PI) if _backward else _angle
	if _speed < 0.3:
		turn = 0.0
	pose.legs = lerpf(pose.legs, turn, 1.0 - exp(-12.0 * delta))

	var stride := gaits[0].y
	var pace := maxf(_speed, gaits[0].x)  # below walking speed the steps get shorter, not slower
	for i in gaits.size():
		var from := gaits[i - 1].x if i else 0.0
		var mix := clampf((_speed - from) / (gaits[i].x - from), 0.0, 1.0)
		_tree.set("parameters/mix%d/blend_amount" % i, mix)
		if i:
			stride = lerpf(stride, gaits[i].y, mix)
	if _speed > 0.05:
		_step = fposmod(_step + pace * delta / (stride * _legs) * (-1.0 if _backward else 1.0), 1.0)
	for i in gaits.size():
		_tree.set("parameters/seek%d/seek_request" % i, _step * player.get_animation(gait_clips[i]).length)


## Plays `clip` from second `from`, squeezed or stretched so that what is left lasts `seconds`.
func act(clip: StringName, seconds: float, upper_only := false, from := 0.0, blend := 0.1) -> void:
	_act.animation = clip
	_shot.filter_enabled = upper_only
	_rate = (player.get_animation(clip).length - from) / seconds
	_hold = 0.0
	_tree.set("parameters/act_scale/scale", _rate)
	_tree.set("parameters/act_seek/seek_request", from)
	_tree.set("parameters/shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	pose.smooth(blend)


## Changes the speed of the running clip.
func pace(rate: float) -> void:
	_rate = rate
	_tree.set("parameters/act_scale/scale", rate)


## Lets the legs of the running clip walk, or takes them back.
func free_legs(on: bool) -> void:
	if _shot.filter_enabled != on:
		_shot.filter_enabled = on
		pose.smooth(0.15)


## Ends the clip early.
func release() -> void:
	_tree.set("parameters/shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)


## A blow that lands stops the arm for a moment.
func hold_still(seconds: float) -> void:
	_hold = seconds
	_tree.set("parameters/act_scale/scale", 0.02)


func freeze(on: bool) -> void:
	_tree.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


func die(seconds: float) -> void:
	freeze(false)
	_tree.active = false
	pose.legs = 0.0
	pose.lean = Vector2.ZERO
	pose.smooth(0.15)
	player.play(&"Death", 0.0, player.get_animation(&"Death").length / seconds)


func revive() -> void:
	player.stop()
	_tree.set("parameters/shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	_tree.active = true
