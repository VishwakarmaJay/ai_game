class_name Mage
extends Style
## Distance and area. Bolt, bolt, big bolt from the tip of the wand. He blinks instead of rolling,
## and standing still charges his next skill.

const BLINK_LENGTH := 4.5
const BLINK_TIME := 0.155  ## just over nine ticks, so it always lasts ten
const CHARGE_TIME := 1.2  ## standing still for this long charges the next skill
const CHARGE_LOSS := 0.5  ## walking for this long loses it
const CHARGE_BOOST := 1.35
const BIG := 2.3  ## size of the third bolt
const PALE := Color(0.6, 0.75, 0.9)
## Per combo step: speed of the clip, blend into it, and when the arm sinks again. A move may last
## longer than its clip, so its length does not set the speed.
const PLAY: Array[Vector3] = [Vector3(1.0, 0.16, 0.38), Vector3(1.0, 0.1, 0.45), Vector3(0.85, 0.12, 0.5)]

var charged := false

var _still := 0.0
var _moved := 0.0
var _seen := -1.0  ## clock of the last tick
var _began := -1.0
var _release_at := INF
var _aims_until := -9.0
var _casts := false
var _glow := 0.0
var _colour := PALE
var _crystal: StandardMaterial3D
var _motes: GPUParticles3D
var _arm: CastArm


func _init(p_player: Player) -> void:
	super(p_player)
	outfits = [preload("res://assets/mage.glb"), preload("res://assets/mage_f.glb")]
	weapon = preload("res://wand.tscn").instantiate()
	idle = &"Idle"
	combo = [
		Move.make({clip = &"Charge", length = 0.5, hit = 0.15, chain = 0.36, free = 0.4, lunge = 0.0, pace = 0.5}),
		Move.make({clip = &"Cross", from = 0.08, length = 0.55, hit = 0.18, chain = 0.38, free = 0.42, lunge = 0.0, pace = 0.5}),
		Move.make({clip = &"Throw", from = 0.15, length = 0.75, hit = 0.26, chain = 0.62, free = 0.66, damage = 1.8, lunge = 0.0, pace = 0.3}),
	]
	clips = {&"bolt": [&"Cross", 0.75, 0.25], &"burst": [&"Throw", 1.25, 0.16], &"beam": [&"Charge", 2.1, 0.0]}
	var gem: MeshInstance3D = weapon.find_children("*Crystal*", "MeshInstance3D")[0]
	_crystal = gem.get_active_material(0).duplicate()
	gem.material_override = _crystal


func strike(move: Move, step: int) -> void:
	player.skills.basic_bolt(player.basic_damage() * move.damage)
	var big := step == combo.size() - 1
	var bolt: Node3D = player.skills._bolts[-1].node
	bolt.scale = Vector3.ONE * (BIG if big else 1.0)
	bolt.reset_physics_interpolation()  # or its first picture is drawn beside the wand
	if big:
		player.kick(0.12)
	_flash(tip(), 1.0 if big else 0.45)
	_glow = 1.0
	if big:
		player.human.hold_still(1.0)  # he stays in the throw for a moment; tick() lets him rise
	if _arm:
		_arm.recoil = 1.0 if big else 0.6


func dodge(dir: Vector3) -> void:
	_burst(player.global_position)
	var lasts := ceilf(BLINK_TIME * Engine.physics_ticks_per_second) / Engine.physics_ticks_per_second
	player.start_dash(dir, BLINK_LENGTH * BLINK_TIME / lasts, BLINK_TIME)
	player.body.visible = false
	# Unseen, he takes the pose in which he comes out: the wand arm thrown forward, then it sinks.
	player.human.act(&"SpellExit", 0.6, false, 0.0, 0.12)
	_release_at = player._clock + 0.6  # until then tick() frees the legs when he walks on
	_aims_until = player._clock + 0.25
	# A tween, not tick(): it also fires after death, revive or a change of class.
	var tween := player.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_callback(_arrive).set_delay(lasts)


func _arrive() -> void:
	player.body.visible = true
	_burst(player.global_position)
	if player.health > 0.0:
		player.human.pose.lean.y = 0.3  # he comes out leaning into it, and settles


func tick(delta: float) -> void:
	var now := player._clock
	if now - _seen > 0.1:
		_reset()
		_release_at = INF
	_seen = now
	_watch_arm()
	if now + delta >= player._rush_until and now < player._rush_until:
		player.velocity = player.velocity.limit_length(Player.SPEED * 0.6 if Input.get_vector("move_left", "move_right", "move_forward", "move_back").length() > 0.1 else Player.WALK)  # a blink ends where it ends
	if player._move and player._move_at != _began:
		_began = player._move_at
		_start(player._move, player._step)
	if _casts:
		_casts = false
		if player.human._act.animation == &"Charge":  # a beam lasts longer
			_release_at += 0.17
			_aims_until = _release_at
	if now >= _release_at:
		_release_at = INF
		player.human.release()
	elif now < _release_at and player._move == null and _release_at != INF:
		player.human.free_legs(player._moving())
	_charge(delta)


func spend_boost() -> float:
	if not charged:
		return 1.0
	_reset()
	_glow = 1.0
	return CHARGE_BOOST


