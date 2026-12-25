extends SceneTree
## "$GODOT" --headless --path game --fixed-fps 60 --script res://tests/test_phase0.gd

var passed := 0
var failed := 0
var main: Node
var player: Player


func _initialize() -> void:
	for t: String in ["test_maths", "test_every_recipe_hits", "test_joined", "test_essences", "test_reactions", "test_player", "test_enemy_and_waves", "test_human", "test_shore", "test_effects_clean_up", "test_craft_screen", "test_layout"]:
		seed(7)
		main = load("res://main.tscn").instantiate()
		root.add_child(main)
		await process_frame
		player = main.player
		if await call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish" % t)
		paused = false
		main.free()
		await process_frame
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func ok(good: bool, label: String) -> void:
	if good:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + label)


func ticks(n: int) -> void:
	for i in n:
		await physics_frame


func tap(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	Input.action_release(action)
	await physics_frame


## A target that has health, stands still, and never dies.
func post(at: Vector3) -> Hollow:
	var h: Hollow = load("res://hollow.tscn").instantiate()
	h.dummy = true
	h.position = at
	main.add_child(h)
	return h


func test_maths() -> bool:
	# The worked example in the design: level 10, Dash + Frost + Linger with Breath leaves 20.
	ok(Skill.make([&"dash"], &"frost", &"linger", &"breath").stats(10).power == 20, "design example power")
	ok(is_equal_approx(Skill.make([&"slash"], &"fire").stats(10).damage, 25.0), "plain damage at 10")
	ok(Skill.make([&"burst"], &"fire", &"split").stats(1).error != "", "too expensive at level 1 is refused")
	ok(not Skill.make([&"bolt"], &"fire").usable("Swordsman", 10), "other class is refused")
	ok(Skill.make([&"bolt"], &"fire").usable("Swordsman", 50), "other class opens at 50")
	for level: int in [1, 10, 25, 50]:
		var legal := 0
		var total := 0
		for cls: String in ["Swordsman", "Mage"]:
			for f: Array in Skill.form_choices(cls, level):
				for e in Skill.ESSENCES:
					for t in Skill.TWISTS:
						for d in Skill.DRAWBACKS:
							total += 1
							legal += int(Skill.make(f, e, t, d).usable(cls, level))
		print("level %d: %d of %d recipes can be made" % [level, legal, total])
		ok(legal > total / 2, "enough legal recipes at %d" % level)
	return true


func test_every_recipe_hits() -> bool:
	player.level = 50
	main.get_node("Dummy").free()
	var worst := {}
	var count := 0
	for f: Array in Skill.form_choices("Mage", 50):
		for t: StringName in Skill.TWISTS:
			for e: StringName in Skill.ESSENCES:
				for d: StringName in Skill.DRAWBACKS:
					var target := post(Vector3(0, 0.05, -2.2))
					player.revive(Vector3(0, 0.05, 0))
					player.skills.clear()
					player.skills.slots[0] = Skill.make(f, e, t, d)
					player.skills.ready_at[0] = 0.0
					ok(player.skills.cast(0), "cast %s %s %s %s" % [f, t, e, d])
					var dealt := 0.0
					var before := 0.0
					for i in 300:
						await physics_frame
						dealt += maxf(0.0, target.combo - before)
						before = target.combo
						if i > 60 and player.skills._queue.is_empty() and player.skills._areas.is_empty() and player.skills._bolts.is_empty():
							break
					ok(dealt > 1.0, "%s %s %s %s does damage" % [f, t, e, d])
					ok(player.skills._queue.is_empty() and player.skills._areas.is_empty(), "%s %s ends by itself" % [f, t])
					if e == &"storm" and d == &"":
						worst["%s %s" % ["+".join(f), t]] = roundi(dealt)
					count += 1
					target.free()
	print("%d recipes cast. Damage to one still target, level 50, Storm: %s" % [count, worst])
	return true


func test_joined() -> bool:
	player.level = 50
	main.get_node("Dummy").free()
	player.revive(Vector3(0, 0.05, 0))
	var near := post(Vector3(1.2, 0.05, -3))
	var far := post(Vector3(2.4, 0.05, -7))  # out of the dash's reach, inside the blast at its end
	player.skills.slots[0] = Skill.make([&"dash", &"burst"], &"fire")
	player._yaw = 0.0
	near.remove_from_group(&"hollow")  # so aim help does not bend the dash
	far.remove_from_group(&"hollow")
	player.skills.cast(0)
	await ticks(5)
	near.add_to_group(&"hollow")
	far.add_to_group(&"hollow")
	await ticks(9)
	ok(near.combo > 0.0 and is_zero_approx(far.combo), "the dash hits what it passes, not beyond")
	ok(absf(player.global_position.z + 6.0) < 0.5, "the dash ends 6 m ahead (%s)" % player.global_position)
	await ticks(20)
	ok(far.combo > 0.0, "the blast starts where the dash ended")
	return true


func test_essences() -> bool:
	var a := post(Vector3(0, 0.05, 0))
	var b := post(Vector3(3, 0.05, 0))
	player.skills._hit([a], 30.0, Skill.make([&"slash"], &"storm"))
	ok(is_equal_approx(b.combo, 15.0) and is_equal_approx(a.combo, 30.0), "storm jumps once, for half")
	a.combo = 0.0
	a.take_hit(30.0, &"fire", false, Vector3.ZERO)
	await ticks(150)
	ok(a.combo > 38.0 and a.burn > 0.0, "fire keeps burning (%s)" % a.combo)
	b.take_hit(5.0, &"frost", false, Vector3.ZERO)
	ok(b.frozen > 0.0, "a frost hit freezes")
	var c := post(Vector3(9, 0.05, 0))
	c.take_hit(5.0, &"frost", true, Vector3.ZERO)
	ok(c.frozen == 0.0 and c.slow > 0.0, "an area tick slows but never freezes")
	await ticks(80)
	b.take_hit(5.0, &"frost", false, Vector3.ZERO)
	ok(b.frozen == 0.0, "it cannot be frozen again at once")
	return true


func strike(target: Hollow, essence: StringName) -> float:
	var before := target.combo
	player.skills._hit([target], 10.0, Skill.make([&"slash"], essence))
	return target.combo - before


## Every order of two and of three elements.
func test_reactions() -> bool:
	player.level = 50
	main.get_node("Dummy").free()
	player.revive(Vector3(0, 0.05, 14))
	var power: float = Skill.make([&"slash"], &"fire").stats(50).damage
	for a: StringName in Skill.ESSENCES:
		for b: StringName in Skill.ESSENCES:
			var id := Reaction.of([a, b])
			var r: Dictionary = Reaction.LIST[id]
			var t := post(Vector3(0, 0.05, 0))
			var near := post(Vector3(2, 0.05, 0))
			strike(t, a)
			near._clear_marks()
			ok(t.marks() == [a], "%s leaves its mark" % a)
			await ticks(66)
			var other := near.combo
			var dealt := strike(t, b)
			ok(dealt >= 10.0 + power * r.bonus - 0.1, "%s + %s = %s hits harder (%s)" % [a, b, id, dealt])
			if a != b:
				ok(t.marks().is_empty(), "%s uses both elements up" % id)
				ok(near.combo - other >= power * r.splash - 0.1, "%s reaches its neighbour" % id)
			match id:
				&"steam":
					ok(t.stunned > 1.0 and near.stunned > 1.0, "steam stuns both")
				&"shatter":
					ok(is_equal_approx(strike(t, a), 13.0), "a shattered target takes 30% more")
				&"blaze":
					ok(near.burn > 0.0 and t._burn_rate > power * 0.2, "blaze spreads and is hotter")
				&"deep_freeze":
					ok(t.frozen > 1.5, "deep freeze lasts longer")
				&"thunder":
					ok(t.stunned > 0.0, "thunder stuns")
			for c: StringName in Skill.ESSENCES:
				if a != b and c != a and c != b:
					var last := post(Vector3(20, 0.05, 0))
					strike(last, a)
					strike(last, b)
					ok(strike(last, c) >= 10.0 + power * 1.5 - 0.1, "%s + %s + %s = cataclysm" % [a, b, c])
					last.free()
			t.free()
			near.free()
	# One cast must never react with itself, whatever its form and twist.
	await ticks(90)  # the names of the reactions above fade first
	for form: StringName in Skill.FORMS:
		for twist: StringName in [&"repeat", &"linger", &"split"]:
			for e: StringName in Skill.ESSENCES:
				var t := post(Vector3(0, 0.05, -2.2))
				player.revive(Vector3(0, 0.05, 0))
				player.skills.clear()
				player.skills.ready_at[0] = 0.0
				player.skills.slots[0] = Skill.make([form], e, twist)
				player.skills.cast(0)
				var words := 0
				for i in 240:
					await physics_frame
					words += player.skills.find_children("*", "Label3D", false, false).size()
					if i > 60 and player.skills._queue.is_empty() and player.skills._areas.is_empty() and player.skills._bolts.is_empty():
						break
				ok(words == 0, "%s %s %s does not react with itself" % [form, e, twist])
				t.free()
	return true


func test_player() -> bool:
	player.revive(Vector3(0, 0.05, 8))
	Input.action_press("move_forward")
	await ticks(60)
	Input.action_release("move_forward")
	ok(player.global_position.z < 3.0 and player.global_position.z > 1.5, "walks about 6 m in a second (%s)" % player.global_position.z)
	await ticks(20)
	var from := player.global_position
	await tap(&"dodge")
	ok(not player.take_hit(10.0), "a dodge avoids a hit")
	await ticks(24)
	ok(absf(from.distance_to(player.global_position) - 4.5) < 0.8, "dodge length (%s)" % from.distance_to(player.global_position))
	ok(player.take_hit(10.0) and player.health == 90.0, "after the dodge hits land")
	player.revive(Vector3(0, 0.05, -2))
	player._yaw = 0.0
	var dummy: Hollow = main.get_node("Dummy")
	await tap(&"attack")
	await ticks(14)  # the cut lands when the blade passes
	ok(is_equal_approx(dummy.combo, player.basic_damage()), "sword hits the dummy")
	player.cls = "Mage"
	player.revive(Vector3(0, 0.05, 6))
	dummy.combo = 0.0
	await ticks(30)
	await tap(&"attack")
	await ticks(40)
	ok(dummy.combo > 0.0, "mage shot reaches the dummy")
	player.revive(Vector3(0, 0.05, -14))
	player.start_dash(Vector3.FORWARD, 12.0, 0.2)
	await ticks(30)
	ok(player.global_position.z > -17.1 and player.global_position.z < -16.0, "a dash stops at the sea wall (%s)" % player.global_position.z)
	return true


func test_enemy_and_waves() -> bool:
	main.start_wave()
	ok(main.left == 3 and main.wave == 1, "wave 1 has three")
	player.revive(Vector3(0, 0.05, 3))
	for i in 1500:
		await physics_frame
		if player.health <= 0.0:
			break
	ok(player.health <= 0.0, "standing still loses")
	await ticks(130)
	ok(player.health == Player.MAX_HEALTH and main.left == 0 and main.wave == 0, "after falling, the same wave is ready again")
	main.start_wave()
	for h: Hollow in get_nodes_in_group(&"hollow"):
		if not h.dummy:
			var hits := 0
			while h.alive():
				h.take_hit(Skill.make([&"slash"], &"storm").stats(player.level).damage, &"", false, Vector3.ZERO)
				hits += 1
			ok(hits == 3, "a plain skill needs three hits")
	ok(main.left == 0, "the wave ends")
	return true


func test_human() -> bool:
	for form: StringName in Skill.FORMS:
		ok(player.human.player.has_animation(player.style_of(form).clips[form][0]), "%s has a clip" % form)
	for clip: StringName in [&"Idle", &"SwordIdle", &"Run", &"Roll", &"Hit", &"Death", &"Charge", &"SwordA", &"SwordB"]:
		ok(player.human.player.has_animation(clip), "player clip %s" % clip)
	var hollow: Hollow = main.get_node("Dummy")
	for clip: StringName in [&"Idle", &"Walk", &"Scratch", &"Hit", &"Death"]:
		ok(hollow.human.player.has_animation(clip), "hollow clip %s" % clip)
	var skel := player.human.skeleton
	var hand := func() -> Vector3: return skel.global_transform * skel.get_bone_global_pose(skel.find_bone("hand_r")).origin
	var head := func() -> float: return (skel.global_transform * skel.get_bone_global_pose(skel.find_bone("head")).origin).y
	await ticks(20)
	ok(player.style.weapon.global_position.distance_to(hand.call()) < 0.2, "the sword is in the hand")
	ok(head.call() > 1.2 and head.call() < 1.8, "stands upright (%s)" % head.call())  # sword guard bends the knees: 1.36
	var still: Vector3 = hand.call()
	player.animate(&"slash")
	await ticks(10)
	ok(still.distance_to(hand.call()) > 0.15, "a slash moves the arm")
	player.take_hit(1000.0)
	await ticks(90)
	ok(head.call() < 0.6, "falls down when dead (%s)" % head.call())
	player.revive(Vector3(0, 0.05, 3))
	await ticks(20)
	ok(head.call() > 1.2, "stands again after reviving")
	return true


func test_effects_clean_up() -> bool:
	player.level = 50
	await ticks(5)
	var before := main.find_children("*", "", true, false).size()
	for form: StringName in Skill.FORMS:
		for essence: StringName in Skill.ESSENCES:
			for twist: StringName in [&"split", &"linger"]:
				player.skills.clear()
				player.skills.ready_at[0] = 0.0
				player.skills.slots[0] = Skill.make([form], essence, twist)
				ok(player.skills.cast(0), "%s %s %s casts" % [form, essence, twist])
				await ticks(12)
	await ticks(330)
	ok(player.skills.get_child_count() == 0, "no effect is left behind (%d)" % player.skills.get_child_count())
	var after := main.find_children("*", "", true, false).size()
	ok(after <= before, "the arena is as empty as before (%d, was %d)" % [after, before])
	return true


func test_shore() -> bool:
	var shape := CylinderShape3D.new()
	shape.radius = 13.5  # the Hollow appear at 13 m and walk straight in
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin.y = 1.0
	query.collision_mask = 1
	await ticks(2)
	ok(main.get_world_3d().direct_space_state.intersect_shape(query).is_empty(), "nothing solid stands in the fighting ground")
	var land := (main.get_node("Shore/Ground").find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.generate_triangle_mesh()
	for x in range(-16, 17, 4):
		for z in range(-14, 17, 4):
			var hit := land.intersect_ray(Vector3(x, 9, z), Vector3.DOWN)
			ok(not hit.is_empty() and absf(hit.position.y) < 0.08, "ground picture matches the floor at %d, %d" % [x, z])
	ok((main.get_node("Shore/Grass") as MultiMeshInstance3D).multimesh.instance_count > 1000, "grass is planted")
	return true


func press(row: String, text: String) -> void:
	for b: Button in main.craft._rows[row].get_children():
		if b.text.begins_with(text):
			b.pressed.emit()
			return
	ok(false, "no button %s in %s" % [text, row])


func test_craft_screen() -> bool:
	player.revive(Vector3(0, 0.05, 3.5))
	await ticks(3)
	var event := InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	Input.parse_input_event(event)
	await process_frame
	await process_frame
	ok(main.craft.visible and paused, "the fire opens the screen and pauses")
	ok(root.gui_get_focus_owner() != null, "a button has focus")
	press("Form", "Dash")
	press("Essence", "Frost")
	press("Twist", "Linger")
	press("Drawback", "Breath")
	main.craft._name.text = "Winter Road"
	main.craft._name.text_changed.emit("Winter Road")
	main.craft.put_in_slot(1)
	var s := player.skills.slots[1]
	ok(s != null and s.title == "Winter Road" and s.forms[0] == &"dash" and s.twist == &"linger", "the named skill is in slot 2")
	press("Level (test)", "1")
	press("Drawback", "None")
	ok(main.craft._slot_buttons[0].disabled, "too expensive cannot be equipped")
	press("Level (test)", "50")
	press("Form", "Dash + Burst")
	main.craft.put_in_slot(0)
	ok(player.skills.slots[0].forms.size() == 2, "joined skill can be made at 50")
	ok(player.skills.slots[1].title == "Winter Road", "a later skill does not change an earlier one")
	press("Level (test)", "10")
	ok(not player.skills.slots[0].usable(player.cls, 10), "joined skill is closed below 50")
	main.craft.close()
	await process_frame
	ok(not paused and main.made.size() == 2, "closing goes back to the game")
	return true


func test_layout() -> bool:
	player.level = 50
	main.craft.open()
	for size: Vector2i in [Vector2i(1152, 648), Vector2i(1536, 648), Vector2i(1152, 864)]:
		root.size = size
		await process_frame
		await process_frame
		var screen := root.get_visible_rect()
		for layer: Node in [main.craft, main.hud]:
			for c: Control in layer.find_children("*", "Control", true, false):
				if c.is_visible_in_tree() and not screen.grow(1).encloses(c.get_global_rect()):
					ok(false, "%s off screen at %s: %s" % [c, size, c.get_global_rect()])
	ok(true, "layout")
	return true
