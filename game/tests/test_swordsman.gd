class_name TestSwordsman
extends MovesKit
## "$GODOT" --headless --path game --fixed-fps 60 --script res://tests/test_swordsman.gd
## The Swordsman's blows: order, damage, timing, heavy attack, refund, trail and skills in a combo.

const FRONT := 60.0  ## degrees: at the blow the blade must be this close to straight ahead


func tests() -> Array[String]:
	return ["test_sword", "test_combo_order", "test_timing", "test_blade_in_front", "test_refund", "test_heavy", "test_push", "test_early_press", "test_running", "test_after_dodge", "test_reactions", "test_no_snap", "test_legs_after", "test_trail", "test_nothing_left"]


# --- helpers ---

func sword() -> Swordsman:
	return player._styles["Swordsman"]


## Degrees between the blade's tip and straight ahead, as it is drawn now.
func aside() -> float:
	var tip := player.body.global_transform.affine_inverse() * (bone(&"weapon_r") * (Vector3.UP * Swordsman.BLADE))
	return absf(rad_to_deg(atan2(-tip.x, -tip.z)))


## Ticks until the blow of the running move lands; -1 if it never does.
func until_struck() -> int:
	for i in 80:
		if player._struck:
			return i
		await physics_frame
	return -1


## A full combo with one press per move. Returns for each move: step, damage dealt, degrees at the blow, seconds to it.
func full_combo(target: Hollow) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in 3:
		var before := target.combo if target else 0.0
		await tap(&"attack")
		for k in 60:
			if player._step == i and not player._struck:
				break
			await physics_frame
		var step := player._step
		await until_struck()
		var took := player._clock - player._move_at
		await process_frame
		var angle := aside()
		await ticks(1)
		out.append({step = step, damage = target.combo - before if target else 0.0, angle = angle, took = took})
		if i < 2:
			while player._move and player._clock - player._move_at < player._move.chain - 0.05:
				await physics_frame
	return out


func check_combo(got: Array[Dictionary], label: String, hits := true) -> void:
	for i in 3:
		ok(got[i].step == i, "%s: move %d comes in turn (%d)" % [label, i, got[i].step])
		ok(got[i].angle < FRONT, "%s: move %d hits with the blade in front (%.0f degrees)" % [label, i, got[i].angle])
		if hits:
			ok(is_equal_approx(got[i].damage, player.basic_damage() * [1.0, 1.0, 1.8][i]), "%s: damage of move %d (%s)" % [label, i, got[i].damage])
	print("%s: degrees at the blow %s, seconds to it %s" % [label, got.map(func(g: Dictionary) -> int: return roundi(g.angle)), got.map(func(g: Dictionary) -> float: return snappedf(g.took, 0.001))])


func near() -> Hollow:
	return post(player.global_position + Vector3(0, 0, -2.0))


# --- tests ---

func test_sword() -> bool:
	await stage("Swordsman")
	var tris := 0
	for m: MeshInstance3D in sword().weapon.find_children("*", "MeshInstance3D", true, false):
		if m.mesh is ArrayMesh:
			for i in m.mesh.get_surface_count():
				tris += m.mesh.surface_get_array_index_len(i) / 3
	ok(tris > 500 and tris < 3000, "triangles of the sword (%d)" % tris)
	var tip: Marker3D = sword().weapon.get_node("Tip")
	ok(is_equal_approx(tip.position.y, Swordsman.BLADE), "the tip marker and the trail agree")
	sword().glow(&"frost")
	await ticks(3)
	ok(sword()._steel.emission_energy_multiplier > 2.0 and sword()._steel.emission.b > 0.9, "the blade glows in the colour of the skill")
	await ticks(60)
	ok(is_zero_approx(sword()._steel.emission_energy_multiplier), "and stops")
	return true


func test_combo_order() -> bool:
	await stage("Swordsman")
	check_combo(await full_combo(near()), "standing")
	await ticks(130)
	ok(player._move == null, "it ends by itself")
	await tap(&"attack")
	ok(player._step == 0, "and starts with the first cut again")
	return true


func test_timing() -> bool:
	await stage("Swordsman")
	var got := await full_combo(null)
	for i in 2:
		ok(got[i].took >= 0.12 and got[i].took <= 0.2, "cut %d lands %.3f s after it starts" % [i, got[i].took])
	ok(got[2].took > got[0].took * 2.0, "the finisher takes longer")
	return true


## Each cut on its own too, and with the button held as long as a slow finger does.
func test_blade_in_front() -> bool:
	await stage("Swordsman")
	bone(&"weapon_r")
	for held: int in [1, 5, 7, 9]:
		var target := near()
		Input.action_press(&"attack")
		await ticks(held)
		Input.action_release(&"attack")
		var least := 180.0
		for i in 30:
			await physics_frame
			await process_frame
			if target.combo > 0.0:
				least = aside()
				break
		ok(least < FRONT, "pressed for %d ticks: the blade is in front when it hurts (%.0f degrees)" % [held, least])
		ok(player._step == 0, "pressed for %d ticks: still a light cut" % held)
		target.free()
		await ticks(130)
	return true


