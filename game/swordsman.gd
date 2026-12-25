class_name Swordsman
extends Style
## Fast and close. Cut, cut, leaping finisher; hold the button for a slow blow from overhead.

const REACH := 2.6
const REFUND := 0.5  ## seconds a landed finisher takes off every cooldown
const BLADE := 0.845  ## metres from the fist to the tip
const FLURRY := 1.7  ## rate of the clip; it also tells the flurry from the slash, both use the combo clip
## After a skill: at this second, this clip, from here, at this rate.
const AFTER_FLURRY := [0.45, &"SwordBRec", 0.0, 1.2]
const AFTER_SLASH := [0.3, &"SwordARec", 0.0, 1.2]
const SKILL_CLIPS := [&"SwordCombo", &"SwordDash", &"SwordARec", &"SwordBRec"]


## A blow with its own rhythm: quick into the wind-up, full speed through the target, slow to settle.
class Cut:
	extends Style.Move
	## [second of the move, clip, start inside the clip, rate]. An empty clip only changes the rate.
	var beats: Array = []
	var coil := INF  ## wind-up is complete: the arm waits here until it is clear if the button is held
	var leap := 0.6  ## metres forward before the hit; `lunge` is switched on and off by tick()
	var reach := REACH
	var wide := 110.0
	var stop := 0.05  ## the blade sticks this long in what it hits
	var push := 0.0  ## metres
	var plants := false  ## the whole body is in it: running stops at once, the leap carries the speed on
	var kick := 0.0

	static func cut(values: Dictionary) -> Cut:
		var c := Cut.new()
		for k: StringName in values:
			assert(k in c, "no such value: %s" % k)
			c.set(k, values[k])
		c.clip = c.beats[0][1]
		c.from = c.beats[0][2]
		c.lunge = 0.0
		return c

var _steel: StandardMaterial3D
var _trail := SwordTrail.new(BLADE)
var _fade: Tween
var _cut: Cut
var _began := -1.0
var _beat := 0
var _rate := 1.0
var _late := 0.0  ## how far the clip is behind the clock: hit-stops and waiting
var _waits := false
var _cast_at := -9.0


func _init(p_player: Player) -> void:
	super(p_player)
	outfits = [preload("res://assets/player.glb"), preload("res://assets/player_f.glb")]
	weapon = preload("res://sword.tscn").instantiate()
	weapon.add_child(_trail)
	var blade: MeshInstance3D = weapon.find_children("SM_SwordBlade*", "MeshInstance3D", true, false)[0]
	_steel = blade.mesh.surface_get_material(0).duplicate()
	_steel.emission_enabled = true
	_steel.emission = Color.BLACK
	blade.material_override = _steel
	# The cuts come from the long combo clip, although each has a clip of its own: a clip fades out in its
	# last 0.25 s, and in the short ones that is the blow itself.
	combo = [
		Cut.cut({beats = [[0.0, &"SwordCombo", 0.1, 0.95], [0.23, &"", 0.0, 0.5], [0.46, &"SwordARec", 0.0, 1.25]],
			coil = 0.09, hit = 0.175, chain = 0.3, free = 0.42, length = 1.23, leap = 0.6, pace = 0.6}),
		Cut.cut({beats = [[0.0, &"SwordCombo", 0.557, 1.0], [0.24, &"", 0.0, 0.6], [0.42, &"SwordBRec", 0.05, 1.25]],
			coil = 0.09, hit = 0.165, chain = 0.32, free = 0.42, length = 1.2, leap = 0.6, pace = 0.6}),
		Cut.cut({beats = [[0.0, &"SwordC", 0.04, 1.6], [0.33, &"", 0.0, 1.0], [0.58, &"", 0.0, 0.8], [0.78, &"", 0.0, 1.5]],
			hit = 0.47, chain = 0.85, free = 0.9, length = 1.52, damage = 1.8, leap = 1.5, pace = 0.15,
			reach = 3.1, wide = 150.0, stop = 0.08, push = 1.2, kick = 0.4, plants = true}),
	]
	heavy = Cut.cut({beats = [[0.0, &"SwordHeavy", 2.25, 0.5], [0.52, &"", 0.0, 1.0], [0.85, &"SwordHeavy", 3.2, 1.5]],
		hit = 0.63, chain = 1.0, free = 1.05, length = 1.55, damage = 2.5, leap = 1.0, pace = 0.1,
		reach = 3.0, wide = 90.0, stop = 0.08, push = 2.5, kick = 0.55, plants = true})
	clips = {&"slash": [&"SwordCombo", 2.8 / 0.95, 0.2], &"flurry": [&"SwordCombo", 2.8 / FLURRY, 0.2], &"dash": [&"SwordDash", 1.437, 0.13]}


