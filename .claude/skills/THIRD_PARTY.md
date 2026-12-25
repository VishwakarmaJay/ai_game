# Third-party skills

Copied 2026-12-24. Each folder keeps its own `LICENSE` (and `NOTICE` where supplied). No installer was run.

| Skills | Source and commit | Licence |
|---|---|---|
| `blender-core`, `blender-asset-qa`, `blender-export-pipelines` | [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills/tree/04fbfe6f4e93a9c9df623144e4ba64e43645a58b) `04fbfe6` | MIT, (c) 2026 EL4CTEO |
| `godot-3d-essentials`, `godot-gdscript-headless-testing` | [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/tree/2edd54a2af7234030770e862b155057df79988be) `2edd54a` | Apache-2.0, (c) 2026 Abhishek Barali and contributors |
| `godot-gdscript`, `godot-nodes-scenes`, `godot-physics`, `godot-resources`, `godot-ui-control`, `input-systems`, `camera-systems`, `rpg`, `game-docs` (added 2026-12-25) | same repository and commit, `2edd54a` | Apache-2.0, as above |
| Agents `creative-director`, `narrative-director`, `writer`, `technical-director` (added 2026-12-25) | [Donchitos/Claude-Code-Game-Studios](https://github.com/Donchitos/Claude-Code-Game-Studios/tree/abc0de79d6ceb0b5d7aa693945849b3937afbe6a) `abc0de7` | MIT, text in `.claude/licenses/` |

`game-asset-contract` is our own.

## Changes

**EL4CTEO:** script paths point to `.claude/skills/`; `agents/openai.yaml` and `blender-core/references/workflows.md` removed; the routing table and text mention only installed skills; the example using the missing `uv_pack` tool replaced. Python scripts are unchanged.

**awesome-gamedev:** `godot` commands use `"$GODOT"`; the Linux `xvfb-run` step replaced by a windowed Movie Maker command; the check that needs `godot-nodes-scenes` and the Related skills lists removed. `check_3d_scene.gd` is unchanged.

**awesome-gamedev, added 2026-12-25:** `godot` and `python3` commands changed for this machine; Related skills lists, router mentions and `agents/openai.yaml` removed; `game-docs` points to `design/`. Bundled scripts are unchanged.

**Claude-Code-Game-Studios:** only the four role files were taken, and shortened. Removed: the approval step before every file, gate verdicts, session-state files, delegation to roles we do not have, and fixed model choices. Added: a "How to work here" section for this project. None of its hooks, rules, skills or update check were copied.
