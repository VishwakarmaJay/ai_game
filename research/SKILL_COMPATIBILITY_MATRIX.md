# Skill Compatibility Matrix

Date: 2026-12-24. Target: Windows 11, Blender 5.3.0, Godot 4.8 with GDScript, FFmpeg 9.1, Python 3.12.10, Node 26, RTX 3050 with 4 GB VRAM. Commits and evidence: [CLAUDE_SKILLS_RESEARCH.md](CLAUDE_SKILLS_RESEARCH.md). Decisions: [RECOMMENDED_SKILLS.md](RECOMMENDED_SKILLS.md).

## Bottom line

- The recommended skills can live together **if copied singly**. The conflicts come from overlapping triggers, not from files.
- **Three rules prevent most trouble:** one skill per job; the two scenario-labs lead skills set to manual; no plugin hooks.
- **Version risk is moderate for scenario-labs only.** It was tested on Blender 5.2.1 and Godot 4.7.2, while this project uses 5.3.0 and 4.8.
- Nothing has been run on this machine. "Fits" means the files suggest it should work.

Legend: **Yes** = fits; **Edit** = fits after small changes; **Part** = only some of it fits; **No** = does not fit; **n/a** = not relevant.

## 1. Platform and version

| Skill or collection | Blender 5.3 | Godot 4.8 | FFmpeg 9.1 | Three.js r188 | Windows | 4 GB VRAM | Version stated or tested by its author |
|---|---|---|---|---|---|---|---|
| EL4CTEO Blender skills | **Yes** | Export notes | n/a | Export notes | Edit: script paths | Yes | Blender 5.x, with 5.3 notes |
| awesome-gamedev Godot skills | n/a | **Yes** | n/a | Has separate skills | Edit: `python3`, `xvfb-run` | Yes | Godot 4.8 stable |
| scenario-labs Blender | Edit: test first | Export preset | n/a | Export preset | Edit: little tested | Yes | Blender 5.2.1 |
| scenario-labs Godot | n/a | Edit: test first | Optional | n/a | Edit: partly tested | Yes, but budgets need re-measuring | Godot 4.7.2, macOS |
| GodotPrompter | n/a | Yes, one error | n/a | n/a | Yes | Edit: effects advice | Godot 4.3+, with 4.7 and 4.8 notes |
| ffmpeg-skill | n/a | n/a | **Yes** | n/a | Edit: `python3` | Yes | FFmpeg 6.1+, Python 3.10+ |
| majidmanzarpour | Edit: test first | GLB output | n/a | GLB output | Edit: set `BLENDER_BIN` | Yes | Blender up to 5.2 |
| CloudAI-X Three.js | n/a | n/a | n/a | **Yes** | Yes | Yes | Three.js r188 |
| superpowers `systematic-debugging` | Any | Any | Any | Any | Yes | n/a | n/a |
| Claude-Code-Game-Studios | Part | Part | n/a | Part | Part: Bash scripts throughout | n/a | Several engines |
| arjun988 | **Part**: outdated EEVEE | Wrong collision names | n/a | n/a | Yes | Yes | Not clear |
| thedivergentai | n/a | **Part**: missing APIs | n/a | n/a | Yes | Yes | Not checked |
| HermeticOrmus | n/a | **Part**: errors | n/a | n/a | Yes | n/a | Not checked |
| MiniMax `shader-dev` | n/a | No: needs translation | n/a | Part | Yes | Part | WebGL2 / ShaderToy |
| dgreenheck TSL | n/a | n/a | n/a | Part | Yes | Yes | r183 |
| Nice-Wolf Unity | n/a | No | n/a | No | Yes | n/a | Unity 6.3 LTS |

Godot kits in GDScript need no compiler. C# examples in GodotPrompter cannot be used here, because no .NET SDK is installed.

## 2. Installation and dependencies

