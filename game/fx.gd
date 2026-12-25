class_name Fx
extends RefCounted
## The look of the skills. One colour set and one texture per essence, one shape per form.
## Everything here is a picture: it never decides a hit, and it frees itself.

const FIRE := &"fire"
const FROST := &"frost"
const STORM := &"storm"
const LOOKS := {
	FIRE: [Color(1.0, 0.78, 0.32), Color(1.0, 0.3, 0.04), Color(0.45, 0.03, 0.0), 0],
	FROST: [Color(0.88, 0.98, 1.0), Color(0.28, 0.7, 1.0), Color(0.03, 0.16, 0.5), 1],
	STORM: [Color(1.0, 0.92, 1.0), Color(0.62, 0.35, 1.0), Color(0.16, 0.06, 0.6), 2],
	&"": [Color(0.95, 0.97, 1.0), Color(0.6, 0.66, 0.8), Color(0.14, 0.16, 0.24), 3],
}
const ICE_SHARD := preload("res://assets/fx/ice_shard.glb")
const ICE_CLUSTER := preload("res://assets/fx/ice_cluster.glb")
const SHADERS := {
	&"arc": preload("res://fx/arc.gdshader"), &"beam": preload("res://fx/beam.gdshader"), &"shell": preload("res://fx/shell.gdshader"),
	&"ground": preload("res://fx/ground.gdshader"), &"puff": preload("res://fx/puff.gdshader"),
}

static var _made := {}  ## noise, particle settings and meshes, made once
static var _rng := RandomNumberGenerator.new()  ## own dice, so pictures never change the fight


# --- one call per form ---

## A cut that sweeps across `degrees`. `turn` 1 or -1 is the direction, `tilt` rolls the blade.
static func arc(parent: Node, at: Transform3D, radius: float, degrees: float, essence: StringName, life := 0.32, turn := 1, tilt := 0.25) -> void:
	var node := _shape(parent, _sector(radius, degrees), at * Transform3D(Basis(Vector3.BACK, tilt * turn).scaled_local(Vector3(turn, 1, 1)), Vector3.ZERO), &"arc", essence)
	var tween := node.create_tween()
	tween.tween_property(node.material_override, "shader_parameter/progress", 1.0, life)
	tween.tween_callback(node.queue_free)
	if essence:
		spray(parent, at.origin - at.basis.z * radius * 0.75, essence, &"spark", 12, 0.7)


## The rush: a tube of force along the path, and marks that stay a moment.
static func dash(parent: Node, from: Vector3, to: Vector3, essence: StringName) -> void:
	var up := Vector3.UP * 0.9
	_fade(_tube(parent, from + up, to + up, 0.75, essence, 0.0), 0.4)
	_fade(_tube(parent, from + up, to + up, 0.12, essence, 1.0), 0.22)
	_fade(ground(parent, from, to, 0.6, essence), 0.9)
	for i in 4:
		spray(parent, from.lerp(to, (i + 0.5) / 4.0) + up, essence, &"spark", 8, 0.7)
	if essence == STORM:
		lightning(parent, from + up, to + up)
	light(parent, to + up, essence, 3.0, 0.3)


## Returned so the caller can keep moving it with the player. Frees itself after `life`.
static func beam(parent: Node, from: Vector3, to: Vector3, essence: StringName, life: float) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.global_transform = looking(from, (to - from).normalized())
	var far := Vector3.FORWARD * from.distance_to(to)
	for part: Array in [[0.42, 0.0], [0.13, 1.0]]:
		var tube := _tube(node, Vector3.ZERO, far, part[0], essence, part[1], true)
		var tween := tube.create_tween()
		tween.tween_property(tube, "scale", tube.scale, 0.08).from(Vector3(0.05, 1, 0.05))
		tween.tween_property(tube.material_override, "shader_parameter/fade", 0.0, 0.15).set_delay(maxf(life - 0.2, 0.05))
	for z: float in [0.0, 1.0]:
		var spot := emitter(node, essence, &"mist" if essence == FROST else &"spark", 0.25)
		spot.position = far * z
	light(node, from, essence, 3.5, life)
	light(node, to, essence, 3.5, life)
	node.create_tween().tween_callback(release.bind(node)).set_delay(life)
	return node


