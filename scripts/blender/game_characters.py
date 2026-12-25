"""Build the people of the game: MPFB body, CC0 clothes recoloured as wool and leather, retargeted clips.
blender -b --factory-startup --python-exit-code 1 -P game_characters.py -- UAL1.glb UAL2.glb out_dir [man|woman|oda|scribe|hanno|nell|berit|joren|signe|ulf]
man: player.glb, mage.glb, hollow.glb. woman: player_f.glb, mage_f.glb. oda, scribe, hanno, nell, berit, joren, signe, ulf: one file each.
The player files hold three faces (shape keys Face1 and Face2, skins in out_dir/skins) and four hairstyles (SK_Hair0 to 3), chosen in game/avatar.gd.
Needs MPFB with the MakeHuman system assets. The clips come from Quaternius' Universal Animation Library 1 and 2 (CC0).
The source and MPFB's game_engine skeleton share bone names, so rotations and the hip movement are both copied."""
import bpy, sys, os, math, types, addon_utils
import numpy as np
from mathutils.bvhtree import BVHTree
from mathutils import Vector, Matrix, Quaternion, kdtree
args = sys.argv[sys.argv.index("--") + 1:]
ual1, ual2, out = map(os.path.abspath, args[:3]); WHO = args[3] if len(args) > 3 else "man"
RACES = [dict(asian=.33, caucasian=.33, african=.33), dict(asian=0, caucasian=1, african=0), dict(asian=0, caucasian=0, african=1)]
HAIRS = ["short02", "long01", "ponytail01", "afro01"]
# body shape, one skin per face, hair
CAST = {"man": (dict(height=.62, gender=.85, age=.45, muscle=.65, weight=.45), ["young_asian_male/young_lightskinned_male_diffuse3", "young_caucasian_male/young_lightskinned_male_diffuse", "young_african_male/young_darkskinned_male_diffuse"], HAIRS),
        "woman": (dict(height=.66, gender=.08, age=.45, muscle=.6, weight=.45), ["young_asian_female/young_lightskinned_female_diffuse3", "young_caucasian_female/young_lightskinned_female_diffuse", "young_african_female/young_darkskinned_female_diffuse"], HAIRS),
        "oda": (dict(height=.55, gender=.05, age=.86, muscle=.6, weight=.68), ["old_caucasian_female/old_lightskinned_female_diffuse"], ["ponytail01"]),
        "scribe": (dict(height=.6, gender=.95, age=.84, muscle=.35, weight=.35), ["old_caucasian_male/old_lightskinned_male_diffuse"], ["short04"]),
        "hanno": (dict(height=.5, gender=1, age=.8, muscle=.5, weight=.72), ["old_african_male/old_darkskinned_male_diffuse"], ["short02"]),
        "nell": (dict(height=.5, gender=.5, age=.17, muscle=.5, weight=.5), ["young_caucasian_female/young_lightskinned_female_diffuse"], ["ponytail01"]),
        "berit": (dict(height=.6, gender=.05, age=.66, muscle=.5, weight=.55), ["middleage_caucasian_female/middleage_lightskinned_female_diffuse"], ["ponytail01"]),
        "joren": (dict(height=.6, gender=.95, age=.64, muscle=.6, weight=.6), ["middleage_asian_male/middleage_lightskinned_male_diffuse2"], ["short04"]),
        "signe": (dict(height=.68, gender=.08, age=.45, muscle=.5, weight=.4), ["young_african_female/young_darkskinned_female_diffuse"], ["long01"]),
        "ulf": (dict(height=.55, gender=.95, age=.82, muscle=.4, weight=.3), ["old_asian_male/old_lightskinned_male_diffuse2"], ["short02"])}
