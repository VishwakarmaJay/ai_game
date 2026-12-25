"""Build the places of chapter 1: the player's house, the oath house and the harbour street. All shapes are ours.
blender -b --factory-startup --python-exit-code 1 -P room_kit.py -- out_folder
Materials carry only a name (wood, stone, plaster, ...): game/room.gd gives them the textures of the shore, so nothing is stored twice.
Blender +Y is the far wall, which is -Z in Godot. The door is in the near wall."""
import bpy, bmesh, math, os, random, sys
from mathutils import Vector, Matrix
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
parts, solid = [], []

def mat(name): return bpy.data.materials.get(name) or bpy.data.materials.new(name)
def shade(v): return (v, v, v, 1)
def add(name, co, faces, material, tone=1.0, smooth=False, uv=None):
    """uv: a function of the point, else the picture is laid on from the side the face looks to, one picture per 1.5 m."""
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(c) for c in co], [], faces); m.materials.append(mat(material)); m.update()
    l = m.uv_layers.new(name="UVMap").data; c = m.color_attributes.new("Col", 'BYTE_COLOR', 'CORNER').data
    for p in m.polygons:
        n = max(range(3), key=lambda i: abs(p.normal[i])); ax = [(1, 2), (0, 2), (0, 1)][n]
        for li in p.loop_indices:
            q = m.vertices[m.loops[li].vertex_index].co; l[li].uv = uv(q) if uv else (q[ax[0]] / 1.5, q[ax[1]] / 1.5); c[li].color = shade(tone)
    if smooth: m.shade_smooth()
    o = bpy.data.objects.new(name, m); bpy.context.scene.collection.objects.link(o); parts.append(o); return o
def beam(a, b, w, h, material="wood", tone=1.0, bevel=.008):
    """A piece of wood from a to b, its grain along its length."""
    a, b = Vector(a), Vector(b); d = (b - a).normalized(); side = d.cross(Vector((0, 0, 1))); side = (side if side.length > .1 else Vector((1, 0, 0))).normalized(); up = side.cross(d).normalized()
    co = [p + s * side * w / 2 + u * up * h / 2 for p in (a, b) for s, u in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; k = random.random()
    o = add("beam", co, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], material, tone * random.uniform(.8, 1.1))
    if bevel: soften(o, bevel)
    for p in o.data.polygons:
        for li in p.loop_indices:
            q = o.data.vertices[o.data.loops[li].vertex_index].co - a; o.data.uv_layers[0].data[li].uv = (k + (q.dot(side) + q.dot(up)) * .7, k + q.dot(d) * .5)
    return o
def soften(o, width):
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.bevel(bm, geom=bm.edges[:], offset=width, segments=1, affect='EDGES'); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(o.data); bm.free()
def block(lo, hi, material, tone=1.0, bevel=.02, rough=0):
    co = [Vector((x, y, z)) + Vector([random.uniform(-rough, rough) for _ in range(3)]) for z in (lo[2], hi[2]) for x, y in ((lo[0], lo[1]), (hi[0], lo[1]), (hi[0], hi[1]), (lo[0], hi[1]))]
    o = add("block", co, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], material, tone)
    if bevel: soften(o, bevel)
    return o
def lathe(at, rows, material, n=20, tone=1.0):
    """rows: (radius, height) from bottom to top."""
    co = [Vector(at) + Vector((r * math.cos(i / n * math.tau), r * math.sin(i / n * math.tau), z)) for r, z in rows for i in range(n)]
    faces = [(a * n + i, a * n + (i + 1) % n, (a + 1) * n + (i + 1) % n, (a + 1) * n + i) for a in range(len(rows) - 1) for i in range(n)] + [tuple(range(n - 1, -1, -1))]
    return add("lathe", co, faces, material, tone, True)
def cloth(x0, x1, y0, y1, height, material, tone=1.0, n=14):
    """A sheet that follows height(x, y)."""
    co = [(x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * j / n, height(i / n, j / n)) for j in range(n + 1) for i in range(n + 1)]
    return add("cloth", co, [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(n) for i in range(n)], material, tone, True)
def hull(name, lo, hi):
    keep = parts[:]; o = block(lo, hi, "none", bevel=0); parts[:] = keep; o.name = o.data.name = f"{name}-convcolonly"; solid.append(o)

