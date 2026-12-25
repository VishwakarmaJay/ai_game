class_name Player
extends CharacterBody3D

signal died

const SPEED := 6.0
const WALK := 1.4
const SPRINT := 8.0
const JOG := 3.2  ## without a weapon
const START := 4.5  ## top speeds gained per second
const STOP := 6.5
const MAX_HEALTH := 100.0
const DODGE_LENGTH := 4.5
const DODGE_TIME := 0.4
const DODGE_SAFE := 0.3
const DODGE_COOLDOWN := 0.8
const BASIC_SHARE := 0.4  ## of a plain skill's damage at this level
const BUFFER := 0.15      ## a press this early still counts
const COMBO_GRACE := 0.35  ## after a move, the next press still continues the combo
const HOLD := 0.18  ## held this long, the button means the heavy attack
const LOCK_REACH := 16.0
const MOUSE := 0.0025
const STICK := 3.0

var cls := "Swordsman"
var level := 10
var health := MAX_HEALTH
var avatar := Avatar.new()
var free := true  ## false: a scene moves the player, the controls do nothing
var armed := true:  ## false: no weapon and no fighting, only walking
	set(on):
		if armed != on:
			armed = on
			_arm()

var _yaw := 0.0
var _pitch := -0.3
var _clock := 0.0
var _pressed := {}
var _rush := Vector3.ZERO
var _rush_until := 0.0
var _safe_until := 0.0
var _next_dodge := 0.0
var _rush_from := 0.0
var _rush_eases := false
var _face_to := Vector3.FORWARD
var _face_until := 0.0
var _kick := 0.0
var _worn := ""
var _styles := {}
var _move: Style.Move
var _step := -1  ## place in the combo; -1 also stands for the heavy attack
var _move_at := 0.0
var _struck := false
var _combo_until := 0.0
var _held_since := 0.0
var _sprints := false
var _lock: Hollow
var _mark := MeshInstance3D.new()

var style: Style  ## of the weapon in the hand

@onready var skills: SkillRunner = $SkillRunner
@onready var body: Node3D = $Body
@onready var human: Human = $Body/Human
@onready var camera: Camera3D = $Pivot/Arm/Camera
@onready var pivot: Node3D = $Pivot


func _ready() -> void:
	skills.player = self
	$Pivot/Arm.add_excluded_object(get_rid())
	_styles = {"Swordsman": Swordsman.new(self), "Mage": Mage.new(self)}
	_make_mark()
	_dress()


func _exit_tree() -> void:
	for s: Style in _styles.values():
		if is_instance_valid(s.weapon) and not s.weapon.is_inside_tree():
			s.weapon.free()


## The clothes follow the first class, the weapon follows the last skill.
func _dress() -> void:
	_worn = cls
	human.wear(_styles[cls].outfits[avatar.body])
	avatar.apply(human)
	if armed:
		draw(cls)


## Puts the player somewhere, looking at a point. For scenes.
func place(at: Vector3, towards: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	_yaw = atan2(at.x - towards.x, at.z - towards.z)
	_pitch = -0.2
	body.global_basis = Basis(Vector3.UP, _yaw)
	human.move(0.0)
	reset_physics_interpolation()


## Another face or body. Call it after changing `avatar`.
func show_avatar() -> void:
	_worn = ""
	_dress()


func _arm() -> void:
	_end_move()
	_lock = null
	if armed:
		style = null
		draw(cls)
	else:
		human.hold(null)
		human.stand(&"Idle")


func style_of(form: StringName) -> Style:
	return _styles[Skill.FORMS[form].cls]


func draw(of: String) -> void:
	if style != _styles[of]:
		style = _styles[of]
		human.hold(style.weapon)
		human.stand(style.idle)
		_end_move()


func tip() -> Vector3:
	return style.tip()


func spend_boost() -> float:
	return style.spend_boost()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.screen_relative * MOUSE)


