"""Save a skinned Rigify human with a one-second walk clip. Args: out.blend"""
import bpy, sys, math, addon_utils
bpy.ops.wm.read_factory_settings(use_empty=True)
addon_utils.enable("rigify", default_set=True)
bpy.ops.object.armature_human_metarig_add(); meta = bpy.context.object; meta.name = "metarig"
bpy.ops.pose.rigify_generate(); rig = bpy.context.object; rig.name = "rig"
boxes = []
for b in [b for b in rig.data.bones if b.use_deform and b.length > .05]:     # one small box per larger bone
    bpy.ops.mesh.primitive_cube_add(size=.06, location=(b.head_local + b.tail_local) / 2)
    o = bpy.context.object; o.vertex_groups.new(name=b.name).add(range(8), 1, 'REPLACE'); boxes.append(o)
bpy.ops.object.select_all(action='DESELECT')
for o in boxes: o.select_set(True)
bpy.context.view_layer.objects.active = boxes[0]; bpy.ops.object.join(); body = bpy.context.object; body.name = "body"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
body.data.materials.append(bpy.data.materials.new("body"))
body.modifiers.new("Armature", 'ARMATURE').object = rig
def key(name, axis, *frames):                          # XYZ euler keys on one control
    b = rig.pose.bones[name]; b.rotation_mode = 'XYZ'
    for f, v in frames: b.rotation_euler[axis] = v; b.keyframe_insert("rotation_euler", index=axis, frame=f)
key("torso", 2, (1, -.1), (16, .1), (31, -.1))
for S, k in (("L", 1), ("R", -1)):
    for limb in ("thigh_parent", "upper_arm_parent"): rig.pose.bones[f"{limb}.{S}"]["IK_FK"] = 1.0
    key(f"thigh_fk.{S}", 0, (1, -.5 * k), (16, .5 * k), (31, -.5 * k))
    key(f"upper_arm_fk.{S}", 0, (1, .4 * k), (16, -.4 * k), (31, .4 * k))
    # the knee bends while its leg swings from back (+) to front (-)
    key(f"shin_fk.{S}", 0, (1, .05), (8, .05 if k > 0 else .9), (16, .05), (23, .9 if k > 0 else .05), (31, .05))
bpy.context.scene.render.fps = 30
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[-1])
