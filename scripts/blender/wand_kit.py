"""Model the Mage's wand: a crooked piece of driftwood, cord round the grip, a pale crystal held by the split end.
blender -b --factory-startup --python-exit-code 1 -P wand_kit.py -- wand.glb
Frame in Godot: origin = middle of the fist, +Y = towards the tip. Blender +Z becomes Godot +Y."""
import bpy, math, os, random, sys
import numpy as np
from mathutils import Vector
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1]); rng = random.Random(4)
bpy.ops.wm.read_factory_settings(use_empty=True)
step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(min(1, max(0, (x - a) / (b - a))))
def middle(z):                              # straight in the fist, crooked above and below it
    u = max(0, z - .06); d = min(0, z + .06)
    return Vector((.016 * math.sin(u * 17) * step(0, .1, u) - .02 * d, .010 * math.sin(u * 27 + .6) * step(0, .1, u) + .03 * d, z))
def sweep(rows, sides, twist=0):            # rows: (centre, radius or function of the angle)
    co, faces, uv = [], [], []
    for k, (c, r) in enumerate(rows):
        for j in range(sides): a = j / sides * math.tau + twist * k; q = r(a) if callable(r) else r; co.append(c + Vector((math.cos(a) * q, math.sin(a) * q, 0))); uv.append((j / sides * 2, c.z * 8))
    for k in range(len(rows) - 1): faces += [(k * sides + j, k * sides + (j + 1) % sides, (k + 1) * sides + (j + 1) % sides, (k + 1) * sides + j) for j in range(sides)]
    n = len(co); faces += [tuple(range(sides - 1, -1, -1)), tuple(range(n - sides, n))]; return co, faces, uv
def add(name, pieces, mats):
    co, faces, uv, index = [], [], [], []
    for (c, f, u), m in pieces: n = len(co); co += c; uv += u; faces += [tuple(n + i for i in q) for q in f]; index += [m] * len(f)
    me = bpy.data.meshes.new(name); me.from_pydata(co, [], faces); lay = me.uv_layers.new()
    for l in me.loops: lay.data[l.index].uv = uv[l.vertex_index]
    for m in mats: me.materials.append(m)
    me.polygons.foreach_set("material_index", index); o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
def paint(name, colour, rough, grain):
    n = 128; r = np.random.default_rng(2); y, x = np.mgrid[0:n, 0:n]; f = np.hypot(np.fft.fftfreq(n)[:, None] * grain, np.fft.fftfreq(n)[None]) * n
    c = np.fft.ifft2(np.fft.fft2(r.standard_normal((n, n))) * ((f > 2) & (f < 40)) / np.maximum(f, 1)).real; c = np.clip(.75 + c / c.std() * .16, .3, 1.15)
    rgb = np.dstack([c * v for v in colour] + [np.ones((n, n))]); rgb[..., :3] = np.clip(1.055 * np.maximum(rgb[..., :3], 1e-6) ** (1 / 2.4) - .055, 0, 1)
    im = bpy.data.images.new(name, n, n); im.pixels.foreach_set(rgb.astype(np.float32).ravel()); im.update(); im.pack()
    m = bpy.data.materials.new(name); t = m.node_tree; b = next(q for q in t.nodes if q.type == 'BSDF_PRINCIPLED'); i = t.nodes.new('ShaderNodeTexImage'); i.image = im
    t.links.new(i.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = rough; return m
wood, cord = paint("driftwood", (.27, .22, .165), .85, 5), paint("cord", (.10, .055, .03), .9, 1)
crystal = bpy.data.materials.new("crystal"); b = next(q for q in crystal.node_tree.nodes if q.type == 'BSDF_PRINCIPLED'); b.inputs["Base Color"].default_value = (.72, .82, .88, 1); b.inputs["Roughness"].default_value = .15
b.inputs["Emission Color"].default_value = (.6, .75, .9, 1); b.inputs["Emission Strength"].default_value = .3

END = .315
def bark(z):
    base = .0118 if abs(z) < .065 else (.0150 - .0062 * step(.066, END, z) if z > 0 else .0150 + .004 * step(-.075, -.1, z))
    knot = .0055 * math.exp(-((z - .135) / .013) ** 2) + .0035 * math.exp(-((z - .235) / .010) ** 2); rough = rng.uniform(.93, 1.07) if abs(z) > .065 else 1
    return lambda a: (base * (1 + .10 * math.sin(a * 3 + z * 30) * (abs(z) > .065)) + knot * (1 + .7 * math.cos(a - z * 9))) * rough
zs = [-.112, -.108, -.098, -.086, -.074, -.064, 0, .064] + [.076 + i * .0125 for i in range(20)]
rows = [(middle(z), bark(z)) for z in zs]; rows[0] = (middle(-.112), .008)
pieces = [(sweep(rows, 12), 0)]
turns = 13; pitch = .124 / turns; co = [(Vector((0, 0, -.062 + k * pitch / 3)), (.0126, .0136, .0136)[k % 3]) for k in range(turns * 3 + 1)]      # cord: round, 13.6 mm at most
pieces.append((sweep(co, 14), 1))
top = middle(END)
for a in (.3, 2.3, 4.4):                    # three splinters hold the crystal
    d = Vector((math.cos(a), math.sin(a), 0)); pieces.append((sweep([(top + d * .004 + Vector((0, 0, -.012)), .0055), (top + d * .0115 + Vector((0, 0, .006)), .0045), (top + d * .0135 + Vector((0, 0, .019)), .0033), (top + d * .0095 + Vector((0, 0, .031)), .0012)], 6), 0))
stick = add("SM_Wand", pieces, [wood, cord]); stick.data.shade_smooth()
lean = Vector((.05, .03, 1)).normalized(); six = lambda r: (lambda a: r * (1 + .12 * math.cos(a * 2 + 1)))
gem = add("SM_WandCrystal", [(sweep([(top + lean * h, six(r)) for h, r in ((-.004, .004), (.010, .0100), (.030, .0088), (.047, .0010))], 6), 0)], [crystal])
for o in (stick, gem): o.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, use_selection=True, export_animations=False, export_image_format='WEBP')
for o in (stick, gem): o.data.calc_loop_triangles(); print("RESULT", o.name, len(o.data.loop_triangles), "tris")
print("RESULT tip in Godot", [round(x, 3) for x in ((top + lean * .035).x, (top + lean * .035).z, -(top + lean * .035).y)])
