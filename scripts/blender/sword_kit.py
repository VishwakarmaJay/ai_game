"""Model the Swordsman's sword: a plain, worn steel arming sword.
blender -b --factory-startup --python-exit-code 1 -P sword_kit.py -- out_folder
Built in Godot's axes (origin in the fist, +Y to the tip, edges along X), turned to Blender's on output."""
import bpy, bmesh, math, os, sys
import numpy as np
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
TIP, BASE, GUARD = .845, .080, .070
rng = np.random.default_rng(5)
bpy.ops.wm.read_factory_settings(use_empty=True)


# --- textures ---
def soft(h, w, cells):
    """Smooth noise from 0 to 1. cells: (down, across)."""
    g = rng.random((cells[0] + 1, cells[1] + 1)); y, x = np.linspace(0, cells[0] - 1e-6, h), np.linspace(0, cells[1] - 1e-6, w)
    yi, xi = y.astype(int), x.astype(int); fy, fx = (y - yi)[:, None], (x - xi)[None]; fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    return (g[yi][:, xi] * (1 - fx) + g[yi][:, xi + 1] * fx) * (1 - fy) + (g[yi + 1][:, xi] * (1 - fx) + g[yi + 1][:, xi + 1] * fx) * fy

def noise(h, w, cells): return sum(soft(h, w, (cells[0] << k, cells[1] << k)) / 2 ** (k + 1) for k in range(4)) / .9375

def image(name, rgb, data=False):
    h, w = rgb.shape[:2]; im = bpy.data.images.new(name, w, h)
    if data: im.colorspace_settings.name = "Non-Color"
    im.pixels.foreach_set(np.dstack([np.clip(rgb, 0, 1), np.ones((h, w))]).astype(np.float32).ravel()); im.pack(); return im

def material(name, colour, rough, metal):
    m = bpy.data.materials.new(name); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; p = n["Principled BSDF"]
    c = n.new("ShaderNodeTexImage"); c.image = image(name + "_colour", colour); l.new(c.outputs[0], p.inputs["Base Color"])
    o = n.new("ShaderNodeTexImage"); o.image = image(name + "_orm", np.dstack([np.ones_like(rough), rough, metal]), True)
    s = n.new("ShaderNodeSeparateColor"); l.new(o.outputs[0], s.inputs[0]); l.new(s.outputs[1], p.inputs["Roughness"]); l.new(s.outputs[2], p.inputs["Metallic"])
    return m

def scratches(h, w, count, steep):
    """Fine bright lines, mostly across the blade."""
    out = np.zeros((h, w))
    for _ in range(count):
        x, y, a, n = rng.integers(w), rng.integers(h), rng.normal(0, steep), rng.integers(10, 70)
        t = np.arange(n); out[(y + t * math.sin(a)).astype(int) % h, (x + t * math.cos(a)).astype(int) % w] = rng.uniform(.3, 1)
    return out

H, W = 1024, 256
u = np.abs(np.linspace(-1, 1, W))[None].repeat(H, 0); v = np.linspace(0, 1, H)[:, None].repeat(W, 1)
grain, stain, line = noise(H, W, (6, 24)), noise(H, W, (14, 5)), scratches(H, W, 260, .5)
rust = .6 * np.clip((stain * .6 + grain * .4 - .52) * 4, 0, 1) * np.clip(1.25 - u - v * .4, 0, 1)       # dark marks, mostly near the hilt and in the fuller
steel = .62 + (grain - .5) * .16 + line * .13 + np.clip((u - .62) * 1.2, 0, .3) - .17 * np.clip((.27 * (1 - .34 * v) - u) * 14, 0, 1) * np.clip((.68 - v) * 10, 0, 1)  # bright ground edge, dark fuller
blade = np.dstack([steel * (1 - rust * k) for k in (.40, .50, .58)]) * np.array([.98, 1, 1.03])
blade_mat = material("sword_blade", blade, .34 + (stain - .5) * .22 + rust * .3 + line * .1 - np.clip(u - .62, 0, .3) * .25, .60 - rust * .3)

