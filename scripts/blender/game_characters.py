"""Build the player and the Hollow for the game: MPFB body, CC0 clothes recoloured as wool and leather, retargeted clips.
blender -b --factory-startup --python-exit-code 1 -P game_characters.py -- UAL1.glb UAL2.glb out_dir
Needs MPFB with the MakeHuman system assets. The clips come from Quaternius' Universal Animation Library 1 and 2 (CC0).
The source and MPFB's game_engine skeleton share bone names, so rotations and the hip movement are both copied."""
import bpy, sys, os, math, addon_utils
from mathutils import Vector, Matrix, kdtree
ual1, ual2, out = map(os.path.abspath, sys.argv[sys.argv.index("--") + 1:])
# new name: (library, source clip). "-loop" makes Godot repeat it.
PLAYER = {"Idle-loop": (1, "Idle_Loop"), "SwordIdle-loop": (1, "Sword_Idle"), "Run-loop": (1, "Sprint_Loop"), "Roll": (1, "Roll"), "Hit": (1, "Hit_Chest"), "Death": (1, "Death01"),
          "SwordA": (2, "Sword_Regular_A"), "SwordB": (2, "Sword_Regular_B"), "SwordC": (2, "Sword_Regular_C"), "SwordCombo": (2, "Sword_Regular_Combo"),
          "SwordDash": (2, "Sword_Dash"), "Shoot": (1, "Spell_Simple_Shoot"), "Throw": (2, "OverhandThrow"), "Charge-loop": (1, "Spell_Simple_Idle_Loop")}
HOLLOW = {"Idle-loop": (2, "Zombie_Idle_Loop"), "Walk-loop": (1, "Jog_Fwd_Loop"), "Scratch": (2, "Zombie_Scratch"),
          "Hit": (1, "Hit_Chest"), "Death": (1, "Death01")}
sc = bpy.context.scene
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.fps = 30
if not addon_utils.enable("bl_ext.blender_org.mpfb", default_set=True): sys.exit("MPFB is not installed")
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService
from bl_ext.blender_org.mpfb.services.exportservice import ExportService
from bl_ext.blender_org.mpfb.services.locationservice import LocationService
DATA = LocationService.get_user_data()

