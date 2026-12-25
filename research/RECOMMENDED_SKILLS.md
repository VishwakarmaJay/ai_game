# Recommended Skills

Date: 2026-12-24. Pipeline: Blender 5.3, Godot 4.8 with GDScript, FFmpeg 9.1. Evidence and scores: [CLAUDE_SKILLS_RESEARCH.md](CLAUDE_SKILLS_RESEARCH.md). Conflicts and platform details: [SKILL_COMPATIBILITY_MATRIX.md](SKILL_COMPATIBILITY_MATRIX.md).

## Bottom line

**Start with six skills: five copied, one written by us.** Add three when the first animated character is made, and three more only when effects, video or a cinematic are actually planned. That is 11 third-party skills at most, plus two of our own. Two further folders are needed only as support libraries.

Copy single folders at the pinned commits into the project's `.claude/skills/`. Do not install the plugins or use the `npx` installers. Installed on 2026-12-24 in this way; see `.claude/skills/THIRD_PARTY.md`.

## The list

"Body" is the approximate cost when a skill is used. The description cost is permanent.

### Stage 1: at project start

| Skill | Decision | Source path | Body tokens | Why | Confidence |
|---|---|---|---|---|---|
| `blender-core` | **Adapt** | EL4CTEO `skills/blender-core` | 2,070 | Runs Blender headless and reports clear results. The other Blender skills call it | High |
| `blender-asset-qa` | **Adapt** | EL4CTEO `skills/blender-asset-qa` | 1,290 | Checks a mesh before export | High |
| `blender-export-pipelines` | **Adapt** | EL4CTEO `skills/blender-export-pipelines` | 1,350 | Exports GLB and re-checks the file | High |
| `godot-3d-essentials` | **Adapt** | awesome-gamedev `skills/godot/godot-3d-essentials` | 2,180 | 3D scene setup for Godot 4.8, with a headless check | Medium-high |
| `godot-gdscript-headless-testing` | **Adapt** | awesome-gamedev `skills/godot/godot-gdscript-headless-testing` | 2,120 | Lets Claude prove code works without the editor | Medium-high |
| `game-asset-contract` | **Write our own** | n/a | aim for under 1,000 | One agreed set of rules between Blender and Godot. No source has this | High that it is needed |

### Stage 2: first animated character

| Skill | Decision | Source path | Body tokens | Why | Confidence |
|---|---|---|---|---|---|
| `blender-character-rigging` | **Adapt** | EL4CTEO `skills/blender-character-rigging` | 1,240 | Rigify, plus a clean game skeleton | Medium-high |
| `blender-animation` | **Adapt** | EL4CTEO `skills/blender-animation` | 1,400 | Retargeting, baking, loop checks | Medium-high |
| `godot-animation` | **Adapt** | awesome-gamedev `skills/godot/godot-animation` | 2,140 | AnimationTree and state machines for Godot 4.8 | Medium-high |

### Stage 3: only when needed, manual invocation

| Skill | Decision | Source path | Body tokens | Why | Confidence |
|---|---|---|---|---|---|
| `scenario-godot-vfx` | **Adapt** | scenario-labs `skills/game-engines/godot/scenario-godot-vfx` | 5,400, plus 6,000 for its lead skill | Best effects skill found: layered explosions, projectiles, trails, and a check for settings that fail silently | Medium |
| `ffmpeg-skill` | **Adapt** | kajisho5, repository root (see below) | 3,830 | Probe, edit, loudness, subtitles, verify | Medium-high |
| `scenario-blender-previs-storyboard` | **Adapt** | scenario-labs `skills/dcc/blender/scenario-blender-previs-storyboard` | 5,040, plus 4,750 for its lead skill | Turns a script into shots, cameras and an animatic inside Blender | Medium |
| `melee-combat-3d` | **Write our own**, if the game needs it | n/a | aim for under 2,000 | Gap: no source covers it properly | High that it is a gap |

**Support libraries, not counted as skills in use:** `scenario-godot-expert` (for the effects skill) and `scenario-blender-expert` (for shot planning). Keep each beside the skill that imports its scripts, and set `disable-model-invocation: true`. Their descriptions claim almost any Godot or Blender task and would otherwise compete with the Stage 1 skills. That setting also stops a skill being preloaded into a subagent, so a future media agent must be told to read the file, or the setting must be removed for it.

