class_name NamesWall
extends Node3D
## The plaster over the player's bed, and what is behind it: hundreds of skill names and fifty tally marks.
## The front looks along +Z. `fall` breaks the plaster.

const SIZE := Vector2(2.1, 1.35)
const COLUMNS := 7
const ROWS := 5
const FIRST := ["Winter", "Quiet", "Ash", "Salt", "Oda's", "Last", "Red", "Harbour", "Long", "Third", "Cold", "Little", "Bell", "Lantern", "Hollow", "Brother's", "Snow", "Morning", "Broken", "Kind", "Black", "Sister's", "Deep", "Hundredth"]
const SECOND := ["Road", "Kiss", "Door", "Rain", "Answer", "Step", "Fire", "Tide", "Promise", "Needle", "Song", "Hand", "Candle", "Storm", "Thaw", "Goodbye", "Teeth", "Wing", "Debt", "Spark", "Letter", "Stair"]

var _shards: Array[MeshInstance3D] = []


func _ready() -> void:
	var old := MeshInstance3D.new()  # the older plaster, deep enough to cover the stones of the wall
	var box := BoxMesh.new()
	box.size = Vector3(SIZE.x, SIZE.y, 0.12)
	old.mesh = box
	old.position.z = -0.06
	old.material_override = Room.plaster()
	add_child(old)
	_build_shards()


## The wall of names is drawn only when it is needed.
func _show_names() -> void:
	var view := SubViewport.new()
	view.size = Vector2i(1680, 1080)
	view.disable_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var page := Control.new()
	page.size = view.size
	page.draw.connect(_write.bind(page))
	view.add_child(page)
	add_child(view)
	var quad := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = SIZE
	quad.mesh = mesh
	quad.position.z = 0.004
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = view.get_texture()
	mat.roughness = 1.0
	quad.material_override = mat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(quad)


func _write(page: Control) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 51
	page.draw_rect(Rect2(Vector2.ZERO, page.size), Color(0.2, 0.18, 0.155))
	var hand := script_font()
	for i in 340:
		var called: String = "%s %s" % [FIRST[dice.randi() % FIRST.size()], SECOND[dice.randi() % SECOND.size()]]
		var old := i / 340.0  # later winters write over the earlier ones, and are lighter
		var tone := Color(0.72, 0.68, 0.6, 0.18 + 0.62 * old * old)
		page.draw_set_transform(Vector2(dice.randf_range(-60, page.size.x - 130), dice.randf_range(30, page.size.y - 170)), dice.randf_range(-0.09, 0.07))
		var size := dice.randi_range(24, 46)
		var at := Vector2.ZERO
		for letter in called:  # no two letters stand quite on the line
			page.draw_string(hand, at + Vector2(0, dice.randf_range(-0.08, 0.08) * size), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size + dice.randi_range(-3, 3), tone)
			at.x += hand.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	for i in 50:  # one for each winter, in fives
		var five := i / 5
		var x := 325.0 + five * 104.0 + (i % 5) * 17.0
		var lean := dice.randf_range(-5, 5)
		page.draw_set_transform(Vector2.ZERO)
		if i % 5 == 4:
			page.draw_line(Vector2(x - 80, page.size.y - 60 + lean), Vector2(x - 8, page.size.y - 122), Color(0.86, 0.82, 0.74), 5.0, true)
		else:
			page.draw_line(Vector2(x, page.size.y - 128 + lean), Vector2(x + lean, page.size.y - 48), Color(0.86, 0.82, 0.74), 5.0, true)


## One handwriting for the wall, the letter and the new name.
static func script_font() -> FontVariation:
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_transform = Transform2D(Vector2(1, 0.24), Vector2(0, 1), Vector2.ZERO)
	return font


## Plaster in pieces that fit together. The seams stay hidden until it falls.
func _build_shards() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var points := {}
	for y in ROWS + 1:
		for x in COLUMNS + 1:
			var inside := Vector2(float(x not in [0, COLUMNS]), float(y not in [0, ROWS]))
			var loose := Vector2(dice.randf_range(-0.1, 0.1), dice.randf_range(-0.09, 0.09)) * inside
			if x == COLUMNS - 1:
				loose.x = -absf(loose.x)  # the piece with the new name stays wide enough
			points[Vector2i(x, y)] = Vector2(SIZE.x * (x / float(COLUMNS) - 0.5), SIZE.y * (y / float(ROWS) - 0.5)) * dice.randf_range(1.0, 1.05) + loose
	for y in ROWS:
		for x in COLUMNS:
			var ring: Array[Vector2] = [points[Vector2i(x, y)], points[Vector2i(x + 1, y)], points[Vector2i(x + 1, y + 1)], points[Vector2i(x, y + 1)]]
			var shard := MeshInstance3D.new()
			shard.mesh = _slab(ring, 0.03)
			shard.material_override = Room.plaster()
			var middle := (ring[0] + ring[1] + ring[2] + ring[3]) / 4.0
			shard.position = Vector3(middle.x, middle.y, 0.008)
			add_child(shard)
			shard.set_meta(&"stays", x == COLUMNS - 1 or (x == 0 and y != 2) or (y == ROWS - 1 and x % 3 == 1))
			_shards.append(shard)


static func _slab(ring: Array[Vector2], thick: float) -> ArrayMesh:
	var middle := (ring[0] + ring[1] + ring[2] + ring[3]) / 4.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	var corner := func(p: Vector2, z: float) -> void:
		tool.set_uv(p / 1.5 + Vector2(0.3, 0.1))
		tool.set_color(Color.WHITE)
		tool.add_vertex(Vector3(p.x - middle.x, p.y - middle.y, z))
	for i: int in [0, 2, 1, 0, 3, 2]:
		corner.call(ring[i], thick)
	for i in 4:
		var a := ring[i]
		var b := ring[(i + 1) % 4]
		for p: Array in [[a, thick], [b, thick], [b, 0.0], [a, thick], [b, 0.0], [a, 0.0]]:
			corner.call(p[0], p[1])
	tool.generate_normals()
	tool.generate_tangents()
	return tool.commit()


## The pieces come loose from the crack outwards. They end behind the bed, out of sight.
func fall(from: Vector3) -> void:
	_show_names()
	var start := to_local(from)
	for shard in _shards:
		if shard.get_meta(&"stays"):
			continue
		var wait := 0.1 + 0.45 * shard.position.distance_to(start) + randf() * 0.12
		var tween := create_tween().set_parallel()
		tween.tween_property(shard, "position:z", shard.position.z + randf_range(0.12, 0.3), 0.7).set_delay(wait)
		tween.tween_property(shard, "position:y", shard.position.y - 2.2, 0.7).set_delay(wait).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(shard, "rotation", Vector3(randf_range(-2, 2), randf_range(-1, 1), randf_range(-1.5, 1.5)), 0.7).set_delay(wait)
		tween.chain().tween_callback(shard.hide)


## The new name, scratched into the piece that stays.
func scratch(called: String) -> Label3D:
	var label := Label3D.new()
	label.text = called.replace(" ", "\n")
	label.font = script_font()
	label.font_size = 64
	label.outline_size = 0
	label.pixel_size = 0.00075
	label.width = 380
	label.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	label.shaded = true
	label.modulate = Color(1.0, 0.98, 0.94)
	label.position = Vector3(SIZE.x * 0.5 - 0.14, 0.12, 0.041)
	add_child(label)
	return label
