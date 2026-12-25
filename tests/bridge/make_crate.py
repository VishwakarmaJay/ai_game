"""Save a 1 m test crate with UVs, a material and a convex collision object. Args: out.blend"""
import bpy, sys
bpy.ops.wm.read_factory_settings(use_empty=True)
for name in ("SM_Crate", "Crate-convcolonly"):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, .5))
    o = bpy.context.object; o.name = o.data.name = name
    for v in o.data.vertices: v.co.z += .5
    o.location.z = 0                                    # origin at the centre of the base
crate = bpy.data.objects["SM_Crate"]
mat = bpy.data.materials.new("crate"); crate.data.materials.append(mat)
next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED').inputs["Base Color"].default_value = (.45, .25, .1, 1)
bpy.ops.wm.save_as_mainfile(filepath=sys.argv[-1])
