class_name Avatar
extends RefCounted
## How the player looks: body, face, hair and hair colour. The clothes belong to the class, not to this.

const BODIES := ["Man", "Woman"]
const FACES := 3
const HAIRS := ["Short", "Long", "Tied back", "Curls"]
const COLOURS: Array[Color] = [Color(0.11, 0.075, 0.055), Color(0.02, 0.018, 0.018), Color(0.4, 0.19, 0.07), Color(0.75, 0.5, 0.24), Color(0.62, 0.62, 0.62)]
const SKINS := [
	[preload("res://assets/skins/man_0.webp"), preload("res://assets/skins/man_1.webp"), preload("res://assets/skins/man_2.webp")],
	[preload("res://assets/skins/woman_0.webp"), preload("res://assets/skins/woman_1.webp"), preload("res://assets/skins/woman_2.webp")],
]

var body := 0
var face := 0
var hair := 0
var colour := 0


## Reads a saved avatar. Anything out of range becomes the first choice.
static func read(from: Variant) -> Avatar:
	var a := Avatar.new()
	if from is Dictionary:
		a.body = _pick(from.get("body"), BODIES.size())
		a.face = _pick(from.get("face"), FACES)
		a.hair = _pick(from.get("hair"), HAIRS.size())
		a.colour = _pick(from.get("colour"), COLOURS.size())
	return a


static func _pick(value: Variant, count: int) -> int:
	return int(value) if (value is float or value is int) and value >= 0 and value < count else 0


func write() -> Dictionary:
	return {body = body, face = face, hair = hair, colour = colour}


func apply(human: Human) -> void:
	for mesh: MeshInstance3D in human.meshes():
		if mesh.name.begins_with("SK_Hair"):
			mesh.visible = mesh.name == "SK_Hair%d" % hair
		for k in mesh.get_blend_shape_count():
			mesh.set_blend_shape_value(k, 1.0 if k + 1 == face else 0.0)
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if mat == null or not (mat.resource_name == "skin" or mat.resource_name.begins_with("hair_")):
				continue
			# Use the copy that is there: a copy freed in the frame it was made upsets the renderer.
			var mine := mesh.get_surface_override_material(i) as BaseMaterial3D
			mat = mine if mine else mat.duplicate()
			if mat.resource_name == "skin":
				mat.albedo_texture = SKINS[body][face]
			else:
				mat.albedo_color = COLOURS[colour]
			mesh.set_surface_override_material(i, mat)
