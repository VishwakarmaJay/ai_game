class_name Room
extends Node3D
## Gives an imported room its materials. The models store only names; the pictures are those of the shore.

const WOOD := preload("res://assets/shore/rowboat_Diffuse.webp")
const WOOD_N := preload("res://assets/shore/rowboat_nor_gl.webp")
const GRAIN := preload("res://assets/shore/sand_colour.jpg")
const GRAIN_N := preload("res://assets/shore/sand_normal.jpg")

@export var sky_colour := Color(0.28, 0.32, 0.5)  ## seen through the windows
@export var sky_strength := 1.0

static var _made := {}


func _ready() -> void:
	dress(self)
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			if mesh.mesh.surface_get_material(i) and mesh.mesh.surface_get_material(i).resource_name == "sky":
				var mat := StandardMaterial3D.new()
				mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mat.albedo_color = sky_colour * sky_strength
				mesh.set_surface_override_material(i, mat)


static func dress(root: Node) -> void:
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var from := mesh.mesh.surface_get_material(i)
			if from and _look(from.resource_name):
				mesh.set_surface_override_material(i, _look(from.resource_name))


static func plaster() -> StandardMaterial3D:
	return _look("plaster")


static func _look(called: String) -> StandardMaterial3D:
	if _made.has(called):
		return _made[called]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.9
	match called:
		"wood":
			m.albedo_texture = WOOD
			m.albedo_color = Color(0.95, 0.74, 0.55)
			m.normal_enabled = true
			m.normal_texture = WOOD_N
			m.roughness = 0.75
		"stone", "plaster", "soot":
			m.albedo_texture = GRAIN
			m.albedo_color = {"stone": Color(1.15, 1.13, 1.12), "plaster": Color(1.3, 1.2, 1.05), "soot": Color(0.12, 0.11, 0.11)}[called]
			m.normal_enabled = true
			m.normal_texture = GRAIN_N
			m.normal_scale = 1.6
		"iron":
			m.albedo_color = Color(0.1, 0.1, 0.11)
			m.metallic = 0.7
			m.roughness = 0.5
		"clay":
			m.albedo_color = Color(0.55, 0.36, 0.25)
			m.roughness = 0.6
		"linen", "paper", "blanket", "blanket2", "banner":
			m.albedo_color = {"linen": Color(0.74, 0.7, 0.6), "paper": Color(0.86, 0.79, 0.62), "blanket": Color(0.34, 0.16, 0.13), "blanket2": Color(0.17, 0.24, 0.32), "banner": Color(0.32, 0.035, 0.04)}[called]
			m.normal_enabled = called != "paper"
			m.normal_texture = GRAIN_N
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"cobble":
			m.albedo_texture = preload("res://assets/shore/shingle_colour.jpg")
			m.albedo_color = Color(0.62, 0.62, 0.66)
			m.normal_enabled = true
			m.normal_texture = preload("res://assets/shore/shingle_normal.jpg")
			m.roughness = 0.62
		"bronze":
			m.albedo_color = Color(0.36, 0.25, 0.13)
			m.metallic = 0.8
			m.roughness = 0.45
		"soup":
			m.albedo_color = Color(0.5, 0.27, 0.1)
			m.roughness = 0.2
		"ink":
			m.albedo_color = Color(0.09, 0.05, 0.04)
		"wax":
			m.albedo_color = Color(0.85, 0.78, 0.6)
			m.emission_enabled = true
			m.emission = Color(0.35, 0.18, 0.06)
		"flame", "glow":
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(3.0, 1.6, 0.6) if called == "flame" else Color(1.5, 0.75, 0.3)
		_:
			return null
	_made[called] = m
	return m


## Static, so the pictures would outlive the scene.
static func forget() -> void:
	_made.clear()
