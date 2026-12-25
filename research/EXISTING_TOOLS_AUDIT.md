# Existing Tools Audit

Date: 2026-12-24. Status meanings: **working** = run successfully in this audit; **unknown** = found but not exercised; **incomplete** = present but a required part is missing.

## Bottom line

The machine already has the two most important production tools, Blender 5.3 and FFmpeg 9.1, plus Python, `uv`, Node, Git and Git LFS. It has no game engine. The one real fault found is the Blender MCP link, where the server and the Blender add-on come from different projects.

## Creative and media applications

| Name | Version | Status | Purpose | Demand | Compatibility | Recommendation |
|---|---|---|---|---|---|---|
| Blender | 5.3.0 | working | Modelling, rigging, animation, VFX, rendering, video editing | high | Runs OptiX, CUDA and Vulkan | **Keep.** Not on PATH: call by full path |
| Rigify | bundled | installed, not enabled in factory settings | Character rigs | low | Blender 5.3 | **Keep**, enable when needed |
| MPFB | 2.0.18 | installed; test results are in the [Blender report](BLENDER_PRODUCTION_PIPELINE.md) | Human generator | medium | Blender 4.2 or newer | **Keep** |
| MCP for Blender add-on (`blender_mcp.py`, community project) | same file as the local clone at commit `69efd71` | incomplete | Socket bridge to an AI client | low | Speaks a different protocol from the connected Blender Lab server | **Replace** with the Blender Lab add-on, or remove: see below |
| FFmpeg / FFprobe | 9.1 full | working | Transcoding, automation | medium | H.264 encoding verified on CPU, NVENC and AMF | **Keep** |
| Clipchamp, Paint, Photos | Store versions | unknown | Basic media | low | Not scriptable for this pipeline | Ignore |

A 10-second 1080p60 synthetic clip encoded in 3.0 s with libx264, 3.3 s with NVENC and 2.1 s with AMF, on battery and including start-up. Hardware encoding is therefore not automatically an advantage for short clips.

## Development tools

| Name | Version | Status | Purpose | Demand | Recommendation |
|---|---|---|---|---|---|
| Python | 3.12.10 | working | Scripts | low | **Keep clean.** Only `pip` is installed; use `uv` environments per project |
| uv | 0.13.13 | working | Python environments | low | **Keep**; default for project tooling |
| Node.js, npm, pnpm | 26.13.1, 11.20.0, 12.23.0 | working | Web engine, tools | low | **Keep** |
| Global npm packages | Claude Code 2.1.341, firebase-tools, nodemon | unknown (Claude Code reported its version) | Unrelated, except Claude Code | low | Leave alone |
| Git, Git LFS | 2.56.1, 3.8.1 | working | Version control, large assets | low | **Keep** |
| VS Code | 1.151.0 | working (CLI) | Editor | low | **Keep**; engine extension only if wanted |
| JDK | 17.0.12 | working | Android export for some engines | low | Keep |
| .NET | runtime 9.0.23, no SDK | working | Needed only for C# engines | low | Do not add an SDK unless C# is chosen |
| Docker Desktop, WSL 3.0.5 | 4.100.1 | daemon stopped | Containers | high (RAM) | Leave stopped during 3D work |
| winget | 1.30.320 | working | Package manager | low | **Keep** |

## AI tools and local models

| Name | Location | Status | Purpose | Demand | Recommendation |
|---|---|---|---|---|---|
| ACE-Step 1.5 (commit `ca1e85f`, MIT code) | `C:/Projects/_tools/ACE-Step-1.5`, about 6 GB of model files | unknown, not run | Local music generation | high | **Investigate** later: check the model licence and whether it fits in 4 GB VRAM |
| Claude-Code-Game-Studios clone (commit `abc0de7`) | `C:/Projects/_tools/` | reference clone, not installed in Claude Code | Skill and agent collection | low | **Keep as reference**; see [skills research](CLAUDE_SKILLS_RESEARCH.md) |
| MCP for Blender clone (commit `69efd71`) | `C:/Projects/_tools/` | source only | Community Blender MCP | low | Investigate only if the official route fails |
| Animation downloads (164 MB): Quaternius Universal Animation Library 1 and 2 Standard, three CMU BVH clips | `C:/Projects/_tools/anim_downloads` | files present | Animation source | low | **Keep.** Both Quaternius packs contain a CC0 licence file. Check the CMU terms in its bundled read-me |
| OpenAI Codex, ChatGPT desktop | Store app / running process | unknown | AI assistants | medium (about 1.6 GB RAM in use) | Close during 3D work |

## Claude Code configuration

| Item | Found | Recommendation |
|---|---|---|
| User skills | `i-have-adhd`, `ponytail`, `trio` | **Leave as they are** (response style, no conflict) |
| App-provided skills | documents, spreadsheets, PDF, deep research, skill creator, browsers and others | Keep; `skill-creator` is useful in the build phase |
| Plugins | caveman, figma, cowork-plugin-management | Keep; unrelated to games |
| User agents, commands, settings file | none | Nothing to preserve or overwrite |
| MCP servers in the Claude Code configuration | none at user or project scope | Clean start |
| Desktop-app extension | Blender MCP 1.0.1 by Blender Lab | **Configure** |

Account connectors (Drive, Sheets, Figma, Miro and others) exist but are not needed.

## The Blender MCP fault

**Evidence**
1. The live tool failed: `Cannot connect to Blender at localhost:9876`. Blender was not open, so this alone proves nothing.
2. The background tool failed: `Blender executable not found at 'blender'. Set the BLENDER_PATH environment variable`. Blender is installed but not on PATH.
3. The connected server is the **Blender Lab** one (`projects.blender.org/lab/blender_mcp`). Its source sends JSON messages ending in a null byte, and its README requires the Blender Lab add-on from `https://lab.blender.org/`.
4. The installed add-on is the **community** project's. It is byte-equivalent (ignoring line endings) to that project's `addon.py` and dispatches a different command set. Both default to port 9876.

**Conclusion:** they are not designed to work together. Confidence high from source; a live failure with Blender open was not tested.

**Proposed fix, after approval:** install the Blender Lab add-on, disable the community one, and set a user-level `BLENDER_PATH`. Until then, headless Blender from the command line works today.

## Missing for the recommended pipeline

Game engine: yes, essential. Audio editor and node-based compositor: optional. C++ toolchain: not needed unless an engine must be compiled. GitHub CLI: optional.

## Duplicates and conflicts

- Two Blender MCP implementations share one port. Use one.
- No other duplicates were found.
