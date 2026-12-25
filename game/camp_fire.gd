extends Node3D
## Makes the light of the fire flicker.

var _clock := 0.0
@onready var light: OmniLight3D = $Light
@onready var _energy := light.light_energy


func _ready() -> void:
	for part: Node in find_children("*", "MeshInstance3D", true, false):
		(part as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # they sit inside the light


func _process(delta: float) -> void:
	_clock += delta
	light.light_energy = _energy * (0.88 + 0.12 * sin(_clock * 9.0) * sin(_clock * 5.3 + 1.0) + 0.06 * sin(_clock * 23.0))
