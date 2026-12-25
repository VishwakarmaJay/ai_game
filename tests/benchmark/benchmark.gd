# Measures frame time and VRAM for the scene in research/PERFORMANCE_STRATEGY.md section 6.
# Arguments after "--": variants=a,b,c  seconds=5  out=C:/file.json  shot=C:/folder
extends Node3D

const SETTLE := 2.0
const BASE := {chars = 20, lights = 0, particles = 0, scale = 1.0, msaa = 1, ssao = true,
		sdfgi = false, glow = false, volumetric = false, ssr = false, splits = 4}
const VARIANTS := {
	baseline = {},
	chars_10 = {chars = 10},
	chars_50 = {chars = 50},
	lights_4 = {lights = 4},
	lights_8 = {lights = 8},
	particles_1k = {particles = 1000},
	particles_10k = {particles = 10000},
	particles_30k = {particles = 30000},
	scale_77 = {scale = 0.77},
	scale_67 = {scale = 0.67},
	sdfgi = {sdfgi = true},
	profile_a = {msaa = 0, ssao = false, splits = 2, particles = 2000},
	profile_b = {lights = 4, particles = 10000, glow = true},
	profile_c = {lights = 8, particles = 30000, glow = true, sdfgi = true, volumetric = true, ssr = true},
}

var env := Environment.new()
var sun := DirectionalLight3D.new()
var cam := Camera3D.new()
var sparks := GPUParticles3D.new()
var chars: Array[Node3D] = []
var lamps: Array[OmniLight3D] = []
var noise := FastNoiseLite.new()
var angle := 0.0
var frames := PackedFloat32Array()
var gpu_ms := PackedFloat32Array()
var last_us := 0
var recording := false


func _ready() -> void:
	seed(1)
	build()
	var args := {variants = "profile_b", seconds = "5", out = "", shot = ""}
	for a in OS.get_cmdline_user_args():
		args[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	RenderingServer.gi_set_use_half_resolution(true)
	var results := []
	for v: String in args.variants.split(","):
		apply(BASE.merged(VARIANTS[v], true))
		await get_tree().create_timer(SETTLE).timeout
		frames.clear()
		gpu_ms.clear()
		angle = 0.0
		last_us = Time.get_ticks_usec()
		recording = true
		await get_tree().create_timer(float(args.seconds)).timeout
		recording = false
		results.append(measure(v))
		if args.shot != "":
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(args.shot.path_join(v + ".png"))
	if args.out != "":
		var info := {gpu = RenderingServer.get_video_adapter_name(), window = str(DisplayServer.window_get_size()),
				method = RenderingServer.get_current_rendering_method(), results = results}
		FileAccess.open(args.out, FileAccess.WRITE).store_string(JSON.stringify(info, "  "))
	get_tree().quit()


func _process(delta: float) -> void:
	angle += delta * TAU / 5.0  # one full circle in 5 s, so every variant sees the same views
	var p := Vector3(cos(angle) * 14.0, 0.0, sin(angle) * 14.0)
	cam.look_at_from_position(p + Vector3.UP * (ground(p.x, p.z) + 3.0), Vector3.UP * (ground(0, 0) + 1.0))
	if recording:
		var now := Time.get_ticks_usec()
		frames.append((now - last_us) / 1000.0)
		last_us = now
		gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))


func measure(variant: String) -> Dictionary:
	var f := frames.duplicate()
	f.sort()
	gpu_ms.sort()
	var slowest := f.slice(int(f.size() * 0.99))
	var total := 0.0
	for x in slowest:
		total += x
	return {variant = variant, frames = f.size(), median_ms = f[f.size() / 2], low_1pct_fps = 1000.0 * slowest.size() / total,
			worst_ms = f[-1], gpu_ms = gpu_ms[gpu_ms.size() / 2],
			vram_mb = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
			draw_calls = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			triangles = Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}


func apply(s: Dictionary) -> void:
	for i in chars.size():
		chars[i].visible = i < s.chars
		chars[i].process_mode = PROCESS_MODE_INHERIT if i < s.chars else PROCESS_MODE_DISABLED
	for i in lamps.size():
		lamps[i].visible = i < s.lights
	sparks.emitting = s.particles > 0
	sparks.visible = s.particles > 0
	if s.particles > 0:
		sparks.amount = s.particles
	get_viewport().scaling_3d_scale = s.scale
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if s.scale < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	get_viewport().msaa_3d = s.msaa if s.scale == 1.0 else Viewport.MSAA_DISABLED
	env.ssao_enabled = s.ssao
	env.sdfgi_enabled = s.sdfgi
	env.glow_enabled = s.glow
	env.volumetric_fog_enabled = s.volumetric
	env.ssr_enabled = s.ssr
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if s.splits == 4 \
			else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS


