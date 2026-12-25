class_name Reaction
extends RefCounted
## What happens when an element hits an enemy that already carries one. Order never matters.
## bonus and splash are shares of the skill's full damage, so slow and fast forms gain the same.
## Rules and reasons: design/features/skill-crafting/design.md.

const SAME_GAP := 1.0  ## seconds between two hits of one element, so one Flurry cannot react with itself
const MEMORY := 4.0  ## how long the two elements of a reaction wait for the third
const LIST := {
	&"overload": {name = "Overload", parts = [&"fire", &"storm"], bonus = 0.75, splash = 0.5, reach = 3.0, text = "explodes"},
	&"steam": {name = "Steam", parts = [&"fire", &"frost"], bonus = 0.3, splash = 0.15, reach = 3.5, stun = 1.5, text = "stuns everyone near"},
	&"shatter": {name = "Shatter", parts = [&"frost", &"storm"], bonus = 0.4, splash = 0.2, reach = 2.5, brittle = 5.0, text = "target takes 30% more damage"},
	&"blaze": {name = "Blaze", parts = [&"fire", &"fire"], bonus = 0.0, splash = 0.0, reach = 3.0, burn = 0.8, text = "burns hotter and spreads"},
	&"deep_freeze": {name = "Deep Freeze", parts = [&"frost", &"frost"], bonus = 0.1, splash = 0.0, reach = 0.0, freeze = 2.0, text = "a longer freeze"},
	&"thunder": {name = "Thunderstrike", parts = [&"storm", &"storm"], bonus = 0.4, splash = 0.0, reach = 0.0, stun = 0.8, text = "strikes and stuns"},
	&"cataclysm": {name = "Cataclysm", parts = [&"fire", &"frost", &"storm"], bonus = 1.5, splash = 0.75, reach = 4.5, stun = 1.0, text = "the biggest blast"},
}
const BRITTLE := 1.3  ## damage factor on a shattered target


static func of(parts: Array) -> StringName:
	var wanted := parts.duplicate()
	wanted.sort()
	for id: StringName in LIST:
		var have: Array = LIST[id].parts.duplicate()
		have.sort()
		if have == wanted:
			return id
	return &""


## "Fire + Storm = Overload (explodes)" for each mix this element can start.
static func hints(essence: StringName) -> String:
	var out := PackedStringArray()
	for other: StringName in Skill.ESSENCES:
		out.append("+ %s = %s" % [Skill.ESSENCES[other].name, LIST[of([essence, other])].name])
	return "%s %s     All three = %s" % [Skill.ESSENCES[essence].name, "     ".join(out), LIST[&"cataclysm"].name]
