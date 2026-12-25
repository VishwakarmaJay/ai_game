---
name: game-asset-contract
description: This project's rules for assets passing from Blender 5.3 to Godot 4.8 - scale, facing, origin, names, collision and loop suffixes, clip lists, triangle and texture budgets, licence records, and the exact export, validate and import commands. Use before modelling, exporting, downloading or importing any game asset, and when an asset arrives too big, turned around, without collision or not looping.
---

# Asset contract: Blender to Godot

An asset is finished only when step 5 passes. Budgets come from `research/PERFORMANCE_STRATEGY.md`; change them there first.

## Rules

| Topic | Rule |
|---|---|
| Units | 1 Blender unit = 1 metre. Scale and rotation applied: scale is (1, 1, 1) |
| Facing | Front looks along **-Y in Blender**. It arrives facing **+Z in Godot**, so use `look_at(target, Vector3.UP, true)` |
| Origin | Centre of the base for props and characters; a grid corner for modular pieces |
| File | `snake_case.glb`, one asset per file. Keep the `.blend` source beside it in Git; set `filesystem/import/blender/enabled=false` in `project.godot` or Godot tries to import it |
| Meshes | `SM_Name` static, `SK_Name` skinned |
| Collision | Separate low-poly object: `Name-convcolonly` (convex, preferred) or `Name-colonly` (exact, static only). Never `-col` on a detailed mesh |
| Skeleton | One root bone, at most 80 bones and 4 influences. Never export a stock Rigify rig: run `clean_skeleton.py` first |
| Clips | One action per clip. End the name with `-loop` if it repeats. Godot sets looping and strips the suffix: `Walk-loop` is played as `Walk` |
| Materials | Principled BSDF with image textures or constants only. Bake procedural nodes. Normal maps are OpenGL (+Y) |
| Textures | Power of two. 1K default, 2K for heroes. Pack occlusion, roughness, metallic as R, G, B |

| Asset | Triangles | Validator arguments |
|---|---|---|
| Small or medium prop | 3,000 | `3000 80 1024` |
| Weapon, hero prop | 8,000 | `8000 80 2048` |
| Common enemy | 10,000 | `10000 80 2048` |
| Hero character | 35,000 | `35000 80 2048` |

## Steps

Run from the project root in Bash. `BLENDER_EXE` and `GODOT` come from `.claude/settings.json`.

1. **Record the source.** For anything downloaded, add a row to `ASSET_LICENSES.md`: file, author, URL, licence, date. No row, no import. Avoid non-commercial licences; see `research/ASSET_ECOSYSTEM.md`.
2. **Check the mesh** (names the visible meshes, not the collision object):
   `python .claude/skills/blender-core/scripts/run_in_blender.py --blend a.blend --tool qa_check --require-pass -- --objects SM_Name --profile game`
3. **Export**, listing the collision object too:
   `python .claude/skills/blender-core/scripts/run_in_blender.py --blend a.blend --tool export_asset -- --preset godot --objects SM_Name Name-convcolonly --out <absolute path>/name.glb`
4. **Validate the file:**
   `"$BLENDER_EXE" -b --factory-startup --python-exit-code 1 -P scripts/blender/validate_glb.py -- name.glb 3000 80 1024`
5. **Import and test in Godot:**
   `"$GODOT" --headless --path <project> --import`, then the project's test runner. Look for `ERROR` lines: Godot can exit 0 despite them.
6. **Look at it.** Open a rendered PNG. Passing numbers do not prove it looks right.

## When it fails

| Symptom | Cause |
|---|---|
| 100 times too large or small | Unapplied scale, or an FBX source in centimetres |
| Walks backwards | Facing rule broken, or `look_at` called without the third argument |
| No collision | Suffix misspelt, or the collision object was not exported |
| Parts missing | Geometry Nodes instances not realised; use Realize Instances |
| Facial shapes missing | Modifiers were applied on export; bake them before adding shape keys |
| Many root bones | Raw Rigify export |
| Over 80 bones | A cleaned full Rigify human has 161. Use the MPFB `game_engine` skeleton or remove face bones |
| `check_export` reports missing materials | It counts collision meshes too; rely on `validate_glb.py` |

Full check of this route: `python tests/bridge/run.py`.
