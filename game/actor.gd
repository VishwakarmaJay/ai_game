class_name Actor
extends Node3D
## A person in a scene who is not the player: stands, turns, walks to a place, plays a clip.

signal arrived

const GREY := Color(0.72, 0.72, 0.7)

var title := ""  ## the name over what they say
var human := Human.new()

var _to := Vector3.INF
var _pace := 1.4
var _look := Vector3.INF


var _hair: Color


func _init(model: PackedScene, p_title := "", hair := GREY) -> void:
	title = p_title
	_hair = hair
	human.model = model
	human.gaits = [Vector2(1.4, 1.4), Vector2(6.0, 5.665)]
	human.gait_clips = [&"Walk", &"Jog"]
	add_child(human)


func _ready() -> void:
	for mesh: MeshInstance3D in human.meshes():
		for i in mesh.mesh.get_surface_count():
			var mat := mesh.mesh.surface_get_material(i) as BaseMaterial3D
			if mat and mat.resource_name.begins_with("hair_"):
				mat = mat.duplicate()
				mat.albedo_color = _hair
				mesh.set_surface_override_material(i, mat)


func place(at: Vector3, towards: Vector3, clip := &"Idle") -> void:
	_to = Vector3.INF
	_look = Vector3.INF
	global_position = at
	rotation.y = _angle(towards - at)
	human.move(0.0)
	human.stand(clip)
	reset_physics_interpolation()


func turn_to(point: Vector3) -> void:
	_look = point


func walk_to(at: Vector3, pace := 1.4) -> void:
	human.stand(&"Idle")
	_look = Vector3.INF
	_to = at
	_pace = pace


func _physics_process(delta: float) -> void:
	if _to != Vector3.INF:
		var way := SkillRunner._flat(_to - global_position)
		if way.length() < 0.08:
			_to = Vector3.INF
			human.move(0.0)
			arrived.emit()
		else:
			global_position += way.normalized() * minf(_pace * delta, way.length())
			rotation.y = lerp_angle(rotation.y, _angle(way), 1.0 - exp(-6.0 * delta))
			human.move(_pace)
	elif _look != Vector3.INF:
		rotation.y = lerp_angle(rotation.y, _angle(_look - global_position), 1.0 - exp(-4.0 * delta))


static func _angle(way: Vector3) -> float:
	return atan2(-way.x, -way.z)