SHAPE, SKINS, HAIR = CAST[WHO]
# new name: (library, source clip, mirrored). "-loop" makes Godot repeat it. The spells were made for the left hand; ours holds the wand in the right.
PLAYER = {"Idle-loop": (1, "Idle_Loop"), "SwordIdle-loop": (1, "Sword_Idle"), "WandIdle-loop": (1, "Idle_Torch_Loop", True),
          "Walk-loop": (1, "Walk_Loop"), "Jog-loop": (1, "Jog_Fwd_Loop"), "Run-loop": (1, "Sprint_Loop"),
          "Roll": (1, "Roll"), "Hit": (1, "Hit_Chest"), "Knockback": (2, "Hit_Knockback"), "Death": (1, "Death01"),
          "SwordA": (2, "Sword_Regular_A"), "SwordARec": (2, "Sword_Regular_A_Rec"), "SwordB": (2, "Sword_Regular_B"), "SwordBRec": (2, "Sword_Regular_B_Rec"),
          "SwordC": (2, "Sword_Regular_C"), "SwordCombo": (2, "Sword_Regular_Combo"), "SwordHeavy": (2, "Sword_Heavy_Combo"), "SwordChop": (1, "Sword_Attack"),
          "SwordDash": (2, "Sword_Dash"), "Shoot": (1, "Spell_Simple_Shoot", True), "SpellEnter": (1, "Spell_Simple_Enter", True), "SpellExit": (1, "Spell_Simple_Exit", True),
          "Charge-loop": (1, "Spell_Simple_Idle_Loop", True), "Throw": (2, "OverhandThrow"), "Jab": (1, "Punch_Jab"), "Cross": (1, "Punch_Cross"), "Hook": (2, "Melee_Hook")}
# without a weapon the hand is open; these keep it so
STORY = {"LieUp": (2, "LayToIdle"), "SitDown": (1, "Sitting_Enter"), "Sit-loop": (1, "Sitting_Idle_Loop"), "StandUp": (1, "Sitting_Exit"),
         "Talk-loop": (1, "Idle_Talking_Loop"), "Take": (1, "Interact"), "Eat": (2, "Consume")}
PEOPLE = {"Idle-loop": (1, "Idle_Loop"), "Walk-loop": (1, "Walk_Loop"), "Jog-loop": (1, "Jog_Fwd_Loop"), "Fold-loop": (2, "Idle_FoldArms_Loop"), "Sit-loop": (1, "Sitting_Idle_Loop"),
          "Talk-loop": (1, "Idle_Talking_Loop"), "Take": (1, "Interact"), "Kneel": (1, "Fixing_Kneeling"), "Yes": (2, "Yes")}
CYCLES = ("Walk-loop", "Jog-loop", "Run-loop")  # these start at the same foot, so the game can blend them step for step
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
def person(race):
    macro = TargetService.get_default_macro_info_dict(); macro.update(SHAPE, race=race)
    b = HumanService.create_human(macro_detail_dict=macro); r = HumanService.add_builtin_rig(b, "game_engine"); TargetService.bake_targets(b)
    def wear(path, kind): return HumanService.add_mhclo_asset(os.path.join(DATA, path), b, asset_type=kind, subdiv_levels=0, material_type="NONE")
    p = [b, wear("clothes/male_casualsuit02/male_casualsuit02.mhclo", "Clothes"), wear("clothes/shoes01/shoes01.mhclo", "Clothes"), wear("eyes/low-poly/low-poly.mhclo", "Eyes"), wear("eyebrows/eyebrow001/eyebrow001.mhclo", "Eyebrows")]
    p += [wear(f"hair/{h}/{h}.mhclo", "Hair") for h in HAIR]
    ExportService.bake_modifiers_remove_helpers(b, bake_masks=True, remove_helpers=True); bpy.context.view_layer.update(); return r, p
def points(o): return np.array([o.matrix_world @ v.co for v in o.data.vertices])
rig, (body, suit, shoes, eyes, brows, *hairs) = person(RACES[0])
FACES = []                                    # per other face: how far each point of body, eyes, brows and hair moves
for race in RACES[1:len(SKINS)]:
    r, p = person(race); neck, chin = ((rig.matrix_world @ rig.data.bones[n].head_local).z for n in ("neck_01", "head")); old = points(body); move = points(p[0]) - old
    move -= move[np.abs(old[:, 2] - neck) < .02].mean(0); t = np.clip((old[:, 2] - neck - .01) / (chin - neck), 0, 1); shift = (points(p[0]) - old)[np.abs(old[:, 2] - neck) < .02].mean(0)
    FACES.append([move * (t * t * (3 - 2 * t))[:, None]] + [points(a) - points(b) - shift for a, b in zip(p[3:], [eyes, brows, *hairs])])
    for o in [r, *p]: bpy.data.objects.remove(o)
