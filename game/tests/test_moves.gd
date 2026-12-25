extends MovesKit
## "$GODOT" --headless --path game --fixed-fps 60 --script res://tests/test_moves.gd
## What both classes share: grip, walking, lock-on, combo clock.


func tests() -> Array[String]:
	return ["test_grip", "test_speeds", "test_feet", "test_lock_on", "test_combo", "test_dodge_cancels", "test_no_snap", "test_dash_length", "test_dual_class"]


func test_grip() -> bool:
	for cls: String in ["Swordsman", "Mage"]:
		for outfit: PackedScene in player._styles[cls].outfits:
			check_grip(outfit, cls)
	await stage("Swordsman")
	ok(player.style.weapon.global_position.distance_to(bone(&"weapon_r").origin) < 0.02, "the weapon sits in the fist")
	return true


func test_speeds() -> bool:
	await stage("Swordsman")
	for s: Array in [[&"walk", Player.WALK], [&"", Player.SPEED], [&"sprint", Player.SPRINT]]:
		player.revive(Vector3(0, 0.05, 12))
		if s[0]:
			Input.action_press(s[0])
		Input.action_press(&"move_forward")
		await ticks(3)
		ok(player.velocity.length() < s[1] * 0.99, "soft start (%s)" % player.velocity.length())
		await ticks(50)
		ok(absf(player.velocity.length() - s[1]) < 0.1, "reaches %s (%s)" % [s[1], player.velocity.length()])
		Input.action_release(&"move_forward")
		await ticks(2)
		ok(player.velocity.length() > 0.1, "soft stop")
		await ticks(20)
		ok(player.velocity.length() < 0.05, "stands still")
		if s[0]:
			Input.action_release(s[0])
	return true


## While a foot is down it must not move over the ground.
func test_feet() -> bool:
	await stage("Swordsman")
	for s: Array in [[&"walk", &"move_forward"], [&"", &"move_forward"], [&"sprint", &"move_forward"], [&"walk", &"move_back"], [&"", &"move_left"]]:
		player.revive(Vector3(3 if s[1] == &"move_left" else 0, 0.05, 13 if s[1] != &"move_back" else 0))
		var target: Hollow = null
		if s[1] != &"move_forward":
			target = post(Vector3(0, 0.05, -4))
			await tap(&"lock_on")
		if s[0]:
			Input.action_press(s[0])
		Input.action_press(s[1])
		await ticks(45)
		var slides: Array[float] = []
		var last := {}
		for i in 60:
			await physics_frame
			await process_frame
			for b: StringName in [&"ball_l", &"ball_r"]:
				var at := bone(b).origin
				if last.has(b):
					slides.append_array([] if maxf(at.y, last[b].y) > 0.075 else [SkillRunner._flat(at - last[b]).length() * 60.0])
				last[b] = at
		slides.sort()
		var speed := SkillRunner._flat(player.velocity).length()
		var middle: float = slides[slides.size() / 2] if slides else -1.0
		print("%s %s: speed %.2f, foot on the ground moves %.2f m/s (%d frames)" % [s[0], s[1], speed, middle, slides.size()])
		ok(middle >= 0.0 and middle < 0.1 + speed * 0.07, "%s %s: feet do not slide (%.2f of %.2f m/s)" % [s[0], s[1], middle, speed])
		Input.action_release(s[1])
		if s[0]:
			Input.action_release(s[0])
		if target:
			await tap(&"lock_on")
			target.free()
	return true


func test_lock_on() -> bool:
	await stage("Swordsman")
	var a := post(Vector3(3, 0.05, 1))
	var b := post(Vector3(-6, 0.05, -2))
	var near_dummy := post(Vector3(0, 0.05, 4))
	a.dummy = false
	await tap(&"lock_on")
	ok(player._lock == a, "locks on the enemy, not on the nearer dummy")
	near_dummy.free()
	Input.action_press(&"move_left")
	await ticks(50)
	Input.action_release(&"move_left")
	var to := SkillRunner._flat(a.global_position - player.global_position)
	ok(rad_to_deg(to.angle_to(-player.body.global_basis.z)) < 12.0, "faces the enemy while walking sideways")
	ok(rad_to_deg(to.angle_to(player._camera_dir())) < 12.0, "the camera keeps the enemy in view")
	a.take_hit(9999.0, &"", false, Vector3.ZERO)
	await ticks(3)
	ok(player._lock == b, "takes the next one when it falls")
	await tap(&"lock_on")
	ok(not player.locked(), "lets go")
	return true


