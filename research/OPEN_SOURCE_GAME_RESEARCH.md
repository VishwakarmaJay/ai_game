# Open-Source Game Research

Date: 2026-12-24. Statistics, licences and classifications for all compared repositories are in [GITHUB_REPOSITORY_COMPARISON.md](GITHUB_REPOSITORY_COMPARISON.md).

## Bottom line

1. **No inspected repository is a finished base for a commercial 3D game that can be copied whole.** The useful unit of reuse is a system or an add-on. Confidence: high.
2. **Godot 4 has the best reusable parts for this laptop.** GDScript needs no compiler, and the main add-ons are MIT-licensed. The strongest pieces are Cogito (first person), the GDQuest controller and tps-demo (third person), Cat's souls-like template (melee), LimboAI, Terrain3D and Phantom Camera. Confidence: medium-high; none has been run here.
3. **Three.js is a credible second route.** Strada and folio-2025 show how far a browser game can go, but both authors wrote most game systems themselves. Confidence: medium.
4. **The most advanced designs are in code you should read and not copy.** Veloren (world generation, NPC simulation) and OpenMW (streaming, threaded navigation) are GPL. Flax is not open source: its EULA charges royalties and bars copyleft content. Confidence: high.
5. **Assets are the main licence trap.** Code is often MIT while the art is non-commercial. GDQuest's art is CC BY-NC-SA, and GameDemo reuses it under an MIT badge. Confidence: high for the files read.
6. **Pin the engine version.** Godot 4.8 was released on 2026-12-10, and add-ons are split: LimboAI 1.9 needs 4.8, while GUT 9.7 is listed for 4.7. Choose the version all required add-ons support. Confidence: high.

### Method and limits

Fifteen repositories were inspected through sparse clones. I read selected files, not whole code bases. Nothing was built, run or profiled, so every performance remark is a judgement from source. Statements are marked **[source]**, **[docs]** or **[judgement]** where the basis is not obvious from the link.

---

## 1. The seven starting repositories

### 1.1 Strada (Leonxlnx/Strada)

A 24 km driving game in the browser. **Class: proof-of-concept, highly polished.**