bone = {b.name: rig.matrix_world @ b.head_local for b in rig.data.bones}
hip, knee = bone["pelvis"].z, bone["calf_l"].z

N = "clothes/male_casualsuit02/male_casualsuit02_normal.png"
wool, trousers = material("tunic", (.36, .28, .18), .95, normal=N), material("trousers", (.10, .075, .055), .95, normal=N)
leather = material("leather", (.085, .045, .025), .55)
dress(body, material("skin", rough=.6, image=f"skins/{SKINS[0]}.png"))
def neutral(m):
    """Hair becomes light grey; the game multiplies it with the chosen colour."""
    n = next(x for x in m.node_tree.nodes if x.type == 'TEX_IMAGE'); im = n.image.copy(); im.name = m.name; px = np.empty(len(im.pixels), np.float32); im.pixels.foreach_get(px); px = px.reshape(-1, 4)
    l = px[:, :3].mean(1); l = (l / max(l[px[:, 3] > .5].mean(), .01)) ** .7 * .62; px[:, :3] = np.clip(l, 0, 1)[:, None]; im.pixels.foreach_set(px.ravel()); im.update(); im.pack(); n.image = im; return m
def first_png(h): return f"hair/{h}/" + next(f for f in os.listdir(os.path.join(DATA, "hair", h)) if f.endswith("_diffuse.png"))
for h, o in zip(HAIR, hairs): dress(o, neutral(material("hair_" + h, rough=.7, image=first_png(h), alpha=True)))
dress(eyes, material("eyes", rough=.2, image="eyes/materials/brown_eye.png", size=256))
dress(brows, neutral(material("hair_brows", image="eyebrows/eyebrow001/eyebrow001.png", alpha=True, size=256)))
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
SEG = 40; waist = hip + .07; mid = Vector((0, bone["pelvis"].y, 0))
me.calc_loop_triangles(); skin = BVHTree.FromPolygons(cloth, [tuple(x.vertices) for x in me.loop_triangles])
def ring(z, margin, least=None):
    r = []
    for i in range(SEG):                      # look inward from outside: the first cloth met is the surface
        a = i / SEG * math.tau; d = Vector((math.sin(a), -math.cos(a), 0))
        hit = [skin.ray_cast(Vector((0, mid.y, z + dz)) + d * .32, -d, .32)[3] for dz in (-.02, 0, .02)]
        r.append(max([.32 - h for h in hit if h is not None] or [0]))
    for i in range(SEG): r[i] = r[i] or max(r[i - 1], r[(i + 1) % SEG])
    r = [max(r[i], (r[i - 1] + r[i] * 2 + r[(i + 1) % SEG]) / 4) + margin for i in range(SEG)]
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
for k, moves in enumerate(FACES):
    for o, move in zip([body, eyes, brows, *hairs], moves):
        if not o.data.shape_keys: o.shape_key_add(name="Basis")
        key = o.shape_key_add(name=f"Face{k + 1}", from_mix=False); turn = np.array(o.matrix_world.inverted().to_3x3())
        key.data.foreach_set("co", (np.array([v.co for v in o.data.vertices]) + move @ turn.T).astype(np.float32).ravel())
