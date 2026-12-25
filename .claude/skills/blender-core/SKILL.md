---
name: blender-core
description: Run bpy in Blender 5.2 LTS or 5.3 via MCP or headless CLI. Inspect a .blend, find tools, resolve API errors or plan a complete project from blockout or generated mesh to a game-ready character, baked prop with LODs, or finished shot.
license: MIT
metadata:
  author: blender-agent-skills
  version: "2.1.2"
---

<!-- Modified for this project from https://github.com/EL4CTEO/blender-skills at 04fbfe6f4e93a9c9df623144e4ba64e43645a58b (MIT). Changes: ../THIRD_PARTY.md -->

# Blender for agents

Supports Blender 5.2 LTS and 5.3. Prefer 5.3.1 for work in the 5.3 series. [Patch guidance](references/api-changes-5x.md#blender-531) covers differences from 5.3.0. Choose one execution path and load only the specialist relevant to the next decision.

Start with the output the user will inspect. Identify one visual priority and the measurable requirements. For example, a studio still needs a readable silhouette and controlled reflections. An exported asset needs a fresh import. Use the table below to pick one specialist. Open another when the task reaches that stage or the current result exposes a specific problem.

## Establish the target

- **Open scene with unsaved edits** — use the available Blender bridge. Confirm scene, frame, mode and exact object names before edits. A background process sees only the last saved file. Never reset a user's live scene to obtain a clean context.
- **File or reproducible job** — from a checkout, use the commands below. In an installation, substitute the actual path of [run_in_blender.py](scripts/run_in_blender.py) from this skill. No MCP dependency. Host Python 3.9+ starts Blender's bundled Python. `BLENDER_EXE` selects an executable, `--which` prints the resolved path.

```bash
python .claude/skills/blender-core/scripts/run_in_blender.py --list
python .claude/skills/blender-core/scripts/run_in_blender.py --blend input.blend --tool env_report -- --limit 20
python .claude/skills/blender-core/scripts/run_in_blender.py --tool qa_check -- --help
```

`--list` reports installed headless tools. For a partial install, use a sibling tool if present or run the equivalent bpy operation directly. `-- --help` returns JSON options from the real parser, including `choices`, `nargs`, Python keyword `dest` and the value a switch `sets`. `env_report` includes the build, scene, camera, full-frame render size after scaling, pixel aspect, effective fps and units. Filter large inventories with `--match "Hero*" --limit 10`.

## Route by deliverable

Only the skills in this table are installed. For other Blender work write a small `bpy` script and check it with the tools below. Reuse an existing check before writing a custom diagnostic. To measure a shot, for instance, `camera_frame` projects geometry without rendering a mask. Use `-- --help` for the installed arguments.

| Work | Skill | Entry points |
|---|---|---|
| Export and re-import checks | `blender-export-pipelines` | `export_asset`, `check_export` |
| Mesh checks and images | `blender-asset-qa` | `qa_check`, `review_shots` |

## Run and check each handoff

```bash
python .claude/skills/blender-core/scripts/run_in_blender.py --blend input.blend --tool env_report -- --match "Chair*" --limit 12
python .claude/skills/blender-core/scripts/run_in_blender.py --blend input.blend --tool qa_check --require-pass -- --objects Chair --profile game
```

1. Runner arguments precede `--`. Script arguments follow it. The original positional script path still works in place of `--tool NAME`. For a new asset use `--empty` to omit the factory cube, camera and light. For an existing file use `--blend`. Use exact targets. Many tools fall back to selected objects, then visible objects. Check shared data, linked libraries, rigs and existing animation before applying transforms or editing a shared material.
2. Each process exits after one job. Where supported, `--save` writes a working copy. Feed its returned `saved` path to the next invocation. File-producing tools usually use `--out`. A path beginning with `//` resolves beside the **input** blend. Use an absolute output path for an unsaved scene.
3. Read the exit status and JSON. `ok` reports execution. `pass` reports a check. `--require-pass` exits 3 unless the last result has `pass=true`. Read warnings, skipped work and domain fields such as `loops` or `solved`. When a command fails after writing a file, check the last diagnostic and the exact command first. Blender interprets a stray path after `-P script.py` as another project. Reopen the output to establish which step actually failed.
4. For geometry, run `qa_check` and inspect the target from several angles using a viewport tool or the actual `review_shots` PNG. For deliveries, reopen the saved scene, import the export or decode rendered frames. Give measured results, paths and any checks still outstanding. Preserve the source when fixing issues.

For a still, check the composition in a reduced render and inspect fine detail at the intended pixel scale. Group corrections by cause and render the full frame once the preview works. Reuse the saved scene when only the camera or the lighting changes.

## Live calls and custom code

```python
import sys
scripts = r"<installed skills>/blender-asset-qa/scripts"
if scripts not in sys.path:
    sys.path.insert(0, scripts)
import qa_check
print(qa_check.run(objects=["Chair"], profile="game"))
```

Re-import in each bridge call. Keep calls small and check the returned state. `run()` edits the current session where applicable. Saving is separate. Use `bpy.ops.wm.save_as_mainfile(filepath=absolute_path, copy=True)` for a checkpoint. `batch_process` and `check_export` use disposable background processes because they replace the open file.

Prefer data APIs. In Edit Mode use `bmesh.from_edit_mesh` and `bmesh.update_edit_mesh`. For operators check `poll()`, context and `{'FINISHED'}`. After evaluation or ID removal, reacquire references. Use node types and enabled sockets instead of localized display names. Check scene unit scale before assuming meters.

For WSL and Git Bash, the runner translates known path flags. Nested JSON values and raw expressions still need Blender-visible paths. Use `--user-prefs` only when user preferences or additional add-ons are part of the task.

- [Working bpy examples](references/bpy-patterns.md) cover context overrides, evaluated meshes, arrays, actions, links and handlers.
- [API migration](references/api-changes-5x.md) covers version-sensitive properties and replacements.
