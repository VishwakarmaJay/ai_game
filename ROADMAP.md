# Roadmap

Date: 2026-12-24. Updated 2026-12-25: the game is built in small phases.

| Priority | Milestone | Done when | Decision it enables |
|---|---|---|---|
| 0 | Research (phases 1 to 12) | Reports complete. **Done** | Approve the plan |
| 1 | Base environment (Stage A) | Godot runs; skills and agents load. **Done** | Continue |
| 2 | Asset bridge | Crate, human and walk clip pass from Blender into Godot. **Done** | Pipeline is real |
| 3 | **Benchmark on mains power** | Frame time and VRAM recorded. **Done: passed, keep Godot** | **Keep Godot, or compare Unity** |
| 4 | Choose a game concept | One page: camera, core action, art style, platform. **Proposed: [Twicesworn](design/GDD.md), awaiting the user's decision. The user chose the main story, [The Same Winter](design/STORY.md), on 2026-12-25. Four direction and story agents and nine making skills added 2026-12-25; each agent passed one task** | What to build first |
| 5 | Phase 0: arena | Crafting and one joined skill are fun in a grey room ([test](design/PHASES.md)). **Built, not playtested** | Fun is worth pursuing |
| 6 | Phase 1: The Boat | Chapter 1 is playable within the performance budget. **Built with the new story (234 to 275 fps in the new scenes at 1080p, about 850 MB VRAM), not playtested** | Share a demo, change, or stop |
| 7 | Phases 2 to 7 | One chapter at a time, each with its own test | Continue or stop after each |
| 8 | Trailer and audio pipeline | 30-second finished clip | Marketing |

## Rules
- Add a tool, skill or agent only when the current milestone needs it.
- Re-measure performance at every milestone.
- Record the licence of every asset on the day it is downloaded.
- Push finished work to GitHub at the end of every phase.

## Review dates
- Godot 4.8.1: update when released.
- Godot console tools: expected in 2027.
- Skill sources: compare with the pinned commits every three months.