func _process(delta: float) -> void:
	_look(Input.get_vector("look_left", "look_right", "look_up", "look_down") * STICK * delta)
	var here := get_global_transform_interpolated().origin + Vector3.UP * 2.1
	pivot.global_position = here if pivot.global_position.distance_to(here) > 4.0 else pivot.global_position.lerp(here, 1.0 - exp(-22.0 * delta))
	camera.fov = lerpf(camera.fov, 76.0 if _sprints else 70.0, 1.0 - exp(-5.0 * delta))
	if locked():
		var to := SkillRunner._flat(_lock.global_position - global_position)
		if to.length() > 0.5:
			_yaw = lerp_angle(_yaw, atan2(-to.x, -to.z), 1.0 - exp(-7.0 * delta))
	_mark.visible = locked()
	if _mark.visible:
		_mark.global_position = _lock.get_global_transform_interpolated().origin + Vector3.UP * 1.15
		_mark.rotation.z = _clock * 2.0
	_kick = maxf(0.0, _kick - delta * 2.5)
	camera.v_offset = sin(_clock * 71.0) * _kick * _kick * 0.35
	pivot.rotation = Vector3(_pitch, _yaw, 0)


func _look(by: Vector2) -> void:
	if not free:
		return
	if not locked():
		_yaw -= by.x
	_pitch = clampf(_pitch - by.y, deg_to_rad(-65.0), deg_to_rad(20.0))


func _physics_process(delta: float) -> void:
	_clock += delta
	if cls != _worn:
		_dress()
	elif armed and level < Skill.JOIN_LEVEL and style != _styles[cls]:
		draw(cls)
	if health <= 0.0:
		return
	for action: StringName in [&"dodge", &"attack", &"skill_1", &"skill_2", &"skill_3", &"skill_4"]:
		if armed and free and Input.is_action_just_pressed(action):
			_pressed[action] = _clock
	if Input.is_action_just_pressed(&"attack"):
		_held_since = _clock
	if armed and free and Input.is_action_just_pressed(&"lock_on"):
		_lock = null if locked() else _nearest()
	elif _lock and not locked():
		_lock = _nearest()  # the target fell: take the next one
	var stick := Input.get_vector("move_left", "move_right", "move_forward", "move_back") if free else Vector2.ZERO
	var move := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, _yaw)
	_sprints = armed and Input.is_action_pressed(&"sprint") and stick.length() > 0.5 and _move == null and _clock >= _rush_until

	if _clock >= _rush_until:
		if _clock >= _next_dodge and _wants(&"dodge"):
			_end_move()  # a dodge breaks off an attack
			var dir := move.normalized() if move.length() > 0.1 else -body.global_basis.z
			face(dir, DODGE_TIME)
			style.dodge(dir)
			_safe_until = _clock + DODGE_SAFE
			_next_dodge = _clock + DODGE_COOLDOWN
		else:
			for i in 4:
				if _pressed.has(StringName("skill_%d" % (i + 1))) and skills.cast(i):
					_pressed.erase(StringName("skill_%d" % (i + 1)))
					if skills.clock < skills.busy_until:
						_move = null  # the skill's own clip is already running
			_fight(move)
	for action: StringName in _pressed.keys():
		if _clock - _pressed[action] > BUFFER and not (action == &"attack" and _move):
			_pressed.erase(action)

	_walk(move, delta)
	if armed:
		style.tick(delta)


