"""The Mage's clothes: a long wool robe with wide sleeves, a short mantle and a hood on the back, all our own shapes on
the CC0 body and suit. game_characters.py calls build(kit) and joins what it returns into mage.glb.
kit holds the names of that script: body, suit, shoes, hair, eyes, brows (dressed, weighted objects), rig, bone (rest
positions), hip, knee, waist, mid, SEG, me, cloth, copy(), tube(name, rows, material), ring(z, margin, least), wear(), material(), dress().
Return copies, never the originals: the Swordsman still needs them. The first object keeps the joined mesh.
Materials whose name starts with "robe" get softened weights, so they bend instead of tearing."""
import bpy, bmesh, math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROUND = 72                       # points round the skirt
WOOL, TRIM, SASH = (.052, .062, .078), (.24, .205, .155), (.075, .040, .022)     # linear colours
step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(min(1, max(0, (x - a) / (b - a))))


def wool_images():
    """Woven, worn wool that tiles: a grey picture to multiply with the colour, and its normal map."""
    n = 512; rng = np.random.default_rng(5); y, x = np.mgrid[0:n, 0:n]
    f = np.hypot(np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None]) * n
    def cloud(low, high):
        c = np.fft.ifft2(np.fft.fft2(rng.standard_normal((n, n))) * ((f > low) & (f < high)) / np.maximum(f, 1)).real; return c / c.std()
    twill = np.sin((x + y) / n * math.tau * 64) * .5 + np.sin((x - y) / n * math.tau * 32) * .25
    height = twill * .5 + cloud(30, 200) * .55 + cloud(3, 10) * .5
    shade = np.clip(.80 + cloud(1, 7) * .07 + cloud(8, 60) * .05 + twill * .06, .35, 1)
    dx, dy = np.roll(height, -1, 1) - np.roll(height, 1, 1), np.roll(height, -1, 0) - np.roll(height, 1, 0)
    k = .35; normal = np.dstack([-dx * k, -dy * k, np.ones((n, n))]); normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    return shade, normal * .5 + .5


def image(name, rgb, data=False):
    n = rgb.shape[0]; im = bpy.data.images.new(name, n, n, is_data=data)
    if data: im.colorspace_settings.name = 'Non-Color'
    im.pixels.foreach_set(np.dstack([rgb, np.ones((n, n))]).astype(np.float32).ravel()); im.update(); im.pack(); return im


def srgb(c): return np.where(c < .0031308, c * 12.92, 1.055 * np.maximum(c, 1e-6) ** (1 / 2.4) - .055)


