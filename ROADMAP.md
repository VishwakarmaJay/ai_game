# Roadmap

Date: 2026-12-24. No game concept has been chosen, so later stages are deliberately open.

| Priority | Milestone | Done when | Decision it enables |
|---|---|---|---|
| 0 | Research (phases 1 to 12) | Reports complete. **Done** | Approve the plan |
| 1 | Base environment (Stage A) | Godot runs; skills and agents load. **Done** | Continue |
| 2 | Asset bridge | Crate, human and walk clip pass from Blender into Godot. **Done** | Pipeline is real |
| 3 | **Benchmark on mains power** | Frame time and VRAM recorded. **Done: passed, keep Godot** | **Keep Godot, or compare Unity** |
| 4 | Choose a game concept | One page: camera, core action, art style, platform. **Proposed: [Twicesworn](design/GDD.md), awaiting the user's decision. Four direction and story agents and nine making skills added 2026-12-25; each agent passed one task** | What to build first |
| 5 | Movement prototype | Responsive third- or first-person control on a grey test level | Feel is worth pursuing |
| 6 | Combat or core-loop prototype | One attack, one reaction, one enemy, tested | Fun is worth pursuing |
| 7 | Vertical slice | Five polished minutes within the performance budget | Commit or stop |
| 8 | Trailer and audio pipeline | 30-second finished clip | Marketing |
| 9 | Production | Set after the slice | n/a |

## Rules
- Add a tool, skill or agent only when the current milestone needs it.
- Re-measure performance at every milestone.
- Record the licence of every asset on the day it is downloaded.
- Set up an external backup before milestone 5.

## Review dates
- Godot 4.8.1: update when released.
- Godot console tools: expected in 2027.
- Skill sources: compare with the pinned commits every three months.