func test_refund() -> bool:
	await stage("Swordsman")
	for hits: bool in [true, false]:
		var target := near() if hits else null
		var s := player.skills
		s.ready_at.assign([s.clock + 9.0, s.clock + 9.0, 0.0, s.clock + 1.0])
		var before := s.ready_at.duplicate()
		await tap(&"attack")
		await until_struck()
		ok(s.ready_at == before, "the first cut gives nothing back")
		await ticks(130)
		player._step = -1
		await full_combo(target)
		var less: float = before[0] - s.ready_at[0]
		if hits:
			ok(is_equal_approx(less, 0.5) and is_equal_approx(before[1] - s.ready_at[1], 0.5), "a finisher that lands takes 0.5 s off (%s)" % less)
			ok(is_zero_approx(s.ready_at[2]) and is_equal_approx(s.ready_at[3], before[3]), "skills that are ready stay as they are")
			target.free()
		else:
			ok(is_zero_approx(less), "a finisher that misses gives nothing (%s)" % less)
		await ticks(130)
	return true


func test_heavy() -> bool:
	await stage("Swordsman")
	var target := near()
	await tap(&"attack")
	await ticks(40)
	ok(player._step == 0 and is_equal_approx(target.combo, player.basic_damage()), "a tap is a light cut")
	await ticks(150)
	target.combo = 0.0
	Input.action_press(&"attack")
	await ticks(14)
	ok(player._move == player.style.heavy, "holding starts the heavy attack")
	ok(is_zero_approx(target.combo), "without a light cut first")
	await until_struck()
	await process_frame
	ok(aside() < FRONT, "heavy: the blade is in front (%.0f degrees)" % aside())
	await ticks(1)
	ok(is_equal_approx(target.combo, player.basic_damage() * 2.5), "heavy damage (%s)" % target.combo)
	ok(player._kick > 0.3, "the camera feels it")
	await ticks(150)
	ok(player._move == null, "it is not repeated while the button stays down")
	Input.action_release(&"attack")
	await tap(&"attack")
	await until_struck()
	await ticks(20)
	Input.action_press(&"attack")
	await ticks(16)
	ok(player._move == player.style.heavy, "the second cut can become heavy too")
	Input.action_release(&"attack")
	return true


func test_push() -> bool:
	await stage("Swordsman")
	var went := {}
	for heavy: bool in [false, true]:
		var h := near()
		h.dummy = false
		h.health = 9999.0
		h.max_health = 9999.0
		await ticks(5)
		var from := h.global_position
		Input.action_press(&"attack")
		await ticks(14 if heavy else 2)
		Input.action_release(&"attack")
		await ticks(110)
		went[heavy] = SkillRunner._flat(h.global_position - from).length()
		h.free()
		await ticks(60)
	ok(absf(went[true] - 2.5) < 0.5, "the heavy attack pushes back about 2.5 m (%.2f)" % went[true])
	ok(went[true] > went[false] * 3.0, "much further than a cut (%.2f)" % went[false])
	return true


## Pressing again before the blow lands asks for the next cut and does not delay this one.
func test_early_press() -> bool:
	await stage("Swordsman")
	var target := near()
	await tap(&"attack")
	await ticks(5)
	Input.action_press(&"attack")
	await ticks(8)
	ok(player._struck, "the first cut lands in time")
	await ticks(4)
	Input.action_release(&"attack")
	await ticks(12)
	ok(player._step == 1, "and the second follows")
	await until_struck()
	await ticks(2)
	ok(is_equal_approx(target.combo, player.basic_damage() * 2.0), "both hurt (%s)" % target.combo)
	return true


func test_running() -> bool:
	await stage("Swordsman")
	player.revive(Vector3(0, 0.05, 14))
	Input.action_press(&"move_forward")
	await ticks(30)
	var from := player.global_position
	check_combo(await full_combo(null), "running", false)
	ok(from.distance_to(player.global_position) > 2.5, "keeps going forward (%.1f m)" % from.distance_to(player.global_position))
	await ticks(70)
	ok(player._move == null and player.velocity.length() > 5.0, "runs on afterwards")
	return true


func test_after_dodge() -> bool:
	await stage("Swordsman")
	player.revive(Vector3(0, 0.05, 12))
	await ticks(20)
	var target := post(Vector3(0, 0.05, 5.6))
	await tap(&"dodge")
	await ticks(24)
	check_combo(await full_combo(target), "after a dodge")
	return true


