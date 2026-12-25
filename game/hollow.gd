class_name Hollow
extends CharacterBody3D
## The one enemy of phase 0. Walks at the player, raises its arms, strikes. Can also be the dummy.

signal fell

const RADIUS := 0.5
const SPEED := 3.2
const REACH := 2.1
const WINDUP := 0.65
const RECOVER := 1.1
const DAMAGE := 12.0
const SCRATCH := 1.8  ## the clip strikes at 0.65 s, as WINDUP ends

@export var dummy := false

var player: Player
var max_health := 75.0
var health := 75.0
var slow := 0.0
var frozen := 0.0
var burn := 0.0
var combo := 0.0  ## damage since the last pause; shown over the dummy

var _burn_rate := 0.0
var _no_freeze := 0.0
var _windup := 0.0
var _recover := 0.0
var _push := Vector3.ZERO
var _flash := 0.0
var _combo_left := 0.0
var _mat := StandardMaterial3D.new()
var _flames: GPUParticles3D

@onready var body: Node3D = $Body
@onready var human: Human = $Body/Human
@onready var label: Label3D = $Label


func _ready() -> void:
	_mat.roughness = 0.9
	_flames = Fx.emitter(self, &"fire", &"flame", 0.3)
	_flames.position = Vector3.UP * 0.9
	_flames.emitting = false
	for mesh: MeshInstance3D in human.meshes():
		mesh.material_override = _mat


func setup(p_player: Player, level: int) -> void:
	player = p_player
	max_health = 3.0 * (Skill.budget(level) - 5)  # three plain skills
	health = max_health


func alive() -> bool:
	return health > 0.0


func take_hit(damage: float, essence: StringName, light: bool, from: Vector3) -> void:
	if not alive():
		return
	_lose(damage, Skill.ESSENCES[essence].colour if essence else Color.WHITE)
	_flash = 0.12
	if not light and _windup <= 0.0:
		human.act(&"Hit", 0.3, true)
	if not light and not dummy:
		_push = SkillRunner._flat(global_position - from).normalized() * 5.0
	match essence:
		&"fire":
			burn = 3.0
			_burn_rate = maxf(_burn_rate, damage * 0.4 / 3.0)
		&"frost":
			if slow > 0.0 and not light and _no_freeze <= 0.0:
				frozen = 1.2
				Fx.ice(get_parent(), global_position, 0.75, 1.0)
				_no_freeze = 4.0
			else:
				slow = 2.5


func _lose(damage: float, colour: Color, show_number := true) -> void:
	if show_number:
		Fx.number(get_parent(), global_position + Vector3.UP * 2.2, damage, colour)
	combo += damage
	_combo_left = 2.5
	if dummy:
		return
	health -= damage
	if health <= 0.0:
		remove_from_group(&"hollow")
		collision_layer = 0
		set_physics_process(false)
		fell.emit()
		var tween := create_tween()
		human.die(1.0)
		_flames.emitting = false
		label.visible = false
		tween.tween_property(body, "scale", Vector3(1.3, 0.02, 1.3), 0.4).set_delay(0.9)
		tween.tween_callback(queue_free)


func _physics_process(delta: float) -> void:
	slow = maxf(0.0, slow - delta)
	frozen = maxf(0.0, frozen - delta)
	_no_freeze = maxf(0.0, _no_freeze - delta)
	_flash = maxf(0.0, _flash - delta)
	_combo_left -= delta
	if burn > 0.0:
		burn -= delta
		_lose(_burn_rate * delta, Color.WHITE, false)
		if burn <= 0.0:
			_burn_rate = 0.0
		if not alive():
			return
	if _combo_left <= 0.0:
		combo = 0.0
	if dummy:
		label.text = "Practice dummy\n%d damage" % roundi(combo)
	else:
		label.font_size = 18
		label.text = "|".repeat(ceili(20.0 * health / max_health))
		_think(delta)
	_flames.emitting = burn > 0.0
	human.freeze(frozen > 0.0)
	_paint()


func _think(delta: float) -> void:
	var walk := Vector3.ZERO
	if frozen <= 0.0 and player and player.health > 0.0:
		var pace := 0.5 if slow > 0.0 else 1.0
		var to := SkillRunner._flat(player.global_position - global_position)
		if _windup > 0.0:
			_windup -= delta * pace
			if _windup <= 0.0:
				_recover = RECOVER + randf() * 0.6
				if to.length() <= REACH + 0.4 and to.angle_to(-body.global_basis.z) < 1.0:
					player.take_hit(DAMAGE)
		elif to.length() > 0.1:
			body.global_basis = body.global_basis.slerp(Basis.looking_at(to, Vector3.UP), 1.0 - exp(-8.0 * delta)).orthonormalized()
			_recover -= delta * pace
			if to.length() > REACH * 0.85:
				walk = to.normalized() * SPEED * pace
			elif _recover <= 0.0:
				_windup = WINDUP
				human.act(&"Scratch", SCRATCH / pace)
	_push = _push.lerp(Vector3.ZERO, 1.0 - exp(-9.0 * delta))
	var fall := 0.0 if is_on_floor() else velocity.y - 20.0 * delta
	velocity = walk + _push
	velocity.y = fall
	human.move(walk.length())
	move_and_slide()


## Colour is the only readout: white = just hit, red = about to strike, blue = cold, orange = burning.
func _paint() -> void:
	var c := Color(0.5, 0.42, 0.3) if dummy else Color(0.22, 0.24, 0.3)
	if slow > 0.0:
		c = c.lerp(Skill.ESSENCES[&"frost"].colour, 0.4)
	if burn > 0.0:
		c = c.lerp(Skill.ESSENCES[&"fire"].colour, 0.3)
	if _windup > 0.0:
		c = Color(0.9, 0.12, 0.1)
	if frozen > 0.0:
		c = Color(0.75, 0.95, 1.0)
	if _flash > 0.0:
		c = Color.WHITE
	_mat.albedo_color = c