## The flying part of a bolt. The caller moves it, then calls release().
static func bolt(parent: Node, at: Vector3, dir: Vector3, essence: StringName) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.global_transform = looking(at, dir)
	node.reset_physics_interpolation()
	if essence == FROST:
		_ice(node, ICE_SHARD, Transform3D())
	else:
		var ball := _shape(node, _sphere(0.3 if essence else 0.15), node.global_transform, &"shell", essence)
		ball.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	if essence:
		emitter(node, essence, &"flame" if essence == FIRE else &"mist" if essence == FROST else &"spark", 0.12)
		var glow := OmniLight3D.new()
		glow.light_color = LOOKS[essence][1]
		glow.light_energy = 2.0
		glow.omni_range = 5.0
		node.add_child(glow)
	return node


static func warning(parent: Node, centre: Vector3, radius: float, essence: StringName, time: float) -> void:
	var node := ground(parent, centre, centre, radius, essence, true)
	var tween := node.create_tween()
	tween.tween_property(node.material_override, "shader_parameter/progress", 1.0, time)
	tween.tween_property(node.material_override, "shader_parameter/fade", 0.0, 0.08)
	tween.tween_callback(node.queue_free)


## `thin` = the caster stands inside, so the blast must not hide them.
static func blast(parent: Node, centre: Vector3, radius: float, essence: StringName, thin := false) -> void:
	_fade(ground(parent, centre, centre, radius, essence), 1.4)
	light(parent, centre + Vector3.UP, essence, 7.0, 0.45, radius * 3.5)
	spray(parent, centre + Vector3.UP * 0.3, essence, &"spark", 40, 1.6)
	match essence:
		FROST:
			for i in 7:
				var a := i * TAU / 6.0
				var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 6 else radius * 0.62)
				if thin and i == 6:
					continue
				ice(parent, centre + out, 1.5 if i == 6 else _rng.randf_range(0.7, 1.05), 0.75, i * 0.012)
			spray(parent, centre + Vector3.UP * 0.4, essence, &"mist", 24, 1.6)
		STORM:
			for i in 5:
				var a := i * TAU / 4.0 + 0.5
				var out := Vector3(cos(a), 0, sin(a)) * (0.0 if i == 4 else radius * 0.7)
				lightning(parent, centre + out + Vector3(_rng.randf_range(-1, 1), 9, _rng.randf_range(-1, 1)), centre + out, 0.1 if i == 4 else 0.05)
			_shell(parent, centre, radius * 0.8, essence, 0.3, 0.2 if thin else 1.0)
		_:
			_shell(parent, centre + Vector3.UP * 0.3, radius * 0.9, essence, 0.5, 0.2 if thin else 1.0)
			if thin:
				for i in 8:  # a ring of flames around the caster
					spray(parent, centre + Vector3(cos(i * TAU / 8.0), 0.1, sin(i * TAU / 8.0)) * radius * 0.85, essence, &"flame", 4, 1.0)
			else:
				_shell(parent, centre + Vector3.UP * 0.3, radius * 0.6, essence, 0.38)
				spray(parent, centre + Vector3.UP * 0.4, essence, &"flame", 26, 1.7)