def material(name, colour=(1, 1, 1), rough=.85, image=None, normal=None, alpha=False, size=1024):
    m = bpy.data.materials.new(name); t = m.node_tree; b = next(n for n in t.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs["Base Color"].default_value = (*colour, 1); b.inputs["Roughness"].default_value = rough
    def tex(path, data=False):
        im = bpy.data.images.load(os.path.join(DATA, path), check_existing=True)
        if im.size[0] > size: im.scale(size, size); im.pack()
        if data: im.colorspace_settings.name = 'Non-Color'
        n = t.nodes.new('ShaderNodeTexImage'); n.image = im; return n
    if image:
        n = tex(image); t.links.new(n.outputs["Color"], b.inputs["Base Color"])
        if alpha: t.links.new(n.outputs["Alpha"], b.inputs["Alpha"])
    if normal:
        k = t.nodes.new('ShaderNodeNormalMap'); t.links.new(tex(normal, True).outputs["Color"], k.inputs["Color"]); t.links.new(k.outputs["Normal"], b.inputs["Normal"])
    return m

def dress(ob, *mats):
    ob.data.materials.clear()
    for m in mats: ob.data.materials.append(m)

# --- body and clothes
macro = TargetService.get_default_macro_info_dict()
macro.update(height=.62, gender=.85, age=.45, muscle=.65, weight=.45)
body = HumanService.create_human(macro_detail_dict=macro)
rig = HumanService.add_builtin_rig(body, "game_engine")
TargetService.bake_targets(body)
def wear(path, kind): return HumanService.add_mhclo_asset(os.path.join(DATA, path), body, asset_type=kind, subdiv_levels=0, material_type="NONE")
suit = wear("clothes/male_casualsuit02/male_casualsuit02.mhclo", "Clothes"); shoes = wear("clothes/shoes01/shoes01.mhclo", "Clothes")
hair = wear("hair/short02/short02.mhclo", "Hair"); eyes = wear("eyes/low-poly/low-poly.mhclo", "Eyes"); brows = wear("eyebrows/eyebrow001/eyebrow001.mhclo", "Eyebrows")
ExportService.bake_modifiers_remove_helpers(body, bake_masks=True, remove_helpers=True)
bpy.context.view_layer.update()
bone = {b.name: rig.matrix_world @ b.head_local for b in rig.data.bones}
hip, knee = bone["pelvis"].z, bone["calf_l"].z

N = "clothes/male_casualsuit02/male_casualsuit02_normal.png"
wool, trousers = material("tunic", (.36, .28, .18), .95, normal=N), material("trousers", (.10, .075, .055), .95, normal=N)
leather = material("leather", (.085, .045, .025), .55)
dress(body, material("skin", rough=.6, image="skins/young_asian_male/young_lightskinned_male_diffuse3.png"))
dress(hair, material("hair", rough=.7, image="hair/short02/short02_diffuse.png", alpha=True)); dress(eyes, material("eyes", rough=.2, image="eyes/materials/brown_eye.png", size=256))
dress(brows, material("brows", image="eyebrows/eyebrow001/eyebrow001.png", alpha=True, size=256))
dress(shoes, material("shoes", (.05, .03, .02), .6, normal="clothes/shoes01/shoes01_normal.png"))
dress(suit, wool, trousers)
# shirt and trousers are separate pieces of one mesh: a piece whose middle is above the hip is shirt
me = suit.data; link = {v.index: v.index for v in me.vertices}
def find(i):
    while link[i] != i: link[i] = link[link[i]]; i = link[i]
    return i
for e in me.edges: link[find(e.vertices[0])] = find(e.vertices[1])
tops = {}
for v in me.vertices: tops.setdefault(find(v.index), []).append((suit.matrix_world @ v.co).z)
shirt = {k for k, z in tops.items() if (min(z) + max(z)) / 2 > hip}
if not 0 < len(shirt) < len(tops): sys.exit(f"cannot tell shirt from trousers: {[(min(z), max(z)) for z in tops.values()]}")
for p in me.polygons: p.material_index = 0 if find(p.vertices[0]) in shirt else 1

# --- tunic skirt and belt: rings draped round the widest point of the clothes, weights copied from the nearest cloth
cloth = [suit.matrix_world @ v.co for v in me.vertices]; names = {g.index: g.name for g in suit.vertex_groups}
tree = kdtree.KDTree(len(cloth)); [tree.insert(c, i) for i, c in enumerate(cloth)]; tree.balance()
SEG = 32; waist = hip + .07; mid = Vector((0, bone["pelvis"].y, 0))
def ring(z, margin, least=None):
    r = [0.0] * SEG
    for c in cloth:
        if abs(c.z - z) < .05 and abs(c.x) < .35:
            i = round(math.atan2(c.x, -(c.y - mid.y)) / math.tau * SEG) % SEG; d = math.hypot(c.x, c.y - mid.y)
            for k in (-1, 0, 1): r[(i + k) % SEG] = max(r[(i + k) % SEG], d)
    r = [(r[i - 1] + r[i] * 2 + r[(i + 1) % SEG]) / 4 + margin for i in range(SEG)]
    return [max(a, b) for a, b in zip(r, least)] if least else r
def tube(name, rows, mat):
    co = [Vector((math.sin(i / SEG * math.tau) * r[i], mid.y - math.cos(i / SEG * math.tau) * r[i], z)) for z, r in rows for i in range(SEG)]
    faces = [(a * SEG + i, a * SEG + (i + 1) % SEG, (a + 1) * SEG + (i + 1) % SEG, (a + 1) * SEG + i) for a in range(len(rows) - 1) for i in range(SEG)]
    m = bpy.data.meshes.new(name); m.from_pydata(co, [], faces); m.uv_layers.new(); m.shade_smooth(); o = bpy.data.objects.new(name, m); sc.collection.objects.link(o)
    m.materials.append(mat)
    for i, c in enumerate(co):
        w = {}
        near = tree.find_n(c, 14)
        for _, j, d in near:
            for g in me.vertices[j].groups:
                if names[g.group] in bone: w[names[g.group]] = w.get(names[g.group], 0) + g.weight / (d + .02)
        top = sorted(w.items(), key=lambda x: -x[1])[:4]; s = sum(v for _, v in top)
        for n, v in top: (o.vertex_groups.get(n) or o.vertex_groups.new(name=n)).add([i], v / s, 'REPLACE')
    o.parent = rig; o.modifiers.new("Armature", 'ARMATURE').object = rig
    return o
rows, r = [], None
for k in range(7):
    z = waist - (waist - (knee + .13)) * k / 6; r = ring(z, .012 + .005 * k, [x + .002 for x in r] if r else None); rows.append((z, r))
plain = material("tunic_skirt", (.36, .28, .18), .95); plain.use_backface_culling = False
skirt = tube("skirt", rows, plain)
b0 = [x + .008 for x in rows[0][1]]; b1 = [x + .016 for x in rows[0][1]]
belt = tube("belt", [(waist + .03, [x - .012 for x in b0]), (waist + .028, b1), (waist - .022, b1), (waist - .026, [x - .012 for x in b0])], leather)

# --- the Hollow: same body, face worn away, one material, light enough for a crowd
def copy(o):
    n = o.copy(); n.data = o.data.copy(); sc.collection.objects.link(n); return n
face = copy(body); fm = face.data; head = bone["head"]
near = [[] for _ in fm.vertices]
for e in fm.edges: a, b = e.vertices; near[a].append(b); near[b].append(a)
pos = [face.matrix_world @ v.co for v in fm.vertices]
soft = {i: min(1, max(0, (head.y - .02 - c.y) / .05)) for i, c in enumerate(pos) if c.z > head.z - .03 and c.y < head.y - .02}
for _ in range(150):
    new = {i: pos[i].lerp(sum((pos[j] for j in near[i]), Vector()) / len(near[i]), .6 * s) for i, s in soft.items() if near[i]}
    for i, c in new.items(): pos[i] = c
inv = face.matrix_world.inverted()
for i in soft: fm.vertices[i].co = inv @ pos[i]
parts = [face] + [copy(o) for o in (suit, shoes, skirt)]
bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = face; bpy.ops.object.join()
husk = bpy.context.view_layer.objects.active; husk.name = "SK_Hollow"; dress(husk, material("husk", (.05, .055, .07), .95))
for p in husk.data.polygons: p.material_index = 0
husk.data.calc_loop_triangles(); d = husk.modifiers.new("d", 'DECIMATE'); d.ratio = min(1, 9000 / len(husk.data.loop_triangles))
husk.modifiers.move(len(husk.modifiers) - 1, 0); bpy.ops.object.modifier_apply(modifier="d")
bpy.ops.object.select_all(action='DESELECT')
hero = [body, suit, shoes, hair, eyes, brows, skirt, belt]
for o in hero: o.select_set(True)
bpy.context.view_layer.objects.active = body; bpy.ops.object.join(); body.name = "SK_Player"
for o in (body, husk):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
    for g in [g for g in o.vertex_groups if g.name not in bone]: o.vertex_groups.remove(g)
    bpy.ops.object.vertex_group_limit_total(limit=4); bpy.ops.object.vertex_group_normalize_all(lock_active=False)

# --- clips
def load(path):
    acts, old = set(bpy.data.actions), set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path)
    new = set(bpy.data.objects) - old; arm = next(o for o in new if o.type == 'ARMATURE')
    for o in new - {arm}: bpy.data.objects.remove(o)
    return arm, {a.name.split(".")[0]: a for a in set(bpy.data.actions) - acts}