func test_combo() -> bool:
	for cls: String in ["Swordsman", "Mage"]:
		if main.has_node("Dummy"):
			await stage(cls)
		player.cls = cls
		await ticks(30)
		var steps: Array[int] = []
		for i in player.style.combo.size():
			await tap(&"attack")
			steps.append(player._step)
			var m := player._move
			ok(m != null, "%s: move %d starts" % [cls, i])
			await ticks(ceili(m.hit * 60.0) + 1)
			ok(player._struck, "%s: move %d strikes" % [cls, i])
			await ticks(maxi(0, ceili((m.chain - m.hit) * 60.0) - 2))
		ok(steps == Array(range(player.style.combo.size()), TYPE_INT, &"", null), "%s: presses walk through the combo (%s)" % [cls, steps])
		await ticks(120)
		ok(player._move == null, "%s: the combo ends" % cls)
		await tap(&"attack")
		ok(player._step == 0, "%s: after a pause it starts again" % cls)
		await ticks(90)
	return true


func test_dodge_cancels() -> bool:
	await stage("Swordsman")
	var target := post(Vector3(0, 0.05, 4.2))
	await tap(&"attack")
	await tap(&"dodge")
	await ticks(40)
	ok(is_zero_approx(target.combo), "a dodge before the blow cancels it")
	await tap(&"attack")
	ok(player._step == 0, "and the combo starts again")
	return true


## No bone may turn faster than a fast blow does, whatever interrupts what.
func test_no_snap() -> bool:
	for cls: String in ["Swordsman", "Mage"]:
		if main.has_node("Dummy"):
			await stage(cls)
		player.cls = cls
		await ticks(30)
		var memory := {}
		var worst := 0.0
		var where := ""
		Input.action_press(&"move_forward")
		for i in 420:
			if i % 22 == 0:
				Input.action_press(&"attack")
			elif i % 22 == 3:
				Input.action_release(&"attack")
			if i == 200:
				Input.action_release(&"move_forward")
			if i in [150, 290]:
				Input.action_press(&"dodge")
			elif i in [152, 292]:
				Input.action_release(&"dodge")
			if i == 350:
				player.take_hit(1.0)
			await process_frame
			var now := jump(memory)
			if now > worst:
				worst = now
				where = "%s at %d, clip %s" % [fastest, i, player.human._act.animation]
		ok(worst < 60.0, "%s: no snap between clips (%.0f degrees in one frame)" % [cls, worst])
		print("%s: fastest turn of a bone in one frame: %.0f degrees, %s" % [cls, worst, where])
		Input.action_release(&"attack")
	return true


func test_dash_length() -> bool:
	await stage("Swordsman")
	player.revive(Vector3(0, 0.05, 12))
	await ticks(5)
	var from := player.global_position
	player.skills.slots[0] = Skill.make([&"dash"], &"storm")
	ok(player.skills.cast(0), "dash casts")
	await ticks(50)
	var far := from.distance_to(player.global_position)
	ok(far > 5.5 and far < 7.5, "a dash covers about 6 m (%.1f)" % far)
	return true


## Level 50: sword combo, wand skill, wand combo, sword skill, without a pause. The clothes stay.
func test_dual_class() -> bool:
	for first: String in ["Swordsman", "Mage"]:
		if main.has_node("Dummy"):
			await stage(first, 50)
		player.revive(Vector3(0, 0.05, 6))
		player.cls = first
		await ticks(30)
		var target := post(Vector3(0, 0.05, 3.8))
		var outfit := player.human.model
		player.skills.slots[0] = Skill.make([&"bolt"], &"fire")
		player.skills.slots[1] = Skill.make([&"slash"], &"storm")
		player.skills.slots[2] = Skill.make([&"burst"], &"frost")
		for s: Array in [[&"skill_1", "Mage"], [&"skill_2", "Swordsman"], [&"skill_3", "Mage"]]:
			await tap(&"attack")
			await ticks(30)
			var before := target.combo
			await tap(s[0])
			await ticks(45)
			ok(player.style == player._styles[s[1]], "%s: %s draws the weapon of the %s" % [first, s[0], s[1]])
			ok(player.style.weapon.is_inside_tree() and player.style.weapon.global_position.distance_to(bone(&"weapon_r").origin) < 0.03, "%s: it sits in the fist" % first)
			ok(target.combo > before, "%s: %s hits" % [first, s[0]])
		ok(player.human.model == outfit, "%s keeps the clothes" % first)
		ok(target._no_cataclysm > 0.0, "%s: fire, storm and frost end in a Cataclysm" % first)
		target.free()
		player.skills.clear()
		await ticks(60)
	return true
