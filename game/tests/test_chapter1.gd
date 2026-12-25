extends SceneTree
## "$GODOT" --headless --path game --fixed-fps 60 --script res://tests/test_chapter1.gd [-- Swordsman|Mage]
## Plays chapter 1 from start to end with the real controls: walks to each goal, talks, fights, names the skill.

var passed := 0
var failed := 0
var chapter: Chapter1


func _initialize() -> void:
	await process_frame
	SaveGame.path = "user://test_story_%d.json" % OS.get_process_id()
	var only := OS.get_cmdline_user_args()
	test_save()
	for run: Array in [["Swordsman", 0, [0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 0, 0]], ["Mage", 1, [1, 2, 1, 0, 2, 1, 2, 0, 1, 1]]]:
		if only.is_empty() or run[0] in only:
			await play(run[0], run[1], run[2])
	if only.is_empty() or "Swordsman" in only:
		await test_title()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.path))
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func ok(good: bool, label: String) -> void:
	if good:
		passed += 1
	else:
		failed += 1
		push_error("FAIL " + label)


func tap(action: StringName) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)


func test_save() -> void:
	ok(SaveGame.read() == null, "no save: nothing to go on with")
	var s := SaveGame.new()
	s.player_name = "Ása"
	s.avatar = Avatar.read({body = 1, face = 2, hair = 3, colour = 4})
	s.cls = "Mage"
	s.price = &"frost"
	s.scene = 3
	s.slots[2] = Skill.make([&"burst"], &"frost", &"split", &"breath", "Cold \"Night\"")
	s.store()
	var r := SaveGame.read()
	ok(r != null and r.player_name == "Ása" and r.cls == "Mage" and r.price == &"frost" and r.scene == 3, "the story comes back")
	ok(r.avatar.write() == s.avatar.write(), "the avatar comes back")
	ok(r.slots[0] == null and r.slots[2].title == "Cold \"Night\"" and r.slots[2].twist == &"split" and r.slots[2].forms[0] == &"burst", "the skills come back")
	for broken: String in ["", "{", "[]", "{\"version\":1}", "{\"version\":3,\"scene\":1}", "{\"version\":1,\"scene\":\"x\"}"]:
		_write(broken)
		ok(SaveGame.read() == null, "a broken save is refused: %s" % broken)
	for old: Array in [[0, 0], [2, 2], [3, 4], [4, 7]]:
		_write("{\"version\":1,\"scene\":%d}" % old[0])
		ok(SaveGame.read().scene == old[1], "an old save goes on at the right scene (%d)" % old[0])
	_write("{\"version\":2,\"scene\":99,\"name\":\"  \",\"cls\":\"King\",\"price\":\"gold\",\"avatar\":{\"body\":-1,\"face\":\"x\",\"hair\":77},\"slots\":[{\"forms\":[\"nuke\"]},5,{\"forms\":[\"slash\"],\"essence\":\"fire\",\"twist\":\"\",\"drawback\":\"\",\"title\":7}]}")
	r = SaveGame.read()
	ok(r != null and r.scene == SaveGame.SCENES and r.player_name == "Wren" and r.cls == "Swordsman" and r.price == &"" and r.avatar.write() == Avatar.new().write(), "wrong values become safe ones")
	ok(r.slots[0] == null and r.slots[1] == null and r.slots[2] != null, "a wrong skill is dropped, a good one stays")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveGame.path))