## The dangerous area left by Linger. Frees itself after `life`.
static func area(parent: Node, from: Vector3, to: Vector3, radius: float, essence: StringName, life: float) -> Node3D:
	var node := ground(parent, from, to, radius, essence)
	node.material_override.set_shader_parameter("fade", 0.0)
	var tween := node.create_tween()
	tween.tween_property(node.material_override, "shader_parameter/fade", 1.0, 0.15)
	tween.tween_property(node.material_override, "shader_parameter/fade", 0.0, 0.45).set_delay(life - 0.6)
	tween.tween_callback(node.queue_free)
	var spots := clampi(ceili(from.distance_to(to) / 2.5), 1, 5)
	for i in spots:
		var rise := emitter(node, essence, &"flame" if essence == FIRE else &"mist" if essence == FROST else &"spark", radius * 0.7)
		rise.global_position = from.lerp(to, (i + 0.5) / spots)
		rise.create_tween().tween_callback(rise.set_emitting.bind(false)).set_delay(life - 0.6)
		if essence == FROST:
			for k in 3:
				var a := _rng.randf() * TAU
				ice(node, rise.global_position + Vector3(cos(a), 0, sin(a)) * radius * 0.7, _rng.randf_range(0.25, 0.45), life - 0.4)
	return node


## A hit on a body.
static func impact(parent: Node, at: Vector3, essence: StringName) -> void:
	spray(parent, at, essence, &"spark", 14 if essence else 8, 1.0)
	if essence:
		spray(parent, at, essence, &"mist" if essence == FROST else &"flame", 5, 0.8)
	if essence:
		light(parent, at, essence, 2.5, 0.18)


## Two or three elements meet. `thin` = the caster stands close, so nothing may hide them.
static func react(parent: Node, id: StringName, at: Vector3, reach: float, thin: bool) -> void:
	var chest := at + Vector3.UP
	match id:
		&"overload":
			blast(parent, at, reach, FIRE, thin)
			_strikes(parent, at, reach * 0.8, 3)
			light(parent, chest, STORM, 6.0, 0.35, 12.0)
		&"steam":
			for i in 6:
				var a := i * TAU / 6.0
				spray(parent, at + Vector3(cos(a) * reach * 0.5, 0.5, sin(a) * reach * 0.5), &"", &"mist", 12, 1.7)
			spray(parent, chest, &"", &"mist", 16, 2.0)
			spray(parent, chest, FIRE, &"spark", 20, 1.2)
			light(parent, chest, FIRE, 4.0, 0.3)
		&"shatter":
			spray(parent, chest, FROST, &"spark", 46, 1.7)
			spray(parent, chest, FROST, &"mist", 10, 1.3)
			for i in 6:
				var a := i * TAU / 6.0
				lightning(parent, chest, at + Vector3(cos(a), 0.05, sin(a)) * reach, 0.04)
			_fade(ground(parent, at, at, reach, FROST), 1.0)
			light(parent, chest, FROST, 6.0, 0.35, 10.0)
		&"blaze":
			for i in 5:
				spray(parent, at + Vector3.UP * (0.3 + i * 0.5), FIRE, &"flame", 9, 1.5 - i * 0.15)
			_fade(ground(parent, at, at, reach, FIRE), 1.0)
			light(parent, chest, FIRE, 6.0, 0.5, 10.0)
		&"deep_freeze":
			spray(parent, chest, FROST, &"mist", 18, 1.6)
			_fade(ground(parent, at, at, 1.8, FROST), 2.0)
			light(parent, chest, FROST, 5.0, 0.5)
		&"thunder":
			lightning(parent, at + Vector3(0.6, 11, 0.4), at, 0.2)
			_fade(ground(parent, at, at, 1.6, STORM), 0.8)
			spray(parent, at + Vector3.UP * 0.2, STORM, &"spark", 30, 1.4)
			light(parent, chest, STORM, 8.0, 0.35, 14.0)
		&"cataclysm":
			blast(parent, at, reach, FIRE, thin)
			for i in 9:
				var a := i * TAU / 9.0
				ice(parent, at + Vector3(cos(a), 0, sin(a)) * reach * 0.85, 1.2, 0.9, 0.05)
			_strikes(parent, at, reach, 6)
			light(parent, chest, &"", 9.0, 0.5, 18.0)