func _walk(move: Vector3, delta: float) -> void:
	var flat := SkillRunner._flat(velocity)
	var before := flat
	var step := Vector3.ZERO
	if _clock < _rush_until:
		var part := clampf((_clock - _rush_from) / (_rush_until - _rush_from), 0.0, 1.0)
		flat = _rush * (1.6 - 1.2 * part if _rush_eases else 1.0)
	else:
		collision_mask = 1 | 4
		var top := SPRINT if _sprints else (WALK if Input.is_action_pressed(&"walk") else (SPEED if armed else JOG))
		if _move:
			top *= _move.pace
		elif skills.clock < skills.busy_until:
			top *= 0.35
		var wanted := move * top
		var change := START * top if wanted.length() > flat.length() * 0.5 else STOP * maxf(flat.length(), 2.5)
		flat = flat.limit_length(SPRINT)  # a dash ends where it ends
		flat = flat.move_toward(wanted, change * delta)
		step = _lunge()
		flat += step
	velocity = Vector3(flat.x, 0.0 if is_on_floor() else velocity.y - 20.0 * delta, flat.z)
	move_and_slide()
	if _clock >= _rush_until:
		flat -= step
		velocity.x = flat.x
		velocity.z = flat.z

	var looks := -body.global_basis.z
	var turn := 14.0
	if _clock < _face_until or _move:
		looks = _face_to
		turn = 24.0
	elif locked() and not _sprints:
		looks = SkillRunner._flat(_lock.global_position - global_position).normalized()
	elif move.length() > 0.1:
		looks = move.normalized()
		turn = 11.0
	var was := body.global_basis.get_euler().y
	var now := lerp_angle(was, atan2(-looks.x, -looks.z), 1.0 - exp(-turn * delta))
	body.global_basis = Basis(Vector3.UP, now)
	var rushes := _clock < _rush_until
	var ahead := Vector3.FORWARD.rotated(Vector3.UP, now)
	human.move(0.0 if rushes else flat.length(), ahead.signed_angle_to(flat, Vector3.UP) if flat.length() > 0.3 else 0.0)
	# lean into the turn and into the change of speed
	var push := (flat - before).rotated(Vector3.UP, -now) / delta
	var lean := Vector2.ZERO if rushes or _move else Vector2(clampf(wrapf(was - now, -PI, PI) / delta * flat.length() * 0.004, -0.16, 0.16), clampf(-push.z * 0.004, -0.12, 0.14) + (0.08 if _sprints else 0.0))
	human.pose.lean = human.pose.lean.lerp(lean, 1.0 - exp(-9.0 * delta))
	if _move:
		human.free_legs(_moving())


## A step towards the enemy before the blow lands, but never into it.
func _lunge() -> Vector3:
	if _move == null or _struck or _move.lunge <= 0.0:
		return Vector3.ZERO
	var target := _aim_target()
	if target and SkillRunner._flat(target.global_position - global_position).length() < 1.5:
		return Vector3.ZERO
	return _face_to * _move.lunge / _move.hit


## The combo: each press during a move starts the next one as soon as the move allows it.
func _fight(move: Vector3) -> void:
	if _move:
		var t := _clock - _move_at
		if not _struck and t >= _move.hit:
			var held := _step >= 0 and style.heavy != null and Input.is_action_pressed(&"attack") and _held_since >= _move_at - BUFFER and _held_since <= _move_at
			if held and _clock - _held_since >= HOLD:
				_begin(style.heavy, -1)
				return
			if not held:
				_struck = true
				style.strike(_move, _step)
		if _struck and t >= _move.chain and (_wants(&"attack") or (style.heavy == null and Input.is_action_pressed(&"attack"))):
			_begin(style.combo[(_step + 1) % style.combo.size()], (_step + 1) % style.combo.size())
		elif t >= _move.length or (_struck and t >= _move.free and move.length() > 0.1):
			_combo_until = _clock + COMBO_GRACE
			if t < _move.length:
				human.release()
			_move = null
	elif skills.clock >= skills.busy_until and _wants(&"attack"):
		var next := (_step + 1) % style.combo.size() if _clock < _combo_until else 0
		_begin(style.combo[next], next)


func _begin(what: Style.Move, step: int) -> void:
	_move = what
	_step = step
	_move_at = _clock
	_struck = false
	face(aim_dir(), what.length)
	human.act(what.clip, what.length, _moving(), what.from, 0.09)


func _end_move() -> void:
	_move = null
	_step = -1
	_combo_until = 0.0


