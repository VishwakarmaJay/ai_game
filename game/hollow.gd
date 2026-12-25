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
var charged := 0.0
var stunned := 0.0
var brittle := 0.0
var combo := 0.0  ## damage since the last pause; shown over the dummy

var only_by: StringName = &""  ## if set, it can fall only to this element; the first hit of it is enough

var _burn_rate := 0.0
var _no_freeze := 0.0
var _no_deep := 0.0
var _no_cataclysm := 0.0
var _clock := 0.0
var _hit_at := {}  ## element: when it last hit
var _spent: Array[StringName] = []  ## the elements of the last reaction
var _spent_until := 0.0
var _flinch := 0.0
var _windup := 0.0
var _recover := 0.0
var _push := Vector3.ZERO
var _flash := 0.0
var _combo_left := 0.0
var _mat := StandardMaterial3D.new()
var _flames: GPUParticles3D
var _sparks: GPUParticles3D

@onready var body: Node3D = $Body
@onready var human: Human = $Body/Human
@onready var label: Label3D = $Label


func _ready() -> void:
	_mat.roughness = 0.9
	_flames = Fx.emitter(self, &"fire", &"flame", 0.3)
	_flames.position = Vector3.UP * 0.9
	_flames.emitting = false
	_sparks = Fx.emitter(self, &"storm", &"spark", 0.4)
	_sparks.position = Vector3.UP
	_sparks.amount = 10
	_sparks.emitting = false
	_mat.emission_enabled = true
	for mesh: MeshInstance3D in human.meshes():
		mesh.material_override = _mat


func setup(p_player: Player, level: int) -> void:
	player = p_player
	max_health = 3.0 * (Skill.budget(level) - 5)  # three plain skills
	health = max_health


func alive() -> bool:
	return health > 0.0


func marks() -> Array[StringName]:
	var out: Array[StringName] = []
	if burn > 0.0:
		out.append(&"fire")
	if slow > 0.0 or frozen > 0.0:
		out.append(&"frost")
	if charged > 0.0:
		out.append(&"storm")
	return out


## Call before take_hit(). Returns the reaction this element causes, and uses up the elements in it.
func react(essence: StringName) -> StringName:
	if not alive():
		return &""
	var here := marks()
	var again: bool = here.has(essence) and _clock - _hit_at.get(essence, -9.0) >= Reaction.SAME_GAP
	_hit_at[essence] = _clock
	here.erase(essence)
	var known := here.duplicate()
	if _clock < _spent_until:
		for e in _spent:
			if e != essence and not known.has(e):
				known.append(e)
	if known.size() == 2 and _no_cataclysm <= 0.0:
		_clear_marks()
		_spent.clear()
		_no_cataclysm = 6.0
		return Reaction.of([essence] + known)
	if not here.is_empty():
		_clear_marks()
		_spent.assign([essence, here[0]])
		_spent_until = _clock + Reaction.MEMORY
		return Reaction.of([essence, here[0]])
	if again and not (essence == &"frost" and _no_deep > 0.0):
		return Reaction.of([essence, essence])
	return &""


func _clear_marks() -> void:
	burn = 0.0
	_burn_rate = 0.0
	slow = 0.0
	frozen = 0.0
	charged = 0.0


func ignite(rate: float) -> void:
	if alive():
		burn = 3.0
		_burn_rate = maxf(_burn_rate, rate)


func freeze(time: float) -> void:
	if not alive():
		return
	frozen = time
	slow = time + 1.5
	_windup = 0.0
	_no_freeze = 4.0
	if time > 1.5:
		_no_freeze = 6.0
		_no_deep = 6.0
	Fx.ice(get_parent(), global_position, 0.7 if time < 1.5 else 1.15, time - 0.2)


## Stops walking and breaks off a strike.
func stun(time: float) -> void:
	if alive():
		stunned = maxf(stunned, time)
		_windup = 0.0
		human.act(&"Hit", 0.5, true)


