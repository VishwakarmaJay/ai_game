class_name Chapter1
extends Node3D
## Chapter 1, The Boat: the four scenes of design/script/01-the-boat.md, one after the other.
## Each scene is one function that waits for lines, choices and places. SaveGame.now remembers which one runs.

const SHORE := preload("res://shore.tscn")
const HOUSE := preload("res://house.tscn")
const OATH := preload("res://oath_house.tscn")
const HOLLOW := preload("res://hollow.tscn")
const FIRE := preload("res://camp_fire.tscn")
const BOAT := preload("res://assets/shore/rowboat.glb")
const DOOR := Vector3(-7.4, 0.05, 14.3)  ## of the house, on the shore
const CLASSES := ["Swordsman", "Knight", "Mage", "Priest", "Archer"]
const PLAYABLE := [0, 2]
const OATH_WORDS := ["The sword. Every cut you will ever need is on this page.", "The shield. Stand where you are told, and nothing passes.",
	"The fire. The same fire as every mage in Kareth. It is enough.", "The ward. Heal what you can. Judge the rest.", "The bow. Strike from far away, and live long."]
const CANON := {"Swordsman": [&"slash", "The First Cut"], "Mage": [&"bolt", "The First Flame"]}
const HANDS := {"Swordsman": "A sword. Quick hands. I like quick.", "Mage": "Fire from a book. Let's take it out of the book."}
const PRICES := [&"fire", &"storm", &"frost"]

var story: SaveGame
var goal := Vector3.INF  ## where the player should go; tests walk there

var _place: Node3D
var _oda: Actor
var _scribe: Actor
var _side := 1.0  ## the camera changes sides between speakers
var _loops := {}
var _wait := ""
var _fight := false  ## health and skills are on screen while the player has control

@onready var player: Player = $Player
@onready var hud: Hud = $Hud
@onready var talk: Talk = $Talk
@onready var cine: Camera3D = $Cine