func tick(delta: float) -> void:
	var human := player.human
	_trail.follow(human.skeleton)
	var cast := player._clock - _cast_at
	_trail.on = player._move != null or cast < 0.45
	if player._move == null:
		_cut = null
		if cast < 1.2 and human._act.animation in SKILL_CLIPS and player._clock >= player._rush_until:
			_end_skill(cast)
		return
	_cast_at = -9.0
	if player._move != _cut or player._move_at != _began:
		_start()
	_stop_lunge(delta)
	var t := player._clock - _began
	if not player._struck and player._step >= 0:
		_wait(t, delta)
	while _cut and _beat < _cut.beats.size() and t - _late >= _cut.beats[_beat][0]:
		_play(_cut.beats[_beat])
		_beat += 1


func _start() -> void:
	_cut = player._move
	_began = player._move_at
	_beat = 0
	_late = 0.0
	_waits = false
	_cut.lunge = _cut.leap
	if _cut.plants:
		player.velocity = SkillRunner._flat(player.velocity).limit_length(1.4) + Vector3.UP * player.velocity.y
	player.face(player._face_to, _cut.free)  # afterwards the body may turn where it walks


## Player._walk() asks for the lunge before and after it moves. If the enemy came within reach in between,
## the lunge would stay in the velocity and the legs would start to run. So it ends one tick earlier.
func _stop_lunge(delta: float) -> void:
	var target := player._aim_target()
	if player._struck or (target and SkillRunner._flat(target.global_position - player.global_position).length() < 1.6 + _cut.leap / _cut.hit * delta):
		_cut.lunge = 0.0


func _play(beat: Array) -> void:
	var human := player.human
	_rate = beat[3]
	if beat[1]:
		var clip: StringName = beat[1]
		human.act(clip, (human.player.get_animation(clip).length - beat[2]) / _rate, player._moving(), beat[2], 0.1 if _beat == 0 else 0.15)
	elif human._act.animation == _cut.clip:  # not when a blow from an enemy plays its own clip
		_pace(_rate)


func _pace(rate: float) -> void:
	player.human.pace(rate)


## A tap cuts, a hold becomes the heavy blow. Until that is clear the arm waits at the end of the wind-up.
func _wait(t: float, delta: float) -> void:
	var holds := Input.is_action_pressed(&"attack") and player._held_since >= _began - Player.BUFFER
	if holds and player._held_since > _began:
		player._held_since = -9.0  # this press asks for the next cut, it must not delay this one
		holds = false
	if holds and player._clock - player._held_since >= Player.HOLD:
		player._begin(heavy, -1)
		_start()
	elif holds and t >= _cut.coil:
		if not _waits:
			_waits = true
			_pace(0.05)
		_late += delta
	elif _waits:
		_waits = false
		_pace(_rate)


func strike(move: Move, step: int) -> void:
	player.skills._later(_late, _land.bind(move, step))  # when the arm waited, the blade needs that much longer


func _land(cut: Cut, step: int) -> void:
	var skills := player.skills
	var at := player.global_position
	var hit := skills._in_cone(at, player.aim_dir(), cut.reach, cut.wide)
	skills._hit(hit, player.basic_damage() * cut.damage, null)
	if cut.kick > 0.0:
		player.kick(cut.kick if hit else cut.kick * 0.5)
	if step == -1:
		Fx.spray(skills, at + player.aim_dir() * 1.4 + Vector3.UP * 0.1, &"", &"mist", 3, 0.5)
	if hit.is_empty():
		return
	player.human.hold_still(cut.stop)
	_late += cut.stop
	for h: Hollow in hit:
		if cut.push > 0.0 and h.alive() and not h.dummy:
			h._push = SkillRunner._flat(h.global_position - at).normalized() * cut.push * 9.0  # it dies down by exp(-9 t)
			h.stun(0.5)
	if step == combo.size() - 1:
		for i in skills.ready_at.size():
			if skills.ready_at[i] > skills.clock:
				skills.ready_at[i] = maxf(skills.clock, skills.ready_at[i] - REFUND)


## A skill's clip starts at the blow; this gives it a way back to the guard.
func _end_skill(cast: float) -> void:
	var human := player.human
	var next: Array = AFTER_FLURRY if human._rate > 1.5 else AFTER_SLASH
	if human._act.animation == &"SwordCombo" and cast >= next[0]:
		human.act(next[1], (human.player.get_animation(next[1]).length - next[2]) / next[3], player._moving(), next[2], 0.15)
	if player._moving():
		human.free_legs(true)  # and not back: the body would sink into the lunge again


func glow(essence: StringName) -> void:
	_cast_at = player._clock
	if essence == &"":
		return
	if _fade:
		_fade.kill()
	_trail.colour(essence)
	_steel.emission = Fx.LOOKS[essence][1]
	_steel.emission_energy_multiplier = 3.0
	_fade = weapon.create_tween()
	_fade.tween_property(_steel, "emission_energy_multiplier", 0.0, 0.7)
	_fade.tween_callback(_trail.colour.bind(&""))
