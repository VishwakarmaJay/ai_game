class_name PauseMenu
extends CanvasLayer
## Esc during the story: go on, or leave. The checkpoint is already saved.

var _was_paused := false
var _mouse := Input.MOUSE_MODE_CAPTURED


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group(&"menu")
	_was_paused = get_tree().paused
	_mouse = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var back := ColorRect.new()
	back.color = Color(0, 0, 0, 0.7)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var middle := CenterContainer.new()
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(middle)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 320
	middle.add_child(box)
	for entry: Array in [["Go on", close], ["Leave to the title", _leave], ["Quit the game", get_tree().quit]]:
		var b := Button.new()
		b.text = entry[0]
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(entry[1])
		box.add_child(b)
	(box.get_child(0) as Button).grab_focus()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	get_tree().paused = _was_paused
	Input.mouse_mode = _mouse
	queue_free()


func _leave() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://title.tscn")