func _ready() -> void:
	if SaveGame.now == null:
		SaveGame.now = SaveGame.new()
	story = SaveGame.now
	player.avatar = story.avatar
	player.cls = story.cls if story.scene > 2 else "Swordsman"
	player.level = 1
	player.armed = false
	player.show_avatar()
	player.died.connect(_on_died)
	hud.visible = false
	talk.fade(1.0, 0.0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var scenes: Array[Callable] = [_boat, _house, _oath_house, _shore]
	while story.scene < scenes.size():
		if story.scene != 0 or not talk.heard.is_empty():
			story.store()
		await scenes[story.scene].call()
		story.scene += 1
	story.store()
	await _end()


func _exit_tree() -> void:
	Fx.forget()
	Room.forget()


func _process(_delta: float) -> void:
	hud.visible = _fight and player.free and not get_tree().paused
	if hud.visible:
		hud.show_state(player, "", -1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not talk.auto:
		add_child(PauseMenu.new())
	elif event is InputEventMouseButton and event.pressed and player.free and not talk.busy:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# --- the scenes ---

## 1A. The player wakes in a burning funeral boat.
func _boat() -> void:
	_go(SHORE)
	_dusk()
	var boat := BOAT.instantiate()
	_place.add_child(boat)
	for spot: Vector3 in [Vector3(-0.75, 0.55, -1.5), Vector3(0.75, 0.55, -0.8), Vector3(-0.8, 0.5, 0.9), Vector3(0.75, 0.5, 1.2), Vector3(0, 0.6, -2.0), Vector3(0, 0.6, 2.0)]:
		_flames(boat, spot, 0.45 + 0.35 * absf(spot.z), absf(spot.z) > 1.9)
	for z: float in [-1.4, 1.4]:
		Fx.emitter(boat, &"", &"mist", 0.8).position = Vector3(0, 1.6, z)
	boat.position = Vector3(4.4, -0.18, -18.8)
	boat.rotation = Vector3(0.05, 0.5, 0)
	_stage(Vector3(2.0, 0.05, -13.0), Vector3(2.0, 0, -20), &"Idle")
	player.body.visible = false
	_loop("fire", -8.0)
	_loop("sea", -16.0)
	_sound("bell", -10.0)
	await _pause(3.0)
	# From inside: smoke, sky, and fire along the side.
	cine.reparent(boat, false)
	cine.position = Vector3(0.1, 0.42, 0.5)
	cine.look_at(boat.to_global(Vector3(-0.55, 2.0, -1.3)))
	cine.fov = 72.0
	cine.current = true
	var tide := create_tween().set_loops()
	tide.tween_property(boat, "rotation:z", 0.05, 1.7).set_trans(Tween.TRANS_SINE)
	tide.tween_property(boat, "rotation:z", -0.05, 1.7).set_trans(Tween.TRANS_SINE)
	await talk.fade(0.0, 2.5)
	await _pause(1.5)
	_sound("bell", -10.0)
	await talk.say("Oda", "Stay down! Stay down, you fool!")
	talk.hush()
	tide.kill()
	_sound("burn", -14.0)
	var pull := create_tween()
	pull.tween_property(boat, "position", Vector3(2.0, -0.1, -17.5), 0.3 if talk.auto else 2.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await pull.finished
	await talk.fade(1.0, 0.35)
	cine.reparent(self, false)

	_oda = _person("oda")
	_oda.place(Vector3(0.9, 0, -12.6), Vector3(2.0, 0, -13.6))
	player.body.visible = true
	_stage(Vector3(2.0, 0.05, -14.0), Vector3(1.0, 0, -12.5), &"Idle")
	player.human.act(&"LieUp", 4.0, false, 0.0, 0.0)
	player.human.hold_still(9999.0)
	_shot(Vector3(4.4, 1.0, -10.6), Vector3(1.3, 0.7, -14.2), 48.0)
	_oda.human.act(&"Kneel", 5.0, false, 0.0, 0.0)
	await talk.fade(0.0, 0.5)
	await talk.say("Oda", "%s. You were dead. I closed your eyes myself." % story.player_name)
	await talk.say("Oda", "Three days you lay in the front room. Cold as a step.")
	talk.hush()
	player.human.pace(player.human.player.get_animation(&"LieUp").length / 4.0)
	player.human.hold_still(0.05)
	await _pause(3.4)
	_near(_oda, player)
	if await talk.choose(["Who are you?", "I'm cold."]) == 0:
		await _says(_oda, "Oda. Oda Marr. I keep your house. You know that.")
		await _says(_oda, "You don't know that.")
	else:
		await _says(_oda, "Of course you are. You've been in the sea.")
	await _says(_oda, "Up. Lean on me. Don't argue. There's soup.")
	_play()
	_oda.walk_to(DOOR + Vector3(1.0, -0.05, 0.3), 3.0)
	_sound("bell", -14.0)
	await _use(DOOR, "Go with Oda to the house", "Go in", 2.2)
	await talk.fade(1.0)


## 1B. Two beds, two bowls.
func _house() -> void:
	_go(HOUSE)
	_loop("fire", -18.0)
	_loop("sea", -30.0)
	var mine := _thing("bowl", Vector3(-1.02, 0.753, 0.86))
	var other := _thing("bowl", Vector3(-0.42, 0.753, 0.24))
	_oda = _person("oda")
	_oda.place(Vector3(-2.0, 0, -0.35), Vector3(-3.0, 0, 0))
	player.place(Vector3(1.27, 0.05, 1.95), Vector3(-0.4, 0, -1.0))
	_play()
	await talk.fade(0.0)
	_oda.turn_to(player.global_position)
	await _pause(0.6)
	talk.say("Oda", "Sit. Eat. Talk after.")
	await _use(Vector3(-0.9, 0.05, 1.75), "Sit down at the table", "Sit down", 1.0)
	talk.hush()
	await talk.fade(1.0, 0.35)
	_stage(Vector3(-1.09, 0.0, 1.38), Vector3(-0.9, 0, 0), &"Sit")
	_oda.place(Vector3(-0.41, 0.0, -0.28), Vector3(-0.8, 0, 1.0), &"Sit")
	_shot(Vector3(1.7, 1.55, 1.75), Vector3(-0.85, 0.75, 0.2), 50.0)
	await talk.fade(0.0, 0.5)
	var asks := ["Whose bed is that?", "Why two bowls?", "Eat."]
	while true:
		var said: String = asks[await talk.choose(asks)]
		asks.erase(said)
		match said:
			"Whose bed is that?":
				_shot(Vector3(-0.6, 1.5, 0.9), Vector3(1.4, 0.45, -1.8), 55.0)
				await _pause(1.2)
				await _says(_oda, "Yours. They're both yours, I suppose. That one's always been there.")
				await _says(_oda, "Never thought about it. Eat.")
			"Why two bowls?":
				_shot(Vector3(-1.05, 1.3, 1.1), Vector3(-0.42, 0.72, 0.1), 42.0)
				await _pause(1.6)
				await _says(_oda, "I always do two. Don't ask me why.")
				await talk.fade(1.0, 0.3)
				other.visible = false  # she pours it back into the pot
				talk.hush()
				_oda.place(Vector3(-2.25, 0, 0.0), Vector3(-3.2, 0, 0.0))
				_oda.human.act(&"Take", 1.6)
				_shot(Vector3(-0.6, 1.35, 1.0), Vector3(-2.7, 0.8, 0.0), 48.0)
				await talk.fade(0.0, 0.3)
				await _pause(1.0)
				await talk.say("Oda", "Waste not.")
				_oda.place(Vector3(-0.41, 0.0, -0.28), Vector3(-0.8, 0, 1.0), &"Sit")
			_:
				break
		_near(player, _oda)
	mine.visible = true
	_shot(Vector3(1.2, 1.3, 1.5), Vector3(-0.8, 0.85, 0.5), 42.0)
	talk.hush()
	await _pause(1.8)
	await _says(_oda, "You were on the steps of the oath house, on Oath Night. Waiting your turn.")
	await _says(_oda, "Then the Hollow came out of the fog. That's all anyone saw.")
	await _says(_oda, "The scribe's still there. You missed your oath. Best not miss it twice.")
	await talk.fade(1.0)


## 1C. The player swears, and the page burns black.
func _oath_house() -> void:
	_go(OATH)
	_loop("sea", -34.0)
	_sound("bell", -22.0)
	_scribe = _person("scribe")
	_scribe.place(Vector3(0.8, 0.28, -3.78), Vector3(0, 0, 0))
	_oda = _person("oda")
	_oda.place(Vector3(-0.8, 0, 4.0), Vector3(-0.8, 0, -3))
	player.place(Vector3(0.3, 0.05, 4.4), Vector3(0, 0, -3))
	_play()
	await talk.fade(0.0)
	_oda.walk_to(Vector3(-0.75, 0, -1.2), 1.4)
	await _use(Vector3(0, 0.05, -1.2), "Go to the stone table", "Step up", 1.3)
	await talk.fade(1.0, 0.35)
	_stage(Vector3(0, 0.14, -2.12), Vector3(0.3, 0, -4), &"Idle")
	_oda.place(Vector3(-1.0, 0.14, -2.05), Vector3(0.3, 0, -4))
	_scribe.turn_to(player.global_position)
	_near(player, _scribe)
	await talk.fade(0.0, 0.4)
	await _says(_scribe, "Name.")
	await _says(_oda, "%s. Same as on Oath Night." % story.player_name)
	await _says(_scribe, "The register says you are dead.")
	await _says(_oda, "Then the register can cross it out.")
	_shot(Vector3(0, 2.3, -2.25), Vector3(0, 0.95, -2.98), 62.0)
	await talk.say("Scribe", "Choose your oath. The Canon gives each of you the same.")
	var notes := ["Close and fast. Three cuts, and a heavy blow when you hold the button.", "The ink is too faint to swear by. (Comes in a later chapter.)",
		"Far and wide. Three bolts, and standing still makes the next skill stronger.", "The ink is too faint to swear by. (Comes in a later chapter.)", "The ink is too faint to swear by. (Comes in a later chapter.)"]
	var pick: int = await talk.choose(CLASSES, notes, [1, 3, 4])
	story.cls = CLASSES[pick]
	await _says(_scribe, OATH_WORDS[pick])
	# The page is pressed to the forearm and burns.
	talk.hush()
	_scribe.human.act(&"Take", 2.4)
	player.human.act(&"Take", 3.2, true, 0.0, 0.3)
	_shot(Vector3(-0.75, 1.85, -3.75), Vector3(-0.05, 1.25, -2.4), 44.0)
	await _pause(0.9)
	_sound("burn", -4.0)
	var mark := _mark(player.human, 0.05)
	var glow: StandardMaterial3D = mark.material_override
	glow.emission = Color(6.0, 2.2, 0.5)
	Fx.spray(self, mark.global_position, &"fire", &"spark", 14, 0.35)
	Fx.light(self, mark.global_position, &"fire", 2.5, 0.8, 4.0)
	var burns := create_tween()
	burns.tween_property(glow, "emission", Color.BLACK, 2.2)
	await _pause(2.6)
	await _says(_scribe, "...That is not how it burns.")
	await _says(_oda, "Is it done or isn't it?")
	await _pause(0.9)
	await _says(_scribe, "It holds. It is done. Go home, %s." % story.player_name)
	talk.hush()
	await talk.fade(1.0)
	await talk.caption("Oath sworn: %s.\nCanon skill learned: %s." % [story.cls, CANON[story.cls][1]], 3.4)


## 1D. The first Hollow, the voice, the first skill and its name.
func _shore() -> void:
	_go(HOUSE)
	_loop("fire", -24.0)
	_loop("sea", -26.0)
	_place.get_node("Candle").visible = false
	_place.get_node("Evening").light_energy = 0.5
	player.body.visible = false
	_stage(Vector3(-2.5, 0.05, 2.0), Vector3.ZERO, &"Idle")
	_shot(Vector3(-0.5, 1.5, 0.3), Vector3(1.45, 0.4, -1.9), 58.0)
	await talk.fade(0.0, 1.2)
	_drift(Vector3(-0.1, 1.45, -0.1), Vector3(1.9, 0.45, -1.9), 4.0)
	await _pause(1.0)
	await talk.caption("You cannot sleep.", 2.6)
	await talk.fade(1.0)

	_go(SHORE)
	_night()
	_loop("sea", -13.0)
	_ashes(Vector3(2.0, -0.12, -13.6))
	Fx.warm_up(player.skills, Vector3(0, -4, 0))
	player.body.visible = true
	player.cls = story.cls
	player.armed = true
	player.place(DOOR + Vector3(0, 0, -1.0), Vector3(0, 0, -6))
	var canon: Array = CANON[story.cls]
	player.skills.slots[0] = Skill.make([canon[0]], &"fire", &"", &"", canon[1])
	_play()
	await talk.fade(0.0, 1.2)
	goal = Vector3(1.0, 0.05, -4.0)
	talk.hint("Walk down to the ashes of the boat")
	while player.global_position.z > 1.5:
		await get_tree().physics_frame
	goal = Vector3.INF
	talk.hint()

	var foe: Hollow = HOLLOW.instantiate()
	foe.setup(player, 1)
	foe.only_by = &"nothing yet"
	foe.position = player.global_position + SkillRunner._flat(Vector3(1.0, 0, -13.5) - player.global_position).normalized() * 11.0
	_place.add_child(foe)
	_mark(foe.human, 0.058).material_override.emission = Color(0.35, 0.06, 0.01)
	_fight = true
	await _first_look(foe)
	# The first use lands. The second gutters out.
	while foe.combo <= 0.0:
		talk.hint("%s: press 1 (left shoulder button)" % canon[1])
		await _uses_first_skill()
		await _pause(0.7)
	talk.hint("It does not stop. Again: press 1")
	await _pause(0.4)
	player.skills.gutters = true
	await _uses_first_skill()
	talk.hint()
	var waited := 0.0
	while waited < 0.8 or (waited < 5.0 and foe.global_position.distance_to(player.global_position) > 3.2):
		await get_tree().physics_frame
		waited += get_physics_process_delta_time()
	player.skills.gutters = false
	player.health = Player.MAX_HEALTH
	await _first_skill(foe)
	if foe.alive():
		await foe.fell
	talk.hint()
	Fx.spray(self, foe.global_position + Vector3.UP, &"", &"mist", 26, 2.0)
	var pale := _essence(foe.global_position)
	await _pause(1.8)
	await _naming(pale)

	_play()
	await _use(DOOR, "Go home", "Go in", 2.2)
	_fight = false
	await talk.fade(1.0)
	player.armed = false
	_go(HOUSE)
	_loop("fire", -20.0)
	player.body.visible = false
	_stage(Vector3(2.5, 0.05, 2.2), Vector3.ZERO, &"Idle")
	_thing("plate", Vector3(-1.02, 0.753, 0.84))
	_thing("plate", Vector3(-0.42, 0.753, 0.26))
	_shot(Vector3(0.7, 1.6, 1.9), Vector3(-0.75, 0.75, 0.5), 42.0)
	await talk.fade(0.0, 1.2)
	_drift(Vector3(0.15, 1.3, 1.35), Vector3(-0.7, 0.78, 0.5), 5.0)
	await _pause(5.0)
	await talk.fade(1.0, 1.6)


func _end() -> void:
	await talk.caption("Chapter 1\nThe Boat", 3.0)
	talk.hint("The camp fire is open: change %s, or make new skills." % story.slots[0].title)
	var pick: int = await talk.choose(["To the camp fire", "To the title"])
	if not talk.auto:
		get_tree().change_scene_to_file(["res://main.tscn", "res://title.tscn"][pick])


## The enemy comes out of the fog.
func _first_look(foe: Hollow) -> void:
	player.free = false
	var from := player.global_position
	var way := (foe.global_position - from).normalized()
	var side := way.cross(Vector3.UP)
	_shot(from - way * 1.6 + side * 0.9 + Vector3.UP * 1.7, foe.global_position + Vector3.UP * 1.1, 42.0)
	await _pause(2.4)
	player.free = true
	player.camera.current = true


func _uses_first_skill() -> void:
	while await player.skills.used != 0:
		pass


## Time stands still. The voice makes the player's first own skill.
func _first_skill(foe: Hollow) -> void:
	hud.visible = false
	get_tree().paused = true
	_loop("sea", -40.0)
	_sound("murmur", -4.0)
	var way := SkillRunner._flat(foe.global_position - player.global_position).normalized()
	var at := (foe.global_position + player.global_position) * 0.5 + Vector3.UP * 1.2
	var side := way.cross(Vector3.UP)
	_shot(at + side * 3.4 - way * 0.6, at, 50.0)
	_drift(at + side * 2.6 - way * 1.0, at, 30.0)
	await talk.say("A voice", "Not like that. Give it to me.")
	await talk.say("A voice", "Pick a shape. The one your hands know.")
	var forms := Skill.form_choices(story.cls, 1).map(func(f: Array) -> StringName: return f[0])
	var form: StringName = forms[await talk.choose(forms.map(func(f: StringName) -> String: return Skill.FORMS[f].name), forms.map(func(f: StringName) -> String: return Skill.FORMS[f].text))]
	await talk.say("A voice", HANDS[story.cls])
	await talk.say("A voice", "Now what it's made of. That costs. Everything does. Give me something small you remember.")
	var pays := PRICES.map(func(e: StringName) -> String: return "%s: %s" % [Skill.ESSENCES[e].name, Skill.ESSENCES[e].text])
	var paid: int = await talk.choose(["The smell of the soup.", "The sound of the bells.", "The cold of the sea."], pays)
	story.price = PRICES[paid]
	await talk.say("A voice", ["She'll make more.", "Kareth has plenty of bells.", "Nobody will miss that one."][paid])
	_sound("murmur", -4.0)
	await talk.say("A voice", "Good. Lovely. Now you swing.")
	talk.hush()
	story.slots[0] = Skill.make([form], story.price, &"", &"", "?")
	player.skills.slots[0] = story.slots[0]
	player.skills.ready_at[0] = 0.0
	foe.only_by = story.price
	Fx.charge(player, story.price, 0.8)
	_loop("sea", -13.0)
	talk.hint("Swing: press 1")
	player.camera.current = true
	get_tree().paused = false


func _naming(pale: Node3D) -> void:
	_stage(player.global_position, pale.global_position, &"")
	_shot(player.global_position + (player.global_position - pale.global_position).normalized() * 1.7 + Vector3(0.8, 1.7, 0), pale.global_position + Vector3.UP * 0.3, 46.0)
	await talk.say("A voice", "We did that. You did that. It needs a name.")
	talk.hush()
	var skill := story.slots[0]
	skill.title = await talk.ask("Name your first skill", skill.suggested_title(), 24)
	story.store()  # the scene number stays, so leaving now plays the shore again
	await talk.say("A voice", "%s." % skill.title)
	await talk.say("A voice", "Good. Say it like you mean it. Names stay.")
	if await talk.choose(["Who are you?", "Will it come back?"]) == 0:
		await talk.say("A voice", "Someone on your side. Ask me something easier.")
	else:
		await talk.say("A voice", "I don't know. We'll be ready.")
	await talk.say("A voice", "Go home. She'll have kept a plate for you.")
	talk.hush()


func _on_died() -> void:
	await get_tree().create_timer(1.4, false).timeout
	await talk.fade(1.0, 0.4)
	for h: Hollow in get_tree().get_nodes_in_group(&"hollow"):
		h.global_position = Vector3(1.0, 0.05, -13.0)
		h.reset_physics_interpolation()
	player.revive(Vector3(-2.0, 0.05, 6.0))
	await talk.fade(0.0, 0.5)


# --- helpers for scenes ---

## Changes the set. Everything of the old one goes, sounds too.
func _go(set_scene: PackedScene) -> void:
	if _place:
		_place.free()
	for l: AudioStreamPlayer in _loops.values():
		l.queue_free()
	_loops.clear()
	_oda = null
	_scribe = null
	talk.hush()
	talk.hint()
	_place = set_scene.instantiate()
	add_child(_place)
	move_child(_place, 0)
	player.get_node("Pivot/Arm").spring_length = 5.5 if set_scene == SHORE else 2.6


## The player becomes an actor: no controls, no physics.
func _stage(at: Vector3, towards: Vector3, clip: StringName) -> void:
	player.free = false
	player.set_physics_process(false)
	player.place(at, towards)
	if clip:
		player.human.stand(clip)


## The player walks again.
func _play() -> void:
	player.human.release()
	player.human.stand(player.style.idle if player.armed else &"Idle")
	player.set_physics_process(true)
	player.free = true
	player.camera.current = true
	talk.hush()


func _person(called: String) -> Actor:
	var a := Actor.new({"oda": preload("res://assets/oda.glb"), "scribe": preload("res://assets/scribe.glb")}[called])
	_place.add_child(a)
	return a


func _thing(called: String, at: Vector3) -> Node3D:
	var t: Node3D = {"bowl": preload("res://assets/chapter1/bowl.glb"), "plate": preload("res://assets/chapter1/plate.glb")}[called].instantiate()
	_place.add_child(t)
	t.position = at
	Room.dress(t)
	return t


## Waits until the player stands near `at` and presses the button.
func _use(at: Vector3, task: String, verb: String, reach: float) -> void:
	goal = at
	while true:
		var there := SkillRunner._flat(player.global_position - at).length() < reach
		talk.hint("E: %s" % verb if there else task)
		if there and Input.is_action_just_pressed(&"interact"):
			break
		await get_tree().physics_frame
	goal = Vector3.INF
	talk.hint()
	player.free = false


func _pause(seconds: float) -> void:
	await get_tree().create_timer(0.02 if talk.auto else seconds).timeout


func _shot(at: Vector3, to: Vector3, fov: float) -> void:
	if cine.has_meta(&"drift"):
		(cine.get_meta(&"drift") as Tween).kill()
	cine.global_position = at
	cine.look_at(to)
	cine.fov = fov
	cine.current = true


## The camera moves slowly, also while time stands still.
func _drift(at: Vector3, to: Vector3, seconds: float) -> void:
	var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_trans(Tween.TRANS_SINE).set_parallel()
	tween.tween_property(cine, "global_position", at, seconds)
	tween.tween_property(cine, "quaternion", Basis.looking_at(to - at).get_rotation_quaternion(), seconds)
	cine.set_meta(&"drift", tween)


func _head(who: Node3D) -> Vector3:
	var s: Skeleton3D = who.human.skeleton
	return s.global_transform * s.get_bone_global_pose(s.find_bone("head")).origin


## Over the shoulder of one person, at the face of the other.
func _near(shoulder: Node3D, face: Node3D) -> void:
	var from := _head(shoulder)
	var to := _head(face) + Vector3.UP * 0.02
	var way := SkillRunner._flat(to - from).normalized()
	_side = -_side
	_shot(from - way * 0.55 + way.cross(Vector3.UP) * 0.42 * _side + Vector3.UP * 0.16, to, 38.0)


## A line, seen from the side of the one who listens. The camera stays while the same person speaks.
func _says(who: Actor, line: String) -> void:
	if _wait != who.name or not cine.current:
		_near(player, who)
	_wait = who.name
	if who.human._stand != &"Sit":
		who.human.act(&"Talk", 2.5, true, 0.0, 0.3)
	await talk.say("Oda" if who == _oda else "Scribe", line)
	_wait = ""


func _flames(parent: Node3D, at: Vector3, size: float, lit: bool) -> void:
	var f := FIRE.instantiate()
	parent.add_child(f)
	f.position = at
	f.scale = Vector3.ONE * size
	f.get_node("Pit").free()
	f.get_node("Logs").free()
	f.get_node("Light").visible = lit
	(f.get_node("Light") as OmniLight3D).shadow_enabled = false


## What is left of the boat at the tideline.
func _ashes(at: Vector3) -> void:
	var boat := BOAT.instantiate()
	_place.add_child(boat)
	boat.position = at
	boat.rotation = Vector3(0.0, 0.9, 0.22)
	var burnt := StandardMaterial3D.new()
	burnt.albedo_color = Color(0.03, 0.028, 0.027)
	burnt.normal_enabled = true
	burnt.normal_texture = Room.WOOD_N
	for mesh: MeshInstance3D in boat.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = burnt
	Fx.emitter(boat, &"", &"mist", 0.6).position = Vector3(0, 0.6, 0)
	Fx.light(_place, at + Vector3.UP * 0.5, &"fire", 0.8, 600.0, 3.0)


## The black page on the left forearm.
func _mark(human: Human, radius: float) -> MeshInstance3D:
	var on := BoneAttachment3D.new()
	human.skeleton.add_child(on)
	on.bone_name = &"lowerarm_l"
	var band := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.86
	tube.bottom_radius = radius
	tube.height = 0.13
	tube.cap_top = false
	tube.cap_bottom = false
	band.mesh = tube
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.012, 0.01, 0.01)
	mat.roughness = 1.0
	mat.emission_enabled = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	band.material_override = mat
	band.position = Vector3(0, 0.14, 0)
	on.add_child(band)
	return band


## Something pale on the stones.
func _essence(at: Vector3) -> Node3D:
	var ball := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.07
	mesh.height = 0.14
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.5, 1.7, 1.9)
	mesh.material = mat
	ball.mesh = mesh
	_place.add_child(ball)
	ball.global_position = at + Vector3.UP * 0.12
	var light := OmniLight3D.new()
	light.light_color = Color(0.75, 0.85, 1.0)
	light.light_energy = 1.2
	light.omni_range = 3.5
	ball.add_child(light)
	return ball


func _dusk() -> void:
	var env := _air()
	env.fog_light_color = Color(0.34, 0.3, 0.33)
	env.fog_density = 0.022
	env.background_energy_multiplier = 1.15
	env.ambient_light_color = Color(0.72, 0.68, 0.76)
	env.ambient_light_energy = 0.6
	var sun: DirectionalLight3D = _place.get_node("Moon")
	sun.light_color = Color(1.0, 0.8, 0.66)
	sun.light_energy = 1.0


func _night() -> void:
	var env := _air()
	env.fog_density = 0.055
	env.fog_light_color = Color(0.16, 0.2, 0.27)
	env.fog_sky_affect = 0.85


func _air() -> Environment:
	var node: WorldEnvironment = _place.get_node("WorldEnvironment")
	node.environment = node.environment.duplicate()
	return node.environment


func _sound(called: String, volume: float) -> void:
	var p := _speaker(called, volume)
	p.finished.connect(p.queue_free)


## Starts a sound that goes on, or changes how loud it is.
func _loop(called: String, volume: float) -> void:
	if _loops.has(called):
		_loops[called].volume_db = volume
		return
	var p := _speaker(called, volume)
	p.finished.connect(p.play)
	_loops[called] = p


func _speaker(called: String, volume: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load("res://assets/chapter1/%s.wav" % called)
	p.volume_db = volume
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	p.play()
	return p
