class_name HumanPose
extends SkeletonModifier3D
## Runs after the clips. It hides the jump when a clip starts or is cut short, turns the legs towards
## the walking direction while the chest keeps facing the enemy, and leans the body.

const SPINE := [&"spine_01", &"spine_02", &"spine_03"]

var legs := 0.0  ## radians, legs against chest
var lean := Vector2.ZERO  ## radians: x to the right, y forward

var open_hand := false  ## the clips keep the right hand closed round a weapon; this opens it like the left one

var _fingers := {}  ## right finger bone: its left twin
var _pelvis := -1
var _feet: Array[int] = []
var _spine: Array[int] = []
var _last: Array[Quaternion] = []
var _last_hip := Vector3.ZERO
var _gap: Array[Quaternion] = []
var _gap_hip := Vector3.ZERO
var _time := 0.0
var _left := 0.0
var _begin := false


## The next pose may differ from the last one: fade the difference out instead of showing it.
func smooth(seconds: float) -> void:
	_time = seconds
	_begin = true


func _process_modification_with_delta(delta: float) -> void:
	var s := get_skeleton()
	if _pelvis < 0:
		_pelvis = s.find_bone("pelvis")
		_feet = [s.find_bone("ball_l"), s.find_bone("ball_r")]
		for n: StringName in SPINE:
			_spine.append(s.find_bone(n))
		for f: String in ["thumb", "index", "middle", "ring", "pinky"]:
			for k: String in ["01", "02", "03"]:
				if s.find_bone("%s_%s_r" % [f, k]) >= 0:
					_fingers[s.find_bone("%s_%s_r" % [f, k])] = s.find_bone("%s_%s_l" % [f, k])
	if open_hand and s.find_bone("weapon_r") >= 0:
		for right: int in _fingers:
			var q := s.get_bone_pose_rotation(_fingers[right])
			s.set_bone_pose_rotation(right, Quaternion(q.x, -q.y, -q.z, q.w))
	var count := s.get_bone_count()
	if _begin and _last.size() == count:
		_gap.resize(count)
		for i in count:
			_gap[i] = _last[i] * s.get_bone_pose_rotation(i).inverse()
		_gap_hip = _last_hip - s.get_bone_pose_position(_pelvis)
		_left = _time
	_begin = false
	if _left > 0.0:
		_left -= delta
		var share := smoothstep(0.0, 1.0, maxf(0.0, _left / _time))
		for i in count:
			s.set_bone_pose_rotation(i, Quaternion.IDENTITY.slerp(_gap[i], share) * s.get_bone_pose_rotation(i))
		s.set_bone_pose_position(_pelvis, s.get_bone_pose_position(_pelvis) + _gap_hip * share)
	_last.resize(count)
	for i in count:
		_last[i] = s.get_bone_pose_rotation(i)
	_last_hip = s.get_bone_pose_position(_pelvis)
	if absf(legs) > 0.001 or lean.length_squared() > 0.000001:
		_twist(s)
	# A blend of two poses can push a foot into the ground: lift the whole body by that much.
	var low := minf(s.get_bone_global_pose(_feet[0]).origin.y, s.get_bone_global_pose(_feet[1]).origin.y)
	if low < 0.0:
		s.set_bone_pose_position(_pelvis, s.get_bone_pose_position(_pelvis) + s.get_bone_global_pose(s.get_bone_parent(_pelvis)).basis.inverse() * Vector3(0, -low, 0))


func _twist(s: Skeleton3D) -> void:
	var parent := s.get_bone_global_pose(s.get_bone_parent(_pelvis)).basis.get_rotation_quaternion()
	var hip := parent * s.get_bone_pose_rotation(_pelvis)
	var before: Array[Quaternion] = []
	var turn := hip
	for i in _spine:
		turn = turn * s.get_bone_pose_rotation(i)
		before.append(turn)
	hip = Quaternion(Vector3.UP, legs) * hip
	s.set_bone_pose_rotation(_pelvis, parent.inverse() * hip)
	# the model faces +Z, so forward lean is around +X and a lean to its right (-X) around +Z
	var tilt := Quaternion(Vector3.RIGHT, lean.y) * Quaternion(Vector3.BACK, lean.x)
	for k in _spine.size():
		var part := (k + 1.0) / _spine.size()
		var wanted := Quaternion.IDENTITY.slerp(tilt, part) * Quaternion(Vector3.UP, legs * (1.0 - part)) * before[k]
		s.set_bone_pose_rotation(_spine[k], hip.inverse() * wanted)
		hip = wanted