def wall(a, b, height, holes=(), size=(.5, .27)):
    """Rough stones in mortar from a to b on the floor; the room is on the left hand. holes: (from, to, low, high) along the wall."""
    a, b = Vector((*a, 0)), Vector((*b, 0)); d = (b - a).normalized(); into = Vector((-d.y, d.x, 0)); L = (b - a).length
    def free(u0, u1, z0, z1): return all(u1 <= h[0] or u0 >= h[1] or z1 <= h[2] or z0 >= h[3] for h in holes)
    cuts = sorted({0, L, *[h[i] for h in holes for i in (0, 1)]}); lows = sorted({0, height, *[h[i] for h in holes for i in (2, 3)]})
    for u0, u1 in zip(cuts, cuts[1:]):        # mortar behind the stones
        for z0, z1 in zip(lows, lows[1:]):
            if free(u0 + .01, u1 - .01, z0 + .01, z1 - .01): add("mortar", [a + d * u0 + Vector((0, 0, z0)), a + d * u1 + Vector((0, 0, z0)), a + d * u1 + Vector((0, 0, z1)), a + d * u0 + Vector((0, 0, z1))], [(3, 2, 1, 0)], "plaster", .55)
    z = 0; row = 0
    while z < height - .02:
        h = min(size[1] * random.uniform(.8, 1.2), height - z); h = height - z if height - z - h < .1 else h; u = -random.uniform(0, size[0]) * .6; row += 1
        while u < L:
            w = size[0] * random.uniform(.55, 1.4); u0, u1 = max(u, 0), min(u + w, L); u += w
            for hole in holes:                 # a stone ends at the hole
                if z + h > hole[2] + .02 and z < hole[3] - .02:
                    if u0 < hole[0] < u1: u1 = hole[0]
                    elif u0 < hole[1] < u1: u0 = hole[1]
            if u1 - u0 < .07 or not free(u0 + .01, u1 - .01, z + .02, z + h - .02): continue
            g = .012; deep = random.uniform(.03, .075); j = lambda: random.uniform(-.014, .014); inn = .022
            back = [(u0 + g, z + g), (u1 - g, z + g), (u1 - g, z + h - g), (u0 + g, z + h - g)]; c = (sum(p[0] for p in back) / 4, sum(p[1] for p in back) / 4)
            ring = [(p[0] + j() * .6, p[1] + j() * .6, 0) for p in back]; front = [(p[0] + math.copysign(inn, c[0] - p[0]) + j(), p[1] + math.copysign(inn, c[1] - p[1]) + j(), deep + j() * .8) for p in back]
            co = [a + d * p[0] + Vector((0, 0, p[1])) + into * p[2] for p in ring + front]
            add("stone", co, [(7, 6, 5, 4), (4, 5, 1, 0), (5, 6, 2, 1), (6, 7, 3, 2), (7, 4, 0, 3)], "stone", random.uniform(.62, 1.0))
        z += h
def floor(x, y, plank=0):
    if plank:
        u = -x
        while u < x - .01:
            w = min(plank * random.uniform(.8, 1.2), x - u); v = -y
            while v < y - .01: n = min(random.uniform(1.2, 2.6), y - v); beam((u + w / 2, v + .004, -.03 + random.uniform(-.003, .003)), (u + w / 2, v + n - .004, -.03), w - .008, .06, tone=.75, bevel=.004); v += n
            u += w
    else:
        v = -y
        while v < y - .01:
            h = min(random.uniform(.55, .9), y - v); h = y - v if y - v - h < .3 else h; u = -x
            while u < x - .01:
                w = min(random.uniform(.6, 1.2), x - u); w = x - u if x - u - w < .3 else w
                block((u + .006, v + .006, -.08), (u + w - .006, v + h - .006, random.uniform(-.004, .003)), "stone", random.uniform(.5, .72), .012); u += w
            v += h
def candle(at, h=.12, r=.018):
    lathe(at, [(r * 1.9, 0), (r * 2, .008), (r, .014), (r, h), (r * .6, h + .004), (.001, h + .004)], "wax", 10)
    parts[-1].data.materials[0] = mat("wax"); lathe((at[0], at[1], at[2] + h + .01), [(.001, 0), (.007, .012), (.004, .03), (.0005, .045)], "flame", 8)
def start():
    global parts, solid
    bpy.ops.wm.read_factory_settings(use_empty=True); parts, solid = [], []; random.seed(11)
