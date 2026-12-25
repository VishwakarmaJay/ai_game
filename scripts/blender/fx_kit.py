"""Model the ice used by Frost skills: one flying shard, and a cluster that bursts from the ground.
blender -b --factory-startup --python-exit-code 1 -P fx_kit.py -- out_folder"""
import bpy, math, os, random, sys
from mathutils import Matrix, Vector
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])

def crystal(length, radius, rng):
    """A six-sided crystal along +z with a slanted, off-centre tip."""
    co = []
    for z, r in ((0, .75), (length * rng.uniform(.55, .7), 1)):
        for j in range(6): a = j / 6 * math.tau; co.append(Vector((math.cos(a) * radius * r * rng.uniform(.85, 1.1), math.sin(a) * radius * r, z + (rng.uniform(-.08, .08) * length if z else 0))))
    co.append(Vector((rng.uniform(-.3, .3) * radius, rng.uniform(-.3, .3) * radius, length)))
    return co, [(j, (j + 1) % 6, 6 + (j + 1) % 6, 6 + j) for j in range(6)] + [(6 + j, 6 + (j + 1) % 6, 12) for j in range(6)] + [(5, 4, 3, 2, 1, 0)]

def save(name, crystals):
    bpy.ops.wm.read_factory_settings(use_empty=True); co, faces = [], []
    for m, (c, f) in crystals: n = len(co); co += [m @ v for v in c]; faces += [tuple(n + i for i in q) for q in f]
    me = bpy.data.meshes.new("SM_" + name.title().replace("_", "")); me.from_pydata(co, [], faces); me.uv_layers.new(); me.materials.append(bpy.data.materials.new("ice"))
    o = bpy.data.objects.new(me.name, me); bpy.context.scene.collection.objects.link(o); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), use_selection=True, export_animations=False)
    me.calc_loop_triangles(); print("RESULT", name, len(me.loop_triangles), "tris", [round(x, 2) for x in o.dimensions])

rng = random.Random(3)
# the shard flies point first: Blender -y is Godot +z, and skills fly along -z, so the tip points to +y here
save("ice_shard", [(Matrix.Rotation(-math.pi / 2, 4, 'X') @ Matrix.Translation((0, 0, -.45)), crystal(1.1, .13, rng)), (Matrix.Rotation(-math.pi / 2 + .25, 4, 'X') @ Matrix.Translation((.08, 0, -.4)), crystal(.6, .08, rng))])
cluster = []
for i in range(13):
    a, d = i * 2.4, (i / 13) ** .7 * .75; tilt = d * .75 + rng.uniform(-.1, .1)
    cluster.append((Matrix.Translation((math.cos(a) * d, math.sin(a) * d, -.1)) @ Matrix.Rotation(a, 4, 'Z') @ Matrix.Rotation(tilt, 4, 'Y'), crystal((1.35 - d) * rng.uniform(.75, 1.15), .15 * rng.uniform(.6, 1.1), rng)))
save("ice_cluster", cluster)