func _wants(action: StringName) -> bool:
	return _pressed.erase(action)


## Used by the dodge and by the Dash form. Passes through enemies, not walls.
func start_dash(dir: Vector3, length: float, time: float, eases := false) -> void:
	_rush = dir * length / time
	_rush_from = _clock
	_rush_until = _clock + time
	_rush_eases = eases
	collision_mask = 1
	face(dir, time)


func basic_damage() -> float:
	return BASIC_SHARE * (Skill.budget(level) - 5)


## The body follows the skill. Legs keep running when the player does.
func animate(form: StringName, essence: StringName = &"") -> void:
	draw(Skill.FORMS[form].cls)
	style.glow(essence)
	var clip: Array = style.clips[form]
	human.act(clip[0], clip[1], form != &"dash" and _moving(), clip[2])


func _moving() -> bool:
	return SkillRunner._flat(velocity).length() > 1.5


## A short camera shake. 0.15 for a cut, 0.5 for a blast.
func kick(strength: float) -> void:
	_kick = maxf(_kick, strength)


## Turns the body to `dir` and keeps it there for `time`.
func face(dir: Vector3, time := 0.4) -> void:
	_face_to = dir
	_face_until = _clock + time


func locked() -> bool:
	return is_instance_valid(_lock) and _lock.alive() and _lock.global_position.distance_to(global_position) < LOCK_REACH * 1.3


func _nearest() -> Hollow:
	var best: Hollow = null
	var least := INF
	for t: Hollow in get_tree().get_nodes_in_group(&"hollow"):
		var to := SkillRunner._flat(t.global_position - global_position)
		var score := to.length() * (1.0 + to.angle_to(_camera_dir())) + (1000.0 if t.dummy else 0.0)  # the dummy only when nothing else is near
		if t.alive() and to.length() < LOCK_REACH and score < least:
			least = score
			best = t
	return best


## A small ring on the locked enemy.
func _make_mark() -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = 0.09
	ring.outer_radius = 0.115
	ring.rings = 4
	ring.ring_segments = 4
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.9, 0.7)
	mat.no_depth_test = true
	ring.material = mat
	_mark.mesh = ring
	_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mark.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mark.visible = false
	skills.add_sibling.call_deferred(_mark)
	_mark.top_level = true


## Camera direction, bent to an enemy that is almost in the middle of the view.
func aim_dir() -> Vector3:
	var target := _aim_target()
	return SkillRunner._flat(target.global_position - global_position).normalized() if target else _camera_dir()


func aim_point(distance: float) -> Vector3:
	var target := _aim_target()
	return target.global_position if target else global_position + _camera_dir() * distance


func _camera_dir() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, _yaw)


func _aim_target() -> Hollow:
	if locked():
		return _lock
	var best: Hollow = null
	var best_score := 1.0
	for t: Hollow in get_tree().get_nodes_in_group(&"hollow"):
		var to := SkillRunner._flat(t.global_position - global_position)
		if not t.alive() or to.length() < 0.1 or to.length() > 14.0:
			continue
		var score := to.angle_to(_camera_dir()) / deg_to_rad(25.0) + to.length() / 60.0
		if score < best_score:
			best_score = score
			best = t
	return best


func take_hit(amount: float) -> bool:
	if health <= 0.0 or _clock < _safe_until:
		return false
	health = maxf(0.0, health - amount)
	Fx.number(skills, global_position + Vector3.UP * 2.0, amount, Color.RED)
	if health <= 0.0:
		_end_move()
		human.die(1.4)
		skills.clear()
		died.emit()
	else:
		if _move == null or _struck:
			human.act(&"Hit", 0.3, true)
	return true


func revive(at: Vector3) -> void:
	health = MAX_HEALTH
	body.rotation = Vector3.ZERO
	human.revive()
	velocity = Vector3.ZERO
	_rush_until = 0.0
	_face_until = 0.0
	_end_move()
	_pressed.clear()
	global_position = at
	reset_physics_interpolation()
