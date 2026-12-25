extends Node3D
## The first screen, and the avatar screen of a new story.

var _new := SaveGame.new()
var _menu := VBoxContainer.new()
var _maker := VBoxContainer.new()
var _name := LineEdit.new()
var _turn := PI + 0.3

@onready var human: Human = $Human


func _ready() -> void:
	SaveGame.now = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	human.visible = false
	human.stand(&"Idle")
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 56)
	$Screen.add_child(margin)
	for box: VBoxContainer in [_menu, _maker]:
		box.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		box.custom_minimum_size.x = 460
		box.add_theme_constant_override("separation", 10)
		margin.add_child(box)
	_maker.visible = false

	_text(_menu, "Twicesworn", 58)
	_text(_menu, "Chapter 1: The Boat", 22).modulate.a = 0.75
	var old := SaveGame.read()
	if old:
		_button(_menu, "Go on: %s, scene %d" % [old.player_name, old.scene + 1] if old.scene < SaveGame.SCENES else "To the camp fire: %s" % old.player_name, _go_on.bind(old))
	_button(_menu, "New story", _make_avatar)
	_button(_menu, "Training shore", get_tree().change_scene_to_file.bind("res://main.tscn"))
	_button(_menu, "Quit", get_tree().quit)
	_first(_menu).grab_focus()

	_text(_maker, "Who lies in the boat?", 32)
	_name.max_length = SaveGame.NAME_LIMIT
	_name.placeholder_text = "Name (%s)" % _new.player_name
	_name.add_theme_font_size_override("font_size", 22)
	_maker.add_child(_name)
	_row("Body", &"body", Avatar.BODIES)
	_row("Face", &"face", ["1", "2", "3"])
	_row("Hair", &"hair", Avatar.HAIRS)
	_row("Colour", &"colour", ["", "", "", "", ""])
	if old:
		_text(_maker, "This replaces the story of %s." % old.player_name, 17).modulate = Color(1.0, 0.75, 0.5)
	_button(_maker, "Begin", _begin)
	_button(_maker, "Back", func() -> void: _show(_menu))
	_wear()


func _process(delta: float) -> void:
	_turn += Input.get_axis("look_left", "look_right") * 2.0 * delta
	human.rotation.y = _turn


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_turn += event.relative.x * 0.01


func _show(box: VBoxContainer) -> void:
	_menu.visible = box == _menu
	_maker.visible = box == _maker
	human.visible = box == _maker
	_first(box).grab_focus()


func _make_avatar() -> void:
	_show(_maker)
	_name.grab_focus()


func _begin() -> void:
	_new.player_name = SaveGame.clean(_name.text, _new.player_name)
	_go_on(_new)


func _go_on(story: SaveGame) -> void:
	SaveGame.now = story
	story.store()
	get_tree().change_scene_to_file("res://main.tscn" if story.scene >= SaveGame.SCENES else "res://chapter1.tscn")


func _wear() -> void:
	human.wear([preload("res://assets/player.glb"), preload("res://assets/player_f.glb")][_new.avatar.body])
	human.stand(&"Idle")
	_new.avatar.apply(human)


## One row of buttons that sets one value of the avatar.
func _row(label: String, field: StringName, names: Array) -> void:
	var line := HBoxContainer.new()
	_maker.add_child(line)
	_text(line, label, 18).custom_minimum_size.x = 80
	var group := ButtonGroup.new()
	for i in names.size():
		var b := Button.new()
		b.text = names[i]
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = _new.avatar.get(field) == i
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 40
		if field == &"colour":
			b.tooltip_text = ["Brown", "Black", "Red", "Fair", "Grey"][i]
			for state: String in ["normal", "hover", "pressed"]:
				var box := StyleBoxFlat.new()
				box.bg_color = Avatar.COLOURS[i].lightened(0.12)
				box.set_corner_radius_all(4)
				box.set_border_width_all(3 if state == "pressed" else 0)
				box.border_color = Color(1.0, 0.82, 0.35)
				b.add_theme_stylebox_override(state, box)
		b.pressed.connect(func() -> void:
			_new.avatar.set(field, i)
			_wear())
		line.add_child(b)


func _text(box: Control, text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	box.add_child(l)
	return l


func _button(box: Control, text: String, run: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(run)
	box.add_child(b)


func _first(box: Control) -> Button:
	return box.find_children("*", "Button", true, false)[0]


func _exit_tree() -> void:
	Room.forget()