## Pinned sources and attribution

| Source | Commit | Licence | What must be kept |
|---|---|---|---|
| [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills/tree/04fbfe6f4e93a9c9df623144e4ba64e43645a58b) | `04fbfe6f4e93a9c9df623144e4ba64e43645a58b` | MIT | Licence text and copyright line |
| [awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/tree/2edd54a2af7234030770e862b155057df79988be) | `2edd54a2af7234030770e862b155057df79988be` | Apache-2.0 | Licence, the `NOTICE` file, and a note in each changed file |
| [scenario-labs/skills](https://github.com/scenario-labs/skills/tree/208936255772598e9e64f83a5f6873ea882c474f) | `208936255772598e9e64f83a5f6873ea882c474f` | MIT | Licence text and "Copyright (c) 2026 Scenario Inc." |
| [kajisho5/ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill/tree/1613a319640d3c7795ead88772e50317bb980723) | `1613a319640d3c7795ead88772e50317bb980723` | MIT | Licence text and copyright line |

Keep these in `.claude/skills/THIRD_PARTY.md`, with the commit and a list of changes.

**Commercial use:** all four licences allow it. Attribution applies when the skill files are redistributed, for example in a public repository. **If kit code ships inside the game** (such as scenario's particle scripts and shaders), include its licence in the game's credits. Skill licences say nothing about textures, models or sounds you add; check those separately. This is a reading of the licences, not legal advice.

## Changes needed

### All
1. Replace `python3` with `python`.
2. Set the environment variable `PYTHONUTF8=1`. scenario-labs asks for it on Windows with Python older than 3.15; this laptop has 3.12.
3. Remove advice to install missing siblings through `npx` or a hosted MCP server.

### EL4CTEO
- Commands use `python skills/blender-core/scripts/...`. Change them to `.claude/skills/blender-core/scripts/...`.
- Set `BLENDER_EXE` to `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`.
- Remove references to EL4CTEO skills that are not copied.

### awesome-gamedev
- Remove Linux-only `xvfb-run` steps. Drop links to skills not copied. The router skill is unnecessary.

### scenario-labs
- **Its `base_project()` helper will not work from a copied skill:** it clones a `Base3D` project from `tests/projects`, and the repository contains no such project. Use our own Godot project, or set `GD_BASE_PROJECTS` to a folder that holds one named `Base3D`.
- Tested by its authors on Godot 4.7.2, not 4.8, and mainly on macOS. Run its self-test on the first use.
- Its budgets were measured on an Apple M5 Max. **Replace every millisecond figure** with ones measured on the RTX 3050.
- The image checks need Pillow, which is not installed.

### ffmpeg-skill
- `skills/ffmpeg-skill/SKILL.md` is not enough alone. Copy the root `SKILL.md` with `scripts/`, `templates/`, `references/`, `docs/contract.md`, `package.json` and `LICENSE`. Leave out the MCP server.
- Soften "never run raw ffmpeg" to allow custom filter graphs, provided the output is verified.
- Do not run its `setup` command. Transcription needs a separate Whisper engine.

## Skills to write ourselves

| Skill | Contents | Borrow ideas from |
|---|---|---|
| `game-asset-contract` | Metres and applied scale; origin at the base; facing direction; names; Godot suffixes `-col`, `-colonly`, `-loop`; clip list; triangle and texture budgets for 4 GB of VRAM from [PERFORMANCE_STRATEGY.md](PERFORMANCE_STRATEGY.md); the exact export and import commands; pass or fail checks | EL4CTEO export notes; GodotPrompter `assets-pipeline` (its suffix table omits `-colonly`) |
| `melee-combat-3d` | Attack data as Resources; startup, active and recovery windows; one hit per swing; cancel rules; hit-stop; hit reactions; lock-on; headless tests | scenario `godot-gameplay` hitbox and hit-log pattern. Use thedivergentai for ideas only: LGPL-3.0, and its scripts disagree with each other |

Use the installed `skill-creator` to write and test them. Destruction, colour grading and sound-to-picture are also gaps, but should wait until a project needs them.

## Context cost

| Set | Permanent description cost | Typical use |
|---|---|---|
| Stage 1 | About 370 tokens, plus our own skill | One Blender export task loads about 4,700 tokens |
| Stages 1 and 2 | About 560 tokens, plus our own skill | A character task loads 5,000 to 8,000 |
| Stage 3 | None while set to manual only | Effects 11,400; previs 9,800; video 3,800 |

Token counts are estimates (characters divided by four). By comparison, installing all 14 scenario Godot skills or all 59 GodotPrompter skills would add their whole description lists to every session.

## Reserve list

Use only if a real need appears; none is a default.

| Need | Skill |
|---|---|
| Enemy crowds, saves, inventory, quests | scenario-labs `scenario-godot-gameplay` (needs the lead skill) |
| Foot sliding, retargeting inside Godot | scenario-labs `scenario-godot-animation`, replacing `godot-animation` |
| Water, dissolve and other shaders | scenario-labs `scenario-godot-shaders`, or the lighter awesome-gamedev `godot-shaders` |
| Slow frames | awesome-gamedev `skills/disciplines/performance-optimization` |
| Cinematic lighting and framing | EL4CTEO `blender-lighting-lookdev`, `blender-camera-framing` |
| Asset from a reference picture | majidmanzarpour `skills/blender-image-to-3d` at `f5a1a73aad4a75911185df76dcafd60b1a506c6d` |
| Repeated failed bug fixes | superpowers `skills/systematic-debugging` at `522986dabe61efd8bee711a6ffe30df679cf6195` |

## Three.js alternative

Only if the target becomes a web page. Source: [CloudAI-X/threejs-skills](https://github.com/CloudAI-X/threejs-skills/tree/9dd1234d3a3bbc23be6d0d46bce63c2962b940c6), commit `9dd1234d3a3bbc23be6d0d46bce63c2962b940c6`, MIT. It targets r188, the current npm version (0.188.0).

| Skill | Decision | Body tokens |
|---|---|---|
| `threejs-fundamentals` | Adopt as is | 2,780 |
| `threejs-asset-pipeline` | Adopt as is | 2,920 |
| `threejs-performance` | Adopt as is | 3,590 |
| `threejs-shaders` | Only for custom effects | 3,540 |

Keep the three Blender skills and `ffmpeg-skill`; drop the Godot ones. `threejs-asset-pipeline` runs `npx @gltf-transform/cli`, which downloads a package on first use. `threejs-performance` and `threejs-shaders` were not read in full, so confidence is medium. Avoid `dgreenheck/webgpu-claude-skill` until it has a licence file; it has had no commit since April 2026.

## Do not install

| Item | Reason |
|---|---|
| Claude-Code-Game-Studios as a whole | 49 agents, hooks on most events, approval steps for every file. Borrow its deny list |
| arjun988/blender-skills | Little code, outdated EEVEE advice, starts a third-party MCP server |
| Lfan-ke/gamedev-skills | Older fork; use the original |
| HermeticOrmus/claude-code-game-development | Godot errors, deprecated API, much unrelated content |
| thedivergentai/Game-Dev-Agentic-Skills | Inconsistent scripts, APIs missing from 4.8, LGPL-3.0 |
| GodotPrompter as a plugin | SessionStart hook and 59 overlapping skills; one wrong performance claim |
| Nice-Wolf-Studio/unity-claude-skills | Unity only |
| OpenMontage | AGPL-3.0 and an application, not a skill |
| Anything from jwynia/agent-skills | No licence file |

## How to adopt

1. Clone each source to a temporary folder at the pinned commit. Do not run its installer.
2. Copy the listed folders. Read every script once more.
3. Make the changes above and record them in `THIRD_PARTY.md`.
4. Run `claude plugin validate .claude/skills`, then `/context` to see the real cost.
5. Test each skill with one small task, such as exporting a cube to Godot. **Remove any skill that does not improve the result.**
6. Review for updates every few months. Compare changes before accepting them.

## Limitations

No recommended skill has been run here. API names were checked against Blender 5.3.0 and Godot 4.8, which does not prove behaviour. Rankings are judgements. If a Stage 1 skill fails its first test, our own short version is a reasonable replacement.

## Sources

Pinned repositories are linked above. Claude Code: [skills documentation](https://code.claude.com/docs/en/skills). Godot: [import name suffixes](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html).