def build(kit):
    bone, mid, waist = kit.bone, kit.mid, kit.waist
    shade, normal = wool_images(); normal = image("wool_normal", normal, True)
    def wool(name, colour):
        m = kit.material(name, colour, .95); t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
        c = t.nodes.new('ShaderNodeTexImage'); c.image = image(name, srgb(np.dstack([shade * x for x in colour]))); t.links.new(c.outputs[0], b.inputs["Base Color"])
        i, k = t.nodes.new('ShaderNodeTexImage'), t.nodes.new('ShaderNodeNormalMap'); i.image = normal
        t.links.new(i.outputs[0], k.inputs["Color"]); t.links.new(k.outputs[0], b.inputs["Normal"]); m.use_backface_culling = False; return m
    blue, trim = wool("robe", WOOL), wool("robe_trim", TRIM)
    sash, under = kit.material("robe_sash", SASH, .9), kit.material("under", (.035, .034, .036), .95)
    sash.use_backface_culling = under.use_backface_culling = False
    pin = kit.material("pin", (.42, .38, .30), .45)

    def finish(name, verts, faces, mats, index, weight, uv):
        m = bpy.data.meshes.new(name); m.from_pydata(verts, [], faces); o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o)
        for x in mats: m.materials.append(x)
        m.polygons.foreach_set("material_index", index); m.shade_smooth(); lay = m.uv_layers.new(name=kit.suit.data.uv_layers[0].name)
        for l in m.loops: lay.data[l.index].uv = uv[l.vertex_index]
        for i, v in enumerate(verts):
            w = sorted(weight(Vector(v), i).items(), key=lambda q: -q[1])[:4]; s = sum(q for _, q in w)
            for n, q in w:
                if q > 0: (o.vertex_groups.get(n) or o.vertex_groups.new(name=n)).add([i], q / s, 'REPLACE')
        o.parent = kit.rig; o.modifiers.new("Armature", 'ARMATURE').object = kit.rig; return o

    names = {g.index: g.name for g in kit.suit.vertex_groups}
    def nearest(c, _=0):                       # weights of the suit close by
        w = {}
        for _, j, d in kit.tree.find_n(c, 12):
            for g in kit.me.vertices[j].groups:
                if names[g.group] in bone: w[names[g.group]] = w.get(names[g.group], 0) + g.weight / (d + .02)
        s = sum(w.values()); return {k: v / s for k, v in w.items()}
    def grid(rows, cols, closed): return [(a * cols + i, a * cols + (i + 1) % cols, (a + 1) * cols + (i + 1) % cols, (a + 1) * cols + i) for a in range(rows - 1) for i in range(cols if closed else cols - 1)]

    # --- shirt: the tight one stays as an undersleeve, a second one opens into wide sleeves
    def shirt(keep):
        o = kit.copy(kit.suit); bm = bmesh.new(); bm.from_mesh(o.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index or not keep(o.matrix_world @ f.calc_center_median())], context='FACES'); bm.to_mesh(o.data); bm.free(); return o
    tight = shirt(lambda c: abs(c.x) > .30); kit.dress(tight, under)
    robe = shirt(lambda c: c.z > waist - .05); kit.dress(robe, blue, trim)
    m, W = robe.data, robe.matrix_world; back = W.inverted(); group = {g.name: g for g in robe.vertex_groups}
    for s in "lr":
        a, b, c = bone[f"upperarm_{s}"], bone[f"lowerarm_{s}"], bone[f"hand_{s}"]; total = (b - a).length + (c - b).length
        arm = {group[n].index for n in (f"upperarm_{s}", f"lowerarm_{s}", f"hand_{s}") if n in group}
        for v in m.vertices:
            if sum(g.weight for g in v.groups if g.group in arm) < .5: continue
            p = W @ v.co; along = (p - b).dot((c - b).normalized()); fore = along > 0; way = ((c - b) if fore else (b - a)).normalized(); root = b if fore else a
            on = root + way * (p - root).dot(way); u = ((b - a).length + along if fore else (p - a).dot(way)) / total
            out = (p - on).normalized(); down = Vector((0, 0, -1)); down = (down - way * down.dot(way)).normalized()
            wide = step(.30, 1, u); p += out * (.008 + .040 * wide) + down * max(0, out.dot(down)) * .095 * wide ** 1.5 + way * .012 * wide
            p += out * math.sin(math.atan2(out.cross(way).dot(down), out.dot(down)) * 5) * .006 * wide; v.co = back @ p
            hand = [g for g in v.groups if names_of(robe, g.group).startswith((f"hand_{s}", "thumb", "index", "middle", "ring", "pinky"))]
            extra = sum(g.weight for g in hand)            # the cuff hangs from the arm, not from the wrist
            for g in hand: g.weight = 0
            if extra: group[f"lowerarm_{s}"].add([v.index], extra, 'ADD')
        ends = {v.index for v in m.vertices if (W @ v.co - b).dot((c - b).normalized()) > (c - b).length * .90 and (v.co.x > 0) == (s == "l")}
        for p in m.polygons:
            if all(i in ends for i in p.vertices): p.material_index = 1
    uv = m.uv_layers[0].data; area = sum(p.area for p in m.polygons)       # the picture gets the same size everywhere
    flat = sum(abs(sum(uv[p.loop_indices[i]].uv.cross(uv[p.loop_indices[(i + 1) % p.loop_total]].uv) for i in range(p.loop_total))) / 2 for p in m.polygons)
    for l in uv: l.uv = l.uv * math.sqrt(area / flat) * TILE

    # --- skirt to the shins: folds deepen downwards, each side follows its own leg
    hem = bone["foot_l"].z + .13; rows, r = [], None; K = 17
    for k in range(K):
        t = k / (K - 1); z = waist + .012 - (waist + .012 - hem) * t
        r = kit.ring(z, .012 + .034 * t, [x + .0035 for x in r] if r else None)
        a = np.arange(ROUND) / ROUND * math.tau; full = np.interp(a, np.arange(kit.SEG + 1) / kit.SEG * math.tau, r + r[:1])
        fold = np.sin(a * 11 + np.sin(a * 2) * 1.3) * .6 + np.sin(a * 17 + 1) * .4
        rows.append((z, full + fold * .017 * step(.05, 1, t)))
    co, uv = [], []
    for z, r in rows:
        for i in range(ROUND): a = i / ROUND * math.tau; co.append(Vector((math.sin(a) * r[i], mid.y - math.cos(a) * r[i], z))); uv.append((round(1.4 * TILE) * i / ROUND, z * TILE))
    def legs(c, _=0):
        t = (waist - c.z) / (waist - hem); part = step(.02, .42, t) * SHARE; left = step(-.11, .11, c.x); low = step(kit.knee + .09, kit.knee - .14, c.z) * CALF
        w = {k: v * (1 - part) for k, v in ({"pelvis": 1} if t > .12 else nearest(c)).items()}
        for s, q in (("l", left), ("r", 1 - left)): w[f"thigh_{s}"] = w.get(f"thigh_{s}", 0) + part * q * (1 - low); w[f"calf_{s}"] = w.get(f"calf_{s}", 0) + part * q * low
        return w
    faces = grid(K, ROUND, True); skirt = finish("robe_skirt", co, faces, [blue, trim], [int(i // ROUND >= K - 2) for i in range(len(faces))], legs, uv)

    # --- sash, a narrow belt over it, and one hanging end
    top = [x for x in kit.rows[0][1]]
    band = kit.tube("sash", [(waist + .062, [x - .004 for x in top]), (waist + .058, [x + .012 for x in top]), (waist + .03, [x + .019 for x in top]), (waist, [x + .021 for x in top]), (waist - .034, [x + .024 for x in top]), (waist - .04, [x + .004 for x in top])], sash)
    belt = kit.tube("belt", [(waist + .022, [x + .014 for x in top]), (waist + .020, [x + .028 for x in top]), (waist - .006, [x + .029 for x in top]), (waist - .008, [x + .014 for x in top])], kit.leather)
    co, uv = [], []; at = .55                       # radians from the front, on his left
    for k in range(9):
        z = waist - .02 - k * .048; i = min(range(K), key=lambda j: abs(rows[j][0] - z))
        for j in range(3):
            a = at + (j - 1) * .045 * 1.7; r = max(rows[i][1][int(round((a + e) / math.tau * ROUND)) % ROUND] for e in (-.27, -.18, -.09, 0, .09, .18, .27)) + .016 + (.004 if j == 1 else 0)
            r = max(r, top[int(a / math.tau * kit.SEG)] + .026) if k < 2 else r
            co.append(Vector((math.sin(a) * r, mid.y - math.cos(a) * r, z))); uv.append((j * .03, z))
    faces = grid(9, 3, False); tail = finish("sash_end", co, faces, [sash, trim], [int(i >= 14) for i in range(len(faces))], legs, uv)

    # --- mantle: look outward from the chest, the first cloth met carries it
    robe.data.calc_loop_triangles(); skin = BVHTree.FromPolygons([W @ v.co for v in m.vertices], [tuple(x.vertices) for x in m.loop_triangles])
    heart = Vector((0, bone["spine_03"].y * .5 + bone["neck_01"].y * .5, bone["upperarm_l"].z - .09)); R, C = 13, 56; far = np.zeros((R, C)); ways = []
    for k in range(R):
        up = math.radians(66 - 84 * k / (R - 1))
        for i in range(C):
            a = i / C * math.tau; drop = math.radians(-9) * (k / (R - 1)) * abs(math.cos(a)) ** 2       # longer in front and behind
            d = Vector((math.sin(a) * math.cos(up + drop), -math.cos(a) * math.cos(up + drop), math.sin(up + drop))); ways.append(d)
            h = skin.ray_cast(heart, d, .6)[3]; far[k, i] = min(h if h else .20, .285)
    raw = far.copy()
    for _ in range(5):
        p = np.pad(far, ((1, 1), (0, 0)), mode='edge'); far = np.maximum((np.roll(far, 1, 1) + np.roll(far, -1, 1) + p[2:] + p[:-2] + far * 2) / 6, np.minimum(raw, .27))
    co, uv = [], []
    for k in range(R + 1):
        j = min(k, R - 1)
        for i in range(C):
            a = i / C * math.tau; q = far[j, i] + .013 + .012 * j / R + math.sin(a * 9 + 1) * .006 * step(.4, 1, j / R) - (.012 if k == R else 0)
            co.append(heart + ways[j * C + i] * q + Vector((0, 0, .012 if k == R else 0))); uv.append((round(1.3 * TILE) * i / C, k * .03 * TILE))
    faces = grid(R + 1, C, True); mantle = finish("robe_mantle", co, faces, [blue, trim], [int(i // C >= R - 2) for i in range(len(faces))], nearest, uv)

    # --- hood, lying in folds round the neck and down the back
    neck = bone["neck_01"]; N, S_ = 37, 14; co, uv = [], []
    for i in range(N):
        a = math.radians(-155 + 310 * i / (N - 1)); behind = max(0, math.cos(a * .5)) ** 1.6; ends = step(0, .16, min(i, N - 1 - i) / (N - 1))      # a = 0 is behind
        out = Vector((math.sin(a), math.cos(a), 0)); base = Vector((0, neck.y - .012, neck.z + .030)) + out * (.082 + .020 * behind) - Vector((0, 0, .055 * (1 - behind)))
        thick, high = (.012 + .024 * behind) * (.45 + .55 * ends), (.022 + .040 * behind) * (.45 + .55 * ends)
        for j in range(S_):
            b = j / S_ * math.tau; low = max(0, -math.sin(b)) * step(.55, 1, behind)          # the empty point hangs down
            p = base + out * (thick * math.cos(b) + .035 * low + .010 * behind) + Vector((0, 0, high * math.sin(b) - .105 * low))
            p += out * math.sin(b * 3 + a * 2) * .0045 * behind; co.append(p); uv.append((i * .018 * TILE, j * .022 * TILE))
    faces = grid(N, S_, True); n = len(co); faces += [tuple(range(S_ - 1, -1, -1)), tuple(range(n - S_, n))]
    def carried(c, _=0): w = nearest(c); return {**{k: v * .7 for k, v in w.items()}, "spine_03": w.get("spine_03", 0) * .7 + .3}
    hood = finish("robe_hood", co, [f[::-1] for f in faces], [blue], [0] * len(faces), carried, uv)

    # --- a bone pin that closes the mantle
    i = 0; k = 5; spot = heart + ways[k * C + i] * (far[k, i] + .024); co = [spot + Vector((0, -.010, 0))] + [spot + Vector((math.sin(q / 10 * math.tau) * .021, 0, math.cos(q / 10 * math.tau) * .021)) for q in range(10)]
    clasp = finish("pin", co, [(0, 1 + (q + 1) % 10, 1 + q) for q in range(10)], [pin], [0] * 10, nearest, [(c.x, c.z) for c in co])

    # --- an older man: other skin, grey hair
    face = kit.copy(kit.body); kit.dress(face, kit.material("mage_skin", rough=.65, image="skins/middleage_caucasian_male/middleage_lightskinned_male_diffuse.png"))
    hair, brows = kit.copy(kit.hair), kit.copy(kit.brows)
    for o in (hair, brows):
        g = o.data.materials[0].copy(); g.name = "grey_" + g.name; o.data.materials[0] = g; n = next(x for x in g.node_tree.nodes if x.type == 'TEX_IMAGE')
        im = n.image.copy(); im.name = "grey_" + n.image.name; px = np.empty(len(im.pixels), np.float32); im.pixels.foreach_get(px); px = px.reshape(-1, 4)
        l = px[:, :3].mean(1); l = l / max(l[px[:, 3] > .5].mean(), .01) * .40; px[:, :3] = np.clip(np.outer(l, (1.0, .97, .92)), 0, 1); im.pixels.foreach_set(px.ravel()); im.update(); im.pack(); n.image = im
    pants = kit.copy(kit.suit); bm = bmesh.new(); bm.from_mesh(pants.data); bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index == 0 or f.calc_center_median().z > kit.knee], context='FACES'); bm.to_mesh(pants.data)  # no thighs: the robe always hides them, and they would poke through; bm.free()
    turn = pants.matrix_world; home = turn.inverted()                      # and the shins get thinner upwards, inside the narrow cloth
    for v in pants.data.vertices:
        q = turn @ v.co; s = "l" if q.x > 0 else "r"; a, b = bone[f"calf_{s}"], bone[f"foot_{s}"]; axis = a.lerp(b, min(1, max(0, (a.z - q.z) / (a.z - b.z))))
        thin = 1 - .55 * step(hem + .02, kit.knee - .06, q.z); v.co = home @ Vector((axis.x + (q.x - axis.x) * thin, axis.y + (q.y - axis.y) * thin, q.z))
    parts = [face, tight, robe, skirt, band, belt, tail, mantle, hood, clasp, pants, kit.copy(kit.shoes), hair, kit.copy(kit.eyes), brows]
    for o in parts: o.data.calc_loop_triangles(); print("MAGE", o.name, len(o.data.loop_triangles), [x.name for x in o.data.uv_layers])
    return parts


TILE = 2.6                       # wool pictures per metre
SHARE, CALF = .94, .88           # how much the skirt follows the thigh, and the shin below the knee
def names_of(o, i): return o.vertex_groups[i].name