hero = [body, suit, shoes, eyes, brows, skirt, belt]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mage_outfit                            # the Mage: same body and skeleton, own clothes
LOOKS = {"oda": dict(wool=(.075, .040, .030), trim=(.05, .03, .022), sash=(.05, .032, .02), mantle=(.10, .095, .085), apron=(.21, .185, .145), hood=False),
         "scribe": dict(wool=(.035, .034, .036), trim=(.13, .02, .018), sash=(.13, .02, .018), hood=True),
         "hanno": dict(wool=(.040, .050, .042), trim=(.07, .055, .035), sash=(.06, .035, .018), mantle=(.075, .06, .045), hood=False),
         "nell": dict(wool=(.16, .045, .03), trim=(.2, .17, .12), sash=(.07, .04, .025), apron=(.24, .21, .17), hood=False),
         "berit": dict(wool=(.018, .018, .022), trim=(.03, .03, .033), sash=(.03, .025, .02), mantle=(.03, .03, .036), hood=False),
         "joren": dict(wool=(.022, .02, .02), trim=(.04, .034, .03), sash=(.05, .03, .02), hood=True),
         "signe": dict(wool=(.02, .022, .032), trim=(.035, .037, .05), sash=(.03, .03, .04), mantle=(.012, .013, .018), hood=False),
         "ulf": dict(wool=(.026, .024, .021), trim=(.03, .03, .03), sash=(.02, .016, .014), hood=True)}
mage = mage_outfit.build(types.SimpleNamespace(**globals()), **LOOKS.get(WHO, {}))
if WHO in LOOKS: mage += hairs
for o in hero: o.select_set(True)
bpy.context.view_layer.objects.active = body; bpy.ops.object.join(); body.name = "SK_Player"
bpy.ops.object.select_all(action='DESELECT')
for o in mage: o.select_set(True)
bpy.context.view_layer.objects.active = mage[0]; bpy.ops.object.join(); mage = mage[0]; mage.name = "SK_Mage"
for o in [body, husk, mage] + ([] if WHO in LOOKS else hairs):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o
    for g in [g for g in o.vertex_groups if g.name not in bone]: o.vertex_groups.remove(g)
    # softer joints under the arms and at the waist: the cloth folds instead of tearing
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='DESELECT'); bpy.ops.object.mode_set(mode='OBJECT')
    soft_ = {i for i, m in enumerate(o.data.materials) if m.name.startswith(("tunic", "robe", "husk"))}
    for p in o.data.polygons: p.select = p.material_index in soft_ and all(abs((o.matrix_world @ o.data.vertices[v].co).x) < .42 for v in p.vertices)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.object.vertex_group_smooth(group_select_mode='ALL', factor=.5, repeat=6, expand=0); bpy.ops.object.mode_set(mode='OBJECT')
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
GRIP = {}  # right finger rotations of the sword guard; every player clip gets them, so the hand never opens
FINGERS = [f"{f}_{k}_r" for f in ("thumb", "index", "middle", "ring", "pinky") for k in ("01", "02", "03")]
order = [b for b in rig.data.bones]; rest = {b.name: b.matrix_local.copy() for b in order}
def retarget(name, which, clip, mirror=False, grip=False):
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
    frames = list(range(f0, f1 + 1))
    if name in CYCLES:                        # start where the left foot is farthest forward
        def reach(f): sc.frame_set(f); return (W @ src.pose.bones[sname["ball_l"]].head).y - (W @ src.pose.bones[sname["pelvis"]].head).y
        first = min(frames[:-1], key=reach); frames = frames[frames.index(first):-1] + frames[:frames.index(first) + 1]
    for k, f in enumerate(frames):
        sc.frame_set(f); R = {}
        turn = {}                             # how far each bone has turned from rest, in world space
        for b in order:
            if sname[b.name]: turn[b.name] = wq @ src.pose.bones[sname[b.name]].matrix.to_quaternion() @ srest[b.name].inverted() @ fix.get(b.name, Quaternion())
        if mirror:
            other = lambda n: n[:-1] + {"l": "r", "r": "l"}[n[-1]] if n[-2:] in ("_l", "_r") else n
            turn = {n: Quaternion((turn[other(n)].w, turn[other(n)].x, -turn[other(n)].y, -turn[other(n)].z)) for n in turn}
        for b in order:
            n, pb = b.name, rig.pose.bones[b.name]; up = b.parent.name if b.parent else None
            flat = (R[up] @ rest[up].to_quaternion().inverted() if up else Matrix().to_quaternion()) @ rest[n].to_quaternion()
            if n.lower() == "root" or not sname[n]: R[n] = flat; continue
            R[n] = turn[n] @ rest[n].to_quaternion()
            pb.rotation_mode = 'QUATERNION'; q = flat.inverted() @ R[n]
            if grip and n in GRIP: q = GRIP[n].copy(); R[n] = flat @ q
            q.make_compatible(pb.rotation_quaternion) if k else None
            pb.rotation_quaternion = q; pb.keyframe_insert("rotation_quaternion", frame=k)
            if n == "pelvis":
                move = (W @ src.pose.bones[sname[n]].head - at(n)) * scale
                if mirror: move.x = -move.x
                pb.location = rest[n].to_quaternion().inverted() @ move; pb.keyframe_insert("location", frame=k)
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

