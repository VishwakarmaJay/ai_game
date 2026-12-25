class_name Hud
extends CanvasLayer

var _health := ProgressBar.new()
var _hint := Label.new()
var _made := Label.new()
var _slots: Array[Dictionary] = []


func _ready() -> void:
	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 16)
	add_child(root)

	var top := VBoxContainer.new()
	top.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_made.modulate.a = 0.7
	top.add_child(_hint)
	top.add_child(_made)
	root.add_child(top)

	var bottom := VBoxContainer.new()
	bottom.size_flags_vertical = Control.SIZE_SHRINK_END
	bottom.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root.add_child(bottom)
	_health.custom_minimum_size = Vector2(0, 14)
	_health.show_percentage = false
	_health.modulate = Color(1.0, 0.45, 0.4)
	bottom.add_child(_health)
	var row := HBoxContainer.new()
	bottom.add_child(row)
	for i in 4:
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(170, 58)
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = 1.0
		bar.size_flags_vertical = Control.SIZE_FILL
		bar.modulate.a = 0.6
		var text := Label.new()
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		text.clip_text = true
		panel.add_child(bar)
		panel.add_child(text)
		row.add_child(panel)
		_slots.append({bar = bar, text = text})

	var cross := Label.new()
	cross.text = "+"
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.modulate.a = 0.6
	add_child(cross)


func show_state(player: Player, hint: String, made: int) -> void:
	_health.value = player.health
	_hint.text = hint
	_made.visible = made >= 0
	_made.text = "Level %d %s     Different skills made: %d" % [player.level, "Mage + Swordsman" if player.level >= Skill.JOIN_LEVEL else player.cls, made]
	for i in 4:
		var skill := player.skills.slots[i]
		var text: Label = _slots[i].text
		var bar: ProgressBar = _slots[i].bar
		bar.value = 0.0
		if skill == null:
			text.text = "%d\nempty" % (i + 1)
			text.modulate = Color(1, 1, 1, 0.5)
		elif not skill.usable(player.cls, player.level):
			text.text = "%d  %s\ncannot use now" % [i + 1, skill.title]
			text.modulate = Color(1, 1, 1, 0.5)
		else:
			var wait := player.skills.cooldown_left(i)
			text.text = "%d\n%s" % [i + 1, skill.title]
			text.modulate = skill.colour().lightened(0.35)
			bar.value = wait / skill.stats(player.level).cooldown
