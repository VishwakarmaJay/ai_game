class_name Skill
extends RefCounted
## One crafted skill, and the crafting maths. No nodes, so tests can call it directly.
## Numbers come from design/features/skill-crafting/design.md.

const WEAPON_DAMAGE := 20.0
const MIN_POWER := 5
const JOIN_COST := 10
const JOIN_LEVEL := 50
const JOINED_STEP := 0.65  ## each half of a joined skill hits for this share

## hits = total damage of one full cast on one target, in units of the skill's damage.
const FORMS := {
	&"slash": {name = "Slash", cls = "Swordsman", cost = 0, cooldown = 1.6, hits = 1.0, text = "Cut everything in front of you"},
	&"dash": {name = "Dash", cls = "Swordsman", cost = 5, cooldown = 3.0, hits = 1.0, text = "Rush through enemies"},
	&"flurry": {name = "Flurry", cls = "Swordsman", cost = 3, cooldown = 3.5, hits = 1.4, text = "Four fast cuts, close and narrow"},
	&"bolt": {name = "Bolt", cls = "Mage", cost = 0, cooldown = 1.6, hits = 1.0, text = "Throw a bolt"},
	&"burst": {name = "Burst", cls = "Mage", cost = 8, cooldown = 5.0, hits = 1.2, text = "Blast an area"},
	&"beam": {name = "Beam", cls = "Mage", cost = 5, cooldown = 5.0, hits = 1.5, text = "Hold a line of power"},
}
const ESSENCES := {
	&"fire": {name = "Fire", cost = 5, colour = Color(1.0, 0.42, 0.1), text = "burns for 3 seconds"},
	&"frost": {name = "Frost", cost = 5, colour = Color(0.35, 0.8, 1.0), text = "freezes, then slows"},
	&"storm": {name = "Storm", cost = 5, colour = Color(0.75, 0.5, 1.0), text = "jumps to a second enemy and charges both"},
}
const TWISTS := {
	&"": {name = "None", cost = 0, text = ""},
	&"split": {name = "Split", cost = 10, text = "becomes three weaker copies"},
	&"linger": {name = "Linger", cost = 10, text = "leaves a dangerous area behind"},
	&"repeat": {name = "Repeat", cost = 10, text = "happens again after a moment"},
}
const DRAWBACKS := {
	&"": {name = "None", cost = 0, text = ""},
	&"patience": {name = "Patience", cost = -10, text = "long cooldown"},
	&"breath": {name = "Breath", cost = -10, text = "a wind-up before it fires"},
}

var title := ""
var forms: Array[StringName] = [&"slash"]  ## two entries = a joined skill
var essence: StringName = &"fire"
var twist: StringName = &""
var drawback: StringName = &""


static func make(p_forms: Array, p_essence: StringName, p_twist: StringName = &"", p_drawback: StringName = &"", p_title := "") -> Skill:
	var s := Skill.new()
	s.forms.assign(p_forms)
	s.essence = p_essence
	s.twist = p_twist
	s.drawback = p_drawback
	s.title = p_title if p_title != "" else s.suggested_title()
	return s


static func budget(level: int) -> int:
	return 20 + level


## At level 50 the second oath opens the other class.
static func form_choices(cls: String, level: int) -> Array:
	var out := []
	for id: StringName in FORMS:
		if FORMS[id].cls == cls or level >= JOIN_LEVEL:
			out.append([id])
	if level >= JOIN_LEVEL:
		out.append([&"dash", &"burst"])
	return out


static func forms_name(p_forms: Array) -> String:
	return " + ".join(p_forms.map(func(id: StringName) -> String: return FORMS[id].name))


static func forms_cost(p_forms: Array) -> int:
	var cost := JOIN_COST if p_forms.size() > 1 else 0
	for id: StringName in p_forms:
		cost += FORMS[id].cost
	return cost


func colour() -> Color:
	return ESSENCES[essence].colour


## power, damage (one full-strength hit), cooldown, windup, and error ("" when the skill is legal).
func stats(level: int) -> Dictionary:
	var parts := {}
	var cooldown := 0.0
	for id in forms:
		parts[FORMS[id].name] = FORMS[id].cost
		cooldown = maxf(cooldown, FORMS[id].cooldown)
	if forms.size() > 1:
		parts["Joining"] = JOIN_COST
	parts[ESSENCES[essence].name] = ESSENCES[essence].cost
	if twist != &"":
		parts[TWISTS[twist].name] = TWISTS[twist].cost
	if drawback != &"":
		parts[DRAWBACKS[drawback].name] = DRAWBACKS[drawback].cost
	var power := budget(level)
	var dearest := ""
	for part: String in parts:
		power -= parts[part]
		if dearest == "" or parts[part] > parts[dearest]:
			dearest = part
	var error := ""
	if power < MIN_POWER:
		error = "Needs %d more points. Dearest part: %s (%d). Drop a part or add a drawback." % [MIN_POWER - power, dearest, parts[dearest]]
	return {
		power = power,
		damage = WEAPON_DAMAGE * power / 20.0,
		cooldown = cooldown * (2.5 if drawback == &"patience" else 1.0),
		windup = 0.8 if drawback == &"breath" else 0.0,
		error = error,
	}


func usable(cls: String, level: int) -> bool:
	return forms in form_choices(cls, level) and stats(level).error == ""


func suggested_title() -> String:
	var ending: String = {&"": "", &"split": " Fan", &"linger": " Road", &"repeat": " Echo"}[twist]
	return ESSENCES[essence].name + " " + " ".join(forms.map(func(id: StringName) -> String: return FORMS[id].name)) + ending


func describe() -> String:
	var text: String = ", then ".join(forms.map(func(id: StringName) -> String: return FORMS[id].text))
	text += ". %s %s." % [ESSENCES[essence].name, ESSENCES[essence].text]
	if twist != &"":
		text += " It %s." % TWISTS[twist].text
	if drawback != &"":
		text += " Drawback: %s." % DRAWBACKS[drawback].text
	return text