def save(name, limit):
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in parts]; bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = o.data.name = "SM_" + name.title().replace("_", ""); o.data.calc_loop_triangles(); n = len(o.data.loop_triangles)
    if n > limit: sys.exit(f"{name}: {n} triangles, more than {limit}")
    [s.select_set(True) for s in solid]; path = os.path.join(OUT, name + ".glb")
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_animations=False, export_vertex_color='ACTIVE', export_all_vertex_colors=False)
    print("RESULT", name, n, "tris", [round(x, 2) for x in o.dimensions], os.path.getsize(path) // 1024, "KB")

def shell(x, y, h, t=.3):
    for n, lo, hi in (("Far", (-x - t, y, -.2), (x + t, y + t, h)), ("Near", (-x - t, -y - t, -.2), (x + t, -y, h)), ("Left", (-x - t, -y, -.2), (-x, y, h)), ("Right", (x, -y, -.2), (x + t, y, h)), ("Floor", (-x - t, -y - t, -.4), (x + t, y + t, 0)), ("Roof", (-x - t, -y - t, h), (x + t, y + t, h + t))): hull(n, lo, hi)
def door(x, y, w, h):
    """In the near wall, seen from inside."""
    for k in range(6): u = x - w / 2 + w * (k + .5) / 6; beam((u, y - .03, .02), (u, y - .03, h), w / 6 - .006, .05, tone=.6)
    for z in (.35, h - .35): beam((x - w / 2 + .04, y + .01, z), (x + w / 2 - .04, y + .01, z), .035, .13, tone=.5)
    for u in (x - w / 2 - .06, x + w / 2 + .06): beam((u, y + .02, 0), (u, y + .02, h + .06), .13, .16, tone=.55)
    beam((x - w / 2 - .16, y + .02, h + .08), (x + w / 2 + .16, y + .02, h + .08), .17, .17, tone=.55); lathe((x + w / 2 - .12, y + .045, h * .47), [(.03, 0), (.034, .02), (.03, .04), (.001, .05)], "iron", 10)

def house():
    start(); x, y, h = 3.4, 2.7, 2.45
    window = (1.0, 1.75, 1.05, 1.85)                                                  # in the right wall
    wall((-x, y), (-x, -y), h); wall((x, -y), (x, y), h, [window]); wall((x, y), (-x, y), h); wall((-x, -y), (x, -y), h, [(4.2, 5.15, 0, 2.02)])
    floor(x, y, .2); door(-x + 4.675, -y, .95, 1.96)
    for k in range(6): u = -x + .35 + k * 1.22; beam((u, -y, h - .06), (u, y, h - .06), .17, .2, tone=.5, bevel=.015)
    for k in range(20): v = -y + 2 * y * (k + .5) / 20; beam((-x, v, h + .06), (x, v, h + .06), 2 * y / 20 - .006, .04, tone=.42, bevel=0)
    # window: frame, bars, deep sill, and the evening behind it
    v0, v1, z0, z1 = window[0] - y, window[1] - y, window[2], window[3]
    add("sky", [(x + .28, v0 - .2, z0 - .2), (x + .28, v1 + .2, z0 - .2), (x + .28, v1 + .2, z1 + .2), (x + .28, v0 - .2, z1 + .2)], [(3, 2, 1, 0)], "sky")
    for a, b in (((v0, z0), (v1, z0)), ((v0, z1), (v1, z1)), ((v0, z0), (v0, z1)), ((v1, z0), (v1, z1))): beam((x + .1, a[0], a[1]), (x + .1, b[0], b[1]), .3, .07, tone=.6)
    beam((x + .16, (v0 + v1) / 2, z0), (x + .16, (v0 + v1) / 2, z1), .035, .035, tone=.6); beam((x + .16, v0, (z0 + z1) / 2), (x + .16, v1, (z0 + z1) / 2), .035, .035, tone=.6)
    # hearth in the middle of the left wall
    for s in (-1, 1): block((-x, s * .78 - .17, 0), (-x + .62, s * .78 + .17, 1.12), "stone", .8, .03, .012)
    block((-x, -1.02, 1.12), (-x + .70, 1.02, 1.32), "stone", .9, .03, .012); block((-x, -.8, 1.32), (-x + .42, .8, h), "stone", .7, .04, .012); block((-x, -.95, 0), (-x + .85, .95, .06), "stone", .55, .015)
    block((-x + .02, -.62, .06), (-x + .09, .62, 1.12), "soot", 1, 0); beam((-x + .3, -.62, .92), (-x + .3, .62, .92), .03, .03, "iron")
    lathe((-x + .33, 0, .46), [(.05, 0), (.15, .03), (.19, .12), (.18, .22), (.155, .27), (.17, .29), (.15, .285), (.14, .2), (.001, .2)], "iron"); beam((-x + .33, 0, .74), (-x + .33, 0, .91), .015, .015, "iron", bevel=0)
    for s in (-.62, -.3, .42, .7): lathe((-x + .5, s, 1.32), random.choice(([(.05, 0), (.07, .05), (.06, .13), (.035, .16), (.045, .18), (.001, .17)], [(.04, 0), (.05, .02), (.05, .10), (.001, .10)])), "clay", 14, random.uniform(.7, 1))
    candle((-x + .55, .1, 1.32)); hull("Hearth", (-x, -1.0, 0), (-x + .8, 1.0, h))
    # two beds against the far wall: one slept in, one made
    for k, cx in enumerate((.35, 2.2)):
        w, l = .95, 2.0; y1 = y - .1; y0 = y1 - l
        for sx in (-1, 1):
            beam((cx + sx * w / 2, y0, .34), (cx + sx * w / 2, y1, .34), .05, .2, tone=.8)
            for yy, top in ((y0, .55), (y1, .95)): beam((cx + sx * w / 2, yy, 0), (cx + sx * w / 2, yy, top), .08, .08, tone=.75)
        for yy, zz in ((y0, (.34, .47)), (y1, (.34, .56, .78))):
            for q in zz: beam((cx - w / 2, yy, q), (cx + w / 2, yy, q), .035, .15, tone=.8)
        block((cx - w / 2 + .03, y0 + .03, .30), (cx + w / 2 - .03, y1 - .03, .49), "linen", .8, .05)
        block((cx - .30, y1 - .46, .47), (cx + .30, y1 - .08, .60), "linen", 1, .055, .012)
        def cover(u, v, k=k):
            side = min(1, max(0, abs(u - .5) * 2 - .89) / .11); fold = math.sin(u * 17 + v * 5) * .006 + math.sin(v * 11) * .006
            if k == 0: fold += (math.sin(u * 9 + v * 13) * .035 + math.sin(v * 19 - u * 6) * .022) * (1 - side) + max(0, v - .75) * .34   # thrown back this morning
            return .53 + max(fold, -.02) - side * .24
        cloth(cx - w / 2 - .035, cx + w / 2 + .035, y0 + .05, y0 + (1.18 if k == 0 else 1.45), cover, "blanket" if k == 0 else "blanket2", 1, 22)
        hull(f"Bed{k}", (cx - w / 2 - .04, y0 - .04, 0), (cx + w / 2 + .04, y1 + .04, .7))
    chest = (3.02, .02); block((chest[0] - .3, chest[1] - .28, .0), (chest[0] + .3, chest[1] + .28, .42), "wood", .55, .02); beam((chest[0] - .32, chest[1], .45), (chest[0] + .32, chest[1], .45), .60, .06, tone=.6)
    hull("Chest", (2.7, -.3, 0), (3.4, .34, .5))
    # table, two stools, two bowls; the second supper of the last scene is placed by the game
    tx, ty = -.75, -.55
    for k in range(4): v = ty - .33 + k * .22; beam((tx - .78, v, .73), (tx + .78, v, .73), .215, .045, tone=.95)
    for sx in (-1, 1):
        beam((tx + sx * .62, ty - .36, .68), (tx + sx * .62, ty + .36, .68), .07, .06, tone=.7)
        for sy in (-1, 1): beam((tx + sx * .62, ty + sy * .32, 0), (tx + sx * .62, ty + sy * .32, .68), .075, .075, tone=.75)
    beam((tx - .62, ty, .2), (tx + .62, ty, .2), .05, .08, tone=.7); hull("Table", (tx - .78, ty - .44, 0), (tx + .78, ty + .44, .75))
    for sx, sy in ((-.34, -.78), (.34, .78)):
        lathe((tx + sx, ty + sy, .43), [(.15, 0), (.17, .01), (.17, .04), (.16, .045), (.001, .045)], "wood", 18, .85)
        for q in range(3): a = q * math.tau / 3 + .4; beam((tx + sx + math.cos(a) * .15, ty + sy + math.sin(a) * .15, 0), (tx + sx + math.cos(a) * .09, ty + sy + math.sin(a) * .09, .43), .035, .035, tone=.7)
    candle((tx + .05, ty + .02, .752), .1); lathe((tx + .55, ty + .14, .752), [(.055, 0), (.075, .05), (.07, .13), (.045, .17), (.06, .2), (.05, .19), (.035, .16), (.001, .15)], "clay")
    # what a ferrywoman keeps: oars on the wall, a coil of rope, a shelf
    for k, z in enumerate((1.75, 1.95)): beam((-2.9 + k * .1, y - .13, z), (-.75 + k * .1, y - .13, z + .05), .045, .045, tone=.9); beam((-1.2 + k * .1, y - .13, z + .035), (-.62 + k * .1, y - .13, z + .053), .02, .17, tone=.9)
    for u in (-2.6, -1.4): beam((u, y - .02, 1.68), (u, y - .2, 1.68), .03, .03, "iron", bevel=0)
    for q in range(5):
        r, z = .2 - q * .012, .03 + q * .045; co = [(-2.75 + math.cos(a / 24 * math.tau) * (r + math.cos(b / 6 * math.tau) * .024), 2.25 + math.sin(a / 24 * math.tau) * (r + math.cos(b / 6 * math.tau) * .024), z + math.sin(b / 6 * math.tau) * .024) for a in range(24) for b in range(6)]
        add("rope", co, [(a * 6 + b, ((a + 1) % 24) * 6 + b, ((a + 1) % 24) * 6 + (b + 1) % 6, a * 6 + (b + 1) % 6) for a in range(24) for b in range(6)], "linen", .7, True)
    beam((x - .16, -2.4, 1.5), (x - .16, -.9 - .9, 1.5), .26, .035, tone=.7)
    for q in range(3): lathe((x - .16, -2.28 + q * .19, 1.518), [(.05, 0), (.065, .05), (.055, .12), (.035, .145), (.04, .16), (.001, .15)], "clay", 14, random.uniform(.6, 1))
    shell(x, y, h); save("house", 30000)

def bowl(name, plate):
    start(); o = lathe((0, 0, 0), [(.035, 0), (.045, .006), (.085, .04), (.095, .062), (.09, .062), (.078, .04), (.05, .024), (.001, .022)] if not plate else [(.07, 0), (.09, .006), (.13, .02), (.128, .024), (.085, .012), (.001, .011)], "clay", 24)
    if name == "bowl": lathe((0, 0, .046), [(.079, 0), (.04, .001), (.001, .001)], "soup", 20)
    if name == "plate":                       # supper under a cloth
        co = lambda u, v: .012 + .085 * max(0, 1 - ((u - .5) ** 2 + (v - .5) ** 2) * 5.2) ** .6 + .004 * math.sin(math.atan2(v - .5, u - .5) * 9)
        cloth(-.15, .15, -.15, .15, co, "linen", 1, 20)
    save(name, 3000)

def oath_house():
    start(); x, y, h = 4.2, 5.5, 4.6
    slits = [(2.2, 2.7, 1.7, 3.7), (5.25, 5.75, 1.7, 3.7), (8.3, 8.8, 1.7, 3.7)]; tall = (3.5, 4.9, 1.7, 4.1)
    wall((-x, y), (-x, -y), h, slits, (.8, .42)); wall((x, -y), (x, y), h, slits, (.8, .42)); wall((x, y), (-x, y), h, [tall], (.8, .42)); wall((-x, -y), (x, -y), h, [(3.45, 4.95, 0, 2.6)], (.8, .42)); floor(x, y)
    for s in (-1, 1):
        for a, b, _, _ in slits: q = (y - a, y - b) if s < 0 else (a - y, b - y); u = s * (x + .3); f = [(u, q[0], 1.6), (u, q[1], 1.6), (u, q[1], 3.8), (u, q[0], 3.8)]; add("sky", f, [(3, 2, 1, 0), (0, 1, 2, 3)][:1] if s > 0 else [(0, 1, 2, 3)] if q[0] < q[1] else [(3, 2, 1, 0)], "sky")
    add("sky", [(-.8, y + .3, 1.6), (.8, y + .3, 1.6), (.8, y + .3, 4.2), (-.8, y + .3, 4.2)], [(0, 1, 2, 3)], "sky")
    for u in (-.7, 0, .7): block((u - .05, y + .02, 1.7), (u + .05, y + .14, 4.1), "stone", .7, .012)
    block((-.85, y - .1, 1.58), (.85, y + .25, 1.7), "stone", .85, .02); door(0, -y, 1.5, 2.54)
    for s in (-1, 1):                         # pillars carry the beams
        for v in (-3.3, 0, 3.3):
            u = s * 2.75; block((u - .3, v - .3, 0), (u + .3, v + .3, .28), "stone", .75, .03, .006); lathe((u, v, .28), [(.25, 0), (.22, .05), (.205, 1.2), (.2, 3.15), (.24, 3.22)], "stone", 20, .82); block((u - .3, v - .3, 3.48), (u + .3, v + .3, 3.75), "stone", .8, .03, .006)
            hull(f"Pillar{s}{v}", (u - .3, v - .3, 0), (u + .3, v + .3, h))
        beam((s * 2.75, -y, 3.87), (s * 2.75, y, 3.87), .26, .24, tone=.5, bevel=.02)
    for v in (-4.4, -3.3, -2.2, -1.1, 0, 1.1, 2.2, 3.3, 4.4): beam((-x, v, 4.1), (x, v, 4.1), .2, .24, tone=.45, bevel=.02)
    for k in range(22): v = -y + 2 * y * (k + .5) / 22; beam((-x, v, 4.27), (x, v, 4.27), 2 * y / 22 - .008, .05, tone=.35, bevel=0)
    # the stone table on two steps
    block((-2.1, 1.9, 0), (2.1, 4.3, .14), "stone", .7, .02); block((-1.75, 2.25, .14), (1.75, 4.0, .28), "stone", .78, .02)
    hull("Step1", (-2.1, 1.9, 0), (2.1, 4.3, .14)); hull("Step2", (-1.75, 2.25, .1), (1.75, 4.0, .28))
    for u in (-1.0, 1.0): block((u - .18, 2.75, .28), (u + .18, 3.35, 1.06), "stone", .72, .03, .01)
    block((-1.5, 2.6, 1.06), (1.5, 3.5, 1.2), "stone", .95, .025, .004); hull("Table", (-1.5, 2.6, .28), (1.5, 3.5, 1.2))
    # five pages, each with its sign. The game marks which ones can be sworn.
    ink = lambda pts, cx, w=.012, close=False: [beam((cx + a[0], 2.93 + a[1], 1.219), (cx + b[0], 2.93 + b[1], 1.219), w, .003, "ink", bevel=0) for a, b in zip(pts, pts[1:] + (pts[:1] if close else []))][:len(pts) - (0 if close else 1)]
    arc = lambda r, a0, a1, n, ox=0, oy=0: [(ox + math.cos(a0 + (a1 - a0) * i / n) * r, oy + math.sin(a0 + (a1 - a0) * i / n) * r) for i in range(n + 1)]
    for k in range(5):
        cx = -1.1 + k * .55; cloth(cx - .17, cx + .17, 2.71, 3.15, lambda u, v: 1.209 + .012 * max(0, abs(u - .5) * 2 - .75) * 4 * (.6 + .4 * v), "paper", random.uniform(.85, 1), 8)
        ink([(-.13, -.185), (.13, -.185), (.13, .185), (-.13, .185)], cx, .004, True)
        if k == 0: ink([(0, -.13), (0, .13)], cx, .018); ink([(-.045, -.07), (.045, -.07)], cx)
        if k == 1: ink([(-.075, .1), (.075, .1), (.075, 0), (0, -.12), (-.075, 0)], cx, .014, True); ink([(0, .1), (0, -.1)], cx, .008)
        if k == 2: ink([(0, .13), (.05, .04), (.065, -.05), (.03, -.11), (-.03, -.11), (-.065, -.05), (-.02, .02)], cx, .014, True); ink([(0, .0), (.02, -.05), (0, -.085), (-.02, -.05)], cx, .009, True)
        if k == 3: ink(arc(.09, 0, math.tau, 18), cx, .012); ink([(0, -.05), (0, .05)], cx, .014); ink([(-.05, 0), (.05, 0)], cx, .014)
        if k == 4: ink(arc(.13, -1.2, 1.2, 10, -.06), cx, .013); ink([(-.013, -.121), (-.013, .121)], cx, .005); ink([(-.09, 0), (.1, 0)], cx, .008); ink([(.07, .025), (.1, 0), (.07, -.025)], cx, .008)
    for u in (-1.4, -.83, -.28, .28, .83, 1.4): candle((u, 3.36, 1.2), random.uniform(.08, .2), .02)
    block((-.3, 3.52, .28), (.3, 3.9, 1.35), "wood", .6, .02); hull("Desk", (-.3, 3.5, .28), (.3, 3.95, 1.4))      # the register on its stand
    for s in (-1, 1): cloth(min(0, s * .27), max(0, s * .27), 3.56, 3.88, lambda u, v, s=s: 1.37 + .02 * math.sin((u if s > 0 else 1 - u) * math.pi), "paper", .9, 8)
    for s in (-1, 1):
        for v in (-3.9, -2.7, -1.5, -.3):     # benches
            beam((s * 1.0, v, .44), (s * 2.35, v, .44), .3, .05, tone=.75)
            for u in (1.15, 2.2): beam((s * u, v, 0), (s * u, v, .42), .26, .05, tone=.65)
            hull(f"Bench{s}{v}", (min(s * 1.0, s * 2.35), v - .16, 0), (max(s * 1.0, s * 2.35), v + .16, .46))
        for v in (-1.65, 1.65):               # banners of the Canon between the slits
            u = s * (x - .1); n = 10; co = [(u - s * .03 * math.sin(i / n * math.pi * 3), v - .35 + .7 * i / n, 3.7 - j / n * 2.2 - (.18 * (1 - abs(i / n - .5) * 2) if j == n else 0)) for j in range(n + 1) for i in range(n + 1)]
            add("banner", co, [f if s > 0 else f[::-1] for f in [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(n) for i in range(n)]], "banner", 1, True); beam((u, v - .42, 3.72), (u, v + .42, 3.72), .035, .035)
    shell(x, y, h); save("oath_house", 40000)

def house_front():
    """The same house from outside, for the shore. The front looks along -Y; walk round it, not into it."""
    start(); x, y, h = 2.9, 1.8, 2.3
    wall((-x, -y), (-x, y), h, size=(.55, .3)); wall((x, y), (x, -y), h, size=(.55, .3))                    # from outside, left and right change places
    wall((x, -y), (-x, -y), h, [(1.0, 1.95, 0, 2.02), (3.9, 4.6, 1.0, 1.7)], (.55, .3))
    dx = x - 1.475                            # the door, slightly inside the wall
    for k in range(6): u = dx - .475 + .95 * (k + .5) / 6; beam((u, -y + .08, .02), (u, -y + .08, 2.0), .15, .05, tone=.55)
    for z in (.35, 1.6): beam((dx - .44, -y + .04, z), (dx + .44, -y + .04, z), .035, .13, tone=.45)
    for u in (dx - .53, dx + .53): beam((u, -y, 0), (u, -y, 2.06), .13, .2, tone=.5)
    beam((dx - .7, -y, 2.1), (dx + .7, -y, 2.1), .22, .17, tone=.5); block((dx - .7, -y - .5, -.1), (dx + .7, -y, .06), "stone", .7, .02)
    a, b = x - 4.6, x - 3.9; add("glow", [(a, -y + .1, 1.0), (b, -y + .1, 1.0), (b, -y + .1, 1.7), (a, -y + .1, 1.7)], [(0, 1, 2, 3)], "glow")
    for p, q in (((a, 1.0), (b, 1.0)), ((a, 1.7), (b, 1.7)), ((a, 1.0), (a, 1.7)), ((b, 1.0), (b, 1.7)), (((a + b) / 2, 1.0), ((a + b) / 2, 1.7)), ((a, 1.35), (b, 1.35))): beam((p[0], -y, p[1]), (q[0], -y, q[1]), .06, .06, tone=.55)
    ridge, over = 1.75, .4; run = y + over; slope = ridge / y                                                  # wooden shingles on both sides of the ridge
    for s in (-1, 1):
        for r in range(11):
            u = -x - .3
            while u < x + .3:
                w = min(random.uniform(.18, .4), x + .3 - u); f0, f1 = r / 11, (r + 1.35) / 11; lift = .05 + random.uniform(0, .02)
                p = lambda f, up: (s * run * (1 - f), h + ridge - slope * run * (1 - f) + up); lo, hi_ = p(f0, lift), p(min(f1, 1), .015)
                add("shingle", [(u + .004, lo[0], lo[1]), (u + w - .004, lo[0], lo[1]), (u + w - .004, hi_[0], hi_[1]), (u + .004, hi_[0], hi_[1]), (u + .004, lo[0], lo[1] - .035), (u + w - .004, lo[0], lo[1] - .035)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0), (4, 5, 1, 0) if s < 0 else (0, 1, 5, 4)], "wood", random.uniform(.3, .55)); u += w
        add("boards", [(-x - .3, s * (run - .04), h + ridge - slope * run), (x + .3, s * (run - .04), h + ridge - slope * run), (x + .3, 0, h + ridge - .01), (-x - .3, 0, h + ridge - .01)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], "wood", .12)      # nothing shows between the shingles
        add("gable", [(s * x, -y, h), (s * x, y, h), (s * x, 0, h + ridge)], [(0, 1, 2) if s > 0 else (2, 1, 0)], "plaster", .5)
        for v in (-1, 1): beam((s * (x + .06), v * run, h + ridge - slope * run + .03), (s * (x + .06), 0, h + ridge + .05), .08, .16, tone=.4)
    block((-x + .1, -.35, h), (-x + .8, .35, h + ridge + .7), "stone", .7, .04, .02); beam((-x - .32, 0, h + ridge + .06), (x + .32, 0, h + ridge + .06), .16, .1, tone=.35)
    hull("House", (-x - .1, -y - .05, 0), (x + .1, y + .1, h + ridge)); save("house_front", 20000)

