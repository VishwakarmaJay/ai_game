class_name SkillRunner
extends Node3D
## Runs crafted skills. Every delay is a queue entry on the physics clock, so a run is repeatable
## and nothing waits on a node that may be gone. A joined skill is the same loop with two steps:
## the second form starts where the first one ended.

const SPLIT_ANGLE := {&"slash": 1.2, &"flurry": 0.9, &"dash": 0.6, &"bolt": 0.26, &"beam": 0.45, &"burst": 0.0}
const SPLIT_SHARE := 0.5
const REPEAT_SHARE := 0.8
const REPEAT_DELAY := 0.45
const LINGER_SHARE := 0.15  ## per tick
const LINGER_TICK := 0.5
const LINGER_TIME := 3.0
const DASH_LENGTH := 6.0
const DASH_TIME := 0.2
const HERE := Vector3.INF  ## "start at the caster"

signal used(slot: int)

var player: Player
var gutters := false  ## the skill flickers and fails, as the Canon does in the story
var slots: Array[Skill] = [null, null, null, null]
var ready_at: Array[float] = [0.0, 0.0, 0.0, 0.0]
var clock := 0.0
var busy_until := 0.0

var _turn := 1  ## cuts go left, then right
var _queue: Array[Dictionary] = []
var _bolts: Array[Dictionary] = []
var _areas: Array[Dictionary] = []


func _physics_process(delta: float) -> void:
	clock += delta
	var due := _queue.filter(func(q: Dictionary) -> bool: return q.at <= clock)
	_queue = _queue.filter(func(q: Dictionary) -> bool: return q.at > clock)
	for q in due:
		q.run.call()
	_move_bolts(delta)
	_tick_areas()


func cooldown_left(slot: int) -> float:
	return maxf(0.0, ready_at[slot] - clock)


func cast(slot: int) -> bool:
	var skill := slots[slot]
	if skill == null or cooldown_left(slot) > 0.0 or clock < busy_until or not skill.usable(player.cls, player.level):
		return false
	player.draw(Skill.FORMS[skill.forms[0]].cls)
	var stats := skill.stats(player.level)
	ready_at[slot] = clock + stats.windup + stats.cooldown
	busy_until = clock + stats.windup + 0.15
	if stats.windup > 0.0:
		player.human.act(&"Charge", 2.1, true)
		Fx.charge(player, skill.essence, stats.windup)
	used.emit(slot)
	if gutters:
		player.animate(skill.forms[0])
		Fx.spray(self, player.tip(), skill.essence, &"spark", 4, 0.25)
		Fx.spray(self, player.tip(), &"", &"mist", 4, 0.3)
		return true
	_later(stats.windup, _run_step.bind(skill, stats.damage * player.spend_boost(), 0, HERE))
	return true


## A weak shot with no essence: the Mage's basic attack.
func basic_bolt(damage: float) -> void:
	_add_bolt(player.global_position, player.aim_dir(), damage, null, false, Callable())


func clear() -> void:
	_queue.clear()
	for b in _bolts:
		b.node.queue_free()
	_bolts.clear()
	for a in _areas:
		a.node.queue_free()
	_areas.clear()
	busy_until = clock


func _later(delay: float, run: Callable) -> void:
	if delay <= 0.0:
		run.call()
	else:
		_queue.append({at = clock + delay, run = run})


func _run_step(skill: Skill, damage: float, step: int, origin: Vector3) -> void:
	var last := step == skill.forms.size() - 1
	if skill.forms.size() > 1:
		damage *= Skill.JOINED_STEP
	var next := Callable()
	if not last:
		next = func(end: Vector3) -> void: _run_step(skill, damage / Skill.JOINED_STEP, step + 1, end)
	# The twist belongs to the last form, so a joined skill stays readable.
	_beat(skill, skill.forms[step], damage, origin, last, next)
	if last and skill.twist == &"repeat":
		_later(REPEAT_DELAY, _beat.bind(skill, skill.forms[step], damage * REPEAT_SHARE, origin, false, Callable()))


func _beat(skill: Skill, form: StringName, damage: float, origin: Vector3, twisted: bool, next: Callable) -> void:
	var dir := player.aim_dir()
	player.face(dir)
	var linger := twisted and skill.twist == &"linger"
	if twisted and skill.twist == &"split":
		for i: int in [1, -1]:
			_form(skill, form, damage * SPLIT_SHARE, origin, dir.rotated(Vector3.UP, SPLIT_ANGLE[form] * i), i, linger, Callable())
		damage *= SPLIT_SHARE
	_form(skill, form, damage, origin, dir, 0, linger, next)


