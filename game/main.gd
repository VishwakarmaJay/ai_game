extends Node3D
## The camp fire: craft, call a wave, fight, change your skills, go again.
## After chapter 1 it is the player of the story who sits here; otherwise it is the training shore.

const HOLLOW := preload("res://hollow.tscn")
const START := Vector3(0, 0.05, 3.5)
const FIRE_REACH := 4.0
const KEYS := "Click: combo   Hold: heavy (sword)   Space: dodge   Shift: sprint   Ctrl: walk   Tab: lock on"

var wave := 0
var left := 0
var made := {}  ## different recipes tried, for the playtest question

@onready var player: Player = $Player
@onready var hud: Hud = $Hud
@onready var craft: CraftScreen = $CraftScreen


func _ready() -> void:
	player.died.connect(_on_died)
	if SaveGame.now:
		player.avatar = SaveGame.now.avatar
		player.cls = SaveGame.now.cls
		player.level = SaveGame.now.level()
		player.skills.slots = SaveGame.now.slots  # the same list, so a new skill is in the save too
		player.show_avatar()
		craft.for_story()
	Fx.warm_up(player.skills, START + Vector3(0, -4, -6))
	craft.player = player
	craft.crafted.connect(_on_crafted)
	craft.closed.connect(func() -> void: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	var hint := ""
	if player.health <= 0.0:
		hint = "You fell. Back to the fire..."
	elif left > 0:
		hint = "Wave %d: %d Hollow left" % [wave, left]
	elif near_fire():
		hint = "E: craft skills     G: call the Hollow (wave %d)\n%s" % [wave + 1, KEYS]
	else:
		hint = "Go to the fire to craft     G: call the Hollow (wave %d)" % (wave + 1)
	hud.show_state(player, hint, made.size())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and left == 0 and near_fire() and player.health > 0.0:
		get_viewport().set_input_as_handled()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		craft.open()
	elif event.is_action_pressed("call_wave") and left == 0 and player.health > 0.0:
		start_wave()
	elif event.is_action_pressed("ui_cancel"):
		add_child(PauseMenu.new())
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _exit_tree() -> void:
	Fx.forget()
	Room.forget()


func near_fire() -> bool:
	return player.global_position.distance_to($Fire.global_position) < FIRE_REACH


func start_wave() -> void:
	wave += 1
	left = mini(2 + wave, 7)
	var turn := randf() * TAU
	for i in left:
		var h: Hollow = HOLLOW.instantiate()
		h.setup(player, player.level)
		h.position = Vector3(0, 0.05, -13).rotated(Vector3.UP, turn + 0.35 * i)
		h.fell.connect(_on_fell)
		add_child(h)


func _on_fell() -> void:
	left -= 1
	if left == 0:
		player.health = Player.MAX_HEALTH


func _on_died() -> void:
	await get_tree().create_timer(1.6, false).timeout
	for h: Hollow in get_tree().get_nodes_in_group(&"hollow"):
		if not h.dummy:
			h.queue_free()
	left = 0
	wave -= 1  # try the same wave again
	player.revive(START)


func _on_crafted(skill: Skill) -> void:
	if SaveGame.now:
		SaveGame.now.store()
	made["%s/%s/%s/%s" % [skill.forms, skill.essence, skill.twist, skill.drawback]] = true
