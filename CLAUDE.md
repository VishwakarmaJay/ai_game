# Game development environment

Blender 5.3 to GLB to Godot 4.8 (GDScript, Forward+), with FFmpeg for media. The proposed game is Twicesworn (`design/GDD.md`); the user chose to build it in phases (`design/PHASES.md`). Ask before treating items marked [ASSUMPTION] as settled.

## Machine limits
RTX 3050 Laptop with **4 GB VRAM**, about 20 GB usable RAM, one SSD and no backup drive. Target 1080p, 60 fps, under 3 GB VRAM. Run one GPU-heavy program at a time. No C++ compiler and no .NET SDK.

## Commands
Run from this folder in Bash. `.claude/settings.json` sets `GODOT`, `BLENDER_EXE` and `PYTHONUTF8`; Godot is not on PATH.

- Godot: `"$GODOT" --headless --path <project> ...`
- Blender script: `"$BLENDER_EXE" -b --factory-startup --python-exit-code 1 -P script.py -- args`
- Blender tools: `python .claude/skills/blender-core/scripts/run_in_blender.py --list`
- Game: `"$GODOT" --path game`. After changing it: `"$GODOT" --headless --path game --fixed-fps 60 --script res://tests/test_phase0.gd` (run `--headless --path game --import` first on a fresh copy)
- Rebuild the characters: `scripts/blender/game_characters.py` (usage at the top of the file; the two animation libraries are in `C:/Projects/_tools/anim_downloads`)
- Full Blender-to-Godot check: `python tests/bridge/run.py`

## Rules
- Follow the `game-asset-contract` skill for every asset. Record licences in `ASSET_LICENSES.md`.
- Godot can exit 0 with script errors. Always read the output.
- Performance: the test scene has large headroom (Profile B about 205 fps), but it is far simpler than a game. Keep to the budgets and re-run `python tests/benchmark/run.py` (full screen, mains power) after rendering changes.
- Add a tool, add-on, skill or agent only when the current milestone in `ROADMAP.md` needs it. Ask before downloading or installing. Pin versions and record third-party skills in `.claude/skills/THIRD_PARTY.md`.
- Python packages go in a `uv` environment, never the system Python.

## Who does what
- **Direction, story and script:** agents `creative-director` (vision, scope), `narrative-director` (plot, world rules), `writer` (scenes, dialogue, item text; saves scripts in `design/script/`), `technical-director` (how to build it).
- **Making:** the main session with the awesome-gamedev skills: `game-docs` and `rpg` for design notes and numbers, the `godot-*` skills, `input-systems` and `camera-systems` for code.
- After editing `design/`, run `python .claude/skills/game-docs/scripts/check_docs.py design`.

## Where things are
- Decisions: `research/FINAL_TECH_STACK.md`. Everything else in `research/` is background: open it only when needed.
- Next steps: `INSTALLATION_PLAN.md`, `ROADMAP.md`. Test evidence: `research/TESTING_RESULTS.md`.
- `tools/` is downloaded and not in Git: see `INSTALLATION_PLAN.md` to restore it.