| Source | Vendor's install method | Method to use here | Runtime needs | Works as a single folder? |
|---|---|---|---|---|
| EL4CTEO | Plugin, npm command, install scripts | Copy folders | Blender | **Yes, with `blender-core`** beside it |
| awesome-gamedev | Plugin marketplace | Copy folders | Python for one check; Godot for others | **Yes** |
| scenario-labs | `npx skills add` | Copy folders | Python standard library; Pillow for contact sheets (not installed) | **No:** needs its lead skill beside it |
| ffmpeg-skill | `npx ffmpeg-skill` | Copy listed files | Python standard library; Whisper engine only for transcription | **Yes**, if all listed folders are copied |
| GodotPrompter | Plugin | Copy folders | None | Yes |
| majidmanzarpour | Copy or skills installer | Copy folder | Blender; Pillow for the review step | Yes |
| CloudAI-X | Copy or skills installer | Copy folders | npm packages named in the examples | Yes |
| Claude-Code-Game-Studios | Clone as the project | Do not use | Bash | **No:** skills call shared hook scripts |

## 3. Security and permissions

| Source | Hooks | Network use | Pre-approved tools | Runs programs | Licence risk |
|---|---|---|---|---|---|
| EL4CTEO | None found | None found in skill scripts | None | Starts Blender | Low (MIT) |
| awesome-gamedev | None in the copied skills | None found in the copied skills | None | Tells Claude to start Godot | Low (Apache-2.0: keep NOTICE) |
| scenario-labs | None found | **Yes, when called:** export templates, test frameworks | None | Starts Godot and Blender | Low (MIT) |
| ffmpeg-skill | None found | None found in the scripts scanned; `setup` may install packages | None | Starts FFmpeg | Low (MIT) |
| GodotPrompter | **SessionStart** (plugin only) | Not checked | Not checked | Hook only | Low (MIT) |
| Claude-Code-Game-Studios | **Most events** | Daily update check | Yes, narrow | Bash scripts | Low (MIT) |
| arjun988 | None found | Third-party MCP server | Not checked | `uvx` | Low (MIT) |
| Nice-Wolf `unity-ops` | **PreToolUse** | Not checked | Not checked | Hook program | Low (MIT) |
| curiositech video | Not checked | Not checked | **Any `python` command** | FFmpeg, Python | Low (MIT) |
| thedivergentai | Not checked | Not checked | Not checked | Not checked | **Medium:** LGPL-3.0 code inside a game needs care |
| jwynia, dgreenheck | Not checked | Not checked | Not checked | Not checked | **High:** no licence file |
| OpenMontage | Not checked | Paid services | Not checked | Application | **High:** AGPL-3.0 |

A script inside a skill runs with the user's full account rights. Read it before first use, and commit work first.

## 4. Conflicts between skills

| Pair | Problem | Rule |
|---|---|---|
| EL4CTEO `blender-core` and scenario `blender-expert` | Both claim general Blender work | EL4CTEO is the default; scenario manual only |
| EL4CTEO `blender-export-pipelines` and scenario `blender-export` | Same job, different presets | Keep EL4CTEO only |
| awesome-gamedev `godot-animation` and scenario `godot-animation` | Same triggers | One at a time. Move to scenario only for foot sliding or retargeting |
| awesome-gamedev `godot-3d-essentials` and scenario `godot-expert` | The lead skill claims any Godot task | Lead skill manual only |
| Any Godot skill and GodotPrompter plugin | 59 overlapping descriptions and a session hook | Do not install the plugin |
| EL4CTEO `blender-video-editing` and `ffmpeg-skill` | Both assemble video | Blender for shots tied to scenes; FFmpeg for joining, loudness and delivery |
| scenario previs and DirectorSKILL | Both plan shots | Keep scenario; it targets Blender |
| scenario Godot and Three.js export advice | The web preset uses meshopt, which scenario marks as not for Godot | Use the `godot` preset for Godot |
| `ffmpeg-skill` and hand-written FFmpeg | It forbids raw FFmpeg | Allow raw filter graphs, then verify output |
| Test frameworks | awesome-gamedev uses plain headless scripts; scenario uses GUT or gdUnit4 | Choose one before writing tests |
| Any skill and the Blender MCP server | Skills assume different tool names | Prefer headless Blender. See [MCP_INTEGRATION_REPORT.md](MCP_INTEGRATION_REPORT.md) |
| `ponytail` (already installed) and long gated workflows | One asks for the smallest change, the other for many steps | Invoke the gated skill by name |

