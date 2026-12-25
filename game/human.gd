class_name Human
extends Node3D
## An animated human body. move() blends idle and run; act() plays one clip on top, on the whole
## body or only above the hips so the legs keep running.

@export var model: PackedScene
@export var run_clip := &"Run"
@export var run_speed := 5.5  ## ground speed at which the run clip looks right

var skeleton: Skeleton3D
var player: AnimationPlayer

var _tree := AnimationTree.new()
var _idle := AnimationNodeAnimation.new()
var _act := AnimationNodeAnimation.new()
var _shot := AnimationNodeOneShot.new()


func _ready() -> void:
	var body := model.instantiate()
	body.rotation.y = PI  # models face +Z, the game faces -Z
	add_child(body)
	skeleton = body.find_children("*", "Skeleton3D")[0]
	player = body.find_children("*", "AnimationPlayer")[0]
	for mesh: MeshInstance3D in meshes():
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if mat and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR  # hair: no sorting faults
				mat.alpha_scissor_threshold = 0.4

	var graph := AnimationNodeBlendTree.new()
	stand(&"Idle")
	var run := AnimationNodeAnimation.new()
	run.animation = run_clip
	_act.animation = &"Hit"
	_shot.fadein_time = 0.06
	_shot.fadeout_time = 0.18
	graph.add_node(&"idle", _idle)
	graph.add_node(&"run", run)
	graph.add_node(&"run_scale", AnimationNodeTimeScale.new())
	graph.add_node(&"walk", AnimationNodeBlend2.new())
	graph.add_node(&"act", _act)
	graph.add_node(&"act_scale", AnimationNodeTimeScale.new())
	graph.add_node(&"shot", _shot)
	graph.connect_node(&"run_scale", 0, &"run")
	graph.connect_node(&"walk", 0, &"idle")
	graph.connect_node(&"walk", 1, &"run_scale")
	graph.connect_node(&"act_scale", 0, &"act")
	graph.connect_node(&"shot", 0, &"walk")
	graph.connect_node(&"shot", 1, &"act_scale")
	graph.connect_node(&"output", 0, &"shot")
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
	return find_children("*", "MeshInstance3D", true, false)


## The item's +Y leaves the fist on the thumb side. Measured from the finger bones, so it fits any body.
func hold_in_right_hand(item: Node3D) -> void:
	var hand := BoneAttachment3D.new()
	skeleton.add_child(hand)
	hand.bone_name = &"hand_r"
	item.reparent(hand, false)
	var index := skeleton.get_bone_rest(skeleton.find_bone("index_01_r")).origin
	var pinky := skeleton.get_bone_rest(skeleton.find_bone("pinky_01_r")).origin
	var up := (index - pinky).normalized()
	var palm := up.cross((index + pinky).normalized()).normalized()
	item.transform = Transform3D(Basis(up.cross(palm), up, palm), (index + pinky) / 2.0 + palm * 0.03)


func stand(clip: StringName) -> void:
	if _idle.animation != clip:
		_idle.animation = clip


func move(speed: float) -> void:
	_tree.set("parameters/walk/blend_amount", clampf(speed / (run_speed * 0.5), 0.0, 1.0))
	_tree.set("parameters/run_scale/scale", maxf(0.5, speed / run_speed))


## Plays `clip`, squeezed or stretched to last `seconds`.
func act(clip: StringName, seconds: float, upper_only := false) -> void:
	_act.animation = clip
	_shot.filter_enabled = upper_only
	_tree.set("parameters/act_scale/scale", player.get_animation(clip).length / seconds)
	_tree.set("parameters/shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


func freeze(on: bool) -> void:
	_tree.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT


func die(seconds: float) -> void:
	freeze(false)
	_tree.active = false
	player.play(&"Death", 0.1, player.get_animation(&"Death").length / seconds)


func revive() -> void:
	player.stop()
	_tree.set("parameters/shot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	_tree.active = true
