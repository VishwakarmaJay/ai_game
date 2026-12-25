extends MovesKit
## "$GODOT" --headless --path game --fixed-fps 60 --script res://tests/test_mage.gd
## What only the Mage does: bolts from the wand, blink, the charge of standing still.


func tests() -> Array[String]:
	return ["test_combo", "test_tip", "test_hold", "test_combo_running", "test_combo_after_blink", "test_blink", "test_blink_wall",
		"test_visible_again", "test_charge", "test_reactions", "test_legs_after_cast", "test_no_snap", "test_grip", "test_nothing_left"]


func mage() -> Mage:
	return player.style as Mage


## Presses once per move and gives back what each bolt did to the dummy.
func full_combo(target: Hollow) -> Array[float]:
	var out: Array[float] = []
	for i in 3:
		var before := target.combo
		var last := player._move_at
		await tap(&"attack")
		for k in 12:
			if player._move_at == last:  # pressed early or during a blink: it starts right after
				await physics_frame
		ok(player._step == i, "press %d starts move %d (%d)" % [i, i, player._step])
		var m := player._move
		for k in 60:
			await physics_frame
			if player._move != m or player._clock - player._move_at >= m.chain - 0.08:  # the press waits for its turn
				break
		out.append(target.combo - before)
	return out


func test_combo() -> bool:
	await stage("Mage")
	var target := post(Vector3(0, 0.05, 3))
	await ticks(3)
	var got := await full_combo(target)
	var base := player.basic_damage()
	for i in 3:
		ok(absf(got[i] - base * [1.0, 1.0, 1.8][i]) < 0.01, "bolt %d does %.1f (%.1f)" % [i, base * [1.0, 1.0, 1.8][i], got[i]])
	for m: Style.Move in player.style.combo:
		ok(m.hit < m.chain and m.chain <= m.free and m.free <= m.length, "%s: times are in order" % m.clip)
	await ticks(90)
	await tap(&"attack")
	ok(player._step == 0, "after a pause it starts again")
	await ticks(4)
	Input.action_press(&"dodge")
	await ticks(20)
	Input.action_release(&"dodge")
	ok(player._move == null, "a blink breaks it off")
	return true


## Each bolt leaves the crystal while the arm is stretched.
func test_tip() -> bool:
	for run in [false, true]:
		if main.has_node("Dummy"):
			await stage("Mage")
		player.revive(Vector3(0, 0.05, 12))
		await ticks(20)
		bone(&"spine_03")
		if run:
			Input.action_press(&"move_forward")
			await ticks(20)
		for i in 3:
			await tap(&"attack")
			var pressed := player._move_at
			var tip := Vector3.ZERO
			while not player._struck:
				await process_frame
				tip = player.tip()
				await physics_frame
			var left := player._clock - pressed
			ok(left < (0.21 if i < 2 else 0.31), "bolt %d leaves %.2f s after the press" % [i, left])
			var node: Node3D = player.skills._bolts[-1].node
			ok(node.get_global_transform_interpolated().origin.distance_to(node.global_position) < 0.45, "bolt %d is not drawn somewhere else first" % i)
			ok(node.global_position.distance_to(tip) < 0.75, "bolt %d starts at the tip (%.2f m)" % [i, node.global_position.distance_to(tip)])
			ok(is_equal_approx(node.scale.x, Mage.BIG if i == 2 else 1.0), "the size of bolt %d" % i)
			var here := player.body.global_transform.affine_inverse()
			var chest := here * bone(&"spine_03").origin
			ok(-(here * tip).z + chest.z > 0.55, "bolt %d: the tip is in front of the chest (%.2f m)" % [i, -(here * tip).z + chest.z])
			var hand := bone(&"hand_r").origin
			var arm := bone(&"upperarm_r").origin.distance_to(hand) / (bone(&"upperarm_r").origin.distance_to(bone(&"lowerarm_r").origin) + bone(&"lowerarm_r").origin.distance_to(hand))
			ok(arm > 0.85, "bolt %d: the arm is stretched (%.2f)" % [i, arm])
			while player._move and player._clock - player._move_at < player._move.chain - 0.03:
				await physics_frame
		Input.action_release(&"move_forward")
		await ticks(60)
	return true


func test_hold() -> bool:
	for run in [false, true]:
		if main.has_node("Dummy"):
			await stage("Mage")
		player.revive(Vector3(0, 0.05, 14))
		await ticks(10)
		if run:
			Input.action_press(&"move_left")
		Input.action_press(&"attack")
		var steps := []
		for i in 170:
			await physics_frame
			if player._move and (steps.is_empty() or steps[-1] != player._step):
				steps.append(player._step)
		Input.action_release(&"attack")
		Input.action_release(&"move_left")
		ok(steps.slice(0, 5) == [0, 1, 2, 0, 1], "holding repeats the combo, running %s (%s)" % [run, steps])
		await ticks(60)
	return true


