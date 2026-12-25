extends Node3D
## Gives the imported ground mesh its blended shingle and sand material.

@export var ground_material: Material


func _ready() -> void:
	Room.dress($HouseFront)
	for mesh: MeshInstance3D in $Ground.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = ground_material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
