class_name SwordTrail
extends MeshInstance3D
## A ribbon behind the blade. It is drawn from where the blade really was, so it always fits the swing.
## Lives on the sword, so it goes when the sword goes.

const LIFE := 0.13  ## seconds a piece stays
const STEPS := 7  ## pieces per frame: a fast cut turns 60 degrees between two frames
const SLOW := 20.0  ## the tip leaves no trail below this speed, a full one above FAST (metres per second)
const FAST := 38.0
const ROOT := 0.3  ## metres from the fist to the inner edge
const LOOK := "shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform vec3 edge; uniform vec3 body;
void fragment() {
	float along = COLOR.a;  // 1 at the blade, 0 at the end of the trail
	float across = UV.y;    // 0 near the hand, 1 at the tip
	float lines = 0.6 + 0.4 * sin(across * 47.0 + sin(across * 19.0) * 3.0);
	float rim = smoothstep(0.8, 0.95, across) * (1.0 - smoothstep(0.97, 1.0, across));
	float a = along * along * (smoothstep(0.0, 0.9, across) * 0.34 * lines + rim * 0.55);
	ALBEDO = mix(body, edge, clamp(rim + along * along * 0.4, 0.0, 1.0));
	ALPHA = a;
}"

static var _shader: Shader

var on := false  ## only a blow leaves a trail, not a roll

var _ribbon := ImmediateMesh.new()
var _mat := ShaderMaterial.new()
var _tips := PackedVector3Array()
var _roots := PackedVector3Array()
var _ages := PackedFloat32Array()
var _strong := PackedFloat32Array()
var _skeleton: Skeleton3D
var _bone := -1
var _length := 0.85
var _was: Array[Transform3D] = []  ## the last two places of the fist
var _clock := 0.0
var _seen := 0.0


func _init(length: float) -> void:
	_length = length
	if _shader == null:
		_shader = Shader.new()
		_shader.code = LOOK
	_mat.shader = _shader
	mesh = _ribbon
	top_level = true
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = PHYSICS_INTERPOLATION_MODE_OFF
	custom_aabb = AABB(Vector3.ONE * -500.0, Vector3.ONE * 1000.0)
	colour(&"")


func colour(essence: StringName) -> void:
	var look: Array = Fx.LOOKS[essence]
	var strong := 2.2 if essence else 1.15
	for k in 2:
		_mat.set_shader_parameter(["edge", "body"][k], Vector3(look[k].r, look[k].g, look[k].b) * strong)


## Reads the fist from this skeleton. Call again after a change of clothes.
func follow(skeleton: Skeleton3D) -> void:
	if skeleton == _skeleton:
		return
	_let_go()
	_skeleton = skeleton
	_bone = skeleton.find_bone("weapon_r")
	skeleton.skeleton_updated.connect(_sample)


func clear() -> void:
	_tips.clear()
	_roots.clear()
	_ages.clear()
	_strong.clear()
	_was.clear()
	_ribbon.clear_surfaces()


func size() -> int:
	return _tips.size()


func _let_go() -> void:
	if is_instance_valid(_skeleton):
		_skeleton.skeleton_updated.disconnect(_sample)
	_skeleton = null
	clear()


func _exit_tree() -> void:
	_let_go()


func _process(delta: float) -> void:
	_clock += delta


## Runs when the pose of this frame is final, just before it is drawn.
func _sample() -> void:
	if not is_inside_tree() or _clock <= _seen:
		return
	var now := _skeleton.get_global_transform_interpolated() * _skeleton.get_bone_global_pose(_bone)
	now.basis = now.basis.orthonormalized()
	var delta := _clock - _seen
	_seen = _clock
	while not _ages.is_empty() and _clock - _ages[0] > LIFE:
		_tips.remove_at(0)
		_roots.remove_at(0)
		_ages.remove_at(0)
		_strong.remove_at(0)
	if _was.size() == 2:
		var from := _was[1]
		var speed := (now * Vector3.UP * _length).distance_to(from * Vector3.UP * _length) / delta
		var strength := smoothstep(SLOW, FAST, speed) if on else 0.0
		if strength > 0.0 or (not _strong.is_empty() and _strong[-1] > 0.0):
			_add(from, now, strength, delta)
	_was.append(now)
	if _was.size() > 2:
		_was.remove_at(0)
	_draw_ribbon()


## Fills the gap between two frames along the curve through the last three places.
func _add(from: Transform3D, to: Transform3D, strength: float, delta: float) -> void:
	var a := from.basis.get_rotation_quaternion()
	var b := to.basis.get_rotation_quaternion()
	var before := _was[0].basis.get_rotation_quaternion()
	var first: float = _strong[-1] if not _strong.is_empty() else 0.0
	for i in range(1, STEPS + 1):
		var t := float(i) / STEPS
		var turn := a.spherical_cubic_interpolate(b, before, b, t)
		var hand := from.origin.cubic_interpolate(to.origin, _was[0].origin, to.origin, t)
		var up := turn * Vector3.UP
		_tips.append(hand + up * _length)
		_roots.append(hand + up * ROOT)
		_ages.append(_clock - delta * (1.0 - t))
		_strong.append(lerpf(first, strength, t))


func _draw_ribbon() -> void:
	_ribbon.clear_surfaces()
	if _tips.size() < 2:
		return
	_ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _mat)
	for i in _tips.size():
		var fresh := clampf(1.0 - (_clock - _ages[i]) / LIFE, 0.0, 1.0) * _strong[i]
		_ribbon.surface_set_color(Color(1, 1, 1, fresh))
		_ribbon.surface_set_uv(Vector2(0, 0))
		_ribbon.surface_add_vertex(_roots[i])
		_ribbon.surface_set_color(Color(1, 1, 1, fresh))
		_ribbon.surface_set_uv(Vector2(0, 1))
		_ribbon.surface_add_vertex(_tips[i])
	_ribbon.surface_end()
