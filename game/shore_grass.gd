extends MultiMeshInstance3D
## Scatters grass on the dunes around the arena, where nobody fights.

const TUFT := preload("res://assets/shore/grass.glb")
const TUFTS := 1500

@export var ground: Node3D
@export var material: Material


func _ready() -> void:
	var source := TUFT.instantiate()
	var tuft: Mesh = (source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	source.free()
	var land := (ground.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.generate_triangle_mesh()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var spots: Array[Transform3D] = []
	while spots.size() < TUFTS:
		var p := Vector3(rng.randf_range(-34, 34), 20, rng.randf_range(-14, 34))
		var edge := maxf(absf(p.x), p.z)
		if edge < 16.5 or rng.randf() > (edge - 15.0) / 8.0:
			continue
		var hit := land.intersect_ray(p, Vector3.DOWN)
		var at := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.5)), hit.position)
		spots.append(at)
		for i in 3:  # grass grows in clumps
			spots.append(at.translated(Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.5, 0.5))))
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # grass never moves; set before the mesh
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = tuft
	multimesh.instance_count = spots.size()
	for i in spots.size():
		multimesh.set_instance_transform(i, spots[i])
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