def street():
    """Harbour street: cobbles, the quay with its steps, the front of the oath house and the bell. The houses are house_front, placed by street.gd.
    You walk along +Y (-Z in Godot) to the oath house at y = 13.5. The sea is on the +X side from y = -2.5 on."""
    start(); q = 5.2                          # the edge of the quay
    nx, ny = 34, 72; co = [(-9 + (q + 9) * i / nx, -21 + 36 * j / ny, random.uniform(-.012, .012)) for j in range(ny + 1) for i in range(nx + 1)]
    g = add("cobbles", co, [(j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i) for j in range(ny) for i in range(nx)], "cobble", 1, True)
    tones = [random.uniform(.55, 1) * (.72 if abs(c[0] + .3) > 3.6 else 1) for c in co]     # dirtier along the walls
    for l in g.data.loops: g.data.color_attributes["Col"].data[l.index].color = shade(tones[l.vertex_index])
    hull("Ground", (-9, -21, -.5), (q, 15, 0))
    for r in range(4):                        # the quay down to the water
        v = -21.0
        while v < 15:
            w = random.uniform(.6, 1.3); block((q - .35, v, -.5 * (r + 1)), (q + random.uniform(0, .04), min(v + w, 15) - .015, -.5 * r - .012), "stone", random.uniform(.45, .8) * (1 - .12 * r), .025, .008); v += w
    for a, b in ((-2.5, 4.0), (6.0, 13.3)):   # the low wall, open at the steps
        v = a
        while v < b - .01:
            w = min(random.uniform(.55, 1.1), b - v); w = b - v if b - v - w < .3 else w
            block((q - .42, v, 0), (q, v + w - .012, .55), "stone", random.uniform(.6, .95), .03, .012); block((q - .5, v, .56), (q + .06, v + w - .01, .70), "stone", random.uniform(.75, 1), .03, .008); v += w
        hull(f"Quay{a}", (q - .5, a, 0), (q + .1, b, 2.5))
    for k in range(8): block((q + .34 * k - .02, 4.02, -.22 * (k + 1) - .5), (q + .34 * (k + 1), 5.98, -.22 * (k + 1)), "stone", random.uniform(.55, .8), .02, .006)
    hull("Steps", (q + .05, 4, 0), (q + .3, 6, 2.5))
    # the front of the oath house
    f, l, r, h, top = 13.5, -5.4, 4.4, 5.2, 8.6; m = (l + r) / 2
    wall((r, f), (l, f), h, [(3.8, 6.0, 0, 2.95), (1.5, 2.05, 2.0, 4.2), (7.75, 8.3, 2.0, 4.2)], (.85, .44))
    for a, b in ((1.5, 2.05), (7.75, 8.3)): add("glow", [(r - b, f + .12, 2.0), (r - a, f + .12, 2.0), (r - a, f + .12, 4.2), (r - b, f + .12, 4.2)], [(0, 1, 2, 3)], "glow"); block((r - b - .1, f - .16, 1.86), (r - a + .1, f + .1, 2.0), "stone", .9, .02)
    add("gable", [(l, f, h), (r, f, h), (m, f, top)], [(0, 1, 2)], "stone", .62)
    for s, e in ((-1, l), (1, r)):
        side = [(e, f, 0), (e, f + 6, 0), (e, f + 6, h), (e, f, h)]; add("side", side, [(3, 2, 1, 0) if s < 0 else (0, 1, 2, 3)], "stone", .5)
        roof = [(e + s * .45, f - .4, h - .3), (m, f - .4, top + .08), (m, f + 6, top + .08), (e + s * .45, f + 6, h - .3)]; add("roof", roof, [(0, 3, 2, 1) if s < 0 else (0, 1, 2, 3)], "wood", .4)
        beam((e + s * .45, f - .36, h - .28), (m, f - .36, top + .1), .12, .26, tone=.42)
        u = m + s * 2.15; n = 10; w = [(u - .36 + .72 * i / n, f - .10 - .03 * math.sin(i / n * 9), 4.5 - j / n * 2.3 - (.18 * (1 - abs(i / n - .5) * 2) if j == n else 0)) for j in range(n + 1) for i in range(n + 1)]
        add("banner", w, [(j * (n + 1) + i, (j + 1) * (n + 1) + i, (j + 1) * (n + 1) + i + 1, j * (n + 1) + i + 1) for j in range(n) for i in range(n)], "banner", 1, True); beam((u - .44, f - .1, 4.52), (u + .44, f - .1, 4.52), .04, .04)
    for s in (-1, 1):
        for k in range(5): a = m + s * 1.05 * k / 5; b = m + s * 1.05 * (k + 1) / 5; beam(((a + b) / 2, f + .1, .3), ((a + b) / 2, f + .1, 2.9), .205, .07, tone=.5)
        for z in (.75, 2.35): beam((m + s * .08, f + .04, z), (m + s * .98, f + .04, z), .03, .12, "iron")
        beam((m + s * 1.17, f - .04, 0), (m + s * 1.17, f - .04, 3.05), .2, .26, tone=.45)
    beam((m - 1.4, f - .04, 3.08), (m + 1.4, f - .04, 3.08), .28, .24, tone=.45)
    for k in range(2): block((m - 1.9 + .35 * k, f - 1.0 + .45 * k, .14 * k), (m + 1.9 - .35 * k, f + .1, .14 * (k + 1)), "stone", .8, .025, .006)
    hull("Oath", (l, f - .1, 0), (r, f + 1, h)); hull("Stair", (m - 1.9, f - 1.0, 0), (m + 1.9, f, .14))
    # the bell in its frame
    x, y = -3.9, 11.4
    for s in (-1, 1):
        beam((x + s * .8, y, 0), (x + s * .62, y, 3.5), .2, .2, tone=.55, bevel=.02); beam((x + s * .8, y - .55, .05), (x + s * .8, y + .55, .05), .2, .16, tone=.5); beam((x + s * .8, y - .5, .1), (x + s * .72, y, 1.3), .12, .12, tone=.5); beam((x + s * .8, y + .5, .1), (x + s * .72, y, 1.3), .12, .12, tone=.5)
        add("cap", [(x - 1.1, y + s * .75, 3.55), (x + 1.1, y + s * .75, 3.55), (x + 1.1, y, 4.15), (x - 1.1, y, 4.15)], [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], "wood", .4)
    beam((x - .85, y, 3.45), (x + .85, y, 3.45), .22, .24, tone=.5, bevel=.02)
    beam((x + .32, y - .1, 1.0), (x + .3, y - .02, 3.3), .03, .03, "linen", .6, 0); hull("Bell", (x - .95, y - .6, 0), (x + .95, y + .6, 3))
    # planks close the gaps between the houses
    for a, b, v in ((-4.75, -4.75, -9.5), (-4.75, -4.75, -2.5), (-4.75, -4.75, 4.5), (4.8, 4.8, -9.5)):
        for k in range(7): beam((a, v - .75 + .22 * k, 0), (a + random.uniform(-.02, .02), v - .75 + .22 * k, random.uniform(1.7, 2.1)), .05, .2, tone=random.uniform(.4, .7))
    hull("Left", (-5.4, -21, 0), (-4.65, 15, 3)); hull("Right", (4.7, -21, 0), (5.3, -2.4, 3)); hull("Back", (-9, -17.4, 0), (6, -16.9, 3))
    save("street", 60000)

def bell():
    """Hangs from its own origin, so the game can swing it."""
    start(); lathe((0, 0, -1), [(.46, 0), (.44, .05), (.36, .2), (.30, .5), (.27, .72), (.16, .84), (.05, .88), (.05, 1.0)], "bronze", 28); beam((0, 0, -1.15), (0, 0, -.6), .05, .05, "iron"); save("bell", 2000)

house(); house_front(); bowl("bowl", False); bowl("plate", True); oath_house(); street(); bell()
