"""Fail on common GLB export faults.
blender -b --factory-startup --python-exit-code 1 -P validate_glb.py -- file.glb [max_tris max_bones max_texture]"""
import bpy, sys, json, math, os
a = sys.argv[sys.argv.index("--") + 1:]
if len(a) not in (1, 4) or not os.path.isfile(a[0]):
    sys.exit("usage: file.glb [max_tris max_bones max_texture]")
max_tris, max_bones, max_tex = map(int, a[1:]) if len(a) == 4 else (35000, 80, 2048)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(a[0]))
err, tris = [], 0
rigs = [o for o in bpy.data.objects if o.type == 'ARMATURE']
shapes = {b.custom_shape for r in rigs for b in r.pose.bones}        # importer's bone display mesh
meshes = [o for o in bpy.data.objects if o.type == 'MESH' and o not in shapes]
if not meshes: err.append("no mesh")
for o in meshes:
    me = o.data; me.calc_loop_triangles()
    s = tuple(round(v, 3) for v in o.matrix_world.to_scale())
    if s != (1, 1, 1): err.append(f"{o.name}: scale {s}")
    if any(t.area < 1e-10 for t in me.loop_triangles): err.append(f"{o.name}: degenerate triangles")
    if "colonly" in o.name: continue                                # collision needs no UVs or material
    tris += len(me.loop_triangles)
    if not me.uv_layers: err.append(f"{o.name}: no UV map")
    if not me.materials: err.append(f"{o.name}: no material")
    if any(m.type == 'ARMATURE' for m in o.modifiers) and any(sum(g.weight for g in v.groups) < .99 for v in me.vertices):
        err.append(f"{o.name}: unweighted vertices")
if tris > max_tris: err.append(f"triangles {tris} > {max_tris}")
for r in rigs:
    roots = [b.name for b in r.data.bones if not b.parent]
    if len(r.data.bones) > max_bones: err.append(f"{r.name}: {len(r.data.bones)} bones > {max_bones}")
    if len(roots) != 1: err.append(f"{r.name}: {len(roots)} root bones")
for i in bpy.data.images:
    w, h = i.size
    if not w or not h or max(w, h) > max_tex or math.log2(w) % 1 or math.log2(h) % 1: err.append(f"{i.name}: bad size {w}x{h}")
print("RESULT", json.dumps(dict(file=os.path.basename(a[0]), tris=tris, clips=[x.name for x in bpy.data.actions], errors=err)))
sys.exit(bool(err))
