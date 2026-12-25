class_name CraftScreen
extends CanvasLayer
## Pick parts, see the result, name it, put it in a slot. The game is paused while it is open.

signal crafted(skill: Skill)
signal closed

const TEST_LEVELS := [1, 10, 25, 50]

var player: Player
var draft := Skill.make([&"slash"], &"fire")

var _rows := {}
var _name := LineEdit.new()
var _preview := RichTextLabel.new()
var _power := ProgressBar.new()
var _slot_buttons: Array[Button] = []
var _auto_name := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	visible = false
	var back := ColorRect.new()
	back.color = Color(0.05, 0.06, 0.09, 0.88)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	margin.add_child(box)

	var title := Label.new()
	title.text = "Make a skill"
	title.add_theme_font_size_override("font_size", 26)
	box.add_child(title)
	for row: String in ["Class", "Level (test)", "Form", "Essence", "Twist", "Drawback"]:
		var line := HBoxContainer.new()
		var label := Label.new()
		label.text = row
		label.custom_minimum_size.x = 110
		line.add_child(label)
		var buttons := HFlowContainer.new()
		buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(buttons)
		box.add_child(line)
		_rows[row] = buttons

	_power.max_value = 70
	_power.show_percentage = false
	_power.custom_minimum_size.y = 12
	box.add_child(_power)
	_preview.bbcode_enabled = true
	_preview.fit_content = true
	_preview.custom_minimum_size.y = 84
	box.add_child(_preview)

	var naming := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = "Name it"
	name_label.custom_minimum_size.x = 110
	naming.add_child(name_label)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.max_length = 24
	_name.text_changed.connect(func(t: String) -> void: _auto_name = t.strip_edges() == "")
	naming.add_child(_name)
	box.add_child(naming)

	var slots := HBoxContainer.new()
	var slot_label := Label.new()
	slot_label.text = "Put in slot"
	slot_label.custom_minimum_size.x = 110
	slots.add_child(slot_label)
	for i in 4:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.pressed.connect(put_in_slot.bind(i))
		slots.add_child(b)
		_slot_buttons.append(b)
	box.add_child(slots)
	var done := Button.new()
	done.text = "Back to the arena (Esc)"
	done.pressed.connect(close)
	box.add_child(done)


## In the story the class and the level are not a choice.
func for_story() -> void:
	for row: String in ["Class", "Level (test)"]:
		_rows[row].get_parent().visible = false


func open() -> void:
	get_tree().paused = true
	visible = true
	_refresh()
	(_rows["Form"].get_child(0) as Button).grab_focus()


func close() -> void:
	visible = false
	get_tree().paused = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func put_in_slot(i: int) -> void:
	if not draft.usable(player.cls, player.level):
		return
	var title := draft.suggested_title() if _auto_name else _name.text.strip_edges()
	var skill := Skill.make(draft.forms, draft.essence, draft.twist, draft.drawback, title)
	player.skills.slots[i] = skill
	player.skills.ready_at[i] = 0.0
	crafted.emit(skill)
	_auto_name = true
	_refresh()


func _refresh() -> void:
	var choices := Skill.form_choices(player.cls, player.level)
	if draft.forms not in choices:
		draft.forms.assign(choices[0])
	var both := player.level >= Skill.JOIN_LEVEL
	_fill("Class", ["Swordsman", "Mage"], func(c: String) -> String: return c,
		func(c: String) -> bool: return both or player.cls == c, func(c: String) -> void: player.cls = c)
	_fill("Level (test)", TEST_LEVELS, func(l: int) -> String: return "%d%s" % [l, " (dual class)" if l >= Skill.JOIN_LEVEL else ""],
		func(l: int) -> bool: return player.level == l, func(l: int) -> void: player.level = l)
	_fill("Form", choices, func(f: Array) -> String: return "%s (%d)" % [Skill.forms_name(f), Skill.forms_cost(f)],
		func(f: Array) -> bool: return draft.forms == Array(f, TYPE_STRING_NAME, &"", null), func(f: Array) -> void: draft.forms.assign(f))
	_fill("Essence", Skill.ESSENCES.keys(), func(e: StringName) -> String: return "%s (%d)" % [Skill.ESSENCES[e].name, Skill.ESSENCES[e].cost],
		func(e: StringName) -> bool: return draft.essence == e, func(e: StringName) -> void: draft.essence = e)
	_fill("Twist", Skill.TWISTS.keys(), func(t: StringName) -> String: return "%s (%d)" % [Skill.TWISTS[t].name, Skill.TWISTS[t].cost] if t else "None",
		func(t: StringName) -> bool: return draft.twist == t, func(t: StringName) -> void: draft.twist = t)
	_fill("Drawback", Skill.DRAWBACKS.keys(), func(d: StringName) -> String: return "%s (gives %d)" % [Skill.DRAWBACKS[d].name, -Skill.DRAWBACKS[d].cost] if d else "None",
		func(d: StringName) -> bool: return draft.drawback == d, func(d: StringName) -> void: draft.drawback = d)

	var s := draft.stats(player.level)
	_power.value = maxi(0, s.power)
	_power.modulate = draft.colour() if s.error == "" else Color(0.6, 0.6, 0.6)
	var text := "%s\nPower left: %d of %d" % [draft.describe(), s.power, Skill.budget(player.level)]
	if s.error == "":
		text += "     Damage: %d     Cooldown: %.1f s     A plain attack: %d" % [roundi(s.damage), s.cooldown, roundi(player.basic_damage())]
	else:
		text += "\n[color=#ff8080]%s[/color]" % s.error
	text += "\n[color=#9fb4cc]%s[/color]" % Reaction.hints(draft.essence)
	_preview.text = text
	if _auto_name:
		_name.text = ""
	_name.placeholder_text = draft.suggested_title()
	for i in 4:
		var old := player.skills.slots[i]
		_slot_buttons[i].text = "%d: %s" % [i + 1, old.title if old else "empty"]
		_slot_buttons[i].disabled = s.error != ""


## Rebuilds one row of choice buttons, and keeps the focus where it was.
func _fill(row: String, values: Array, label: Callable, chosen: Callable, pick: Callable) -> void:
	var box: Container = _rows[row]
	var focus := -1
	for b: Button in box.get_children():
		if b.has_focus():
			focus = b.get_index()
	for b in box.get_children():
		box.remove_child(b)
		b.queue_free()
	for v: Variant in values:
		var b := Button.new()
		b.text = label.call(v)
		b.toggle_mode = true
		b.button_pressed = chosen.call(v)
		if b.button_pressed:
			b.modulate = Color(1.0, 0.82, 0.35)
		b.pressed.connect(func() -> void:
			pick.call(v)
			_refresh())
		box.add_child(b)
	if focus >= 0:
		(box.get_child(mini(focus, box.get_child_count() - 1)) as Button).grab_focus()