N = 512  # hilt: the lower half is leather, the upper half is the darker steel of guard and pommel
TURNS = 9
uu, vv = np.meshgrid(np.linspace(0, 1, N), np.linspace(0, 1, N // 2))
wrap = (vv * TURNS + uu) % 1; seam = np.clip(1 - np.minimum(wrap, 1 - wrap) * 9, 0, 1)
hide, worn = noise(N // 2, N, (10, 20)), noise(N // 2, N, (3, 5))
tone = (.62 + hide * .5 + np.clip(worn - .5, 0, 1) * 1.1) * (1 - seam * .7)
leather = np.dstack([tone * k for k in (.30, .175, .105)])
g2, s2, l2 = noise(N // 2, N, (12, 12)), noise(N // 2, N, (5, 5)), scratches(N // 2, N, 90, 3)
dark = .36 + (g2 - .5) * .14 + l2 * .2; r2 = np.clip((s2 - .52) * 5, 0, 1)
iron = np.dstack([dark * (1 - r2 * k) for k in (.2, .38, .5)])
hilt_mat = material("sword_hilt", np.vstack([leather, iron]), np.vstack([.72 - np.clip(worn - .5, 0, 1) * .5 + seam * .1, .46 + r2 * .3 - l2 * .1]), np.vstack([np.zeros((N // 2, N)), .6 - r2 * .3]))


# --- shapes ---
def build(name, mat):
    bm = bmesh.new(); return bm, bm.loops.layers.uv.new("UVMap"), name, mat

def quad(bm, uvs, vs, uv, smooth=False):
    if len(set(vs)) < 3: return
    f = bm.faces.new(vs); f.smooth = smooth
    for l, c in zip(f.loops, uv): l[uvs].uv = c

def finish(b):
    bm, _, name, mat = b
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for x in bm.verts: x.co = (x.co.x, -x.co.z, x.co.y)  # Godot (x, y, z) is Blender (x, -z, y)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); me.materials.append(mat)
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); o.select_set(True); me.calc_loop_triangles(); return len(me.loop_triangles)

def tube(b, rings, uv, smooth=True, caps=False):
    """rings: lists of points of the same count, joined one after another."""
    bm, uvs = b[:2]; vs = [[bm.verts.new(p) for p in r] for r in rings]; n = len(rings[0])
    for i in range(len(rings) - 1):
        for j in range(n):
            k = (j + 1) % n; quad(bm, uvs, [vs[i][j], vs[i][k], vs[i + 1][k], vs[i + 1][j]], [uv(i, j), uv(i, j + 1), uv(i + 1, j + 1), uv(i + 1, j)], smooth)
    if caps:
        for r, i in ((vs[0], 0), (vs[-1], len(rings) - 1)): quad(bm, uvs, r, [uv(i, j * .3) for j in range(n)])

# the blade: ground edges, flats and a fuller that runs out before the point
b = build("SM_SwordBlade", blade_mat); bm, uvs = b[:2]; front, back = [], []
for s in [0, .08, .16, .25, .34, .43, .52, .61, .66, .70, .76, .82, .87, .91, .945, .975, .992]:
    y = BASE + (TIP - BASE) * s
    w = (.0250 - .0085 * s) * (1 if s < .82 else math.sqrt(max(0, 1 - ((s - .82) / .18) ** 2)) * .45 + .55 * (1 - (s - .82) / .18))
    t = (.0030 - .0012 * s) * min(1, w / .010); f = 1 - np.clip((s - .60) / .10, 0, 1)                       # half thickness; how deep the fuller is
    nick = [rng.uniform(.0003, .0010) if 0 < s < .9 and rng.random() < .55 else 0 for _ in range(2)]
    half = [(-w * .62, t), (-w * .30, t), (-w * .16, t - .0013 * f * min(1, t / .002)), (w * .16, t - .0013 * f * min(1, t / .002)), (w * .30, t), (w * .62, t)]
    edge = [bm.verts.new((-w + nick[0], y, 0)), bm.verts.new((w - nick[1], y, 0))]
    front.append([edge[0]] + [bm.verts.new((x, y, z)) for x, z in half] + [edge[1]]); back.append([edge[0]] + [bm.verts.new((x, y, -z)) for x, z in half] + [edge[1]])
uv = lambda x: (.5 + x.co.x / .052, (x.co.y - BASE) / (TIP - BASE))
for side in (front, back):
    for i in range(len(side) - 1):
        for j in range(7): q = [side[i][j], side[i][j + 1], side[i + 1][j + 1], side[i + 1][j]]; quad(bm, uvs, q, [uv(x) for x in q])
point = bm.verts.new((0, TIP, 0))
for side in (front, back):
    for j in range(7): q = [side[-1][j], side[-1][j + 1], point]; quad(bm, uvs, q, [uv(x) for x in q])
tris = finish(b)

# grip, guard and pommel
b = build("SM_SwordHilt", hilt_mat); SEG, ROWS = 14, 38; Y0, Y1 = -.068, .074
def leather_ring(i):
    y = Y0 + (Y1 - Y0) * i / ROWS; out = []
    for j in range(SEG):
        turn = ((i / ROWS) * TURNS + j / SEG) % 1; r = .0126 + .0009 * math.sin(math.pi * turn) + .0004 * math.cos((y - .0) / .07 * 1.5)
        a = j / SEG * math.tau; out.append((math.cos(a) * r, y, math.sin(a) * r))
    return out
tube(b, [leather_ring(i) for i in range(ROWS + 1)], lambda i, j: (j / SEG, .004 + i / ROWS * .49))
metal = lambda i, j: (.05 + i * .06 % .9, .53 + j * .02)
ARMS = 14; rings = []                                                # guard: a bar that bends towards the blade and widens at its ends
for i in range(ARMS + 1):
    s = i / ARMS * 2 - 1; x = s * .092; y = GUARD + .008 + .020 * abs(s) ** 2.4; slope = .020 * 2.4 * abs(s) ** 1.4 * np.sign(s) / .092; c = 1 / math.hypot(1, slope)
    h = .0058 + .0030 * abs(s) ** 6 + .0022 * max(0, 1 - abs(s) * 5); d = .0075 + .0055 * max(0, 1 - abs(s) * 3.2) + .0012 * abs(s) ** 6
    rings.append([(x - math.sin(a) * h * slope * c, y + math.sin(a) * h * c, math.cos(a) * d) for a in (k / 8 * math.tau + math.pi / 8 for k in range(8))])
tube(b, rings, metal, False, True)
tube(b, [[(math.cos(k / 14 * math.tau) * r, y, math.sin(k / 14 * math.tau) * r) for k in range(14)] for y, r in ((-.0605, .0128), (-.0615, .0150), (-.0660, .0150), (-.0690, .0110))], metal)
WHEEL = 22; tube(b, [[(math.cos(k / WHEEL * math.tau) * r, -.0850 + math.sin(k / WHEEL * math.tau) * r, z) for k in range(WHEEL)] for r, z in ((.0090, .0118), (.0120, .0096), (.0165, .0096), (.0205, .0062), (.0205, -.0062), (.0165, -.0096), (.0120, -.0096), (.0090, -.0118))], metal, True, True)
tube(b, [[(math.cos(k / 8 * math.tau) * r, y, math.sin(k / 8 * math.tau) * r) for k in range(8)] for y, r in ((-.1040, .0055), (-.1080, .0050), (-.1095, .0030))], metal, False, True)
tris += finish(b)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "sword.glb"), use_selection=True, export_animations=False, export_image_format='WEBP')
print("RESULT sword", tris, "tris")
