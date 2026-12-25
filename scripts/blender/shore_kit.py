"""Build the shore: cut Poly Haven scans down to game size, and model the ground, rowing boat, fire logs and grass.
blender -b --factory-startup --python-exit-code 1 -P shore_kit.py -- polyhaven_folder out_folder [name ...]
Get the folder with scripts/assets/fetch_polyhaven.py. With names, only those are built."""
import bpy, bmesh, math, os, random, sys
import numpy as np
from mathutils import Vector, noise
args = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = map(os.path.abspath, args[:2]); ONLY = args[2:]
# out name: (asset, meshes whose name contains one of these, triangles, scale, grey 0-1, tint, texture size)
SCANS = {
    "cliff": ("namaqualand_cliff_02", [""], 8000, 1, .8, (.62, .63, .64), 2048),
    "boulder": ("namaqualand_boulder_04", [""], 2500, 1, .8, (.50, .52, .54), 1024),
    "rock_a": ("rock_moss_set_01", ["rock04"], 2500, 1, .45, (.62, .68, .70), 1024),
    "rock_b": ("rock_moss_set_01", ["rock01"], 2500, 1, .45, (.62, .68, .70), 1024),
    "driftwood": ("dead_tree_trunk_02", [""], 3000, 1, .6, (.75, .75, .75), 1024),
    "fire_pit": ("stone_fire_pit", [""], 3000, 1, .3, (.6, .6, .62), 1024),
    "pier": ("modular_wooden_pier", ["section"], 8000, 1, .3, (.62, .62, .64), 1024),
    "barrel": ("wine_barrel_01", [""], 3000, 1, .3, (.7, .7, .7), 1024),
    "crate": ("wooden_crate_01", [""], 3000, 1.35, .3, (.7, .7, .7), 1024),
    "bucket": ("wooden_bucket_01", [""], 3000, 1, .3, (.7, .7, .7), 1024),
    "lantern": ("wooden_lantern_01", [""], 3000, 1, .1, (1, 1, 1), 1024),
    "ship": ("dutch_ship_medium", [""], 20000, 1.3, .5, (.6, .6, .65), 1024)}

