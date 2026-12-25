# Installation Plan

Date: 2026-12-24. **Status: Stage A approved and done** ([results](research/TESTING_RESULTS.md)). Stages B and C done 2026-12-25.

Principles: one change at a time, official sources, pinned versions, checksums where published, everything project-local where possible, and a way back for each step. Each download is confirmed with the user, stating file, source and size.

## Stage A: essential

| # | Step | Source | Size | Changes outside the project | Undo |
|---|---|---|---|---|---|
| 1 | Create a Git repository in `game-development-ai/` with `.gitignore` and LFS rules | local | none | none | delete `.git` |
| 2 | Download Godot 4.8 standard, verify SHA-512, unzip to `tools/godot/` (ignored by Git) | [godotengine/godot releases](https://github.com/godotengine/godot/releases/tag/4.8-stable) | 67 MB | none for the editor (an empty `_sc_` file keeps settings in `tools/godot/`); projects that save user data use `%APPDATA%/Godot` | delete the folder |
| 3 | Copy the five Stage 1 skills at pinned commits into `.claude/skills/`, adapt paths, add `THIRD_PARTY.md` | [Recommended skills](research/RECOMMENDED_SKILLS.md) | under 1 MB | none | delete the folder |
| 4 | Write our own `game-asset-contract` skill | local | none | none | delete |
| 5 | Create three agents: `researcher`, `blender-artist`, `qa-performance` | [Agent design](research/AGENT_ARCHITECTURE.md) | none | none | delete |
| 6 | Write `CLAUDE.md` and the scripts proven in the Blender report: export, clean skeleton, validator | local | none | none | delete |

To restore `tools/godot/`: download `Godot_v4.8-stable_win64.exe.zip`, check it against `SHA512-SUMS.txt` from the same release, unzip it there and add an empty file named `_sc_`.

## Stage B: repair the Blender connection

| # | Step | Source | Risk | Undo |
|---|---|---|---|---|
| 7 | Back up the Blender 5.3 user configuration folder | local | none | n/a |
| 8 | Add the Blender Lab extension repository and install its MCP add-on | `https://lab.blender.org/` | It lets Claude run Python in Blender **without a sandbox** | remove the add-on |
| 9 | Disable the community MCP add-on (keep its file) | local | none | enable again |
| 10 | Set the user variable `BLENDER_PATH` to the Blender 5.3 executable | local | none | delete the variable |

Done 2026-12-25 with `mcp` 1.0.3, after reading its source. Stage B is optional: headless Blender works without it.

To undo: in Blender's preferences, remove the MCP extension and the Blender Lab repository, and enable the community "Blender MCP" add-on again. Delete the user variable `BLENDER_PATH` and remove `C:\Program Files\Blender Foundation\Blender 5.3` from the user `PATH` (old value: `tools/backup/user-path-2026-12-25.txt`). Change both when upgrading Blender. A full copy of the earlier settings is in `tools/backup/blender-5.3-2026-12-25/` (not in Git).

## Stage C: prove it (Phase 15)

| Test | Pass condition |
|---|---|
| Godot opens and runs headless | version printed, exit code 0 |
| New project, import, test runner | a deliberately broken test fails, then passes when restored |
| Crate, human and walk clip from Blender into Godot | correct scale, one skeleton root, animation plays, materials present |
| Particle effect | visible in a captured frame |
| Video and audio | frames to MP4, loudness check passes |
| Skills and agents | found by Claude Code and each completes one small task |
| Blender MCP | reads the scene and returns a screenshot |
| **Benchmark, on mains power** | 1080p, 20 characters, 60 fps, under 3 GB of VRAM |

Results go to `research/TESTING_RESULTS.md`, failures included.

## Later, only when a project needs it

| Item | Trigger | Size |
|---|---|---|
| Three character skills | first animated character | small |
| LimboAI 1.9.0 | first enemy | 22 MB |
| MPFB CC0 asset packs | first clothed human | check on the day |
| Godot export templates | first build to share | 1.26 GB |
| Terrain3D 1.1, Phantom Camera 0.12 | large terrain; advanced cameras | check on the day |
| Reaper or Ardour | first real sound mix | about 17 MB for Reaper; paid licence after trial |
| Effects, video and storyboard skills; `media-producer` agent | first effect or cinematic | small |
| Blender 5.3.1 | a bug it fixes is hit | full installer |
| Godot MCP trial | reading the running game becomes a bottleneck | needs uv; telemetry off |

## Storage

Stages A to C need under 1 GB, plus test output. With export templates, about 3 GB. 145 GB is free; stop and review if it falls below 50 GB.

## Will not be touched

System Python, NVIDIA and AMD drivers, the global `C:/Users/black/.claude` folder and personal skills, other projects in `C:/Projects`, and installed games.