HANDLE = .0125  # radius in metres of every weapon's grip
FLESH = .008    # half a finger's thickness
def fist():
    """Lay a handle on the skin of the palm, curl every finger bone until it touches, and put the bone weapon_r on the handle's axis."""
    act = retarget("guard", *PLAYER["SwordIdle-loop"]); sc.frame_set(0); bpy.context.view_layer.update()
    P = lambda n: rest[n].translation
    ax = (P("index_01_r") - P("pinky_01_r")).normalized(); out_ = P("middle_01_r") - P("hand_r"); out_ = (out_ - ax * out_.dot(ax)).normalized()
    palm = ax.cross(out_)
    to_rest = rest["hand_r"] @ rig.pose.bones["hand_r"].matrix.inverted()
    if (to_rest @ rig.pose.bones["middle_03_r"].matrix.translation - P("middle_03_r")).dot(palm) < 0: palm = -palm     # the side the guard curls to
    rig.animation_data.action = None; bpy.data.actions.remove(act)
    spot = (P("index_01_r") + P("middle_01_r") + P("ring_01_r") + P("pinky_01_r")) / 4 - out_ * .012        # just behind the knuckles
    hands = {g.index for g in body.vertex_groups if g.name == "hand_r" or g.name.endswith("_01_r") and g.name[:5] != "thumb"}
    skin_ = max(((body.matrix_world @ v.co) - spot).dot(palm) for v in body.data.vertices if any(g.group in hands and g.weight > .3 for g in v.groups)
                and abs(((body.matrix_world @ v.co) - spot).dot(out_)) < .012 and abs(((body.matrix_world @ v.co) - spot).dot(ax)) < .03)
    centre = spot + palm * (skin_ + HANDLE - .001)
    hinge = out_.cross(palm)
    def gap(a, b):                            # from the handle's axis to the outer part of a finger bone, across the handle
        flat = [((a.lerp(b, s) - centre) - ax * (a.lerp(b, s) - centre).dot(ax)).length for s in (.4, .55, .7, .85, 1)]; return min(flat)
    D_ = {}
    def put(n, up, now):
        D_[n] = now; GRIP[n] = (rest[n].to_quaternion().inverted() @ D_.get(up, Quaternion()).inverted() @ now @ rest[n].to_quaternion()).normalized()
    for f in ("index", "middle", "ring", "pinky"):
        names = [f"{f}_{k}_r" for k in ("01", "02", "03")]; ends = [P(names[1]), P(names[2]), P(names[2]) + (P(names[2]) - P(names[1])).normalized() * .022]
        way = (P(names[2]) - P(names[0])).normalized(); splay = math.asin(way.dot(ax))
        now = min((Quaternion(palm, s * splay * .85) for s in (1, -1)), key=lambda q: abs((q @ way).dot(ax)))     # fingers side by side
        at = P(names[0])
        for k, n in enumerate(names):
            for deg in range(0, (100, 110, 75)[k] + 1):
                q = Quaternion(hinge, math.radians(deg)) @ now; end = at + q @ (ends[k] - P(n))
                if gap(at, end) <= HANDLE + FLESH: break
            put(n, names[k - 1] if k else None, q); now, at = q, end
            print(f"FIST {n} turned {deg}, {gap(at, end) * 1000:.0f} mm from the axis")
    # the thumb rises beside the handle and lies across it, over the fingers
    names = [f"thumb_{k}_r" for k in ("01", "02", "03")]; ends = [P(names[1]), P(names[2]), P(names[2]) + (P(names[2]) - P(names[1])).normalized() * .025]; at = P(names[0]); now = Quaternion()
    for k, (n, deg, up) in enumerate(zip(names, (58, 48, 2), (.15, .0, -.1))):
        aim = (out_ * math.cos(math.radians(deg)) + palm * math.sin(math.radians(deg)) + ax * up).normalized()
        now = (now @ (ends[k] - P(n))).rotation_difference(aim) @ now; end = at + now @ (ends[k] - P(n)); put(n, names[k - 1] if k else None, now)
        print(f"FIST {n} {gap(at, end) * 1000:.0f} mm from the axis"); at = end
    print(f"FIST palm skin {skin_ * 1000:.0f} mm from the knuckle line")
    bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active = rig; rig.select_set(True)
    for pb in rig.pose.bones: pb.matrix_basis.identity()
    bpy.ops.object.mode_set(mode='EDIT'); b = rig.data.edit_bones.new("weapon_r"); b.head = rig.matrix_world.inverted() @ centre; b.tail = b.head + ax * .1
    b.parent = rig.data.edit_bones["hand_r"]; b.use_connect = False; b.align_roll(ax.cross(-out_)); bpy.ops.object.mode_set(mode='OBJECT')  # local X = the knuckles, where a blade's edge goes
    order[:] = [b for b in rig.data.bones]; rest.update({b.name: b.matrix_local.copy() for b in order})