## side: 0 is the real form, 1 and -1 are the copies made by Split.
func _form(skill: Skill, form: StringName, damage: float, origin: Vector3, dir: Vector3, side: int, linger: bool, next: Callable) -> void:
	var essence := skill.essence
	if side == 0:
		player.animate(form, essence)
	var start := player.global_position if origin == HERE else origin
	match form:
		&"slash":
			_turn = -_turn
			Fx.arc(self, Fx.looking(start + Vector3.UP, dir), 3.2, 100.0, essence, 0.32, _turn)
			_hit(_in_cone(start, dir, 3.2, 100.0), damage, skill)
			if linger:
				_add_area(start + dir * 1.8, start + dir * 1.8, 1.8, damage, skill)
			_finish(next, start + dir * 1.5, 0.15)
		&"flurry":
			for i in 4:
				_later(0.09 * i, func() -> void:
					var from := player.global_position if origin == HERE else origin
					Fx.arc(self, Fx.looking(from + Vector3.UP * (0.8 + 0.15 * i), dir), 2.8, 60.0, essence, 0.2, 1 if i % 2 else -1, 0.9 - 0.35 * i)
					_hit(_in_cone(from, dir, 2.8, 60.0), damage * 0.35, skill))
			if linger:
				_add_area(start + dir * 1.6, start + dir * 1.6, 1.4, damage, skill)
			_finish(next, start + dir * 1.5, 0.36)
		&"dash":
			if side == 0:
				player.start_dash(dir, DASH_LENGTH, DASH_TIME)
				var trail := Fx.emitter(player, essence, &"flame" if essence == &"fire" else &"spark", 0.4)
				trail.position = Vector3.UP
				trail.create_tween().tween_callback(Fx.release.bind(trail)).set_delay(DASH_TIME)  # not queued: clear() would lose it
			_later(DASH_TIME, func() -> void:
				var end := player.global_position if side == 0 else start + dir * DASH_LENGTH
				Fx.dash(self, start, end, essence)
				_hit(_near_line(start, end, 1.5), damage, skill)
				if linger:
					_add_area(start, end, 1.1, damage, skill)
				if next.is_valid():
					next.call(end))
		&"bolt":
			_add_bolt(start, dir, damage, skill, linger, next)
		&"burst":
			var centre := player.aim_point(8.0) if origin == HERE else origin
			centre += dir.cross(Vector3.UP) * 3.0 * side
			Fx.warning(self, centre, 3.0, essence, 0.22)
			_later(0.22, func() -> void:
				Fx.blast(self, centre, 3.0, essence, centre.distance_to(player.global_position) < 2.5)
				player.kick(0.5)
				_hit(_near_line(centre, centre, 3.0), damage * 1.2, skill)
				if linger:
					_add_area(centre, centre, 3.0, damage, skill)
				if next.is_valid():
					next.call(centre))
		&"beam":
			var ray := Fx.beam(self, start + Vector3.UP * 1.2 + dir * 0.7, start + Vector3.UP * 1.2 + dir * 12.0, essence, 0.62)
			for i in 6:
				_later(0.1 * i, func() -> void:
					var from := player.global_position if origin == HERE else origin
					if is_instance_valid(ray):
						ray.global_position = from + Vector3.UP * 1.2 + dir * 0.7
					_hit(_near_line(from, from + dir * 12.0, 0.9), damage * 0.25, skill))
			if linger:
				_add_area(start + dir, start + dir * 12.0, 0.9, damage, skill)
			_finish(next, start + dir * 12.0, 0.6)


func _finish(next: Callable, end: Vector3, delay: float) -> void:
	if next.is_valid():
		_later(delay, next.bind(end))


# --- things that live for a while ---

func _add_bolt(from: Vector3, dir: Vector3, damage: float, skill: Skill, linger: bool, next: Callable) -> void:
	var node := Fx.bolt(self, from + Vector3.UP * 1.2 + dir * 0.6, dir, skill.essence if skill else &"")
	# It is seen leaving the weapon and joins the true path within a few metres.
	var off := player.tip() - (from + Vector3.UP * 1.2 + dir * 0.6) if from.is_equal_approx(player.global_position) else Vector3.ZERO
	node.global_position += off
	node.reset_physics_interpolation()
	_bolts.append({node = node, pos = from + dir * 0.6, dir = dir, left = 18.0, off = off, damage = damage, skill = skill, linger = linger, next = next})