| Field | Finding |
|---|---|
| README, docs | Detailed [README](https://github.com/Leonxlnx/Strada/blob/main/README.md) with editing and regeneration steps; [FILMS.md](https://github.com/Leonxlnx/Strada/blob/main/FILMS.md) covers trailer capture |
| Structure, languages | `src/` about 32,000 lines of JavaScript, `art/` Python and Blend files, `tools/`, `tests/`, small `server/` |
| Dependencies, build | Only [Three.js 0.180 and a QR library at runtime](https://github.com/Leonxlnx/Strada/blob/main/package.json); Vite, npm |
| Rendering | WebGL 2, custom [renderer](https://github.com/Leonxlnx/Strada/blob/main/src/renderer.js) with road mirror, cube probe and shadow scheduling; [temporal reconstruction shader](https://github.com/Leonxlnx/Strada/blob/main/src/reconstruct.js) |
| Physics, controller | No physics library. Own [chassis model](https://github.com/Leonxlnx/Strada/blob/main/src/chassis.js) stepped at a [fixed 120 Hz](https://github.com/Leonxlnx/Strada/blob/main/src/drive.js). No walking character |
| Animation, combat | Procedural part motion only; no combat |
| AI | Traffic streams and [five rivals using the player's driving physics](https://github.com/Leonxlnx/Strada/blob/main/src/race.js) |
| Procedural generation | Road and terrain from a route definition; vegetation scattered in a [web worker, one job in flight](https://github.com/Leonxlnx/Strada/blob/main/src/landscape.js) |
| Assets, Blender | Cars are [built by Python scripts in headless Blender 5.2](https://github.com/Leonxlnx/Strada/blob/main/art/coachwork.py) and written to a custom binary format, not glTF |
| Tests | More than 60 Node test files, for example [dynamics](https://github.com/Leonxlnx/Strada/blob/main/tests/dynamics.test.js); no CI configuration found |
| Performance | [Quality presets as data](https://github.com/Leonxlnx/Strada/blob/main/src/fidelity.js): draw distances stay fixed and only pixel density adapts |
| Licence | Code and included assets MIT; film music is separate CC BY 4.0 |
| Activity | Last commit 2026-12-15; 4 visible commits, one author; 6 open issues; no release |

**Learn:** world content must not change when the GPU is busy; reduce resolution, reflections and shadows instead. The scripted Blender pipeline is directly relevant to the Blender install here.
**Limits:** dense code tuned to one road, custom model format, no maintenance record.

### 1.2 Veloren

Voxel action RPG. **Class: mature experimental.**

| Field | Finding |
|---|---|
| README, docs | [README](https://github.com/veloren/veloren/blob/master/README.md) points to a separate contributor book |
| Structure, languages | Rust [workspace](https://github.com/veloren/veloren/blob/master/Cargo.toml) split into common, server, world, rtsim and voxygen (client) |
| Rendering | Own renderer on [wgpu 27](https://github.com/veloren/veloren/blob/master/voxygen/Cargo.toml); shadow maps, rain occlusion, sprite levels of detail |
| Physics, controller | Own [voxel collision](https://github.com/veloren/veloren/blob/master/common/systems/src/phys/collision.rs); each movement or attack is a [character state](https://github.com/veloren/veloren/blob/master/common/src/states/behavior.rs) |
| Animation | Procedural [skeleton code](https://github.com/veloren/veloren/blob/master/voxygen/anim/src/lib.rs), not imported clips |
| Combat | Attacks are [data files](https://github.com/veloren/veloren/blob/master/assets/common/abilities/sword/agile_double_slash.ron) with build-up, swing, hit timing and recovery; [parry, block, poise](https://github.com/veloren/veloren/blob/master/common/src/combat.rs) resolved centrally |
| AI | Near-player [agent tactics](https://github.com/veloren/veloren/blob/master/server/agent/src/attack.rs) plus [rtsim](https://github.com/veloren/veloren/blob/master/rtsim/src/lib.rs), a low-resolution simulation of the entire world |
| Procedural generation | [Erosion](https://github.com/veloren/veloren/blob/master/world/src/sim/erosion.rs), sites, economy, caves |
| Assets, Blender | Voxel models and thousands of data files; no Blender pipeline found |
| Build, tests, performance | Cargo, GitLab CI; parallel generation with rayon; distant simulation runs at lower tick rates |
| Licence | GPL-3.0-or-later; contributions are asked to be compatible with it |
| Activity | Last commit 2026-12-23; v0.18.0 on 2026-01-23; 684 open issues on GitLab |

**Learn:** the attack phase schema, and two-tier AI (detailed near the player, coarse elsewhere). Reimplement the ideas from scratch.
**Limits:** Rust toolchain, GPL, and a voxel-specific design.

### 1.3 OpenMW

Open-world RPG engine for Morrowind data. **Class: production-ready for its purpose.**

| Field | Finding |
|---|---|
| README, docs | [README](https://github.com/OpenMW/openmw/blob/master/README.md); extensive [Lua reference](https://github.com/OpenMW/openmw/tree/master/docs/source/reference/lua-scripting) |
| Structure, languages | C++: `apps/openmw` for the game, `components` for reusable parts, plus an editor |
| Rendering | OpenSceneGraph; [post-processing chain](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwrender/postprocessor.cpp), water, ground cover |
| Physics, controller | Bullet with [worker threads](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwphysics/mtphysics.hpp); kinematic solver with explicit [step and slope constants](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwphysics/constants.hpp) |
| Animation | Skeletal clips driven by a large [character controller](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwmechanics/character.cpp), with blend controllers |
| Combat, AI | [Combat formulas](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwmechanics/combat.cpp); AI is a [sequence of packages](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwmechanics/aisequence.cpp) such as wander, follow, combat |
| Procedural generation | Not applicable (hand-made world); navigation meshes are generated at run time |
| Assets, Blender | Reads original game formats; Blender path not checked |
| Build, tests | CMake; GitLab CI runs [GoogleTest suites](https://github.com/OpenMW/openmw/blob/master/.gitlab-ci.yml) |
| Performance | Distant objects merged into [quadtree chunks](https://github.com/OpenMW/openmw/blob/master/apps/openmw/mwrender/objectpaging.hpp); [asynchronous navmesh tiles with a disk cache](https://github.com/OpenMW/openmw/blob/master/components/detournavigator/asyncnavmeshupdater.cpp) |
| Licence | GPL-3.0; game data is commercial and must be bought |
| Activity | Last commit and version 0.52.0 both 2026-12-24; 1,312 open issues on GitLab |

**Learn:** how to keep a large world responsive: page objects by distance, build navigation tiles in the background, cache results.
**Limits:** older renderer foundation; GPL.

### 1.4 Luanti

Voxel game platform. **Class: production-ready.**

| Field | Finding |
|---|---|
| README, docs | Very large [Lua API manual](https://github.com/luanti-org/luanti/blob/master/doc/lua_api.md), a [direction document](https://github.com/luanti-org/luanti/blob/master/doc/direction.md) and a [profiling guide](https://github.com/luanti-org/luanti/blob/master/doc/developing/profiling.md) |
| Structure, languages | C++ core, Lua for games and mods; an in-tree Irrlicht fork in `irr/` |
| Rendering | OpenGL family drivers, mesh blocks, dynamic shadows, selectable [occlusion culling](https://github.com/luanti-org/luanti/blob/master/src/client/clientmap.cpp) |
| Physics, controller | Own box [collision with step height](https://github.com/luanti-org/luanti/blob/master/src/collision.cpp); no general rigid bodies |
| Animation, combat, AI | Basic engine support; behaviour is left to Lua games |
| Procedural generation | Eight [map generators behind one interface](https://github.com/luanti-org/luanti/blob/master/src/mapgen/mapgen.h), produced by [several emerge threads](https://github.com/luanti-org/luanti/blob/master/src/emerge.cpp) |
| Assets, Blender | File-based textures and models per mod; Blender path not checked |
| Build, tests | CMake, unit tests, CI on Linux, Windows, macOS and Android |
| Licence | [Engine LGPL-2.1+, media mostly CC BY-SA](https://github.com/luanti-org/luanti/blob/master/LICENSE.txt); each game and mod has its own licence |
| Activity | Last commit 2026-12-22; 5.18.1 on 2026-12-02; 1,492 open issues |

**Learn:** a stable scripting boundary between engine and game, and asynchronous chunk generation. It can also be used directly to make a voxel game without a compiler.
**Limits:** the visual style and controls are tied to the engine. The project [restricts AI-generated contributions](https://github.com/luanti-org/luanti/blob/master/doc/developing/ai_policy.md); this affects contributing, not using it.

### 1.5 Godot tps-demo

Official third-person shooter demo. **Class: educational.**

| Field | Finding |
|---|---|
| README, docs | Short [README](https://github.com/godotengine/tps-demo/blob/master/README.md); the code is the documentation |
| Structure, languages | About 1,600 lines of GDScript, Godot 4.7, grouped by feature |
| Rendering | Switchable [SDFGI, VoxelGI or baked lightmaps](https://github.com/godotengine/tps-demo/blob/master/level/level.gd), occlusion data, volumetric fog, FSR 2 |
| Physics, controller | `CharacterBody3D` moved by [root motion](https://github.com/godotengine/tps-demo/blob/master/player/player.gd); camera-relative input is a [separate node](https://github.com/godotengine/tps-demo/blob/master/player/player_input.gd) |
| Animation | AnimationTree with transitions, strafe blend space and additive aim |
| Combat, AI | Projectiles; a [four-state robot](https://github.com/godotengine/tps-demo/blob/master/enemies/red_robot/red_robot.gd) with line-of-sight checks and no pathfinding found |
| Procedural generation | None |
| Assets, Blender | Blend sources sit beside exported GLB; [direct Blend import is switched off](https://github.com/godotengine/tps-demo/blob/master/project.godot) |
| Build, tests | Godot export; CI checks [file formatting only](https://github.com/godotengine/tps-demo/blob/master/.github/workflows/static_checks.yml) |
| Performance | Settings for scale, global illumination, SSAO, shadows; imported meshes generate levels of detail |
| Licence | [Code MIT, assets and music CC BY 3.0](https://github.com/godotengine/tps-demo/blob/master/LICENSE.md) |
| Activity | Last commit 2026-08-31 for Godot 4.7; 19 open issues |

**Learn:** root motion, additive aiming and a server-authoritative input split.
**Do not copy blindly [source]:**
- In [settings.gd](https://github.com/godotengine/tps-demo/blob/master/menu/settings.gd) the "SSAO disabled" branch is followed by a second `if` whose `else` turns SSAO on again. Medium also requests the high quality preset, and high requests medium.
- Enemy shots only shake the camera. The damage branch is an unfinished `pass`.
- `project.godot` still names "Bullet" as the 3D physics engine, a leftover from Godot 3. Its effect was not tested.

**On 4 GB VRAM [judgement]:** start with the lightmap option.

### 1.6 Battle for Wesnoth

2D turn-based strategy game. **Class: production-ready.** Relevant for method, not 3D technique.

| Field | Finding |
|---|---|
| README, docs | [README](https://github.com/wesnoth/wesnoth/blob/master/README.md), install guide, long public wiki |
| Structure, languages | C++ engine, WML data, Lua scripting |
| Rendering, physics, controller | 2D through SDL3; physics and character controller not applicable |
| Animation | Data-driven [unit animations](https://github.com/wesnoth/wesnoth/blob/master/src/units/animation.cpp) selected by matching conditions |
| Combat | [Attack resolution](https://github.com/wesnoth/wesnoth/blob/master/src/actions/attack.cpp) kept apart from [attack evaluation for the AI](https://github.com/wesnoth/wesnoth/blob/master/src/ai/default/attack.cpp) |
| AI | [Candidate actions](https://github.com/wesnoth/wesnoth/blob/master/src/ai/composite/rca.hpp): each scores itself, the best one runs; [Lua actions](https://github.com/wesnoth/wesnoth/tree/master/data/ai/lua) extend it |
| Procedural generation, Blender | Random maps exist but were not inspected; no Blender pipeline found |
| Assets | A [licence table with author and hash](https://github.com/wesnoth/wesnoth/blob/master/copyrights.csv) of 396 entries |
| Build, tests | SCons and CMake; [CI](https://github.com/wesnoth/wesnoth/blob/master/.github/workflows/ci-main.yml) builds several compilers and runs unit and scenario tests |
| Performance | Not inspected |
| Licence | Code GPL-2.0+; the table lists GPL-2.0+ (343), CC BY-SA 4.0 (48) and CC0 (5) |
| Activity | Last commit 2026-12-23; development version 1.19.31; 1,476 open issues |

**Learn:** score-based AI, which is easy to rebuild in any language, and **keeping an asset licence table from day one**.

### 1.7 Flax Engine

C++ and C# engine with source access. **Class: commercially restricted.**

| Field | Finding |
|---|---|
| README, docs | [README](https://github.com/FlaxEngine/FlaxEngine/blob/master/README.md), separate manual, repository guide for coding agents |
| Structure, languages | `Source/Engine` in clear modules, `Source/Editor`, own build tool |
| Rendering | Deferred renderer with [probe-based global illumination](https://github.com/FlaxEngine/FlaxEngine/blob/master/Source/Engine/Renderer/GI/DynamicDiffuseGlobalIllumination.h), surface atlas, TAA and SMAA |
| Physics, controller | PhysX behind a wrapper; [CharacterController](https://github.com/FlaxEngine/FlaxEngine/blob/master/Source/Engine/Physics/Colliders/CharacterController.h) with slope and step limits, vehicles, cloth |
| Animation | [Animation graph](https://github.com/FlaxEngine/FlaxEngine/blob/master/Source/Engine/Animations/Graph/AnimGraph.h) with state machines and root motion, inverse kinematics, [scene animation timeline](https://github.com/FlaxEngine/FlaxEngine/blob/master/Source/Engine/Animations/SceneAnimations/SceneAnimation.h) |
| Combat, procedural generation | Not applicable to an engine; terrain and foliage tools exist |
| AI | [Behaviour trees](https://github.com/FlaxEngine/FlaxEngine/blob/master/Source/Engine/AI/BehaviorTree.h) and navigation |
| Assets, Blender | [Import registry](https://github.com/FlaxEngine/FlaxEngine/blob/master/Source/Engine/ContentImporters/AssetsImportingManager.cpp) lists Blend files; quality not tested |
| Build, tests | Source build needs Visual Studio 2026 and .NET 10; [CI tests](https://github.com/FlaxEngine/FlaxEngine/blob/master/.github/workflows/tests.yml) |
| Performance | Culling, streaming and GPU profiling modules; not measured |
| Licence | [EULA](https://flaxengine.com/wp-content/uploads/2017/11/Flax%20EULA.pdf) dated 2023-10-31: 4% of gross revenue above USD 250,000 per product per calendar quarter; GPL, statically linked LGPL and CC BY-SA content prohibited |
| Activity | Last commit 2026-12-22; 1.13.7015.2 on 2026-11-25; 792 open issues; the latest 20 commits are by one author |

**Learn:** readable engine module boundaries.
**Limits:** the repository looks open but is not. Do not carry its code into another engine. For permissive renderer code to study, use [Wicked Engine](https://github.com/turanszkij/WickedEngine) (MIT).

---

## 2. Additional projects inspected at source level

### 2.1 Godot 4

| Field | Cogito | GDQuest controller | GameDemo | Cat's souls-like | Reia |
|---|---|---|---|---|---|
| Class | Mature experimental | Educational | Educational, engineering reference | Educational | Proof-of-concept |
| Purpose | First-person immersive-sim template | Third-person demo | Tested third-person sample | Melee template | Online action RPG |
| Engine, language | Godot 4.6, GDScript | Godot 4.7, GDScript | Godot 4.7.2, C# | Godot 4.2, GDScript | Godot 4.7, GDScript and Rust |
| Dependencies | State Charts, Input Helper | None | [About a dozen Chickensoft packages](https://github.com/chickensoft-games/GameDemo/blob/main/GameDemo.csproj) | None | [Rust extension with networking and database crates](https://github.com/Quaint-Studios/Reia/blob/master/rust/Cargo.toml) |
| Rendering | Forward+ | Forward+ | Godot standard | Compatibility renderer | Forward+ |
| Physics | Jolt | Jolt | Jolt | Godot body | Jolt |
| Controller | [Simple](https://codeberg.org/Phazorknight/Cogito/src/branch/main/addons/cogito/CogitoObjects/cogito_player_simple.gd) or state-based; stairs, ladders, swimming | [One 296-line script](https://github.com/gdquest-demos/godot-4-3d-third-person-controller/blob/main/player/player.gd) | [Hierarchical state files](https://github.com/chickensoft-games/GameDemo/tree/main/src/player/state) | [Root-motion state machine](https://github.com/catprisbrey/Cats-Godot4-Modular-Souls-like-Template/blob/main/player/player_charbody3D.gd) | Entity-component systems |
| Animation | Clips on an AnimationTree for NPCs | AnimationTree wrapper | Model script driven by state | 110+ clips, nested trees [docs] | Not inspected in depth |
| Combat | Melee and projectile items | Melee area, bullets, grenades | None | Parry window, block, dodge, lock-on | Early, partly server-side |
| AI | [Navigation, sight and hearing](https://codeberg.org/Phazorknight/Cogito/src/branch/main/addons/cogito/CogitoNPC/cogito_npc.gd), state chart | Two simple enemies | None | [Navigation, combat timer, stagger on parry](https://github.com/catprisbrey/Cats-Godot4-Modular-Souls-like-Template/blob/main/enemy/enemy_base_root_motion.gd) | Early |
| Procedural generation | None | None | None | None | In-editor blockout tool only |
| Assets, Blender | GLB and scenes; no scripted Blender step found | Same | Same | Same | Same |
| Tests | None found | None found | [61 test files](https://github.com/chickensoft-games/GameDemo/tree/main/test) and visual CI | None found | One Rust file with tests found |
| Performance work | Not a focus | 60 fps cap only | Not a focus | Low-poly assets | Rust networking |
| Licence | Code MIT, assets mixed | Code MIT, art CC BY-NC-SA 4.0 | Badge MIT, art mostly GDQuest | Unlicense | AGPL-3.0 |
| Last commit, open issues | 2026-12-20, 26 | 2026-08-15, 9 | 2026-12-09, 10 | 2025-12-20, 4 | 2026-12-03, 16 |

Notes:

- **Cogito moved.** The GitHub address returns 404, and the live project is on [Codeberg](https://codeberg.org/Phazorknight/Cogito). It has the widest feature set of the Godot templates inspected. The state-based player script is 2,269 lines, so expect to simplify it. Its [credits](https://codeberg.org/Phazorknight/Cogito/wiki/Credits%2C-Contributors%2C-License) list one Attribution-NonCommercial sound that must be removed for commercial use.
- **GameDemo** is the best example of testable Godot code, at the cost of many small files and the .NET SDK, which is not installed here.
- **Cat's template** targets Godot 4.2, and its README says version 3 will replace the code base. Copy ideas or small parts and do not depend on updates.
- **Reia** is AGPL. Offering a modified version over a network also triggers source obligations. Its [roadmap](https://github.com/Quaint-Studios/Reia/blob/master/docs/ROADMAP.md) shows how large an online RPG is: most of it is still open.

### 2.2 Three.js and web

| Field | folio-2025 | ecctrl | leonida |
|---|---|---|---|
| Class | Mature experimental | Mature experimental | Proof-of-concept |
| Purpose | Playable portfolio world | Controller library | Open-city sandbox |
| Stack | Three.js 0.187, Rapier, Vite, JavaScript | React Three Fiber, Rapier, TypeScript | Three.js 0.185, Rapier, Vite, TypeScript |
| Rendering | [WebGPU renderer with shader nodes](https://github.com/brunosimon/folio-2025/blob/main/sources/Game/Rendering.js), bloom, cheap depth of field | Host application decides | WebGL, [city merged into chunks](https://github.com/bridge-mind/leonida/blob/main/src/gfx/GeometryBatch.ts), instanced cars and people |
| Physics, controller | [Rapier vehicle](https://github.com/brunosimon/folio-2025/blob/main/sources/Game/Physics/PhysicsVehicle.js) | [Floating capsule with spring and damping](https://github.com/pmndrs/ecctrl/blob/main/src/character/Ecctrl.tsx), moving platforms, custom gravity | [Rapier wrapper](https://github.com/bridge-mind/leonida/blob/main/src/physics/Physics.ts), on foot and in vehicles |
| Animation | Mostly shader and tween motion | [State resolver](https://github.com/pmndrs/ecctrl/blob/main/src/character/animation/resolveAnimationState.ts) for your clips | Procedural limb motion |
| Combat, AI | None | None | Hitscan weapons, [civilian state machine](https://github.com/bridge-mind/leonida/blob/main/src/systems/peds/brains/CivilianBrain.ts), police |
| Cinematics | Scripted intro | None | [Step-based cutscene system](https://github.com/bridge-mind/leonida/blob/main/src/systems/cutscene/index.ts) |
| Procedural generation | [Grass](https://github.com/brunosimon/folio-2025/blob/main/sources/Game/World/Grass.js), weather | None | Seeded city |
| Assets, Blender | Blend source included; [compression script](https://github.com/brunosimon/folio-2025/blob/main/scripts/compress.js) for textures and Draco meshes | GLB examples | None: generated in code |
| Tests | None found | None found | 16 test files and a headless boot check |
| Performance work | Two quality levels, instancing, GPU texture formats | Precomputed curve tables | Instancing, chunk culling, on-screen counters |
| Licence | MIT; music rights unclear | MIT, example clips CC0 | MIT code; borrowed brand names |
| Last commit, open issues | 2026-11-04, 13 | 2026-09-06, 53 | 2026-09-02, 13 |

Notes:

- **folio-2025** documents an explicit [order for every system in the frame](https://github.com/brunosimon/folio-2025/blob/main/readme.md). That is worth adopting in any engine.
- **leonida** is honest about its state: its [progress file](https://github.com/bridge-mind/leonida/blob/main/docs/PROGRESS.md) marks most systems as done but not yet run in a browser. Its debug actions and scripted self-tests are more reusable than its gameplay.

---

## 3. Findings by topic

| Topic | Best evidence | What to take | Confidence |
|---|---|---|---|
| Character controller | GDQuest, tps-demo, ecctrl | Separate input, movement and animation. Use code-driven motion for responsive control, root motion for weighty attacks | High |
| Melee combat | Veloren data files, Cat's template | Describe attacks as build-up, active and recovery phases in data. Cat's parry is a 0.3 s timed flag, simple but fixed to a timer | High |
| NPC AI | Cogito, LimboAI, Wesnoth | State machine or behaviour tree per NPC, sight and hearing as separate components, scoring for choices | High |
| Large worlds | OpenMW, Terrain3D, Luanti | Stream chunks, merge distant objects, generate in background threads | Medium: not measured here |
| Procedural content | Luanti, Veloren, ez-tree | Seeded, chunk-based generation. For a small game, scattered hand-made assets cost less | Medium |
| Physics | Rapier, Jolt, OpenMW | Use the engine's solver, with a fixed step. Only Strada wrote its own, for one vehicle type | High |
| Cinematics | Phantom Camera, leonida, Theatre.js | Engine timeline plus blended cameras. Theatre.js's public repository has been still since August 2024 | Medium |
| Blender pipeline | Strada, folio-2025, tps-demo | Keep Blend sources, export GLB by script, compress last | High |
| Rendering budget | Strada, tps-demo | Quality presets as data; lower resolution and effects before content | High |
| Testing | GameDemo, Strada, leonida | Test rules without the scene; add one headless boot test | High |

### DOGWALK (Blender Studio)

The most relevant Blender-to-Godot production example, released 2025-07-11, was **not inspected**: Blender's servers refused automated access. The [itch.io page](https://blenderstudio.itch.io/dogwalk) states MIT for code and CC BY 4.0 for assets. A web search result quoted an earlier forum comment giving GPLv3 for the code, and indicated that the source bundle is behind a Blender Studio login. **Check the licence file inside the download before reuse.**

---

## 4. What is worth studying, ranked

| Rank | Project | For | Fit on this laptop | Reuse |
|---:|---|---|---|---|
| 1 | Cogito | First-person, survival and interaction games | Good [judgement] | Code yes; replace one sound |
| 2 | GDQuest controller | Learning third-person movement in an afternoon-sized code base | Good | Code yes, art no |
| 3 | tps-demo | Animation blending, lighting options | Good with lightmaps; about 780 MB repository | Code yes, assets with credit |
| 4 | LimboAI, Phantom Camera, Terrain3D | Production add-ons | Good; Terrain3D cost depends on texture size | Yes, MIT |
| 5 | Cat's souls-like template | Melee mechanics | Good, low-poly | Yes, public domain |
| 6 | Strada | Performance scaling, scripted Blender assets | Browser game; frame rate not tested | Yes, MIT |
| 7 | folio-2025 with ecctrl and Rapier | Web game stack | Good [judgement] | Code yes; check music |
| 8 | GameDemo | Tests, saving, architecture | Needs the .NET SDK | Code yes, art no |
| 9 | OpenMW | Streaming and background navigation | Reading only | Ideas only |
| 10 | Veloren | Combat data, NPC simulation, world generation | Reading only; needs Rust to build | Ideas only |
| 11 | Wesnoth | Utility AI, asset licence tracking | Reading only | Ideas only |
| 12 | Luanti | Voxel game without a compiler | Good | Lua game on top, within its licences |

## 5. What not to copy, and why

| Source | Reason |
|---|---|
| Veloren, OpenMW, Wesnoth, Pioneer, Unvanquished, SuperTuxKart, Hyperfy code | GPL. A distributed game containing it must be released under compatible terms |
| Reia code | AGPL: as above, and network use also counts |
| Luanti engine code | LGPL. Using the engine is fine; copying parts into a closed game is not simple |
| Cataclysm-DDA code or data | CC BY-SA 3.0 |
| Flax engine code | Proprietary EULA |
| GDQuest models and textures, and the same art inside GameDemo | Non-commercial, share-alike |
| Cogito's NonCommercial fire sound | Non-commercial |
| Theatre.js studio inside a shipped game | AGPL; the core runtime is Apache-2.0 |
| leonida's names, characters and setting | Third-party trademarks |
| Morrowind data used with OpenMW | Commercial game content |

Ideas, structure at a high level and published algorithms can be learned from GPL projects. Translating their code line by line is still a derivative work. This is general information, not legal advice.

## 6. Recommendations

| Recommendation | Evidence | Limitation | Confidence |
|---|---|---|---|
| Use Godot 4 with MIT add-ons as the default route for learning and reuse | Sections 1.5 and 2.1; [LimboAI version table](https://github.com/limbonaut/limboai#supported-godot-versions) | Not run on this laptop | Medium-high |
| Start from Kenney's [CC0 starter](https://github.com/KenneyNL/Starter-Kit-3D-Platformer) when a clean legal base matters most | README states MIT code, CC0 assets | Very small | High |
| Match the engine version to the chosen add-ons. **Project decision: Godot 4.8**, because LimboAI 1.9, Terrain3D 1.1 and Phantom Camera 0.12 support it and GUT is not required ([final stack](FINAL_TECH_STACK.md#version-decision)). Fall back to 4.7.2 if 4.8 proves unstable | [Godot 4.8 release](https://github.com/godotengine/godot/releases/tag/4.8-stable), [GUT table](https://github.com/bitwes/Gut) | On 4.7.2, LimboAI must stay on 1.8.x | Medium |
| Use Three.js only if browser delivery is a goal | Strada and folio-2025 needed large custom code bases | Libraries improve quickly | Medium |
| Keep a licence table for every asset from the first day | [Wesnoth's file](https://github.com/wesnoth/wesnoth/blob/master/copyrights.csv); traps in section 5 | Needs discipline | High |

## 7. Not verified

- Performance, stability and build success of every project.
- DOGWALK's source, pipeline and licence file.
- Asset licences of Strada, Veloren, folio-2025 and Reia at the level of single files.
- Whether Chickensoft has separate permission for the GDQuest art. Its LICENSE file names no exception.
- Contributor totals. Activity statements use the latest 20 commits only.

## Sources

File-level evidence is linked inline. General sources, read 2026-12-24: GitHub search API and release feeds; [Flax licensing page](https://flaxengine.com/licensing/) and EULA; [Cogito wiki](https://codeberg.org/Phazorknight/Cogito/wiki); [DOGWALK on itch.io](https://blenderstudio.itch.io/dogwalk); GitLab project data for [Veloren](https://gitlab.com/veloren/veloren) and [OpenMW](https://gitlab.com/OpenMW/openmw). Hardware assumptions: [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md).