func test_combo_running() -> bool:
	await stage("Mage")
	player.revive(Vector3(3.5, 0.05, 12))
	var target := post(Vector3(0, 0.05, 2))
	Input.action_press(&"move_left")
	await ticks(20)
	var got := await full_combo(target)
	Input.action_release(&"move_left")
	await ticks(40)
	ok(target.combo > player.basic_damage() * 3.79, "all three bolts land while running (%s, %.1f)" % [got, target.combo])
	return true


func test_combo_after_blink() -> bool:
	await stage("Mage")
	player.revive(Vector3(0, 0.05, 12))
	var target := post(Vector3(0, 0.05, 2))
	Input.action_press(&"dodge")
	await ticks(11)
	Input.action_release(&"dodge")
	await full_combo(target)
	await ticks(40)
	ok(absf(target.combo - player.basic_damage() * 3.8) < 0.01, "the full combo lands after a blink (%.1f of %.1f)" % [target.combo, player.basic_damage() * 3.8])
	return true


func test_blink() -> bool:
	await stage("Mage")
	for way: StringName in [&"", &"move_left", &"move_back"]:
		player.revive(Vector3(3 if way == &"move_left" else 0, 0.05, 4))
		await ticks(60)
		var from := player.global_position
		if way:
			Input.action_press(way)
			await physics_frame
			from = player.global_position
		Input.action_press(&"dodge")
		await ticks(3)
		ok(not player.body.visible, "he vanishes")
		if way:
			Input.action_release(way)
		var hidden := 3
		while not player.body.visible and hidden < 60:
			hidden += 1
			await physics_frame
		Input.action_release(&"dodge")
		var far := SkillRunner._flat(player.global_position - from).length()
		ok(hidden <= 12, "he is back after %d ticks" % hidden)
		ok(absf(far - Mage.BLINK_LENGTH) < 0.6, "blink %s: %.2f m" % [way, far])
		await ticks(30)
		ok(SkillRunner._flat(player.global_position - from).length() < far + 0.4, "and does not slide on (%.2f m)" % SkillRunner._flat(player.global_position - from).length())
	return true


func test_blink_wall() -> bool:
	await stage("Mage")
	player.revive(Vector3(0, 0.05, -15.5))
	await ticks(20)
	Input.action_press(&"dodge")
	await ticks(30)
	Input.action_release(&"dodge")
	ok(player.global_position.z > -17.6 and player.global_position.z < -16.0, "the sea wall stops the blink (z %.2f)" % player.global_position.z)
	ok(player.body.visible, "and he is visible there")
	return true


func test_visible_again() -> bool:
	await stage("Mage")
	for what: String in ["death", "revive", "class", "skill"]:
		player.cls = "Mage"
		player.level = 50
		player.revive(Vector3(0, 0.05, 6))
		await ticks(60)
		Input.action_press(&"dodge")
		await ticks(3)
		Input.action_release(&"dodge")
		ok(not player.body.visible, "%s: hidden during the blink" % what)
		match what:
			"death":
				player._safe_until = 0.0
				player.take_hit(9999.0)
			"revive":
				player.revive(Vector3(0, 0.05, 8))
			"class":
				player.cls = "Swordsman"
			"skill":
				player.draw("Swordsman")
		await ticks(20)
		ok(player.body.visible, "%s in mid-blink: visible again" % what)
	return true


func test_charge() -> bool:
	await stage("Mage")
	var plain := Skill.make([&"bolt"], &"fire").stats(player.level).damage as float
	var target := post(Vector3(0, 0.05, 3))
	player.skills.slots[0] = Skill.make([&"bolt"], &"storm")
	Input.action_press(&"move_back")
	await ticks(40)
	Input.action_release(&"move_back")
	await ticks(40)
	ok(not mage().charged, "not charged after half a second")
	await ticks(60)
	ok(mage().charged, "charged after standing still")
	await tap(&"attack")
	await ticks(40)
	ok(mage().charged, "a basic bolt does not use it up")
	await ticks(200)
	for i in 2:
		player.skills.ready_at[0] = 0.0
		target.combo = 0.0
		var hit := target.combo
		await tap(&"skill_1")
		await ticks(35)
		hit = target.combo
		var wanted := plain * (Mage.CHARGE_BOOST if i == 0 else 1.0)
		ok(absf(hit - wanted) < 0.02, "skill %d does %.1f (%.1f)" % [i, wanted, hit])
		target._clear_marks()
		target.free()
		target = post(Vector3(0, 0.05, 3))
	await ticks(90)
	ok(mage().charged, "it charges again")
	Input.action_press(&"move_back")
	await ticks(12)
	Input.action_release(&"move_back")
	await ticks(6)
	ok(mage().charged, "a short step keeps it")
	Input.action_press(&"move_back")
	await ticks(45)
	Input.action_release(&"move_back")
	ok(not mage().charged, "walking loses it")
	ok(is_equal_approx(player.spend_boost(), 1.0), "and then a skill gets nothing")
	return true


