# Claude Skills Research

Date: 2026-12-24. Target: the laptop in [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md) with Blender 5.3.0, Godot 4.8 (chosen in [ENGINE_COMPARISON.md](ENGINE_COMPARISON.md), not installed) and FFmpeg 9.1.

Evidence labels: **[S]** read in source files, **[D]** read in documentation or a README, **[T]** tested by my own check, **[J]** my judgement. No script, test or installer from any repository was run. All repository figures are from GitHub on 2026-12-24.

## Bottom line

1. **No single collection covers the pipeline.** Pick individual skills from four sources: `EL4CTEO/blender-skills` (Blender), `gamedev-skills/awesome-gamedev-agent-skills` (Godot), `scenario-labs/skills` (Godot effects, gameplay and shot planning) and `kajisho5/ffmpeg-skill` (video). The short list is in [RECOMMENDED_SKILLS.md](RECOMMENDED_SKILLS.md).
2. **`scenario-labs/skills` was not on the original list and is the deepest source found**, with toolkits its authors report running in Godot 4.7.2 and Blender 5.2.1. The costs are context (about 5,000 tokens per skill), a mandatory lead skill, and little Windows testing.
3. **Popularity was a poor guide.** `arjun988/blender-skills` (9,376 stars) is mostly short checklists with outdated EEVEE settings. `Lfan-ke/gamedev-skills` is an older fork of the awesome-gamedev collection.
4. **Do not install any collection whole.** Hooks, duplicated triggers and context cost outweigh the benefit for one person.
5. **Real gaps remain:** real-time destruction, a complete 3D melee combat skill, mocap clean-up, colour-grading judgement, audio-to-picture sync, ECS in Godot, and GDExtension C++. See [section 5](#5-gaps).

Confidence: high on what the files contain, medium on ranking, low on real-world results, because nothing was run on a project.

## 1. How Claude Code treats skills

From the official [skills](https://code.claude.com/docs/en/skills), [plugins](https://code.claude.com/docs/en/plugins-reference) and [subagents](https://code.claude.com/docs/en/sub-agents) pages [D]:

| Topic | Fact that affects the choice |
|---|---|
| Location | Project skills live in `.claude/skills/<name>/SKILL.md`; personal ones in `~/.claude/skills/`. Plugin skills are namespaced `/plugin:skill` |
| Permanent cost | Skill names and descriptions are always in context. Each description is capped at 1,536 characters, and the whole list at about 1% of the context window; the least-used descriptions are dropped first |
| Cost on use | The body loads only when invoked, then stays. After compaction each skill keeps its first 5,000 tokens, within a shared 25,000 |
| Size guidance | Keep `SKILL.md` under 500 lines; put detail in reference files |
| Manual only | `disable-model-invocation: true` stops automatic triggering and removes the description from context. It also prevents preloading the skill into a subagent |
| Risk | `allowed-tools` pre-approves tools without a prompt. `` !`command` `` runs a shell command before Claude sees the text. Plugins can add hooks and MCP servers |

**Skill, agent, plugin, MCP server and app are different things:** a skill is instructions plus optional scripts; an agent is a separate context with its own tools; a plugin packages any of these with hooks; an MCP server is a running program that offers tools. Several "skill" repositories below are really plugins or project templates.

## 2. Repositories inspected

### 2.1 The eight named repositories

| Repository (commit) | What it is | Stars / forks | Last commit | Releases | Licence |
|---|---|---|---|---|---|
| [Donchitos/Claude-Code-Game-Studios](https://github.com/Donchitos/Claude-Code-Game-Studios) `abc0de7` | Project template: 78 skills, 49 agents, 18 hook scripts | 44,295 / 5,882 | 2026-11-09 | v1.3.0 | MIT |
| [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) `2edd54a` | Plugin marketplace: 82 skills and a router | 17,797 / 1,929 | 2026-12-21 | 3.1 (2026-12-20) | Apache-2.0 + NOTICE |
| [arjun988/blender-skills](https://github.com/arjun988/blender-skills) `7b6c2b1` | Plugin: 95 skill folders, plus an MCP configuration | 9,376 / 772 | 2026-12-10 | None | MIT |
| [EL4CTEO/blender-skills](https://github.com/EL4CTEO/blender-skills) `04fbfe6` | Plugin: 28 skills, 125 Python files | 7,365 / 645 | 2026-12-22 | v2.1.2 (2026-12-22) | MIT |
| [Lfan-ke/gamedev-skills](https://github.com/Lfan-ke/gamedev-skills) `19d93f9` | **Fork** of awesome-gamedev, 77 skills | 0 | 2026-10-28 | None | Apache-2.0 |
| [majidmanzarpour/blender-game-skills](https://github.com/majidmanzarpour/blender-game-skills) `f5a1a73` | One skill, 8 scripts | 322 / 42 | 2026-12-03 | None | MIT |
| [Nice-Wolf-Studio/unity-claude-skills](https://github.com/Nice-Wolf-Studio/unity-claude-skills) `a149d3e` | Unity 6 plugin, 37 `SKILL.md` | 41 / 7 | 2026-09-15 | None | MIT |
| [HermeticOrmus/claude-code-game-development](https://github.com/HermeticOrmus/claude-code-game-development) `b0d3bbf` | Marketplace, 89 `SKILL.md`, many not about games | 90 / 19 | 2026-10-04 | v2.1.0 (2026-10-01) | MIT, with NOTICE |

### 2.2 Found by further search

| Repository (commit) | What it is | Stars / forks | Last commit | Licence |
|---|---|---|---|---|
| [scenario-labs/skills](https://github.com/scenario-labs/skills) `2089362` | Large vendor collection; 15 Blender and 14 Godot expert skills | 6,065 / 554 | 2026-12-20 | MIT |
| [kajisho5/ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) `1613a31` | One skill, 41 Python scripts, optional MCP server | 18,666 / 1,415 | 2026-12-24 | MIT |
| [jame581/GodotPrompter](https://github.com/jame581/GodotPrompter) `d791c0e` | Plugin: 59 skills, 9 agents, one SessionStart hook | 1,080 / 71 | 2026-12-22 | MIT |
| [thedivergentai/Game-Dev-Agentic-Skills](https://github.com/thedivergentai/Game-Dev-Agentic-Skills) `db004d7` | 184 `SKILL.md`, Godot and Bevy | 1,102 / 69 | 2026-10-16 | **LGPL-3.0** |
| [htdt/godogen](https://github.com/htdt/godogen) `07eaa1d` | Two skills that generate whole games, partly through paid services | 7,873 / 736 | 2026-11-21 | MIT |
| [CloudAI-X/threejs-skills](https://github.com/CloudAI-X/threejs-skills) `9dd1234` | 18 Three.js skills for r188 | 5,635 / 665 | 2026-12-23 | MIT |
| [dgreenheck/webgpu-claude-skill](https://github.com/dgreenheck/webgpu-claude-skill) `af2319b` | One WebGPU/TSL skill | 1,325 / 130 | 2026-04-10 | README says MIT; **no licence file** |
| [MiniMax-AI/skills](https://github.com/MiniMax-AI/skills) `02853d8` | Mixed; includes `shader-dev` | 14,030 / 1,214 | 2026-11-10 | MIT |
| [wuwangzhang1216/DirectorSKILL](https://github.com/wuwangzhang1216/DirectorSKILL) `c65ae0d` | One directing skill for AI video | 561 / 88 | 2026-08-31 | MIT |
| [smixs/visual-skills](https://github.com/smixs/visual-skills) `df65a20` | Image and video prompting | 1,015 / 130 | 2026-12-14 | CC-BY-4.0 |
| [kajisho5/color-grading-skill](https://github.com/kajisho5/color-grading-skill) `07e40a4` | Grading tool contract | 16 / 3 | 2026-11-26 | MIT |
| [digitalsamba/agent-video-toolkit](https://github.com/digitalsamba/agent-video-toolkit) `4a9b3b4` | Video toolkit with a Blender skill of about 19,400 tokens | 3,147 / 547 | 2026-12-23 | MIT |
| [OpenMontageInc/OpenMontage](https://github.com/OpenMontageInc/OpenMontage) `4daa056` | Video application | 90,838 / 12,427 | 2026-12-18 | **AGPL-3.0** |
| [obra/superpowers](https://github.com/obra/superpowers) `522986d` | Software-engineering plugin, 15 skills | 343,217 / 30,383 | 2026-12-11 | MIT |
| [anthropics/skills](https://github.com/anthropics/skills) `719bc4d` | Official examples | 211,687 / 24,687 | 2026-12-22 | Per skill; no root licence |
| [wshobson/agents](https://github.com/wshobson/agents) `a9ef557` | Marketplace; one Godot skill | 44,085 / 4,656 | 2026-12-24 | MIT |
| [affaan-m/ECC](https://github.com/affaan-m/ECC) `88e768f` | Large collection; Godot and Blender items | 327,788 / 47,802 | 2026-12-23 | MIT |
| [TerminalSkills/skills](https://github.com/TerminalSkills/skills) `7e76370` | General; seven relevant skills | 246 / 47 | 2026-12-12 | Apache-2.0 |
| [curiositech/some_claude_skills](https://github.com/curiositech/some_claude_skills) `f368881` | General; one video-editing skill | 303 / 54 | 2026-11-27 | MIT |
| [jwynia/agent-skills](https://github.com/jwynia/agent-skills) `e02ec7e` | General; Godot practices | 213 / 27 | 2026-02-24 | **No licence file** |

Lists used only for discovery: [hesreallyhim/awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code), [VoltAgent/awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills), [travisvn/awesome-claude-skills](https://github.com/travisvn/awesome-claude-skills), [ComposioHQ/awesome-claude-skills](https://github.com/ComposioHQ/awesome-claude-skills). Setcode Gamedev Skills appeared in a directory listing, but its repository address returned 404.

### 2.3 Popularity against other activity

These are observations only. The cause is unknown, and none of this was used as evidence of quality.

| Repository | Created | Stars | Commits | Open issues | Watchers |
|---|---|---|---|---|---|
| EL4CTEO/blender-skills | 2026-10-14 | 7,365 | 53 | 3 | 21 |
| arjun988/blender-skills | 2026-07-05 | 9,376 | 18 | 10 | 36 |
| kajisho5/ffmpeg-skill | 2026-09-03 | 18,666 | 1,207 | 29 | 33 |
| Claude-Code-Game-Studios | 2026-02-12 | 44,295 | 44 | 106 | 291 |
| awesome-gamedev-agent-skills | 2026-06-24 | 17,797 | 417 | 26 | 85 |
| jame581/GodotPrompter | 2026-04-03 | 1,080 | 726 | 5 | 8 |

`kajisho5/color-grading-skill`, by the same author as ffmpeg-skill, has 16 stars. EL4CTEO's repository contains a draft promotional post (`docs/reddit-post.md`). EL4CTEO is recommended on its code, not its stars.

## 3. Checks I ran

### 3.1 Blender 5.3.0 [T]

- **EL4CTEO's version notes:** every migration claim I tested in headless Blender 5.3.0 was correct. This covered compositor effects, layered actions, Boolean solvers, video output settings, Geometry Nodes inputs and sequencer overlap modes.
- **Static check of Python code** (parsed, never executed) against the operators and node types in Blender 5.3:

| Source | Valid operators | Valid node types | Note |
|---|---|---|---|
| EL4CTEO | 177 of 178 | 261 of 261 | The exception is a Rigify operator, which exists once Rigify is enabled (checked) |
| scenario-labs Blender | 270 of 274 | 589 of 590 | Three of the four operators are Rigify's; two were confirmed to exist, `rigify_upgrade_face` was not checked. The node is a partial name |
| majidmanzarpour | 35 of 35 | 24 of 24 | |
| TerminalSkills | 65 of 65 | 33 of 33 | |
| arjun988 | 8 of 8 | none used | Shows how little code there is |

This proves the names exist. It does not prove the scripts give good results.

### 3.2 Godot 4.8-stable [T]

I compared code against the 1,105 class files in Godot's `4.8-stable` tag.

| Source | References found in the class files | Finding |
|---|---|---|
| scenario-labs Godot | 4,253 of 4,323 | The misses I looked at appear to be reused variable names or undocumented getters; not all were examined |
| awesome-gamedev Godot | 166 of 168 | The two misses are one undocumented but valid getter |
| GodotPrompter | 984 of 991 | No clear API error among those listed |
| thedivergentai | 5,313 of 5,389 | Real errors: `Animation.CALL_MODE_DISCRETE`, `AnimationPlayer.add_animation`, `audio_track_set_key_volume` and `BaseMaterial3D.TRANSPARENCY_ADD` are not in 4.8 |
| HermeticOrmus | 266 of 273 | Real errors, for example `Control.LAYOUT_DIRECTION_AUTO`; also teaches the deprecated `SkeletonIK3D` |

**One factual error in a good source:** GodotPrompter's `particles-vfx` presents `amount_ratio` as a performance control. Godot's documentation says reducing it has no performance benefit. scenario-labs and thedivergentai get this right.

### 3.3 FFmpeg 9.1 [T]

All 20 filters checked are in the installed build, including `loudnorm`, `lut3d`, `zscale`, `libplacebo`, `vidstabdetect`, `xfade`, `subtitles` and `sidechaincompress`.

### 3.4 Security scan [S]

- No hidden instructions to agents and no suspicious invisible text were found in the cloned files.
- Nothing recommended uses `allowed-tools`, hooks or shell injection.

| Item | Concern |
|---|---|
| Claude-Code-Game-Studios | Hooks on most events; a daily background GitHub update check (can be disabled); shell injection in most skills |
| arjun988 | `.mcp.json` starts a third-party `uvx blender-mcp` server |
| GodotPrompter plugin | SessionStart hook adds text to every session in a Godot project. Copying single skills avoids it |
| Nice-Wolf `unity-ops` | PreToolUse hook on Bash, Write, Edit and Skill |
| scenario-labs Godot toolkit | Contains download functions (export templates about 1.3 GB, checked against published checksums; GUT and gdUnit4 test frameworks). Only when called |
| scenario-labs text | Every skill suggests its hosted MCP server or `npx` when a sibling is missing. Decline: neither is needed |
| ffmpeg-skill | `npx ffmpeg-skill setup` can call a system package manager. Copy by hand instead |
| curiositech video skill | `allowed-tools` pre-approves any `python` command |
| godogen `asset-gen` | Sends work to paid services |

## 4. Scores

Sub-scores are my judgement from 0 to 10, for **this** laptop and pipeline. Totals were computed by script. Weights: usefulness 20, code quality 15, maintenance 15, documentation 10, compatibility 15, hardware 10, security and licence 10, integration 5. Treat differences under about 3 points as ties.

| Candidate | Useful 20 | Code 15 | Maint. 15 | Docs 10 | Compat. 15 | Hardware 10 | Sec./lic. 10 | Integr. 5 | **Total** | Depth | Main reason |
|---|---|---|---|---|---|---|---|---|---|---|---|
| EL4CTEO blender-export-pipelines | 9 | 9 | 8 | 8 | 9 | 9 | 9 | 8 | **87.0** | Full | Exports, then re-reads the file; engine notes |
| EL4CTEO blender-asset-qa | 9 | 9 | 8 | 8 | 9 | 9 | 9 | 8 | **87.0** | Full | Concrete pass or fail checks |
| awesome-gamedev godot-gdscript-headless-testing | 9 | 8 | 9 | 8 | 8 | 9 | 9 | 9 | **86.0** | Full | Proof without the editor; some Linux wording |
| awesome-gamedev godot-animation | 8 | 8 | 9 | 8 | 9 | 9 | 9 | 9 | **85.5** | Full | Targets 4.8; state check script |
| EL4CTEO blender-core | 8 | 9 | 8 | 8 | 9 | 9 | 9 | 8 | **85.0** | Full | Reliable runner; others depend on it |
| kajisho5 ffmpeg-skill | 9 | 8 | 9 | 9 | 8 | 9 | 8 | 7 | **85.0** | Full | Probe, act, verify; standard-library Python |
| awesome-gamedev godot-3d-essentials | 8 | 8 | 9 | 8 | 9 | 8 | 9 | 9 | **84.5** | Full | Targets 4.8; scene check script |
| EL4CTEO blender-animation | 8 | 8 | 8 | 8 | 9 | 9 | 9 | 8 | **83.5** | Full | Correct 5.x action API; retarget, bake, loop check |
| awesome-gamedev performance-optimization | 8 | 8 | 9 | 8 | 8 | 9 | 9 | 8 | **83.5** | Full | Measure first; engine-neutral in parts |
| CloudAI-X threejs-fundamentals / asset-pipeline | 8 | 8 | 8 | 8 | 9 | 9 | 9 | 8 | **83.5** | Full | Current for r188; practical commands |
| scenario godot-gameplay | 9 | 9 | 9 | 9 | 7 | 8 | 8 | 5 | **83.0** | Part | AI, hitboxes, saves, quests with tests; heavy |
| scenario godot-animation | 9 | 9 | 9 | 9 | 7 | 8 | 8 | 5 | **83.0** | Part | Measures foot speed, retargeting and IK; heavy |
| superpowers systematic-debugging | 7 | 8 | 9 | 8 | 9 | 9 | 9 | 8 | **83.0** | Full | Clear method; partly native behaviour already |
| awesome-gamedev godot-shaders | 7 | 8 | 9 | 8 | 9 | 8 | 9 | 9 | **82.5** | Full | Compile check; less depth than scenario |
| EL4CTEO blender-character-rigging | 8 | 8 | 8 | 8 | 8 | 9 | 9 | 8 | **82.0** | Full | Rigify to game skeleton; joints still placed by eye |
| scenario godot-vfx | 9 | 9 | 9 | 9 | 7 | 7 | 8 | 5 | **82.0** | Full | Layered effects, silent-failure audit; heavy |
| EL4CTEO blender-lighting-lookdev / camera-framing | 7 | 8 | 8 | 8 | 9 | 8 | 9 | 8 | **80.5** | Part | Measured framing check; cinematic use only |
| scenario godot-shaders | 8 | 9 | 9 | 9 | 7 | 7 | 8 | 5 | **80.0** | Part | Water, dissolve, renderer traps; heavy |
| scenario blender-previs-storyboard | 8 | 8 | 9 | 9 | 7 | 8 | 8 | 5 | **79.5** | Full | Real shot method with an audit; needs lead skill |
| GodotPrompter assets-pipeline | 7 | 7 | 9 | 8 | 8 | 8 | 9 | 7 | **78.5** | Full | Good import detail; suffix table incomplete |
| scenario blender-expert | 7 | 8 | 9 | 9 | 7 | 8 | 7 | 5 | **76.5** | Part | Good protocol; overlaps EL4CTEO core; vendor plugin advice |
| GodotPrompter (whole plugin) | 7 | 7 | 9 | 8 | 8 | 7 | 7 | 6 | **75.0** | Part | Broad; C# doubles the text; session hook |
| TerminalSkills blender-motion-capture | 6 | 6 | 7 | 7 | 8 | 9 | 9 | 7 | **72.0** | Part | Correct 5.x API; basic retargeting |
| GodotPrompter particles-vfx | 6 | 6 | 9 | 8 | 7 | 6 | 9 | 7 | **71.5** | Full | Wrong performance claim for amount_ratio |
| majidmanzarpour blender-image-to-3d | 7 | 8 | 5 | 8 | 7 | 7 | 9 | 6 | **71.0** | Full | Strong gates; heavy; two commits |
| DirectorSKILL cinematic-director | 5 | 6 | 6 | 7 | 5 | 8 | 9 | 5 | **62.0** | Part | Good coverage method, aimed at AI video |
| MiniMax shader-dev | 5 | 7 | 7 | 8 | 4 | 6 | 8 | 5 | **61.5** | Part | WebGL GLSL; needs translating to Godot |
| Claude-Code-Game-Studios (template) | 5 | 7 | 7 | 8 | 6 | 6 | 6 | 2 | **61.0** | Part | Well made, far too heavy for one person |
| Lfan-ke gamedev-skills (fork) | 4 | 7 | 3 | 7 | 7 | 8 | 8 | 4 | **58.5** | Sample | Older copy of awesome-gamedev |
| dgreenheck webgpu-threejs-tsl | 6 | 7 | 3 | 7 | 5 | 8 | 3 | 7 | **56.0** | Part | No licence file; eight months idle |
| thedivergentai godot-combat-system | 5 | 4 | 6 | 6 | 5 | 7 | 5 | 6 | **53.5** | Full | Good ideas; scripts disagree; LGPL-3.0 |
| HermeticOrmus game plugins | 4 | 4 | 6 | 6 | 4 | 7 | 7 | 5 | **51.5** | Part | API errors; deprecated IK |
| arjun988 blender-skills (collection) | 3 | 3 | 6 | 4 | 5 | 8 | 6 | 5 | **47.5** | Part | Mostly prose; outdated EEVEE advice |
| Nice-Wolf-Studio unity-claude-skills | 2 | 6 | 6 | 7 | 2 | 4 | 7 | 2 | **44.0** | Sample | Unity only; not our engine |

"Depth" states how much I read: **Full** = the whole `SKILL.md` and some scripts; **Part** = a substantial part; **Sample** = extracts and automated checks.

### Why the scores fall where they do

- **EL4CTEO** has short bodies (1,000 to 2,100 tokens), working-looking scripts, a check step after each action and accurate 5.3 notes. Maintenance is held at 8 because the project is ten weeks old.
- **awesome-gamedev** states a Godot 4.8 target and ships small headless checks with each skill. Advice is solid rather than deep. Some commands assume Linux.
- **scenario-labs** is the best on substance: measured numbers, silent-failure lists, audit scripts. It loses points for context cost and dependence on a lead skill. Its README is candid: a blind comparison scored 79% without the skills and 92% with them on written plans, with one grader per scenario, and says to read that "as a direction, not a statistic". On Windows only part of the toolkit was run, on a hosted runner.
- **ffmpeg-skill** probes first and verifies output, and covers loudness, subtitles, drift, LUTs and beat snapping. It tells Claude never to run raw FFmpeg, which is too strict for custom filter graphs.
- **majidmanzarpour** has a strong gated method for building an asset from a reference image, but at about 5,600 tokens and only two commits, it is a specialist tool.
- **Claude-Code-Game-Studios** has good ideas: an honest "not assessed, no data" verdict, and a strong deny list. Its skills depend on shared hook scripts, so they cannot be copied singly, and the 49-agent process is too heavy for one person.
- **arjun988** contains 8 Blender operator calls in total. Its rendering advice lists Bloom and Screen Space Reflections settings that EEVEE no longer has, and it suggests collision names Godot does not use.
- **thedivergentai** has good design ideas, but its hitbox script calls `take_damage` with two arguments while its health script accepts one.

## 5. Gaps

| Category | Best available | Verdict |
|---|---|---|
| **Architecture** | | |
| Game architecture, scenes, loops | scenario `godot-architecture`; awesome-gamedev `godot-nodes-scenes` | Covered |
| Saves, inventory, quests | scenario `godot-gameplay` and `godot-architecture`; awesome-gamedev `save-systems` | Covered at starter level |
| RPG mechanics, level design | awesome-gamedev `genres/rpg`, `level-design` | Listed, not read in depth |
| ECS | Bevy and Unity DOTS skills only | **Gap for Godot**, whose design is node-based; rarely needed |
| **Blender** | | |
| Modelling, UV, PBR, baking, Geometry Nodes, export | EL4CTEO | Covered |
| Retopology, sculpting | EL4CTEO; scenario | Guidance exists; **organic quality still needs a person** |
| Rigging and animation | EL4CTEO; scenario | Covered for Rigify and clip work |
| **Action** | | |
| Movement, IK, retargeting, foot sliding | scenario `godot-animation` | Covered; tested by its authors on a generated humanoid only |
| Enemy AI | scenario `godot-gameplay`; awesome-gamedev `game-ai` | Covered |
| 3D melee combat (combos, cancel windows, lock-on, hit reactions) | Hitboxes in scenario; ideas in thedivergentai | **Gap: write our own** |
| Mocap | TerminalSkills `blender-motion-capture` (basic import and copy) | **Gap: clean-up and markerless capture** |
| **VFX** | | |
| Particles, magic, explosions | scenario `godot-vfx` | Covered |
| Water, weather | scenario `godot-shaders` (stylised water); EL4CTEO `blender-weather-fx` (Blender only) | Partial: no in-game weather system |
| Volumetrics | scenario `godot-rendering-lighting` | Covered, but costly on 4 GB of VRAM |
| Real-time destruction | None | **Gap** |
| **Cinematic** | | |
| Storyboarding, camera direction | scenario `blender-previs-storyboard` | Covered; the only dedicated storyboarding skill read here that targets Blender rather than AI video |
| Lighting, compositing, editing | EL4CTEO | Covered |
| Colour grading | ffmpeg-skill applies LUTs; color-grading-skill is a tool contract | **Gap: no creative judgement** |
| Audio sync | ffmpeg-skill (drift, beat snapping) | **Gap: placing sound to picture** |
| **Scripting** | | |
| GDScript, Python, bpy, JS/TS | Several | Covered |
| C# | GodotPrompter | Exists, but the laptop has no .NET SDK |
| C++ / GDExtension | Mentioned in scenario; its authors did not run the builds | **Gap** |
| **Quality** | | |
| Tests, profiling, asset checks | awesome-gamedev; EL4CTEO `blender-asset-qa` | Covered |
| Code review, security review | Built into Claude Code (`/code-review`, `/security-review`) | Covered; add nothing |
| Debugging | superpowers `systematic-debugging` | Good single skill, optional |
| Build automation | scenario `godot-pipeline-automation` | Covered; load when needed |

## 6. Not verified

- Behaviour of any skill on a real project. No Godot installation existed, so no Godot code was run.
- Quality of any script's output, and the test results the authors report.
- Compatibility of the scenario Godot kits (tested on 4.7.2) with 4.8, beyond API names.
- Bodies of most skills in ECC, TerminalSkills, wshobson, Nice-Wolf and curiositech, which were sampled only.
- Release history of repositories in table 2.2 other than those named in the text, and reasons for any star count.
- EL4CTEO's statement that Blender 5.3.1 shipped on 2026-12-08 with relevant fixes; the laptop has 5.3.0.

## Sources

Repositories: linked in section 2, read at the commits shown. Claude Code documentation: [skills](https://code.claude.com/docs/en/skills), [plugins reference](https://code.claude.com/docs/en/plugins-reference), [subagents](https://code.claude.com/docs/en/sub-agents). Godot: [4.8-stable source](https://github.com/godotengine/godot/tree/4.8-stable), [GPUParticles3D](https://docs.godotengine.org/en/stable/classes/class_gpuparticles3d.html). Scenario's own evaluation and platform notes: [Godot README](https://github.com/scenario-labs/skills/blob/208936255772598e9e64f83a5f6873ea882c474f/skills/game-engines/godot/README.md).
