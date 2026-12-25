class_name Talk
extends CanvasLayer
## Everything a scene says to the player: spoken lines, choices, a name to type, hints, black screens.
## Each function is awaited:  await talk.say("Oda", "Sit. Eat.")

signal _go_on
signal _picked(i: int)

const SPEED := 48.0  ## letters per second
const COLOURS := {"Oda": Color(1.0, 0.8, 0.55), "Scribe": Color(0.75, 0.82, 0.95), "Hanno": Color(0.72, 0.9, 0.7), "Nell": Color(1.0, 0.68, 0.62), "Berit": Color(0.8, 0.8, 0.84), "A voice": Color(0.8, 0.66, 1.0)}

var auto := false  ## for tests: nothing waits, and choices come from `picks`
var picks: Array[int] = []
var typed := "Test Name"
var heard: Array[String] = []  ## every line shown, for tests
var busy := false  ## a choice or a name is open

var _box := PanelContainer.new()
var _who := Label.new()
var _line := Label.new()
var _more := Label.new()
var _choices := VBoxContainer.new()
var _hint := Label.new()
var _caption := Label.new()
var _black := ColorRect.new()
var _letters := 0.0
var _speaks := false


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black.color = Color.BLACK
	_black.modulate.a = 0.0
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_black)
	_caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption.add_theme_font_size_override("font_size", 30)
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption)

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 28)
	add_child(root)
	_hint.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override("font_size", 20)
	_hint.add_theme_constant_override("outline_size", 8)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	root.add_child(_hint)
	var column := VBoxContainer.new()
	column.size_flags_vertical = Control.SIZE_SHRINK_END
	column.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.custom_minimum_size.x = 860
	column.add_theme_constant_override("separation", 10)
	root.add_child(column)
	column.add_child(_choices)
	column.add_child(_box)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.035, 0.05, 0.86)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(18)
	_box.add_theme_stylebox_override("panel", style)
	_box.custom_minimum_size.y = 128
	var text := VBoxContainer.new()
	_box.add_child(text)
	_who.add_theme_font_size_override("font_size", 19)
	text.add_child(_who)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.add_theme_font_size_override("font_size", 25)
	_line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	text.add_child(_line)
	_more.text = "Click or E"
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_more.modulate.a = 0.55
	text.add_child(_more)
	_box.visible = false


func _process(delta: float) -> void:
	if _speaks and _line.visible_characters >= 0:
		_letters += SPEED * delta
		_line.visible_characters = int(_letters)
		if _line.visible_characters >= _line.text.length():
			_line.visible_characters = -1
	_more.modulate.a = 0.55 if _speaks and _line.visible_characters < 0 else 0.0


func _input(event: InputEvent) -> void:
	if not _speaks or event.is_echo() or get_tree().get_first_node_in_group(&"menu"):
		return
	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"dodge") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		if _line.visible_characters >= 0:
			_line.visible_characters = -1
		else:
			_go_on.emit()


func say(who: String, line: String) -> void:
	heard.append(line)
	_who.text = who
	_who.modulate = COLOURS.get(who, Color.WHITE)
	_line.text = line
	_line.modulate = Color(0.93, 0.88, 1.0) if who == "A voice" else Color.WHITE
	_letters = 0.0
	_line.visible_characters = 0
	_box.visible = true
	if auto:
		await get_tree().process_frame
		return
	_speaks = true
	await _go_on
	_speaks = false


## A page in the player's hand, until they go on.
func read(text: String) -> void:
	heard.append(text.replace("\n", " "))
	var paper := PanelContainer.new()
	var look := StyleBoxFlat.new()
	look.bg_color = Color(0.83, 0.77, 0.63)
	look.set_content_margin_all(48)
	look.shadow_color = Color(0, 0, 0, 0.5)
	look.shadow_size = 18
	paper.add_theme_stylebox_override("panel", look)
	var words := Label.new()
	words.text = text
	words.add_theme_font_override("font", NamesWall.script_font())
	words.add_theme_font_size_override("font_size", 34)
	words.add_theme_constant_override("line_spacing", 14)
	words.add_theme_color_override("font_color", Color(0.13, 0.1, 0.12))
	paper.add_child(words)
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	paper.rotation = -0.02
	if auto:
		await get_tree().process_frame
	else:
		await get_tree().create_timer(0.6).timeout
		hint("Click or E: put it away")
		_line.visible_characters = -1
		_speaks = true
		await _go_on
		_speaks = false
		hint()
	paper.queue_free()


## The box goes away: nobody speaks now.
func hush() -> void:
	_speaks = false
	_box.visible = false


## notes: a smaller text for each option. closed: options that are shown but cannot be taken.
func choose(options: Array, notes: Array = [], closed: Array = []) -> int:
	busy = true
	for i in options.size():
		var b := Button.new()
		b.text = options[i] if notes.is_empty() else "%s\n%s" % [options[i], notes[i]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = i in closed
		b.add_theme_font_size_override("font_size", 20)
		for state: String in ["normal", "hover", "pressed", "disabled"]:
			var look := StyleBoxFlat.new()
			look.bg_color = Color(0.16, 0.17, 0.23, 0.94) if state in ["hover", "pressed"] else Color(0.03, 0.035, 0.05, 0.88)
			look.set_corner_radius_all(4)
			look.set_content_margin_all(8)
			b.add_theme_stylebox_override(state, look)
		b.pressed.connect(func() -> void: _picked.emit(i))
		_choices.add_child(b)
	var mouse := Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for b: Button in _choices.get_children():
		if not b.disabled:
			b.grab_focus()
			break
	var got: int
	if auto:
		await get_tree().process_frame
		got = picks.pop_front() if not picks.is_empty() else 0
		assert(got < options.size() and got not in closed)
	else:
		got = await _picked
	heard.append(options[got])
	Input.mouse_mode = mouse
	_clear()
	hush()
	return got


## A name typed by the player; `otherwise` when the field stays empty.
func ask(question: String, otherwise: String, limit: int) -> String:
	busy = true
	var label := Label.new()
	label.text = question
	label.add_theme_font_size_override("font_size", 22)
	var field := LineEdit.new()
	field.max_length = limit
	field.placeholder_text = otherwise
	field.add_theme_font_size_override("font_size", 26)
	field.text_submitted.connect(func(_t: String) -> void: _picked.emit(0))
	var done := Button.new()
	done.text = "Name it"
	done.add_theme_font_size_override("font_size", 20)
	done.pressed.connect(func() -> void: _picked.emit(0))
	for c: Control in [label, field, done]:
		_choices.add_child(c)
	var mouse := Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	field.grab_focus()
	if auto:
		await get_tree().process_frame
		field.text = typed
	else:
		await _picked
	Input.mouse_mode = mouse
	var out := SaveGame.clean(field.text, otherwise, limit)
	_clear()
	return out


func _clear() -> void:
	busy = false
	for c in _choices.get_children():
		_choices.remove_child(c)
		c.queue_free()


func hint(text := "") -> void:
	_hint.text = text


## Black screen: 1 is black, 0 is clear.
func fade(to: float, seconds := 0.8) -> void:
	if auto:
		seconds = 0.02
	var tween := create_tween()
	tween.tween_property(_black, "modulate:a", to, seconds)
	await tween.finished


## Large text in the middle of the screen, for a moment.
func caption(text: String, seconds := 2.6) -> void:
	_caption.text = text
	await get_tree().create_timer(0.02 if auto else seconds).timeout
	_caption.text = ""
