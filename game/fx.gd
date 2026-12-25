class_name Fx
extends RefCounted
## Placeholder effects: one flat colour per essence, one shape per form.


static func material(colour: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = colour
	return m


## Adds a mesh that fades out over `life` seconds, then frees itself.
static func flash(parent: Node, mesh: Mesh, at: Transform3D, colour: Color, life := 0.3, alpha := 0.7) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var mat := material(Color(colour, alpha))
	node.material_override = mat
	parent.add_child(node)
	node.global_transform = at
	var tween := node.create_tween()
	tween.tween_property(mat, "albedo_color:a", 0.0, life).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(node.queue_free)
	return node


static func looking(at: Vector3, dir: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(dir, Vector3.UP), at)


static func sphere(radius: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	return m


static func disc(radius: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = radius
	m.bottom_radius = radius
	m.height = 0.05
	return m


## A flat pie slice that points along -Z.
static func sector(radius: float, degrees: float) -> ArrayMesh:
	var points := PackedVector3Array()
	var steps := 16
	var half := deg_to_rad(degrees) / 2.0
	for i in steps:
		var a := lerpf(-half, half, float(i) / steps)
		var b := lerpf(-half, half, float(i + 1) / steps)
		points.append_array([Vector3.ZERO, Vector3(sin(a), 0, -cos(a)) * radius, Vector3(sin(b), 0, -cos(b)) * radius])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m


static func line(parent: Node, from: Vector3, to: Vector3, width: float, colour: Color, life := 0.3, alpha := 0.7, height := 0.0) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = Vector3(width, height if height > 0.0 else width, maxf(from.distance_to(to), 0.05))
	var dir := (to - from).normalized() if from.distance_to(to) > 0.05 else Vector3.FORWARD
	return flash(parent, box, looking((from + to) / 2.0, dir), colour, life, alpha)


static func number(parent: Node, at: Vector3, amount: float, colour: Color) -> void:
	var label := Label3D.new()
	label.text = str(maxi(1, roundi(amount)))
	label.modulate = colour.lightened(0.4)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 64
	label.outline_size = 16
	label.pixel_size = 0.008
	label.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(label)
	label.global_position = at + Vector3(randf_range(-0.4, 0.4), 0, 0)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y + 1.0, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	tween.tween_callback(label.queue_free)
