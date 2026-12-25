"""Create an MPFB human with the game_engine rig and export it.
blender -b --factory-startup --python-exit-code 1 -P mpfb_human.py -- out.glb [gender age muscle weight] (each 0 to 1)
shortcut: plain skin-coloured material, install MPFB CC0 asset packs for real skin, hair and clothes."""
import bpy, sys, os, addon_utils
a = sys.argv[sys.argv.index("--") + 1:]
if len(a) not in (1, 5): sys.exit("usage: out.glb [gender age muscle weight]")
bpy.ops.wm.read_factory_settings(use_empty=True)
if not addon_utils.enable("bl_ext.blender_org.mpfb", default_set=True): sys.exit("MPFB is not installed")
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService
from bl_ext.blender_org.mpfb.services.exportservice import ExportService
m = TargetService.get_default_macro_info_dict()
m["gender"], m["age"], m["muscle"], m["weight"] = map(float, a[1:] or (.9, .5, .75, .45))
human = HumanService.create_human(macro_detail_dict=m)
rig = HumanService.add_builtin_rig(human, "game_engine")
TargetService.bake_targets(human)
ExportService.bake_modifiers_remove_helpers(human, bake_masks=True, remove_helpers=True)
human.name = "SK_Human"
mat = bpy.data.materials.new("skin_placeholder"); human.data.materials.clear(); human.data.materials.append(mat)
bsdf = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
bsdf.inputs["Base Color"].default_value = (.55, .33, .24, 1); bsdf.inputs["Roughness"].default_value = .6
bpy.ops.object.select_all(action='DESELECT'); human.select_set(True); rig.select_set(True)
bpy.context.view_layer.objects.active = rig
bpy.ops.export_scene.gltf(filepath=os.path.abspath(a[0]), use_selection=True, export_animations=False)
