class_name Style
extends RefCounted
## How one class fights: outfit, weapon, combo, dodge and passive. Player runs the clock and the
## input; a class only says what its moves are. One file per class: swordsman.gd, mage.gd.

## A move of the combo. All times are seconds of play.
class Move:
	var clip: StringName
	var from := 0.0  ## start inside the clip, to skip a slow wind-up
	var length := 0.6  ## the clip from `from` to its end is played in this time
	var hit := 0.15  ## when strike() is called
	var chain := 0.3  ## from here the next press starts the next move
	var free := 0.45  ## from here walking ends the move
	var damage := 1.0  ## times the basic damage
	var lunge := 0.6  ## metres forward before the hit
	var pace := 0.35  ## walking speed during the move

	static func make(values: Dictionary) -> Move:
		var m := Move.new()
		for k: StringName in values:
			assert(k in m, "no such value: %s" % k)
			m.set(k, values[k])
		return m

var player: Player
var outfits: Array[PackedScene] = []  ## for a man, for a woman
var weapon: Node3D
var idle := &"SwordIdle"
var combo: Array[Move] = []
var heavy: Move = null  ## played when the button is held; null: holding repeats the combo
## Skill form: [clip, seconds, start inside the clip]
var clips := {}


func _init(p_player: Player) -> void:
	player = p_player


## The moment a move lands. `step` counts from 0; -1 is the heavy attack.
func strike(_move: Move, _step: int) -> void:
	pass


func dodge(dir: Vector3) -> void:
	player.start_dash(dir, Player.DODGE_LENGTH, Player.DODGE_TIME, true)
	player.human.act(&"Roll", 0.62, false, 0.1, 0.08)


## Called every physics tick while this style's weapon is drawn.
func tick(_delta: float) -> void:
	pass


## A factor for the skill that is being cast now; called once per cast.
func spend_boost() -> float:
	return 1.0


## Lights the weapon up while a skill of this class runs.
func glow(_essence: StringName) -> void:
	pass


## Where bolts, beams and sparks leave the weapon.
func tip() -> Vector3:
	return (weapon.get_node(^"Tip") as Node3D).global_position