def clear(): bpy.ops.wm.read_factory_settings(use_empty=True)
def pick(obs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
def save(name, obs):
    pick(obs)
    if len(obs) > 1: bpy.ops.object.join()
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.dissolve_degenerate(threshold=.0005); bpy.ops.object.mode_set(mode='OBJECT')
    ob = bpy.context.view_layer.objects.active; ob.name = ob.data.name = "SM_" + name.title().replace("_", "")
    path = os.path.join(OUT, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_image_format='WEBP', export_image_quality=85, export_animations=False)
    ob.data.calc_loop_triangles(); print("RESULT", name, len(ob.data.loop_triangles), "tris", [round(x, 2) for x in ob.dimensions], os.path.getsize(path) // 1024, "KB")

def grade(mat, grey, tint, size):
    """Shrink the textures, and mute the desert colours of the scans."""
    b = next((n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'), None); base, todo = None, [b.inputs["Base Color"]]
    while todo and not base:
        for l in todo.pop().links:
            if l.from_node.type == 'TEX_IMAGE': base = l.from_node.image
            else: todo += [i for i in l.from_node.inputs if i.type == 'RGBA']
    for n in mat.node_tree.nodes:
        if n.type == 'TEX_IMAGE' and n.image.size[0] > size: n.image.scale(size, size); n.image.pack()
    if base and not base.get("graded"):
        a = np.empty(len(base.pixels), np.float32); base.pixels.foreach_get(a); a = a.reshape(-1, 4)
        luma = a[:, :3] @ np.array([.3, .59, .11], np.float32); a[:, :3] = (a[:, :3] * (1 - grey) + luma[:, None] * grey) * np.array(tint, np.float32)
        base.pixels.foreach_set(a.ravel()); base.update(); base.pack(); base["graded"] = 1

def scan(name, asset, keep, tris, scale, grey, tint, size):
    clear(); bpy.ops.import_scene.gltf(filepath=f"{SRC}/{asset}/{asset}.gltf"); bpy.context.view_layer.update()
    obs = [o for o in bpy.data.objects if o.type == 'MESH' and any(k in o.name for k in keep)]
    for m in {s.material for o in obs for s in o.material_slots}: grade(m, grey, tint, size)
    pick(obs); bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
    if len(obs) > 1: bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    lo, hi = (Vector(f(v.co[i] for v in ob.data.vertices) for i in range(3)) for f in (min, max))
    base = Vector(((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, 0 if asset in ("dutch_ship_medium", "modular_wooden_pier") else lo.z))
    for v in ob.data.vertices: v.co = (v.co - base) * scale
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')      # weld the seams glTF splits,
    bpy.ops.mesh.remove_doubles(threshold=.0002); bpy.ops.object.mode_set(mode='OBJECT')  # or cutting opens cracks there
    ob.data.calc_loop_triangles(); n = len(ob.data.loop_triangles)
    if n > tris:
        ob.modifiers.new("d", 'DECIMATE').ratio = tris / n; bpy.ops.object.modifier_apply(modifier="d")
    save(name, [ob])

def material(name, colour=(1, 1, 1), rough=.9, texture=None, grey=0, glow=None, vertex=False):
    m = bpy.data.materials.new(name); t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs["Base Color"].default_value = (*colour, 1); b.inputs["Roughness"].default_value = rough
    if glow: b.inputs["Emission Color"].default_value = (*glow, 1); b.inputs["Emission Strength"].default_value = 3
    if texture:
        for f, sock in (("Diffuse", "Base Color"), ("nor_gl", "Normal")):
            n = t.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(f"{SRC}/{texture}/{f}.jpg", check_existing=True)
            if sock == "Normal":
                n.image.colorspace_settings.name = 'Non-Color'; k = t.nodes.new('ShaderNodeNormalMap'); t.links.new(n.outputs[0], k.inputs["Color"]); n = k
            t.links.new(n.outputs[0], b.inputs[sock])
        grade(m, grey, colour, 1024)
    if vertex: n = t.nodes.new('ShaderNodeVertexColor'); n.layer_name = "Col"; t.links.new(n.outputs[0], b.inputs["Base Color"])
    return m
def mesh(name, co, faces, mat, uv=None, smooth=False):
    m = bpy.data.meshes.new(name); m.from_pydata(co, [], faces); m.materials.append(mat); l = m.uv_layers.new()
    for i, lp in enumerate(m.loops): l.data[i].uv = uv(m.vertices[lp.vertex_index].co, lp.vertex_index) if uv else (0, 0)
    if smooth: m.shade_smooth()
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); return o
def box(a, b, w, h, mat):
    """A plank from a to b, w wide and h high, textured along its length."""
    a, b = Vector(a), Vector(b); d = (b - a).normalized(); side = d.cross(Vector((0, 0, 1)))
    side = (side if side.length > .1 else Vector((1, 0, 0))).normalized() * w / 2; up = side.cross(d).normalized() * h / 2
    co = [p + s * side + u * up for p in (a, b) for s, u in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    L = (b - a).length; shift = random.random()
    faces = [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
    o = mesh("plank", co, faces, mat); l = o.data.uv_layers[0]
    for p in o.data.polygons:
        for k, li in enumerate(p.loop_indices):
            i = o.data.loops[li].vertex_index; l.data[li].uv = (shift + (.1 if k in (1, 2) else 0), shift + (L * .5 if i > 3 else 0))
    return o

def rowboat():
    """A clinker-built boat: each plank laps over the one below."""
    clear(); random.seed(4); wood = material("boat_wood", (.62, .54, .46), .8, "wood_planks_grey", .4); N, K, H = 25, 6, 2.15
    beam = lambda s: .78 * max(0, 1 - abs(s) ** 2.4) ** .75; keel = lambda s: .34 * abs(s) ** 3.5; top = lambda s: .56 + .30 * s * s
    def point(s, t, side, out=0):                       # t: 0 at the keel, 1 at the rim
        a = t * math.pi / 2; return Vector((side * (beam(s) * math.sin(a) ** .8 + out), H * s * (1 + .06 * t), keel(s) + (top(s) - keel(s)) * (1 - math.cos(a)) ** .85 + .06))
    parts = []
    for side in (-1, 1):
        for k in range(K):
            co, faces = [], []
            for i in range(N):
                s = -1 + 2 * i / (N - 1); fade = min(1, (1 - abs(s)) * 8)
                a, b = point(s, k / K, side, .022 * fade), point(s, (k + 1.12) / K if k < K - 1 else 1, side, .004)
                co += [a, b, b - Vector((side * .02 * fade, 0, 0)), a - Vector((side * .02 * fade, 0, 0))]
            for i in range(N - 1):
                for q in range(4):
                    f = (i * 4 + q, i * 4 + (q + 1) % 4, i * 4 + 4 + (q + 1) % 4, i * 4 + 4 + q); faces.append(f if side < 0 else f[::-1])
            parts.append(mesh("strake", co, faces, wood, lambda c, i, k=k: (k * .17 + (i % 4 in (1, 2)) * .15, c.y * .5)))
        rim = [point(-1 + 2 * i / 12, 1, side, .01) for i in range(13)]; parts += [box(a, b, .06, .045, wood) for a, b in zip(rim, rim[1:])]
        for s in (-.62, -.31, 0, .31, .62):             # ribs
            r = [point(s, t / 5, side, -.03) for t in range(6)]; parts += [box(a, b, .05, .03, wood) for a, b in zip(r, r[1:])]
    for e in (-1, 1):
        post = [Vector((0, e * H * y, z)) for y, z in ((.80, .10), (.95, .28), (1.03, .55), (1.08, 1.02))]; parts += [box(a, b, .07, .09, wood) for a, b in zip(post, post[1:])]
    parts.append(box((0, -H * .82, .05), (0, H * .82, .05), .07, .10, wood))
    for s in (-.5, 0, .5): w = beam(s) * .93; parts.append(box((-w, H * s, .43), (w, H * s, .43), .24, .035, wood))
    for x in (-.2, .22): parts += [box((x, -1.5, .50), (x * .6, 1.0, .49), .045, .045, wood), box((x * .6, 1.0, .49), (x * .45, 1.7, .48), .15, .02, wood)]
    save("rowboat", parts)

def fire_logs():
    clear(); random.seed(2); char, ember = material("charred_log", (.12, .10, .09), .95, "wood_planks_grey", .7), material("ember", (.2, .03, .01), 1, glow=(1, .22, .03)); parts = []
    for i in range(7):
        a = i / 7 * math.tau + random.uniform(-.2, .2); r = random.uniform(.045, .075); low = Vector((math.cos(a) * .44, math.sin(a) * .44, .16)); high = Vector((-math.cos(a) * .06, -math.sin(a) * .06, .50 + random.uniform(-.06, .05)))
        d = (high - low).normalized(); u = d.orthogonal().normalized(); v = d.cross(u); co = []
        for k in range(5):
            for j in range(9): t = j / 9 * math.tau; co.append(low.lerp(high, k / 4) + (u * math.cos(t) + v * math.sin(t)) * r * random.uniform(.82, 1.12))
        faces = [(k * 9 + j, k * 9 + (j + 1) % 9, k * 9 + 9 + (j + 1) % 9, k * 9 + 9 + j) for k in range(4) for j in range(9)] + [tuple(range(8, -1, -1)), tuple(range(36, 45))]
        parts.append(mesh("log", co, faces, char, lambda c, i: (i % 9 / 9 * .4, i // 9 * .2)))
    for i in range(26):
        a, d, s = random.random() * math.tau, random.random() ** .6 * .36, random.uniform(.03, .07); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=s, location=(math.cos(a) * d, math.sin(a) * d, .17))
        o = bpy.context.object; o.scale.z = .6; o.data.materials.append(ember if random.random() < .6 else char); parts.append(o)
    pick(parts); bpy.ops.object.transform_apply(location=True, rotation=True, scale=True); save("fire_logs", parts)

def grass():
    clear(); random.seed(7); mat = material("shore_grass", rough=.85, vertex=True); mat.use_backface_culling = False; co, faces, col = [], [], []
    for _ in range(34):
        a, d = random.random() * math.tau, random.random() * .16; root = Vector((math.cos(a) * d, math.sin(a) * d, -.03)); lean = Vector((math.cos(a), math.sin(a), 0)) * random.uniform(.08, .34)
        h, w = random.uniform(.32, .72), random.uniform(.008, .014); side = Vector((-math.sin(a + random.uniform(-1, 1)), math.cos(a), 0)) * w; n = len(co); dry = random.random()
        for t in (0, .4, .75): c = root + lean * t * t + Vector((0, 0, h * t)); co += [c - side * (1 - t * .5), c + side * (1 - t * .5)]; col += [(t, dry)] * 2
        co.append(root + lean + Vector((0, 0, h * .97))); col.append((1, dry)); faces += [(n, n + 1, n + 3, n + 2), (n + 2, n + 3, n + 5, n + 4), (n + 4, n + 5, n + 6)]
    o = mesh("tuft", co, faces, mat); c = o.data.color_attributes.new("Col", 'FLOAT_COLOR', 'POINT')
    for i, (t, dry) in enumerate(col): g = .25 + .75 * t; c.data[i].color = ((.15 + .16 * dry) * g, (.17 + .10 * dry) * g, (.09 + .04 * dry) * g, 1)
    o.data.normals_split_custom_set_from_vertices([(v.co.x * .8, v.co.y * .8, 1) for v in o.data.vertices]); save("grass", [o])

def ground():
    """Flat where people fight (the physics floor is flat), dunes behind, sloping under the sea. Blender +y is the sea."""
    clear(); mat = material("ground"); axis = lambda n, r, p: [r * abs(t) ** p * (1 if t > 0 else -1) for t in (i / n * 2 - 1 for i in range(n + 1))]
    xs, ys = axis(110, 75, 1.35), axis(110, 75, 1.35); ease = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(min(1, max(0, (x - a) / (b - a))))
    def height(x, y):
        n = noise.fractal(Vector((x * .07, y * .07, 3)), 1, 2, 4); land = ease(17.5, 34, max(abs(x), -y)) * (2.6 + 1.6 * n)
        sea = ease(15.5, 34, y); return (land * (1 - sea) - 3.2 * sea) + .035 * noise.noise(Vector((x * .5, y * .5, 0))) * (1 - ease(12, 30, max(abs(x), abs(y))) * .5) - .015
    W = len(xs); co = [(x, y, height(x, y)) for y in ys for x in xs]
    save("ground", [mesh("ground", co, [(j * W + i, j * W + i + 1, j * W + W + i + 1, j * W + W + i) for j in range(W - 1) for i in range(W - 1)], mat, lambda c, i: (c.x / 3, c.y / 3), True)])

os.makedirs(OUT, exist_ok=True)
for n, a in SCANS.items():
    if not ONLY or n in ONLY: scan(n, *a)
for f in (rowboat, fire_logs, grass, ground):
    if not ONLY or f.__name__ in ONLY: f()