## status = false when a reaction has just used the element up.
func take_hit(damage: float, essence: StringName, light: bool, from: Vector3, status := true) -> void:
	if not alive():
		return
	if only_by and essence == only_by:
		only_by = &""
		health = 1.0
	_lose(damage, Skill.ESSENCES[essence].colour if essence else Color.WHITE)
	_flash = 0.12
	if not light and _windup <= 0.0:
		human.act(&"Hit", 0.3, true)
	if not light and not dummy:
		_push = SkillRunner._flat(global_position - from).normalized() * 5.0
	if not status or not alive():
		return
	match essence:
		&"fire":
			ignite(damage * 0.4 / 3.0)
		&"frost":
			if not light and _no_freeze <= 0.0:
				freeze(0.9)
			else:
				slow = maxf(slow, 2.5)
		&"storm":
			charged = 4.0


func _lose(damage: float, colour: Color, show_number := true) -> void:
	if brittle > 0.0:
		damage *= Reaction.BRITTLE
	if show_number:
		Fx.number(get_parent(), global_position + Vector3.UP * 2.2, damage, colour)
	combo += damage
	_combo_left = 2.5
	if dummy:
		return
	health = maxf(health - damage, 1.0) if only_by else health - damage
	if health <= 0.0:
		remove_from_group(&"hollow")
		collision_layer = 0
		set_physics_process(false)
		fell.emit()
		var tween := create_tween()
		human.die(1.0)
		_flames.emitting = false
		_sparks.emitting = false
		label.visible = false
		tween.tween_property(body, "scale", Vector3(1.3, 0.02, 1.3), 0.4).set_delay(0.9)
		tween.tween_callback(queue_free)


func _physics_process(delta: float) -> void:
	slow = maxf(0.0, slow - delta)
	frozen = maxf(0.0, frozen - delta)
	_no_freeze = maxf(0.0, _no_freeze - delta)
	_no_deep = maxf(0.0, _no_deep - delta)
	_no_cataclysm = maxf(0.0, _no_cataclysm - delta)
	charged = maxf(0.0, charged - delta)
	stunned = maxf(0.0, stunned - delta)
	brittle = maxf(0.0, brittle - delta)
	_clock += delta
	_flinch -= delta
	if _flinch <= 0.0 and frozen <= 0.0 and _windup <= 0.0 and (burn > 0.0 or charged > 0.0):
		_flinch = 0.9
		human.act(&"Hit", 0.4, true)  # writhes while it burns, jerks while it is charged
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
	_sparks.emitting = charged > 0.0
	var states := _states()
	if states:
		label.text += "\n" + states
	human.freeze(frozen > 0.0)
	_paint()


func _think(delta: float) -> void:
	var walk := Vector3.ZERO
	if frozen <= 0.0 and stunned <= 0.0 and player and player.health > 0.0:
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


## The same facts as the colours, in words.
func _states() -> String:
	var out := PackedStringArray()
	if frozen > 0.0:
		out.append("Frozen")
	elif slow > 0.0:
		out.append("Cold")
	if burn > 0.0:
		out.append("Burning")
	if charged > 0.0:
		out.append("Charged")
	if stunned > 0.0:
		out.append("Stunned")
	if brittle > 0.0:
		out.append("Brittle")
	return "  ".join(out)


## White = just hit, red = about to strike, blue = cold, glowing black = burning, violet flicker = charged.
func _paint() -> void:
	var c := Color(0.5, 0.42, 0.3) if dummy else Color(0.22, 0.24, 0.3)
	if slow > 0.0:
		c = c.lerp(Skill.ESSENCES[&"frost"].colour, 0.4)
	if burn > 0.0:
		c = Color(0.06, 0.035, 0.03)  # charred
	if _windup > 0.0:
		c = Color(0.9, 0.12, 0.1)
	if frozen > 0.0:
		c = Color(0.75, 0.95, 1.0)
	if _flash > 0.0:
		c = Color.WHITE
	_mat.albedo_color = c
	var glow := Color.BLACK
	if frozen > 0.0:
		glow = Color(0.05, 0.2, 0.32)
	elif burn > 0.0:
		glow = Color(0.5, 0.13, 0.02) * (0.45 + 0.25 * sin(_clock * 13.0) * sin(_clock * 7.1))
	elif charged > 0.0:
		glow = Color(0.45, 0.22, 0.9) * (0.7 if fmod(_clock * 7.0, 1.0) < 0.3 else 0.15)
	_mat.emission = glow
	_mat.roughness = 0.15 if frozen > 0.0 else 0.9