static func _strikes(parent: Node, at: Vector3, reach: float, count: int) -> void:
	for i in count:
		var a := i * TAU / count + _rng.randf()
		var foot := at + Vector3(cos(a), 0, sin(a)) * reach
		lightning(parent, foot + Vector3(_rng.randf_range(-1, 1), 9, _rng.randf_range(-1, 1)), foot, 0.07)


## Power gathers around the caster during a wind-up.
static func charge(caster: Node3D, essence: StringName, time: float) -> void:
	var node := emitter(caster, essence, &"gather", 1.3)
	node.position = Vector3.UP
	node.create_tween().tween_callback(release.bind(node)).set_delay(time)
	light(caster, caster.global_position + Vector3.UP * 1.2, essence, 3.0, time + 0.2, 6.0, true)
	warning(caster, caster.global_position, 1.1, essence, time)


## A jagged line of light with two side branches.
static func lightning(parent: Node, from: Vector3, to: Vector3, width := 0.06) -> void:
	for pass_nr in 2:  # drawn twice, a moment apart: that is the flicker
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var points := _jagged(from, to)
		_ribbon(mesh, points, width)
		for k in 2:
			var root: Vector3 = points[_rng.randi_range(1, points.size() - 2)]
			_ribbon(mesh, _jagged(root, root + (to - from) * 0.22 + _any() * from.distance_to(to) * 0.16), width * 0.45)
		mesh.surface_end()
		var node := _shape(parent, mesh, Transform3D(), &"", STORM)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.disable_fog = true
		mat.albedo_color = Color(1.5, 1.05, 2.1)
		node.material_override = mat
		node.visible = pass_nr == 0
		var tween := node.create_tween()
		tween.tween_property(node, "visible", true, 0.0).set_delay(0.07 * pass_nr)
		tween.tween_property(mat, "albedo_color", Color.BLACK, 0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.tween_callback(node.queue_free)


## Ice that shoots up, stays for `life`, and sinks back.
static func ice(parent: Node, at: Vector3, size: float, life: float, delay := 0.0) -> Node3D:
	var node := _ice(parent, ICE_CLUSTER, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU), at))
	var tween := node.create_tween()
	node.scale = Vector3.ONE * 0.01
	tween.tween_property(node, "scale", Vector3.ONE * size, 0.13).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector3(size, 0.01, size), 0.3).set_delay(life).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(node.queue_free)
	return node


static func light(parent: Node, at: Vector3, essence: StringName, energy: float, life: float, reach := 7.0, growing := false) -> void:
	var node := OmniLight3D.new()
	node.light_color = LOOKS[essence][1]
	node.omni_range = reach
	node.light_energy = 0.0 if growing else energy
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(node)
	node.global_position = at
	var tween := node.create_tween()
	tween.tween_property(node, "light_energy", energy if growing else 0.0, life)
	tween.tween_callback(node.queue_free)


# --- particles ---

## One puff of particles, then gone. kind: spark, flame, mist or gather.
static func spray(parent: Node, at: Vector3, essence: StringName, kind: StringName, amount: int, size := 1.0) -> void:
	var node := _particles(essence, kind, 0.3 * size)
	node.amount = amount
	node.one_shot = true
	node.explosiveness = 0.95
	node.speed_scale = 1.0 if kind == &"mist" else 1.3
	parent.add_child(node)
	node.global_position = at
	node.scale = Vector3.ONE * size
	node.emitting = true
	node.create_tween().tween_callback(node.queue_free).set_delay(node.lifetime + 0.2)


## Particles that keep coming, for things that move or stay.
static func emitter(parent: Node, essence: StringName, kind: StringName, radius: float) -> GPUParticles3D:
	var node := _particles(essence, kind, radius)
	node.amount = clampi(roundi(18 + radius * 14), 18, 44)
	parent.add_child(node)
	return node