def export(ob, clips, path, grip=False, extra=()):
    acts = [retarget(n, *v, grip=grip and n not in STORY) for n, v in clips.items()]
    bpy.ops.object.select_all(action='DESELECT'); rig.select_set(True); [o.select_set(True) for o in (ob, *extra)]; bpy.context.view_layer.objects.active = rig
    rig.animation_data.action = None
    for pb in rig.pose.bones: pb.matrix_basis.identity()
    for n, a in zip(clips, acts):
        t = rig.animation_data.nla_tracks.new(); t.name = n; s = t.strips.new(n, 0, a); s.action_slot = a.slots[0]
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_animation_mode='NLA_TRACKS', export_image_format='WEBP', export_image_quality=85)
    for t in list(rig.animation_data.nla_tracks): rig.animation_data.nla_tracks.remove(t)
    for a in acts: bpy.data.actions.remove(a)
    ob.data.calc_loop_triangles(); print("RESULT", os.path.basename(path), "tris", len(ob.data.loop_triangles), "size", [round(max((ob.matrix_world @ v.co)[i] for v in ob.data.vertices) - min((ob.matrix_world @ v.co)[i] for v in ob.data.vertices), 2) for i in range(3)], "KB", os.path.getsize(path) // 1024)

if WHO in LOOKS:
    export(mage, PEOPLE, os.path.join(out, WHO + ".glb")); sys.exit()
for k, o in enumerate(hairs): o.name = o.data.name = f"SK_Hair{k}"
end = "_f" if WHO == "woman" else ""
os.makedirs(os.path.join(out, "skins"), exist_ok=True)
for k, s in enumerate(SKINS):
    im = bpy.data.images.load(os.path.join(DATA, "skins", s + ".png"), check_existing=False); im.scale(1024, 1024)
    im.file_format = 'WEBP'; im.save(filepath=os.path.join(out, "skins", f"{WHO}_{k}.webp"), quality=88)
fist()
export(body, {**PLAYER, **STORY}, os.path.join(out, f"player{end}.glb"), True, hairs)
export(mage, {**PLAYER, **STORY}, os.path.join(out, f"mage{end}.glb"), True, hairs)
if WHO == "man": export(husk, HOLLOW, os.path.join(out, "hollow.glb"))