lib = {1: load(ual1), 2: load(ual2)}
AIM = {}
for s in "lr":
    AIM.update({f"upperarm_{s}": f"lowerarm_{s}", f"lowerarm_{s}": f"hand_{s}", f"hand_{s}": f"middle_01_{s}", f"thigh_{s}": f"calf_{s}", f"calf_{s}": f"foot_{s}"})
    for f in ("thumb", "index", "middle", "ring", "pinky"): AIM.update({f"{f}_01_{s}": f"{f}_02_{s}", f"{f}_02_{s}": f"{f}_03_{s}"})
order = [b for b in rig.data.bones]; rest = {b.name: b.matrix_local.copy() for b in order}
def retarget(name, which, clip):
    src, acts = lib[which]
    if clip not in acts: sys.exit(f"no clip {clip}")
    act = acts[clip]; src.animation_data_create().action = act; src.animation_data.action_slot = act.slots[0]
    W = src.matrix_world; wq = W.to_quaternion(); SB = src.data.bones
    sname = {b.name: next((x for x in (b.name, b.name.capitalize(), b.name.lower()) if x in SB), None) for b in order}
    at = lambda n: W @ SB[sname[n]].head_local
    fix = {}
    for b in order:
        n = b.name
        if n in AIM: fix[n] = (rest[AIM[n]].translation - rest[n].translation).rotation_difference(at(AIM[n]) - at(n))
        elif "_03_" in n: fix[n] = fix[n.replace("_03_", "_02_")]
    srest = {n: wq @ SB[s].matrix_local.to_quaternion() for n, s in sname.items() if s}
    scale = rest["pelvis"].translation.z / at("pelvis").z
    new = bpy.data.actions.new(name); rig.animation_data_create().action = new
    f0, f1 = map(round, act.frame_range); feet = {"l": [], "r": []}
    for f in range(f0, f1 + 1):
        sc.frame_set(f); R = {}
        for b in order:
            n, pb = b.name, rig.pose.bones[b.name]; up = b.parent.name if b.parent else None
            flat = (R[up] @ rest[up].to_quaternion().inverted() if up else Matrix().to_quaternion()) @ rest[n].to_quaternion()
            if n.lower() == "root" or not sname[n]: R[n] = flat; continue
            now = wq @ src.pose.bones[sname[n]].matrix.to_quaternion()
            R[n] = now @ srest[n].inverted() @ (fix[n] if n in fix else Matrix().to_quaternion()) @ rest[n].to_quaternion()
            pb.rotation_mode = 'QUATERNION'; q = flat.inverted() @ R[n]; q.make_compatible(pb.rotation_quaternion) if f > f0 else None
            pb.rotation_quaternion = q; pb.keyframe_insert("rotation_quaternion", frame=f - f0)
            if n == "pelvis":
                move = (W @ src.pose.bones[sname[n]].head - at(n)) * scale
                pb.location = rest[n].to_quaternion().inverted() @ move; pb.keyframe_insert("location", frame=f - f0)
        P = {}
        for b in order:                      # foot positions, for the walking speed and the floor check
            n = b.name
            P[n] = P[b.parent.name] + R[b.parent.name] @ (rest[b.parent.name].to_quaternion().inverted() @ (rest[n].translation - rest[b.parent.name].translation)) if b.parent else rest[n].translation.copy()
            if n == "pelvis": P[n] += move
        for s in "lr": feet[s].append(P[f"ball_{s}"].copy())
    speed = []
    for i in range(1, f1 - f0 + 1):
        s = min("lr", key=lambda s: feet[s][i].z + feet[s][i - 1].z); speed.append((feet[s][i].y - feet[s][i - 1].y) * 30)
    speed.sort(); low = min(p.z for s in "lr" for p in feet[s]) - rest["ball_l"].translation.z
    print(f"CLIP {name:12} {(f1 - f0) / 30:.2f}s  ground speed {speed[len(speed) // 2]:.2f} m/s  lowest foot {low * 100:+.1f} cm")
    return new

def export(ob, clips, path):
    acts = [retarget(n, *v) for n, v in clips.items()]
    bpy.ops.object.select_all(action='DESELECT'); rig.select_set(True); ob.select_set(True); bpy.context.view_layer.objects.active = rig
    rig.animation_data.action = None
    for pb in rig.pose.bones: pb.matrix_basis.identity()
    for n, a in zip(clips, acts):
        t = rig.animation_data.nla_tracks.new(); t.name = n; s = t.strips.new(n, 0, a); s.action_slot = a.slots[0]
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_animation_mode='NLA_TRACKS', export_image_format='WEBP', export_image_quality=85)
    for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
    for a in acts: bpy.data.actions.remove(a)
    ob.data.calc_loop_triangles(); print("RESULT", os.path.basename(path), "tris", len(ob.data.loop_triangles), "size", [round(max((ob.matrix_world @ v.co)[i] for v in ob.data.vertices) - min((ob.matrix_world @ v.co)[i] for v in ob.data.vertices), 2) for i in range(3)], "KB", os.path.getsize(path) // 1024)

export(body, PLAYER, os.path.join(out, "player.glb"))
export(husk, HOLLOW, os.path.join(out, "hollow.glb"))