func _move_bolts(delta: float) -> void:
	for b: Dictionary in _bolts.duplicate():
		var step := minf(22.0 * delta, b.left)
		var to: Vector3 = b.pos + b.dir * step
		var hit := _near_line(b.pos, to, 0.9)
		b.pos = to
		b.left -= step
		b.off *= exp(-9.0 * delta)
		b.node.global_position = to + Vector3.UP * 1.2 + b.off
		if hit.is_empty() and b.left > 0.0:
			continue
		_bolts.erase(b)
		Fx.release(b.node)
		Fx.impact(self, to + Vector3.UP * 1.2, b.skill.essence if b.skill else &"")
		if not hit.is_empty():
			_hit([hit[0]], b.damage, b.skill)
		if b.linger:
			_add_area(to, to, 1.8, b.damage, b.skill)
		if b.next.is_valid():
			b.next.call(to)


func _add_area(from: Vector3, to: Vector3, radius: float, damage: float, skill: Skill) -> void:
	var node := Fx.area(self, from, to, radius, skill.essence, LINGER_TIME)
	_areas.append({node = node, from = from, to = to, radius = radius, damage = damage * LINGER_SHARE, skill = skill, next = clock + LINGER_TICK, until = clock + LINGER_TIME})


func _tick_areas() -> void:
	for a: Dictionary in _areas.duplicate():
		if clock >= a.next:
			a.next += LINGER_TICK
			_hit(_near_line(a.from, a.to, a.radius), a.damage, a.skill, true)
		if clock >= a.until:
			_areas.erase(a)


# --- hitting ---

## light = a tick from an area. It never freezes or jumps, so effects cannot feed each other.
func _hit(targets: Array, damage: float, skill: Skill, light := false) -> void:
	if not light and not targets.is_empty():
		player.kick(0.15)
	for t: Hollow in targets:
		if not light:
			Fx.impact(self, t.global_position + Vector3.UP * 1.1, skill.essence if skill else &"")
		var reaction := t.react(skill.essence) if skill and not light else &""
		var used: bool = reaction != &"" and Reaction.LIST[reaction].parts[0] != Reaction.LIST[reaction].parts[1]
		t.take_hit(damage, skill.essence if skill else &"", light, player.global_position, not used)
		if reaction:
			_react(t, reaction, skill)
		if skill == null or skill.essence != &"storm" or light:
			continue
		var others := _near_line(t.global_position, t.global_position, 6.0).filter(func(o: Hollow) -> bool: return o != t)
		if not others.is_empty():
			var o: Hollow = others[0]
			Fx.lightning(self, t.global_position + Vector3.UP, o.global_position + Vector3.UP)
			o.take_hit(damage * 0.5, &"storm", true, t.global_position)


## The extra effect of two or three elements meeting. Its damage has no element, so it cannot chain.
func _react(t: Hollow, id: StringName, skill: Skill) -> void:
	var r: Dictionary = Reaction.LIST[id]
	var power: float = skill.stats(player.level).damage
	var at := t.global_position
	Fx.react(self, id, at, r.reach, at.distance_to(player.global_position) < 2.5)
	Fx.word(self, at + Vector3.UP * 3.7, r.name, Fx.LOOKS[skill.essence][1].lightened(0.3))
	player.kick(0.8 if id == &"cataclysm" else 0.4)
	if r.bonus > 0.0:
		t.take_hit(power * r.bonus, &"", true, player.global_position)
	if r.has("stun"):
		t.stun(r.stun)
	if r.has("freeze"):
		t.freeze(r.freeze)
	if r.has("burn"):
		t.ignite(power * r.burn / 3.0)
	if r.has("brittle"):
		t.brittle = r.brittle
	if r.reach <= 0.0:
		return
	for o: Hollow in _near_line(at, at, r.reach):
		if o == t:
			continue
		if r.splash > 0.0:
			o.take_hit(power * r.splash, &"", true, at)
		if r.has("stun"):
			o.stun(r.stun)
		if r.has("burn"):
			o.ignite(power * r.burn * 0.5 / 3.0)


func _in_cone(from: Vector3, dir: Vector3, reach: float, degrees: float) -> Array:
	return _near_line(from, from, reach).filter(func(t: Hollow) -> bool:
		var to := _flat(t.global_position - from)
		return to.length() < 0.6 or to.angle_to(dir) <= deg_to_rad(degrees) / 2.0)


## Living targets within `radius` of the segment, nearest to `from` first.
func _near_line(from: Vector3, to: Vector3, radius: float) -> Array:
	var out := get_tree().get_nodes_in_group(&"hollow").filter(func(t: Hollow) -> bool:
		if not t.alive():
			return false
		var p := _flat(t.global_position)
		var closest := _flat(from) if from.is_equal_approx(to) else Geometry3D.get_closest_point_to_segment(p, _flat(from), _flat(to))
		return p.distance_to(closest) <= radius + Hollow.RADIUS)
	out.sort_custom(func(a: Hollow, b: Hollow) -> bool:
		return a.global_position.distance_squared_to(from) < b.global_position.distance_squared_to(from))
	return out


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