## Lets the last particles die in place, then frees the node.
static func release(node: Node3D) -> void:
	for child in node.get_children():
		if child is GPUParticles3D:
			child.emitting = false
		elif child is Node3D:
			child.visible = false
	if node is GPUParticles3D:
		node.emitting = false
	node.create_tween().tween_callback(node.queue_free).set_delay(0.9)


static func _particles(essence: StringName, kind: StringName, radius: float) -> GPUParticles3D:
	var node := GPUParticles3D.new()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.lifetime = {&"spark": 0.45, &"flame": 0.6, &"mist": 1.0, &"gather": 0.55}[kind]
	node.visibility_aabb = AABB(Vector3.ONE * -5, Vector3.ONE * 10)
	node.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY if kind in [&"spark", &"gather"] else GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	node.process_material = _once([essence, kind, snappedf(radius, 0.1)], func() -> Resource: return _motion(essence, kind, maxf(snappedf(radius, 0.1), 0.1)))
	node.draw_pass_1 = _once([kind], func() -> Resource:
		var card := QuadMesh.new()
		card.size = {&"spark": Vector2(0.05, 0.38), &"gather": Vector2(0.045, 0.4), &"flame": Vector2(0.75, 0.75), &"mist": Vector2(1.3, 1.3)}[kind]
		var mat := ShaderMaterial.new()
		mat.shader = SHADERS[&"puff"]
		mat.set_shader_parameter("clouds", _noise(false))
		mat.set_shader_parameter("ragged", 0.0 if kind in [&"spark", &"gather"] else 1.0)
		card.material = mat
		return card)
	return node


static func _motion(essence: StringName, kind: StringName, radius: float) -> ParticleProcessMaterial:
	var look: Array = LOOKS[essence]
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius
	p.direction = Vector3.UP
	var strength := 1.0
	match kind:
		&"spark":
			p.spread = 85.0
			p.initial_velocity_min = 2.0
			p.initial_velocity_max = 7.0
			p.gravity = Vector3(0, -9, 0)
			strength = 1.7
		&"gather":
			p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE_SURFACE
			p.radial_velocity_min = -2.6
			p.radial_velocity_max = -1.8
			p.gravity = Vector3.ZERO
			strength = 1.7
		&"flame":
			p.spread = 25.0
			p.initial_velocity_min = 0.6
			p.initial_velocity_max = 2.4
			p.gravity = Vector3(0, 1.5, 0)
			strength = 1.0
		&"mist":
			p.spread = 90.0
			p.initial_velocity_min = 0.2
			p.initial_velocity_max = 1.1
			p.gravity = Vector3(0, 0.15, 0)
			strength = 0.22
	p.scale_min = 0.5
	p.scale_max = 1.2
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 0.35 if kind in [&"flame", &"mist"] else 1.0))
	shrink.add_point(Vector2(0.3, 1.0))
	shrink.add_point(Vector2(1, 1.0 if kind == &"mist" else 0.0))
	var over_life := CurveTexture.new()
	over_life.curve = shrink
	p.scale_curve = over_life
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 0.7, 1.0])
	ramp.colors = PackedColorArray([_glow(look[0], strength, 0.0 if kind == &"mist" else 1.0), _glow(look[1], strength), _glow(look[2].lerp(look[1], 0.4), strength, 0.7), _glow(look[2], strength, 0.0)])
	var colours := GradientTexture1D.new()
	colours.gradient = ramp
	colours.use_hdr = true
	p.color_ramp = colours
	return p


static func _glow(c: Color, strength: float, alpha := 1.0) -> Color:
	return Color(c.r * strength, c.g * strength, c.b * strength, alpha)


# --- shapes ---