func glow(essence: StringName) -> void:
	_colour = Fx.LOOKS[essence][1] if essence else PALE
	_glow = 1.0
	_release_at = player._clock + 0.45
	_aims_until = _release_at
	_casts = true
	_began = -1.0


func _start(move: Move, step: int) -> void:
	var human := player.human
	var play := PLAY[step]
	_colour = PALE
	human.act(move.clip, (human.player.get_animation(move.clip).length - move.from) / play.x, player._moving(), move.from, play.y)
	_release_at = _began + play.z
	_aims_until = _release_at


func _reset() -> void:
	charged = false
	_still = 0.0
	_moved = 0.0


func _charge(delta: float) -> void:
	if SkillRunner._flat(player.velocity).length() > 0.5:
		_still = 0.0
		_moved += delta
		if _moved >= CHARGE_LOSS:
			charged = false
	else:
		_moved = 0.0
		_still += delta
		if _still >= CHARGE_TIME and not charged:
			charged = true
			_flash(tip(), 0.5)
	if _motes == null:
		_motes = Fx.emitter(weapon.get_node(^"Tip"), &"", &"gather", 0.5)
		_motes.amount = 10
		var card: QuadMesh = _motes.draw_pass_1.duplicate()
		card.size *= 0.3
		_motes.draw_pass_1 = card
	_motes.emitting = charged or (_still > 0.35 and player._clock > _aims_until)
	_motes.amount_ratio = 1.0 if charged else 0.5
	_glow = maxf(0.0, _glow - delta * 1.6)
	var energy := 3.0 + 0.8 * sin(player._clock * 5.0) if charged else 0.3 + 1.2 * clampf(_still / CHARGE_TIME, 0.0, 1.0)
	_crystal.emission = PALE.lerp(_colour, minf(1.0, _glow * 2.0))
	_crystal.emission_energy_multiplier = energy + 5.0 * _glow


func _flash(at: Vector3, size: float) -> void:
	Fx.spray(player.skills, at, &"", &"spark", 5 if size < 0.8 else 12, 0.2 + size * 0.3)
	Fx.light(player.skills, at, &"", 1.5 + 2.0 * size, 0.12, 4.0)


func _burst(at: Vector3) -> void:
	for height: float in [0.5, 1.0, 1.5]:
		Fx.spray(player.skills, at + Vector3.UP * height, &"", &"spark", 8, 0.7)
	Fx.light(player.skills, at + Vector3.UP, &"", 2.5, 0.2, 5.0)


## The arm helper sits on the skeleton, which is new after every change of clothes.
func _watch_arm() -> void:
	if not is_instance_valid(_arm) or _arm.get_parent() != player.human.skeleton:
		_arm = CastArm.new()
		_arm.mage = self
		player.human.skeleton.add_child(_arm)


func _aims() -> bool:
	return player.style == self and player.health > 0.0 and player._clock < _aims_until


## The clips were made for fists. While he casts, this bends the wrist so that the wand points at
## the enemy, and lets the left arm hang free instead of guarding the face.
class CastArm extends SkeletonModifier3D:
	const LEFT := [&"clavicle_l", &"upperarm_l", &"lowerarm_l", &"hand_l"]
	const BEND := 0.95  ## radians the wrist may give

	var mage: Mage
	var recoil := 0.0
	var _on := 0.0
	var _hand := -1
	var _grip := -1
	var _chest := -1
	var _rest: Array[Quaternion] = []
	var _left: Array[int] = []


	func _ready() -> void:
		var s := get_skeleton()
		_hand = s.find_bone("hand_r")
		_grip = s.find_bone("weapon_r")
		_chest = s.find_bone("spine_03")
		var clip := mage.player.human.player.get_animation(&"Charge")
		for n: StringName in LEFT:
			_left.append(s.find_bone(n))
			for t in clip.get_track_count():
				if clip.track_get_type(t) == Animation.TYPE_ROTATION_3D and clip.track_get_path(t).get_concatenated_subnames() == n:
					_rest.append(clip.rotation_track_interpolate(t, 0.0))


	func _process_modification_with_delta(delta: float) -> void:
		_on = move_toward(_on, 1.0 if mage._aims() else 0.0, delta * (9.0 if mage._aims() else 4.0))
		recoil *= exp(-11.0 * delta)
		if _on <= 0.0:
			return
		var s := get_skeleton()
		var share := smoothstep(0.0, 1.0, _on)
		for i in _left.size():
			s.set_bone_pose_rotation(_left[i], s.get_bone_pose_rotation(_left[i]).slerp(_rest[i], share))
		var hand := s.get_bone_global_pose(_hand)
		var wand := s.get_bone_global_pose(_grip).basis.y.normalized()
		var out := hand.origin.z - s.get_bone_global_pose(_chest).origin.z  # the model faces +Z
		var to := Vector3(0.0, 0.2 + recoil * 0.8, 1.0).normalized()
		var angle := minf(wand.angle_to(to), BEND) * share * smoothstep(0.2, 0.6, out)
		var axis := wand.cross(to)
		if angle < 0.001 or axis.length() < 0.001:
			return
		var turned := Quaternion(axis.normalized(), angle) * hand.basis.get_rotation_quaternion()
		s.set_bone_pose_rotation(_hand, s.get_bone_global_pose(s.get_bone_parent(_hand)).basis.get_rotation_quaternion().inverse() * turned)
