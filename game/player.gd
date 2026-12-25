class_name Player
extends CharacterBody3D

signal died

const SPEED := 6.0
const MAX_HEALTH := 100.0
const DODGE_LENGTH := 4.5
const DODGE_TIME := 0.22
const DODGE_SAFE := 0.3
const DODGE_COOLDOWN := 0.8
const ATTACK_COOLDOWN := 0.42
const BASIC_SHARE := 0.4  ## of a plain skill's damage at this level
const BUFFER := 0.15      ## a press this early still counts
const MOUSE := 0.0025
const STICK := 3.0
## Skill form: [clip, seconds]
const CLIPS := {&"slash": [&"SwordB", 0.4], &"flurry": [&"SwordCombo", 0.8], &"dash": [&"SwordDash", 0.5], &"bolt": [&"Shoot", 0.35], &"burst": [&"Throw", 0.5], &"beam": [&"Charge", 0.8]}

var cls := "Swordsman"
var level := 10
var health := MAX_HEALTH

var _yaw := 0.0
var _pitch := -0.3
var _clock := 0.0
var _pressed := {}
var _rush := Vector3.ZERO
var _rush_until := 0.0
var _safe_until := 0.0
var _next_dodge := 0.0
var _next_attack := 0.0
var _left_cut := false
var _steel: StandardMaterial3D
var _kick := 0.0

@onready var skills: SkillRunner = $SkillRunner
@onready var body: Node3D = $Body
@onready var sword: Node3D = $Body/Sword
@onready var human: Human = $Body/Human
@onready var camera: Camera3D = $Pivot/Arm/Camera
@onready var pivot: Node3D = $Pivot


func _ready() -> void:
	skills.player = self
	$Pivot/Arm.add_excluded_object(get_rid())
	human.hold_in_right_hand(sword)
	var blade: MeshInstance3D = sword.get_node("Blade")
	_steel = blade.get_surface_override_material(0).duplicate()
	_steel.emission_enabled = true
	_steel.emission_energy_multiplier = 0.0
	blade.set_surface_override_material(0, _steel)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.screen_relative * MOUSE)


func _process(delta: float) -> void:
	_look(Input.get_vector("look_left", "look_right", "look_up", "look_down") * STICK * delta)
	pivot.global_position = get_global_transform_interpolated().origin + Vector3.UP * 2.1
	_kick = maxf(0.0, _kick - delta * 2.5)
	camera.v_offset = sin(_clock * 71.0) * _kick * _kick * 0.35
	pivot.rotation = Vector3(_pitch, _yaw, 0)


func _look(by: Vector2) -> void:
	_yaw -= by.x
	_pitch = clampf(_pitch - by.y, deg_to_rad(-65.0), deg_to_rad(20.0))


func _physics_process(delta: float) -> void:
	_clock += delta
	if health <= 0.0:
		return
	for action: StringName in [&"dodge", &"attack", &"skill_1", &"skill_2", &"skill_3", &"skill_4"]:
		if Input.is_action_just_pressed(action):
			_pressed[action] = _clock
	var stick := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var move := Vector3(stick.x, 0, stick.y).rotated(Vector3.UP, _yaw)

	if _clock >= _rush_until:
		if _clock >= _next_dodge and _wants(&"dodge"):
			start_dash(move.normalized() if move.length() > 0.1 else -body.global_basis.z, DODGE_LENGTH, DODGE_TIME)
			human.act(&"Roll", 0.6)
			_safe_until = _clock + DODGE_SAFE
			_next_dodge = _clock + DODGE_COOLDOWN
		else:
			for i in 4:
				if _pressed.has(StringName("skill_%d" % (i + 1))) and skills.cast(i):
					_pressed.erase(StringName("skill_%d" % (i + 1)))
			if _clock >= _next_attack and skills.clock >= skills.busy_until and _wants(&"attack"):
				_attack()
	for action: StringName in _pressed.keys():
		if _clock - _pressed[action] > BUFFER:
			_pressed.erase(action)

	if _clock < _rush_until:
		velocity = _rush
	else:
		collision_mask = 1 | 4
		var wanted := move * SPEED * (0.35 if skills.clock < skills.busy_until else 1.0)
		var grip := 1.0 - exp(-14.0 * delta)
		velocity.x = lerpf(velocity.x, wanted.x, grip)
		velocity.z = lerpf(velocity.z, wanted.z, grip)
		if move.length() > 0.1 and _clock > _next_attack:
			body.global_basis = body.global_basis.slerp(Basis.looking_at(move, Vector3.UP), grip).orthonormalized()
	velocity.y = 0.0 if is_on_floor() else velocity.y - 20.0 * delta
	move_and_slide()
	sword.visible = cls == "Swordsman" or level >= Skill.JOIN_LEVEL
	human.stand(&"SwordIdle" if sword.visible else &"Idle")
	human.move(0.0 if _clock < _rush_until else SkillRunner._flat(velocity).length())


func _wants(action: StringName) -> bool:
	return _pressed.erase(action)


## Used by the dodge and by the Dash form. Passes through enemies, not walls.
func start_dash(dir: Vector3, length: float, time: float) -> void:
	_rush = dir * length / time
	_rush_until = _clock + time
	collision_mask = 1
	face(dir)


func _attack() -> void:
	_next_attack = _clock + ATTACK_COOLDOWN
	var damage := basic_damage()
	var dir := aim_dir()
	face(dir)
	_left_cut = not _left_cut
	human.act(&"Shoot" if cls == "Mage" else (&"SwordA" if _left_cut else &"SwordB"), 0.38, _moving())
	if cls == "Mage":
		skills.basic_bolt(damage)
	else:
		Fx.arc(skills, Fx.looking(global_position + Vector3.UP, dir), 2.6, 100.0, &"", 0.24, 1 if _left_cut else -1)
		skills._hit(skills._in_cone(global_position, dir, 2.6, 100.0), damage, null)


func basic_damage() -> float:
	return BASIC_SHARE * (Skill.budget(level) - 5)


## The body follows the skill. Legs keep running when the player does.
func animate(form: StringName, essence: StringName = &"") -> void:
	if essence and Skill.FORMS[form].cls == "Swordsman":
		_steel.emission = Fx.LOOKS[essence][1]
		var glow := create_tween()
		glow.tween_property(_steel, "emission_energy_multiplier", 0.0, 0.7).from(3.0).set_ease(Tween.EASE_IN)
	human.act(CLIPS[form][0], CLIPS[form][1], form != &"dash" and _moving())


func _moving() -> bool:
	return SkillRunner._flat(velocity).length() > 1.5


## A short camera shake. 0.15 for a cut, 0.5 for a blast.
func kick(strength: float) -> void:
	_kick = maxf(_kick, strength)


func face(dir: Vector3) -> void:
	body.global_basis = Basis.looking_at(dir, Vector3.UP)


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
		human.die(1.4)
		skills.clear()
		died.emit()
	else:
		human.act(&"Hit", 0.3, true)
	return true


func revive(at: Vector3) -> void:
	health = MAX_HEALTH
	body.rotation = Vector3.ZERO
	human.revive()
	velocity = Vector3.ZERO
	_rush_until = 0.0
	_pressed.clear()
	global_position = at
	reset_physics_interpolation()
