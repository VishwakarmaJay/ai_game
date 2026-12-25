"""Rebuild a generated Rigify human rig as a single-root engine skeleton, bake its active action, export GLB.
blender -b --python-exit-code 1 --factory-startup in.blend -P clean_skeleton.py -- out.glb rig metarig body clip_name
Tested with the Rigify human metarig only. A stock deform-bone export has 98 roots."""
import bpy, sys, os
a = sys.argv[sys.argv.index("--") + 1:]
if len(a) != 5: sys.exit("usage: out.glb rig metarig body clip_name")
out, clip = os.path.abspath(a[0]), a[4]
rig, meta, body = (bpy.data.objects[n] for n in a[1:4])
B = rig.data.bones; sc = bpy.context.scene
f0, f1 = map(round, rig.animation_data.action.frame_range)

def wanted(n):      # previous .00N segment, else the last DEF segment of the metarig parent
    p = B[n].parent
    while p and not p.use_deform: p = p.parent
    if p: return p.name
    m = meta.data.bones.get(n[4:]); m = m and m.parent
    while m and "DEF-" + m.name not in B: m = m.parent
    if not m: return "root"
    last = "DEF-" + m.name
    return last + ".001" if last + ".001" in B and last[4:] + ".001" not in meta.data.bones else last

info = {b.name: (b.head_local.copy(), b.tail_local.copy(), b.matrix_local.to_3x3().col[2].copy(), wanted(b.name)) for b in B if b.use_deform}
arm = bpy.data.armatures.new("Skeleton"); ob = bpy.data.objects.new("Skeleton", arm); sc.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob; bpy.ops.object.mode_set(mode='EDIT')
r = arm.edit_bones.new("root"); r.head, r.tail = (0, 0, 0), (0, 0, .2)
for n, (h, t, z, _) in info.items():
    e = arm.edit_bones.new(n); e.head, e.tail = h, t; e.align_roll(z)
for n, i in info.items(): arm.edit_bones[n].parent = arm.edit_bones[i[3]]
bpy.ops.object.mode_set(mode='POSE')
for n in info:
    c = ob.pose.bones[n].constraints.new('COPY_TRANSFORMS'); c.target = rig; c.subtarget = n
bpy.ops.object.mode_set(mode='OBJECT')
probe, frames = list(info)[-1], (f0, (f0 + f1) // 2, f1)
def tail(o, f): sc.frame_set(f); return (o.matrix_world @ o.pose.bones[probe].tail).copy()
before = [tail(rig, f) for f in frames]
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
bpy.ops.nla.bake(frame_start=f0, frame_end=f1, only_selected=False, visual_keying=True, clear_constraints=True, use_current_action=False, bake_types={'POSE'})
error = max((tail(ob, f) - b).length for f, b in zip(frames, before))
if error > .001: sys.exit(f"bake drifted {error:.4f} m at {probe}")
body.parent = ob; body.modifiers["Armature"].object = ob
baked = ob.animation_data.action
for x in [x for x in bpy.data.actions if x != baked]: bpy.data.actions.remove(x)
baked.name = clip
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_animation_mode='ACTIONS', export_optimize_animation_size=True)
print("RESULT bones", len(arm.bones), "roots", sum(not b.parent for b in arm.bones), "bake_error_m", round(error, 6))