func ground(x: float, z: float) -> float:
	return noise.get_noise_2d(x, z) * 12.0


func build() -> void:
	noise.frequency = 0.006
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.fog_enabled = true
	env.fog_density = 0.002
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	sun.rotation_degrees = Vector3(-40, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	cam.far = 1200.0
	add_child(cam)
	cam.make_current()
	build_terrain()
	build_rocks()
	var human: PackedScene = load("res://assets/human_walk.glb")
	for i in 50:
		var h: Node3D = human.instantiate()
		# rows of 5 around the centre, nearest rows first
		var x := (i % 5 - 2) * 1.8
		var z := ((i / 5 + 1) / 2) * (1 if i / 5 % 2 else -1) * 1.8
		h.position = Vector3(x, ground(x, z), z)
		add_child(h)
		var player: AnimationPlayer = h.find_children("*", "AnimationPlayer", true, false)[0]
		player.play("Walk")
		player.seek(randf(), true)
		chars.append(h)
	for i in 8:
		var lamp := OmniLight3D.new()
		var p := Vector3(cos(i * TAU / 8), 0, sin(i * TAU / 8)) * 5.0
		lamp.position = p + Vector3.UP * (ground(p.x, p.z) + 3.0)
		lamp.omni_range = 10.0
		lamp.light_energy = 3.0
		lamp.light_color = Color.from_hsv(i / 8.0, 0.6, 1.0)
		lamp.shadow_enabled = true
		add_child(lamp)
		lamps.append(lamp)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 1.0
	pm.direction = Vector3.UP
	pm.spread = 40.0
	pm.initial_velocity_min = 3.0
	pm.initial_velocity_max = 8.0
	var quad := QuadMesh.new()
	quad.size = Vector2(0.06, 0.06)
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	glow.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	glow.albedo_color = Color(1.0, 0.45, 0.1)
	quad.material = glow
	sparks.process_material = pm
	sparks.draw_pass_1 = quad
	sparks.lifetime = 2.0
	sparks.position = Vector3(0, ground(0, 0) + 1.0, 0)
	sparks.visibility_aabb = AABB(Vector3(-15, -15, -15), Vector3(30, 30, 30))
	add_child(sparks)


# 1 km square: 64 chunks, 131,072 triangles in total.
func build_terrain() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.3, 0.15)
	for cx in 8:
		for cz in 8:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var step := 125.0 / 32.0
			var origin := Vector2(cx - 4, cz - 4) * 125.0
			for i in 33:
				for j in 33:
					var x := origin.x + i * step
					var z := origin.y + j * step
					st.add_vertex(Vector3(x, ground(x, z), z))
			for i in 32:
				for j in 32:
					var a := i * 33 + j
					for k: int in [a, a + 33, a + 1, a + 1, a + 33, a + 34]:
						st.add_index(k)
			st.generate_normals()
			var chunk := MeshInstance3D.new()
			chunk.mesh = st.commit()
			chunk.material_override = mat
			add_child(chunk)


# 1,500 rocks with 160 materials. Each material owns three 2K BC1 textures: about 1.25 GB in total.
func build_rocks() -> void:
	var image := noise.get_seamless_image(512, 512)
	image.resize(2048, 2048)
	image.convert(Image.FORMAT_RGBA8)
	image.generate_mipmaps()
	image.compress(Image.COMPRESS_S3TC)
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	var mats: Array[StandardMaterial3D] = []
	for i in 160:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color.from_hsv(randf(), 0.25, 0.7)
		m.albedo_texture = ImageTexture.create_from_image(image)
		m.roughness_texture = ImageTexture.create_from_image(image)
		m.emission_enabled = true
		m.emission_texture = ImageTexture.create_from_image(image)
		m.emission_energy_multiplier = 0.02
		mats.append(m)
	for i in 1500:
		var rock := MeshInstance3D.new()
		rock.mesh = mesh
		rock.material_override = mats[i % 160]
		var r := randf_range(18.0, 150.0)
		var t := randf() * TAU
		var p := Vector3(cos(t) * r, 0, sin(t) * r)
		rock.position = p + Vector3.UP * ground(p.x, p.z)
		rock.scale = Vector3.ONE * randf_range(0.5, 2.5)
		add_child(rock)