`i-have-adhd` and `trio` change how replies are written, so no technical conflict is expected. If `trio` is active it includes `ponytail`. The app's own skills for documents, slides, research and Figma do not overlap with this pipeline, and `skill-creator` is useful for our own skills.

## 5. Fit with the planned agents

From [AGENT_ARCHITECTURE.md](AGENT_ARCHITECTURE.md):

| Agent | Skills |
|---|---|
| Main session | `godot-3d-essentials`, `godot-animation`, `game-asset-contract`; `scenario-godot-vfx` and `melee-combat-3d` when needed |
| blender-artist | `blender-core`, `blender-asset-qa`, `blender-export-pipelines`, `game-asset-contract`; `blender-character-rigging` and `blender-animation` for characters |
| qa-performance | `godot-gdscript-headless-testing`, `blender-asset-qa` |
| media-producer | `ffmpeg-skill`, `scenario-blender-previs-storyboard` |
| researcher | None |

Two limits from the [Claude Code documentation](https://code.claude.com/docs/en/skills):

- **Preloading a skill into an agent loads its full text.** The three Stage 1 Blender skills cost about 4,700 tokens each time the agent starts.
- **A manual-only skill cannot be preloaded.** Media-producer must read those files itself, or the setting must be removed.

## 6. Coverage by category

| Category | Recommended | Reserve | Gap |
|---|---|---|---|
| Architecture | `godot-3d-essentials` | scenario `godot-gameplay` | ECS in Godot |
| Blender | Five EL4CTEO skills | majidmanzarpour; other EL4CTEO skills | Organic sculpting quality |
| Action | `godot-animation` | scenario `godot-animation`, `godot-gameplay` | 3D melee combat; mocap clean-up |
| VFX | `scenario-godot-vfx` | scenario `godot-shaders` | Real-time destruction; in-game weather |
| Cinematic | `scenario-blender-previs-storyboard`, `ffmpeg-skill` | EL4CTEO lighting and camera skills | Grading judgement; sound to picture |
| Scripting | Through the skills above | GodotPrompter for C# | C++ and GDExtension |
| Quality | `blender-asset-qa`, `godot-gdscript-headless-testing` | awesome-gamedev `performance-optimization`; superpowers `systematic-debugging` | None important |

## 7. First checks after copying

| Check | Pass condition |
|---|---|
| `claude plugin validate .claude/skills` | No errors |
| `/context` | Stage 1 descriptions near 370 tokens, plus our own |
| Ask for a Blender export | `blender-export-pipelines` triggers, not a scenario skill |
| Export a 1 m cube and import it in Godot | Size 1 m, correct facing, `-col` creates collision |
| Run a deliberately failing Godot test | The failure is reported, not hidden |
| scenario effects self-test on Godot 4.8 | All checks pass; otherwise do not adopt |

## Not verified

- Every "Yes" and "Edit" above, in actual use.
- Cells marked "Not checked".
- Windows behaviour of the scenario toolkits beyond their authors' statement of a partial run on a hosted Windows runner.
- The effect of these skills on each other's triggering, which only a real session can show.

## Sources

Repositories and commits: section 2 of [CLAUDE_SKILLS_RESEARCH.md](CLAUDE_SKILLS_RESEARCH.md#2-repositories-inspected). Windows and Godot versions for scenario-labs: its [Godot README](https://github.com/scenario-labs/skills/blob/208936255772598e9e64f83a5f6873ea882c474f/skills/game-engines/godot/README.md). Claude Code: [skills](https://code.claude.com/docs/en/skills), [subagents](https://code.claude.com/docs/en/sub-agents).