## A mark on the ground from `from` to `to`; a circle when they are the same.
static func ground(parent: Node, from: Vector3, to: Vector3, radius: float, essence: StringName, warn := false) -> MeshInstance3D:
	var length := from.distance_to(to)
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0 + length)
	var middle := (from + to) / 2.0
	if middle.y > -1.0:  # warm_up() draws them under the ground
		middle.y = 0.06 + _rng.randf() * 0.02  # marks that overlap must not flicker
	var node := _shape(parent, plane, looking(middle, (to - from).normalized() if length > 0.05 else Vector3.FORWARD), &"ground", essence)
	node.material_override.set_shader_parameter("radius", radius)
	node.material_override.set_shader_parameter("half_length", length / 2.0)
	node.material_override.set_shader_parameter("warning", warn)
	return node


static func _shell(parent: Node, at: Vector3, radius: float, essence: StringName, life: float, strength := 1.0) -> void:
	var node := _shape(parent, _sphere(1.0), Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * radius * 0.25), at), &"shell", essence)
	var tween := node.create_tween().set_parallel()
	node.material_override.set_shader_parameter("fade", strength)
	tween.tween_property(node, "scale", Vector3.ONE * radius, life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tween.tween_property(node.material_override, "shader_parameter/progress", 1.2, life)
	tween.chain().tween_callback(node.queue_free)


static func _tube(parent: Node, from: Vector3, to: Vector3, radius: float, essence: StringName, core: float, local := false) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = maxf(from.distance_to(to), 0.05)
	mesh.cap_top = false
	mesh.cap_bottom = false
	mesh.radial_segments = 20
	var dir := (to - from).normalized() if from.distance_to(to) > 0.05 else Vector3.FORWARD
	var at := looking((from + to) / 2.0, dir) * Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)
	var node := _shape(parent, mesh, (parent as Node3D).global_transform * at if local else at, &"beam", essence)
	node.material_override.set_shader_parameter("core", core)
	return node


static func _fade(node: MeshInstance3D, life: float) -> void:
	var tween := node.create_tween()
	tween.tween_property(node.material_override, "shader_parameter/fade", 0.0, life).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(node.queue_free)


static func _shape(parent: Node, mesh: Mesh, at: Transform3D, shader: StringName, essence: StringName) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if shader:
		var mat := ShaderMaterial.new()
		mat.shader = SHADERS[shader]
		var look: Array = LOOKS[essence]
		for i in 3:
			mat.set_shader_parameter(["hot", "mid", "edge"][i], Vector3(look[i].r, look[i].g, look[i].b))
		mat.set_shader_parameter("style", look[3])
		mat.set_shader_parameter("progress", 0.0)
		mat.set_shader_parameter("fade", 1.0)
		mat.set_shader_parameter("clouds", _noise(false))
		mat.set_shader_parameter("cells", _noise(true))
		node.material_override = mat
	parent.add_child(node)
	node.global_transform = at
	return node


static func _ice(parent: Node, scene: PackedScene, at: Transform3D) -> Node3D:
	var node: Node3D = scene.instantiate()
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF if scene == ICE_CLUSTER else Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = _once([&"ice"], func() -> Resource:
			var mat := StandardMaterial3D.new()
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.albedo_color = Color(0.5, 0.78, 0.95, 0.86)
			mat.roughness = 0.12
			mat.rim_enabled = true
			mat.rim = 0.8
			mat.emission_enabled = true
			mat.emission = Color(0.06, 0.24, 0.42)
			return mat)
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	if scene == ICE_CLUSTER:
		node.global_transform = at
	return node


static func looking(at: Vector3, dir: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at(dir, Vector3.UP), at)


