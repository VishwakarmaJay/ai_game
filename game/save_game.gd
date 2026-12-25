class_name SaveGame
extends RefCounted
## One checkpoint save. `now` is the running story; null in the training arena and in tests.

const SCENES := 7  ## 1A to 1G; scene 7 means chapter 1 is finished
const FROM_FIRST := [0, 1, 2, 4, 7]  ## saves of version 1 had four scenes: where each of them goes on now
const NAME_LIMIT := 16

static var path := "user://story.json"
static var now: SaveGame = null

var player_name := "Wren"
var avatar := Avatar.new()
var cls := "Swordsman"
var price: StringName = &""  ## the element of the first memory paid
var slots: Array[Skill] = [null, null, null, null]
var scene := 0


func level() -> int:
	return 5 if scene >= SCENES else 1


func store() -> void:
	var list := []
	for s in slots:
		list.append(null if s == null else {forms = s.forms, essence = s.essence, twist = s.twist, drawback = s.drawback, title = s.title})
	var file := FileAccess.open(path + ".new", FileAccess.WRITE)
	if file == null:
		push_warning("cannot save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({version = 2, name = player_name, avatar = avatar.write(), cls = cls, price = price, slots = list, scene = scene}))
	var bad := file.get_error()
	file.close()
	if bad == OK:  # the old save is replaced only by a complete new one
		DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".new"), ProjectSettings.globalize_path(path))


## null when there is no save, or it cannot be used.
static func read() -> SaveGame:
	if not FileAccess.file_exists(path):
		return null
	var reader := JSON.new()
	if reader.parse(FileAccess.get_file_as_string(path)) != OK or not reader.data is Dictionary:
		return null
	var d: Dictionary = reader.data
	if d.get("version") not in [1.0, 2.0] or not d.get("scene") is float:
		return null
	var s := SaveGame.new()
	s.player_name = clean(str(d.get("name", "")), s.player_name)
	s.avatar = Avatar.read(d.get("avatar"))
	s.cls = "Mage" if d.get("cls") is String and d.cls == "Mage" else "Swordsman"
	s.price = StringName(d.price) if d.get("price") is String and Skill.ESSENCES.has(StringName(d.price)) else &""
	s.scene = clampi(int(d.scene), 0, SCENES) if d.version == 2.0 else FROM_FIRST[clampi(int(d.scene), 0, 4)]
	if d.get("slots") is Array:
		for i in mini(4, d.slots.size()):
			s.slots[i] = _skill(d.slots[i])
	return s


static func _skill(d: Variant) -> Skill:
	if not d is Dictionary or not d.get("forms") is Array or d.forms.is_empty() or d.forms.size() > 2:
		return null
	for f: Variant in d.forms:
		if not f is String or not Skill.FORMS.has(StringName(f)):
			return null
	for part: Array in [["essence", Skill.ESSENCES], ["twist", Skill.TWISTS], ["drawback", Skill.DRAWBACKS]]:
		if not d.get(part[0]) is String or not part[1].has(StringName(d[part[0]])):
			return null
	return Skill.make(d.forms.map(func(f: String) -> StringName: return StringName(f)), StringName(d.essence), StringName(d.twist), StringName(d.drawback), clean(str(d.get("title", "")), "", 24))


static func clean(text: String, otherwise: String, limit := NAME_LIMIT) -> String:
	var out := text.strip_escapes().strip_edges().left(limit)
	return out if out else otherwise
