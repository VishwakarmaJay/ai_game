"""Copy a clip from a cleaned Rigify skeleton to an MPFB game_engine human.
blender -b --factory-startup --python-exit-code 1 -P retarget.py -- source.glb human.glb out.glb clip_name
Rotations only: the source and target may differ in height, but hip bob and foot locking are not transferred."""
import bpy, sys, os
a = sys.argv[sys.argv.index("--") + 1:]
if len(a) != 4: sys.exit("usage: source.glb human.glb out.glb clip_name")
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.fps = 30

def load(path):
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath(path))
    return next(o for o in set(bpy.data.objects) - old if o.type == 'ARMATURE')

src, dst = load(a[0]), load(a[1])
MAP = {"pelvis": "DEF-spine", "spine_01": "DEF-spine.001", "spine_02": "DEF-spine.002", "spine_03": "DEF-spine.003"}
for s, S in (("l", "L"), ("r", "R")):
    MAP.update({f"clavicle_{s}": f"DEF-shoulder.{S}", f"upperarm_{s}": f"DEF-upper_arm.{S}", f"lowerarm_{s}": f"DEF-forearm.{S}",
                f"hand_{s}": f"DEF-hand.{S}", f"thigh_{s}": f"DEF-thigh.{S}", f"calf_{s}": f"DEF-shin.{S}", f"foot_{s}": f"DEF-foot.{S}"})
missing = [n for k, v in MAP.items() for n, o in ((k, dst), (v, src)) if n not in o.data.bones]
if missing: sys.exit(f"bones not found: {missing}")
order = [b.name for b in dst.data.bones if b.name in MAP]                    # parents come first
rest = lambda o, n: o.data.bones[n].matrix_local.to_quaternion()
world = lambda o: o.matrix_world.to_quaternion()
f0, f1 = map(round, src.animation_data.action.frame_range)
act = bpy.data.actions.new(a[3]); dst.animation_data_create().action = act
for f in range(f0, f1 + 1):
    sc.frame_set(f)
    for n in order:
        s = MAP[n]
        delta = world(src) @ src.pose.bones[s].matrix.to_quaternion() @ (world(src) @ rest(src, s)).inverted()
        pb = dst.pose.bones[n]
        m = (world(dst).inverted() @ delta @ world(dst) @ rest(dst, n)).to_matrix().to_4x4()
        m.translation = pb.matrix.translation; pb.matrix = m
        bpy.context.view_layer.update(); pb.rotation_mode = 'QUATERNION'; pb.keyframe_insert("rotation_quaternion", frame=f)
for x in [x for x in bpy.data.actions if x != act]: bpy.data.actions.remove(x)
act.name = a[3]                                                              # the source clip may have held this name
bpy.ops.object.select_all(action='DESELECT'); dst.select_set(True)
for c in dst.children: c.select_set(True)
bpy.context.view_layer.objects.active = dst
bpy.ops.export_scene.gltf(filepath=os.path.abspath(a[2]), use_selection=True, export_animation_mode='ACTIONS')