func test_reactions() -> bool:
	await stage("Mage", 50)
	player.skills.slots[0] = Skill.make([&"bolt"], &"fire")
	player.skills.slots[1] = Skill.make([&"burst"], &"frost")
	player.skills.slots[2] = Skill.make([&"beam"], &"storm")
	for pair: Array in [[0, 1], [0, 2], [1, 2]]:
		player.revive(Vector3(0, 0.05, 8))
		var target := post(Vector3(0, 0.05, 2))
		await ticks(10)
		for i in 4:
			player.skills.ready_at[i] = 0.0
		await full_combo(target)
		for i: int in pair:
			ok(player.skills.cooldown_left(i) <= 0.0, "skill %d is ready" % i)
			await tap(StringName("skill_%d" % (i + 1)))
			await ticks(45)
		ok(not target._spent.is_empty(), "combo, then %s and %s: they react" % [player.skills.slots[pair[0]].essence, player.skills.slots[pair[1]].essence])
		await ticks(60)
		target.free()
	return true


## Walking on out of a cast or a blink must free the legs.
func test_legs_after_cast() -> bool:
	await stage("Mage", 50)
	player.skills.slots[0] = Skill.make([&"burst"], &"frost")
	for action: StringName in [&"skill_1", &"dodge"]:
		player.revive(Vector3(0, 0.05, 10))
		await ticks(60)
		await tap(action)
		Input.action_press(&"move_forward")
		await ticks(24)
		ok(player.human._shot.filter_enabled or not player.human._tree.get("parameters/shot/active"), "%s: the legs walk" % action)
		Input.action_release(&"move_forward")
	return true


func test_no_snap() -> bool:
	await stage("Mage", 50)
	for f in 3:
		player.skills.slots[f] = Skill.make([[&"bolt", &"burst", &"beam"][f]], [&"fire", &"frost", &"storm"][f])
	var memory := {}
	var worst := 0.0
	var where := ""
	var plan := {5: &"attack", 30: &"attack", 55: &"attack", 95: &"attack", 105: &"dodge", 125: &"attack", 150: &"skill_1", 185: &"skill_2", 230: &"skill_3", 275: &"dodge", 290: &"attack", 315: &"skill_1", 340: &"dodge", 420: &"skill_2", 428: &"attack", 470: &"dodge"}
	for i in 560:
		if plan.has(i):
			Input.action_press(plan[i])
		elif plan.has(i - 3):
			Input.action_release(plan[i - 3])
		if i == 300:
			Input.action_press(&"move_left")
		elif i == 400:
			Input.action_release(&"move_left")
		if i == 520:
			player._safe_until = 0.0
			player.take_hit(1.0)
		await process_frame
		var now := jump(memory)
		if now > worst:
			worst = now
			where = "%s at %d, clip %s" % [fastest, i, player.human._act.animation]
	ok(worst < 60.0, "no snap in the Mage's moves (%.0f degrees, %s)" % [worst, where])
	print("Mage: fastest turn of a bone in one frame: %.0f degrees, %s" % [worst, where])
	return true


func test_grip() -> bool:
	check_grip(mage_outfit(), "Mage")
	await stage("Mage")
	bone(&"weapon_r")
	var worst := 0.0
	for i in 140:
		if i % 30 == 5:
			Input.action_press(&"attack")
		elif i % 30 == 8:
			Input.action_release(&"attack")
		await physics_frame
		await process_frame
		worst = maxf(worst, player.style.weapon.global_position.distance_to(bone(&"weapon_r").origin))
	ok(worst < 0.02, "the wand stays in the fist through the combo (%.3f m)" % worst)
	return true


func mage_outfit() -> PackedScene:
	return player._styles["Mage"].outfits[0]


func test_nothing_left() -> bool:
	await stage("Mage", 50)
	player.skills.slots[0] = Skill.make([&"bolt"], &"fire")
	post(Vector3(0, 0.05, 1))
	for action: StringName in [&"attack", &"dodge", &"attack", &"skill_1", &"dodge"]:
		await tap(action)
		await ticks(50)
	await ticks(150)
	ok(player.skills._bolts.is_empty() and player.skills._queue.is_empty(), "no bolt or order is left")
	ok(player.skills.get_child_count() == 0, "no picture is left (%d)" % player.skills.get_child_count())
	return true