func test_reactions() -> bool:
	await stage("Swordsman", 50)
	for forms: Array in [[&"slash", &"flurry"], [&"flurry", &"dash"], [&"dash", &"slash"]]:
		for pair: Array in [[&"fire", &"frost"], [&"frost", &"storm"], [&"storm", &"fire"]]:
			player.revive(Vector3(0, 0.05, 6))
			player.skills.clear()
			player._yaw = 0.0
			await ticks(20)
			var target := near()
			await full_combo(target)
			var words := {}
			player.skills.child_entered_tree.connect(func(n: Node) -> void:
				if n is Label3D:
					words[n.text] = true)
			for k in 2:
				player.skills.slots[k] = Skill.make([forms[k]], pair[k])
				player.skills.ready_at[k] = 0.0
				player.skills.busy_until = 0.0
				await tap(StringName("skill_%d" % (k + 1)))
				ok(player._move == null, "%s cuts the combo short" % forms[k])
				await ticks(35)
				if forms[k] == &"dash" and k == 0:  # it went through the enemy: turn round and go back
					player._yaw = PI
					Input.action_press(&"move_forward")
					for i in 120:
						if player.global_position.distance_to(target.global_position) < 2.6:
							break
						await physics_frame
					Input.action_release(&"move_forward")
			var name: String = Reaction.LIST[Reaction.of([pair[1], pair[0]])].name
			ok(words.has(name), "combo, %s %s, %s %s: %s (%s)" % [pair[0], forms[0], pair[1], forms[1], name, words.keys()])
			for c in player.skills.child_entered_tree.get_connections():
				player.skills.child_entered_tree.disconnect(c.callable)
			target.free()
			await ticks(60)
	return true


## Combos that break off into each other: no bone may turn 60 degrees in a frame.
func test_no_snap() -> bool:
	await stage("Swordsman", 50)
	for k in 3:
		player.skills.slots[k] = Skill.make([[&"slash", &"flurry", &"dash"][k]], &"fire")
	for run: bool in [false, true]:
		player.revive(Vector3(0, 0.05, 14))
		await ticks(20)
		var target := near()
		var memory := {}
		var worst := 0.0
		var where := ""
		if run:
			Input.action_press(&"move_forward")
		for i in 900:
			var press := {0: &"attack", 21: &"attack", 42: &"attack", 78: &"skill_1", 100: &"attack", 122: &"skill_2", 160: &"attack", 172: &"dodge", 200: &"attack", 220: &"skill_3", 250: &"attack", 270: &"attack"}
			var n := i % 300
			if press.has(n):
				Input.action_press(press[n])
			elif press.has(n - 3):
				Input.action_release(press[n - 3])
			if n == 285:
				Input.action_press(&"attack")
			elif n == 299:
				Input.action_release(&"attack")
			if i % 300 == 0:
				player.skills.ready_at.fill(0.0)
			if run and i == 450:
				player.global_position = Vector3(0, 0.05, 14)
			await process_frame
			var now := jump(memory)
			if now > worst:
				worst = now
				where = "%s at %d, clip %s" % [fastest, n, player.human._act.animation]
		for action: StringName in [&"move_forward", &"attack", &"dodge", &"skill_1", &"skill_2", &"skill_3"]:
			Input.action_release(action)
		print("%s: fastest turn %.0f degrees, %s" % ["running" if run else "standing", worst, where])
		ok(worst < 60.0, "%s: no snap (%.0f degrees, %s)" % ["running" if run else "standing", worst, where])
		target.free()
	return true


## After a blow or a skill, walking off must not drag a standing body over the ground.
func test_legs_after() -> bool:
	await stage("Swordsman", 50)
	player.revive(Vector3(0, 0.05, 14))
	await ticks(20)
	player.skills.slots[0] = Skill.make([&"slash"], &"fire")
	await tap(&"skill_1")
	await ticks(12)
	Input.action_press(&"move_forward")
	await ticks(14)
	ok(player._moving() and player.human._shot.filter_enabled, "the legs run while the slash ends")
	await ticks(90)
	player.revive(Vector3(0, 0.05, 14))
	await full_combo(null)
	await ticks(40)
	ok(player._move == null, "walking ends the finisher early")
	return true


func test_trail() -> bool:
	await stage("Swordsman")
	var trail := sword()._trail
	ok(trail.size() == 0, "no trail at rest")
	bone(&"weapon_r")
	await ticks(2)
	await tap(&"attack")
	var most := 0
	var off := 0.0
	for i in 20:
		await physics_frame
		await process_frame
		if trail.size() > most:
			most = trail.size()
			off = maxf(off, trail._tips[-1].distance_to(bone(&"weapon_r") * (Vector3.UP * Swordsman.BLADE)))
	ok(most > 20, "a cut leaves a trail (%d pieces)" % most)
	ok(off < 0.15, "it starts at the blade (%.3f m)" % off)
	await ticks(60)
	ok(trail.size() == 0, "and it is gone again")
	await tap(&"dodge")
	await ticks(15)
	ok(trail.size() == 0, "a roll leaves none")
	await ticks(60)
	player.cls = "Mage"
	await ticks(20)
	ok(not trail.is_inside_tree() and trail.size() == 0, "it goes with the sword")
	player.cls = "Swordsman"
	await ticks(20)
	await tap(&"attack")
	await ticks(12)
	ok(trail.size() > 0, "and comes back with it")
	return true


func test_nothing_left() -> bool:
	await stage("Swordsman", 50)
	await ticks(150)
	var target := near()
	await full_combo(target)
	await ticks(60)
	Input.action_press(&"attack")
	await ticks(70)
	Input.action_release(&"attack")
	await ticks(200)
	ok(player.skills.get_child_count() == 0 and player.skills._queue.is_empty(), "nothing is left behind (%d)" % player.skills.get_child_count())
	return true