static func _sphere(radius: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 32
	m.rings = 16
	return m


## A pie slice that points along -Z, without the inner third. UV.x runs along the cut.
static func _sector(radius: float, degrees: float) -> ArrayMesh:
	return _once([&"sector", radius, degrees], func() -> Resource:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var half := deg_to_rad(degrees) / 2.0
		for i in 24:
			for corner: Vector2 in [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(1, 0)]:
				var u := (i + corner.x) / 24.0
				var a := lerpf(-half, half, u)
				tool.set_uv(Vector2(u, corner.y))
				tool.add_vertex(Vector3(sin(a), 0, -cos(a)) * radius * lerpf(0.32, 1.0, corner.y))
		return tool.commit())


static func _jagged(from: Vector3, to: Vector3) -> PackedVector3Array:
	var steps := clampi(roundi(from.distance_to(to) * 1.6), 4, 14)
	var out := PackedVector3Array([from])
	for i in range(1, steps):
		out.append(from.lerp(to, float(i) / steps) + _any() * from.distance_to(to) * 0.055)
	out.append(to)
	return out


## Two crossed strips, so the line has width from every side.
static func _ribbon(mesh: ImmediateMesh, points: PackedVector3Array, width: float) -> void:
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var side := (b - a).cross(Vector3.UP if absf((b - a).normalized().y) < 0.9 else Vector3.RIGHT).normalized()
		for s: Vector3 in [side, side.cross(b - a).normalized()]:
			var w := s * width * 0.5
			for v: Vector3 in [a - w, a + w, b + w, a - w, b + w, b - w]:
				mesh.surface_add_vertex(v)


static func _any() -> Vector3:
	return Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1))


static func _noise(cellular: bool) -> Texture2D:
	return _once([&"noise", cellular], func() -> Resource:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.03 if cellular else 0.016
		noise.fractal_octaves = 4
		if cellular:
			noise.noise_type = FastNoiseLite.TYPE_CELLULAR
			noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_DIV
			noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		var texture := NoiseTexture2D.new()
		texture.width = 256
		texture.height = 256
		texture.seamless = true
		texture.generate_mipmaps = true
		texture.noise = noise
		return texture)


static func _once(key: Array, make: Callable) -> Resource:
	if not _made.has(key):
		_made[key] = make.call()
	return _made[key]


## Shows every effect once, under the ground, so the graphics card prepares them before the first fight.
static func warm_up(parent: Node, at: Vector3) -> void:
	for id: StringName in Reaction.LIST:
		react(parent, id, at, 1.0, false)
	for essence: StringName in LOOKS:
		arc(parent, looking(at, Vector3.FORWARD), 2.0, 90.0, essence)
		dash(parent, at, at + Vector3.FORWARD * 2.0, essence)
		blast(parent, at, 1.0, essence)
		blast(parent, at, 1.0, essence, true)
		impact(parent, at, essence)
		release(beam(parent, at, at + Vector3.FORWARD * 2.0, essence, 0.1))
		release(bolt(parent, at, Vector3.FORWARD, essence))
		for kind: StringName in [&"spark", &"flame", &"mist", &"gather"]:
			spray(parent, at, essence, kind, 4)
		warning(parent, at, 1.0, essence, 0.1)


## Called when the arena closes, so nothing is left in memory.
static func forget() -> void:
	_made.clear()


static func number(parent: Node, at: Vector3, amount: float, colour: Color) -> void:
	_float(parent, at + Vector3(randf_range(-0.4, 0.4), 0, 0), str(maxi(1, roundi(amount))), colour.lightened(0.4), 64, 0.6)


## The name of a reaction, larger and longer than a number.
static func word(parent: Node, at: Vector3, text: String, colour: Color) -> void:
	_float(parent, at, text, colour, 92, 1.2)


static func _float(parent: Node, at: Vector3, text: String, colour: Color, size: int, life: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.modulate = colour
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = size
	label.outline_size = size / 4
	label.pixel_size = 0.008
	label.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(label)
	label.global_position = at
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y + 1.0, life)
	tween.parallel().tween_property(label, "modulate:a", 0.0, life).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(label, "outline_modulate:a", 0.0, life).set_ease(Tween.EASE_IN)
	tween.tween_callback(label.queue_free)