func _write(text: String) -> void:
	var f := FileAccess.open(SaveGame.path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func play(cls: String, body: int, picks: Array) -> void:
	seed(7)
	SaveGame.now = SaveGame.new()
	SaveGame.now.player_name = "Ansgar"
	SaveGame.now.avatar.body = body
	chapter = load("res://chapter1.tscn").instantiate()
	var talk: Talk = chapter.get_node("Talk")
	talk.auto = true
	talk.typed = "Winter Road"
	talk.picks.assign(picks)
	root.add_child(chapter)
	var player := chapter.player
	var seen := {}
	var fell := false
	var frames := 0
	while chapter.story.scene < SaveGame.SCENES and frames < 22000:
		frames += 1
		seen[chapter.story.scene] = true
		if chapter.goal != Vector3.INF and player.free:
			var way := SkillRunner._flat(chapter.goal - player.global_position)
			player._yaw = atan2(-way.x, -way.z)
			if way.length() > 0.8:
				Input.action_press(&"move_forward")
			else:
				Input.action_release(&"move_forward")
				await tap(&"interact")
		else:
			Input.action_release(&"move_forward")
			if player.armed and player.free and not paused:
				if cls == "Swordsman" and not fell and player.health > 0.0:  # losing the fight must not end the story
					fell = true
					player._safe_until = 0.0
					player.take_hit(999.0)
				elif player.skills.cooldown_left(0) <= 0.0 and player.health > 0.0:
					var foes := get_nodes_in_group(&"hollow")
					if not foes.is_empty() and foes[0].global_position.distance_to(player.global_position) < 2.8:
						await tap(&"skill_1")
		await physics_frame
	Input.action_release(&"move_forward")
	ok(chapter.story.scene == SaveGame.SCENES, "%s: chapter 1 can be finished (scene %d after %d frames)" % [cls, chapter.story.scene, frames])
	ok(seen.size() == SaveGame.SCENES, "%s: all scenes ran" % cls)
	for i in 120:
		await process_frame
	ok(talk.picks.is_empty(), "%s: every choice was asked for (%s left)" % [cls, talk.picks])
	var r := SaveGame.read()
	ok(r != null and r.scene == SaveGame.SCENES and r.cls == cls and r.level() == 5, "%s: the end is saved" % cls)
	ok(r != null and r.slots[0] != null and r.slots[0].title == "Winter Road" and Skill.FORMS[r.slots[0].forms[0]].cls == cls and r.slots[0].essence == r.price, "%s: the named skill is saved" % cls)
	script_matches(talk.heard, cls)
	chapter.free()
	await process_frame
	# The camp fire opens with the same person and the same skill.
	SaveGame.now = r
	var fire: Node = load("res://main.tscn").instantiate()
	root.add_child(fire)
	await process_frame
	ok(fire.player.cls == cls and fire.player.level == 5 and fire.player.skills.slots[0].title == "Winter Road", "%s: the camp fire knows the player" % cls)
	ok(fire.player.human.model == fire.player._styles[cls].outfits[body], "%s: the body is the chosen one" % cls)
	ok(fire.player.skills.slots[0].usable(cls, 5), "%s: the first skill works at level 5" % cls)
	fire.free()
	SaveGame.now = null
	await process_frame


## Every line heard in the game stands in the design script, word for word.
func script_matches(heard: Array[String], cls: String) -> void:
	var file := FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../design/script/01-the-boat.md"), FileAccess.READ)
	if file == null:
		ok(false, "the design script can be read")
		return
	var script := file.get_as_text().replace("{player_name}", "Ansgar").replace("{skill_name}", "Winter Road")
	var missing := heard.filter(func(l: String) -> bool: return not script.contains(l) and l not in ["Slash", "Dash", "Flurry", "Bolt", "Burst", "Beam", "To the camp fire", "To the title"])
	ok(missing.is_empty(), "%s: lines that are not in the script: %s" % [cls, missing])
	ok(heard.size() > 50, "%s: the scenes were spoken (%d lines)" % [cls, heard.size()])


func test_title() -> void:
	var title: Node = load("res://title.tscn").instantiate()
	root.add_child(title)
	await process_frame
	ok(title._menu.get_child_count() == 6, "a finished story can go on from the title")
	title._make_avatar()
	for b: Button in title._maker.find_children("*", "Button", true, false):
		if b.toggle_mode:
			b.button_pressed = true
			b.pressed.emit()
	ok(title._new.avatar.write() == {body = 1, face = 2, hair = 3, colour = 4}, "each row sets its value (%s)" % title._new.avatar.write())
	for size: Vector2i in [Vector2i(1152, 648), Vector2i(1536, 648), Vector2i(1152, 864)]:
		root.size = size
		await process_frame
		await process_frame
		for c: Control in title.find_children("*", "Control", true, false):
			if c.is_visible_in_tree() and not root.get_visible_rect().grow(1).encloses(c.get_global_rect()):
				ok(false, "%s off screen at %s" % [c, size])
	title.free()
	await process_frame
