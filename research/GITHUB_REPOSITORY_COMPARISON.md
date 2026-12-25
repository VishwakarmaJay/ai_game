# GitHub Repository Comparison

Date: 2026-12-24. Companion to [OPEN_SOURCE_GAME_RESEARCH.md](OPEN_SOURCE_GAME_RESEARCH.md), which holds the source-level findings and evidence links.

## Bottom line

- **52 repositories compared; 15 inspected at source level**, 26 by README or licence file, 11 on statistics only.
- **Safest to build on for this laptop:** Godot 4 with permissively licensed add-ons (LimboAI, Phantom Camera, Terrain3D) and Kenney's CC0 starter. For the browser: Three.js, Rapier, ecctrl, three-mesh-bvh and glTF-Transform.
- **Best to read, not copy:** Veloren and OpenMW (GPL), Flax (proprietary EULA).
- **A licence badge is not enough.** Eight entries carry restrictions the badge does not show, including both popular Godot third-person demos: see section 3.
- Stars do not indicate readiness. Several well-starred web games have only a handful of visible commits or describe themselves as AI-built.

## How to read the tables

- **Depth.** *Source*: selected files were read in a sparse clone; nothing was built or run. *README*: README, licence or version file read. *Stats only*: no claim beyond the statistics and the project's own description.
- **Statistics** come from the GitHub search API on 2026-12-24, except Cogito (Codeberg API) and 0 A.D. (Gitea API). "Issues" on GitHub includes pull requests. Veloren and OpenMW are GitHub mirrors, so their issue counts are from GitLab.
- **Release** is the newest relevant entry in the project's releases and tags feed. A tag is not always a formal release.
- "Not checked" means not checked, not absent. "Medium" or lower confidence applies to every *Stats only* class.

## 1. Comparison tables

### A. Starting repositories

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [Leonxlnx/Strada](https://github.com/Leonxlnx/Strada) | 269 | 108 | 6 | 2026-12-15 | none published | MIT | MIT (repo states assets included) | JavaScript, Three.js 0.180, WebGL 2 | Web rendering, vehicle dynamics, streaming, scripted Blender assets | Source |
| [veloren/veloren](https://github.com/veloren/veloren) | 7,768 | 600 | 684 (GitLab) | 2026-12-24 | v0.18.0 (2026-01-23, GitLab) | GPL-3.0-or-later | Under the project licence; per-asset exceptions not fully checked | Rust, own engine on wgpu 27 | World generation, data-driven melee, NPC simulation | Source |
| [OpenMW/openmw](https://github.com/OpenMW/openmw) | 6,869 | 1,216 | 1,312 (GitLab) | 2026-12-24 | 0.52.0 (2026-12-24, GitLab) | GPL-3.0 | Needs a purchased copy of Morrowind; fonts separate | C++, OpenSceneGraph, Bullet, Recast, Lua | Open-world streaming, threaded physics and navmesh, AI packages | Source |
| [luanti-org/luanti](https://github.com/luanti-org/luanti) | 14,019 | 2,582 | 1,492 | 2026-12-22 | 5.18.1 (2026-12-02) | LGPL-2.1-or-later | Mostly CC BY-SA 3.0/4.0 | C++ with Lua, IrrlichtMt fork | Voxel sandbox, modding API, map generation | Source |
| [godotengine/tps-demo](https://github.com/godotengine/tps-demo) | 1,423 | 266 | 19 | 2026-08-31 | 4.7-a82f154 (2026-08-31) | MIT | CC BY 3.0; some materials derive from GameTextures.com | GDScript, Godot 4.7 | Root motion, aim blending, GI options, multiplayer split | Source |
| [wesnoth/wesnoth](https://github.com/wesnoth/wesnoth) | 7,047 | 1,321 | 1,476 | 2026-12-23 | 1.19.31 development (2026-12-22) | GPL-2.0-or-later | Mixed: GPL-2.0+, CC BY-SA 4.0, some CC0 | C++17, SDL3, Lua, WML (2D) | Utility AI, content pipeline, asset licence tracking | Source |
| [FlaxEngine/FlaxEngine](https://github.com/FlaxEngine/FlaxEngine) | 7,171 | 747 | 792 | 2026-12-22 | 1.13.7015.2 (2026-11-25) | Proprietary EULA, source available | Engine content under the EULA | C++ and C#, own engine, PhysX | Engine and renderer architecture (reading only) | Source |

### B. Godot 4 games, templates and demos

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [Phazorknight/Cogito](https://codeberg.org/Phazorknight/Cogito) | 78 | 23 | 26 | 2026-12-20 | 1.2.0 (2026-10-10) | MIT | Mixed; one CC BY-NC 4.0 sound | GDScript, Godot 4.6, Jolt | First-person interaction, inventory, quests, saving, stealth NPC | Source |
| [gdquest-demos/godot-4-3d-third-person-controller](https://github.com/gdquest-demos/godot-4-3d-third-person-controller) | 1,062 | 139 | 9 | 2026-08-15 | 0.2.0 (2026-06-03) | MIT | **CC BY-NC-SA 4.0** | GDScript, Godot 4.7 | Compact, readable third-person controller | Source |
| [chickensoft-games/GameDemo](https://github.com/chickensoft-games/GameDemo) | 645 | 62 | 10 | 2026-12-16 | 3.6.0 (2026-07-17) | MIT | README: most 3D assets come from GDQuest, so assume non-commercial until cleared | C#, Godot 4.7.2 | Tested architecture, state machines, save system | Source |
| [catprisbrey/Cats-Godot4-Modular-Souls-like-Template](https://github.com/catprisbrey/Cats-Godot4-Modular-Souls-like-Template) | 438 | 72 | 4 | 2025-12-21 | v2.0.0 (2024-06-08) | Unlicense | Same; author says own work or Kenney | GDScript, Godot 4.2 | Lock-on, parry, dodge, ladders, 110+ animations | Source |
| [Quaint-Studios/Reia](https://github.com/Quaint-Studios/Reia) | 1,037 | 74 | 16 | 2026-12-03 | v1.0.6.0-pre-alpha (2025-03-24) | **AGPL-3.0** | No separate asset licence found | GDScript and Rust, Godot 4.7, Jolt | Entity-component structure, Rust extension, in-editor blockout tool | Source |
| [KenneyNL/Starter-Kit-3D-Platformer](https://github.com/KenneyNL/Starter-Kit-3D-Platformer) | 1,299 | 198 | 0 | 2026-03-12 | none published | MIT | CC0 | GDScript, Godot 4.6 | Cleanest legal starting point | README |
| [godotengine/godot-demo-projects](https://github.com/godotengine/godot-demo-projects) | 10,025 | 2,341 | 85 | 2026-12-11 | 4.7-6ad6167 (2026-07-07) | MIT | MIT per README | GDScript, C#, shaders | One feature at a time, official idioms | README |
| [max99x/wutw-public](https://github.com/max99x/wutw-public) | 270 | 29 | 0 | 2026-12-19 | 1.5c (2026-12-19) | CC0-1.0 | CC0 except all music and effects, which are excluded | GDScript, Godot 4.7 | A complete shipped commercial project to read | README |

### C. Godot 4 add-ons

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [TokisanGames/Terrain3D](https://github.com/TokisanGames/Terrain3D) | 5,517 | 502 | 90 | 2026-12-14 | v1.1.0 (2026-11-02), later cherry-pick tag 2026-12-11 | MIT | n/a | C++ GDExtension, minimum Godot 4.6 | Large sculpted terrain | README |
| [Zylann/godot_voxel](https://github.com/Zylann/godot_voxel) | 4,507 | 454 | 263 | 2026-12-11 | v1.7 (2026-08-20) | MIT | n/a | C++ module or extension, Godot 4 | Destructible smooth or blocky terrain | README |
| [limbonaut/limboai](https://github.com/limbonaut/limboai) | 3,219 | 173 | 57 | 2026-12-21 | v1.9.0 (2026-12-12) | MIT | n/a | C++, GDScript API; 1.9 needs Godot 4.8, 1.8 supports 4.6 and 4.7 | Behaviour trees and state machines | README |
| [bitbrain/beehave](https://github.com/bitbrain/beehave) | 3,356 | 178 | 28 | 2026-09-20 | v2.9.3 (2026-08-18) | MIT | n/a | GDScript, Godot 4 | Behaviour trees without native code | README |
| [ramokz/phantom-camera](https://github.com/ramokz/phantom-camera) | 3,740 | 160 | 62 | 2026-12-06 | v0.12.1.1 (2026-12-03) | MIT | n/a | GDScript, Godot 4.4+ | Follow, framing and blend cameras; simple cinematics | README |
| [nathanhoad/godot_dialogue_manager](https://github.com/nathanhoad/godot_dialogue_manager) | 4,069 | 299 | 2 | 2026-12-24 | v4.3.0 (2026-12-19) | MIT | n/a | GDScript, Godot 4 | Branching dialogue | Stats only |
| [HungryProton/scatter](https://github.com/HungryProton/scatter) | 3,067 | 145 | 73 | 2026-09-27 | 4.0 (2023-10-23) | MIT | n/a | GDScript, Godot 4 | Prop and vegetation placement | Stats only |
| [TokisanGames/Sky3D](https://github.com/TokisanGames/Sky3D) | 1,004 | 76 | 17 | 2026-12-18 | v2.1.0 (2026-05-20) | MIT | Third-party assets carry own licences | GDScript, Godot 4.3+ | Day and night sky | README |
| [GuilhermeGSousa/godot-motion-matching](https://github.com/GuilhermeGSousa/godot-motion-matching) | 274 | 22 | 11 | 2026-11-10 | 0.2.1 (2025-03-13) | MIT | Not checked | C++ extension | Motion matching in Godot | Stats only |
| [bitwes/Gut](https://github.com/bitwes/Gut) | 2,824 | 166 | 86 | 2026-08-18 | v9.7.1 (2026-07-10) | MIT | n/a | GDScript; 9.7.x is for Godot 4.7 | Unit tests for GDScript | README |

### D. Three.js and web games

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [brunosimon/folio-2025](https://github.com/brunosimon/folio-2025) | 2,152 | 381 | 13 | 2026-11-04 | none published | MIT (package.json says ISC) | No separate asset licence found; treat music as unclear | JavaScript, Three.js 0.187 WebGPU/TSL, Rapier | WebGPU look, ordered game loop, glTF/KTX2 compression | Source |
| [bridge-mind/leonida](https://github.com/bridge-mind/leonida) | 745 | 110 | 13 | 2026-09-02 | none published | MIT | Generated in code; third-party trademarks in names and setting | TypeScript, Three.js 0.185, Rapier | System layout, wanted and pedestrian AI, debug hooks | Source |
| [StarKnightt/jungle-trail](https://github.com/StarKnightt/jungle-trail) | 332 | 54 | 1 | 2026-12-06 | none published | MIT | Generated in code | JavaScript, Three.js, no build step | Procedural first-person environment | README |
| [Kevin-Liu-01/Claude-of-Tanks](https://github.com/Kevin-Liu-01/Claude-of-Tanks) | 591 | 121 | 4 | 2026-12-23 | visual archive tags only | MIT | README: first-party procedural vehicles | TypeScript, Three.js, Vite | Ballistics, armour, large test tooling | README |
| [swift502/Sketchbook](https://github.com/swift502/Sketchbook) | 1,759 | 529 | 10 | 2024-10-10 | v0.4.0 (2020-09-04) | MIT | Not checked | TypeScript, Three.js, cannon.js | Character state system, vehicles | README |

### E. Three.js and web building blocks

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [pmndrs/ecctrl](https://github.com/pmndrs/ecctrl) | 829 | 108 | 53 | 2026-09-06 | v2.0.2 (2026-09-06) | MIT | Example animations CC0 (Quaternius) | TypeScript, React Three Fiber, Rapier | Character, vehicle and drone controllers | Source |
| [isaac-mason/navcat](https://github.com/isaac-mason/navcat) | 314 | 22 | 4 | 2026-12-24 | 0.5.0 (2026-12-24) | MIT | n/a | TypeScript | Navmesh generation and crowds without WebAssembly | README |
| [Mugen87/yuka](https://github.com/Mugen87/yuka) | 1,487 | 122 | 6 | 2026-12-03 | v0.7.6 (2021-05-05) | MIT | n/a | JavaScript | Steering, goals, perception | Stats only |
| [gkjohnson/three-mesh-bvh](https://github.com/gkjohnson/three-mesh-bvh) | 3,672 | 380 | 114 | 2026-12-16 | v0.10.1 (2026-12-09) | MIT | n/a | JavaScript, Three.js | Fast raycasts and capsule collision | README |
| [agargaro/instanced-mesh](https://github.com/agargaro/instanced-mesh) | 491 | 46 | 12 | 2026-12-15 | r3 tag (2025-03-23) | MIT | n/a | TypeScript, Three.js | Instance culling, LOD, shadow LOD | README |
| [dgreenheck/ez-tree](https://github.com/dgreenheck/ez-tree) | 1,875 | 251 | 9 | 2026-07-16 | v1.1.0 (2026-01-15) | MIT | Not checked | JavaScript, Three.js | Procedural trees with GLB export | README |
| [takram-design-engineering/three-geospatial](https://github.com/takram-design-engineering/three-geospatial) | 1,824 | 215 | 36 | 2026-05-27 | effects 0.6.4 (2026-05-06) | MIT | Not checked | TypeScript, Three.js | Atmosphere and volumetric clouds | README |
| [theatre-js/theatre](https://github.com/theatre-js/theatre) | 13,426 | 560 | 141 | 2024-08-14 | 0.7.1 (2024-04-11) | Core Apache-2.0; **studio AGPL-3.0** | n/a | TypeScript | Timeline cinematics on the web | README |
| [dimforge/rapier](https://github.com/dimforge/rapier) | 6,486 | 503 | 136 | 2026-11-01 | v0.36.1 (2026-10-06) | Apache-2.0 | n/a | Rust, WebAssembly bindings | Web physics | Stats only |
| [donmccurdy/glTF-Transform](https://github.com/donmccurdy/glTF-Transform) | 2,208 | 254 | 84 | 2026-12-18 | v4.5.1 (2026-09-28) | MIT | n/a | TypeScript, Node | Scripted glTF optimisation | Stats only |

### F. Independent open games on own engines

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [0ad/0ad](https://gitea.wildfiregames.com/0ad/0ad) | 71 | 130 | 1,602 | 2026-12-24 (updated) | v0.28.0 (2026-02-15, Gitea) | Not checked in this pass | Not checked | C++, own engine | RTS pathfinding, art production at scale | Stats only |
| [supertuxkart/stk-code](https://github.com/supertuxkart/stk-code) | 5,548 | 1,307 | 554 | 2026-12-20 | 1.5 (2025-11-13) | GPL (README) | Held separately, not checked | C++, own engine | Complete polished racing game | README |
| [CleverRaven/Cataclysm-DDA](https://github.com/CleverRaven/Cataclysm-DDA) | 13,698 | 4,784 | 1,846 | 2026-12-24 | experimental builds daily | CC BY-SA 3.0 | CC BY-SA 3.0 | C++ (2D) | Depth of survival simulation, JSON content | README |
| [MovingBlocks/Terasology](https://github.com/MovingBlocks/Terasology) | 3,922 | 1,378 | 458 | 2026-12-20 | v5.4.0 (2026-11-01) | Apache-2.0 | CC BY 4.0 | Java | Modular voxel world with permissive terms | README |
| [Unvanquished/Unvanquished](https://github.com/Unvanquished/Unvanquished) | 1,136 | 190 | 675 | 2026-12-21 | v0.56.2 (2026-05-12) | GPL | CC BY-SA 2.5 | C++, Daemon engine | First-person shooter plus RTS, bots | README |
| [pioneerspacesim/pioneer](https://github.com/pioneerspacesim/pioneer) | 1,961 | 438 | 354 | 2026-12-18 | 20260907 | GPL-3.0 | Not checked | C++, Lua | Planet-scale procedural space | README |

### G. Animation runtime library

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [guillaumeblanc/ozz-animation](https://github.com/guillaumeblanc/ozz-animation) | 3,482 | 408 | 29 | 2026-08-01 | 0.17.0 (2026-08-01) | MIT | Not checked | C++ | Skeletal animation runtime | README |

### H. Asset pipeline, rendering and developer tools

| Repository | Stars | Forks | Issues | Last push | Latest release or tag | Licence: code | Licence: assets | Language, engine | Good for | Depth |
|---|---:|---:|---:|---|---|---|---|---|---|---|
| [KhronosGroup/glTF-Blender-IO](https://github.com/KhronosGroup/glTF-Blender-IO) | 1,724 | 387 | 270 | 2026-12-19 | shipped with Blender | Apache-2.0 | n/a | Python | Official Blender glTF exporter | Stats only |
| [Togira123/Goblend-Export-Addon](https://github.com/Togira123/Goblend-Export-Addon) | 126 | 5 | 1 | 2026-11-17 | not checked | **GPL-3.0** | n/a | Python, Blender and Godot | One-click Blender to Godot, material baking | README |
| [RodZill4/material-maker](https://github.com/RodZill4/material-maker) | 6,672 | 484 | 308 | 2026-12-24 | 1.8 (2026-10-25) | MIT | Not checked | GDScript, Godot | Procedural PBR textures | Stats only |
| [turanszkij/WickedEngine](https://github.com/turanszkij/WickedEngine) | 7,524 | 837 | 116 | 2026-12-24 | v0.72.156 (2026-12-02) | MIT | Not checked | C++ | Permissive modern renderer to read | Stats only |
| [baldurk/renderdoc](https://github.com/baldurk/renderdoc) | 11,456 | 1,976 | 46 | 2026-12-18 | v1.47 (2026-10-31) | MIT | n/a | C++ | Frame capture and GPU debugging | Stats only |

## 2. Classification

Classes: production-ready, mature experimental, educational, abandoned, proof-of-concept, commercially restricted. They are my judgement from the evidence in the reason column.

**A. Starting repositories**

| Repository | Class | Reason |
|---|---|---|
| Leonxlnx/Strada | Proof-of-concept (polished) | 4 commits visible, one author, no release; quality is high but maintenance is unproven |
| veloren/veloren | Mature experimental | Playable and very active, still 0.x with rapidly outdated stable builds (README) |
| OpenMW/openmw | Production-ready (for its purpose) | Main quests completable, tests in CI, regular releases |
| luanti-org/luanti | Production-ready | Regular stable releases, 13 authors in the latest 20 commits |
| godotengine/tps-demo | Educational | Official demo; enemy shots do no damage and a settings bug exists |
| wesnoth/wesnoth | Production-ready | Shipped on Steam and mobile, strong CI, very long life |
| FlaxEngine/FlaxEngine | Commercially restricted | 4% royalty above USD 250,000 per product per quarter; GPL, LGPL (static) and CC BY-SA content barred |

**B. Godot 4 games, templates and demos**

| Repository | Class | Reason |
|---|---|---|
| Phazorknight/Cogito | Mature experimental | Broad, documented and released; authors state it is not bug-free. Code is reusable, one sound is not |
| gdquest-demos/godot-4-3d-third-person-controller | Educational | 1,473 lines, no tests; models and textures are non-commercial |
| chickensoft-games/GameDemo | Educational (engineering reference) | 61 test files; small game by design; needs the .NET SDK |
| catprisbrey/Cats-Godot4-Modular-Souls-like-Template | Educational | README says v3 will replace the whole code base; no tests |
| Quaint-Studios/Reia | Proof-of-concept | Pre-alpha; roadmap leaves most systems unticked |
| KenneyNL/Starter-Kit-3D-Platformer | Educational | Small, deliberately minimal starter |
| godotengine/godot-demo-projects | Educational | Isolated feature demos |
| max99x/wutw-public | Production-ready (shipped) | Sold on Steam. No glTF, Blend or OBJ files found, so little 3D value |

**C. Godot 4 add-ons**

| Repository | Class | Reason |
|---|---|---|
| TokisanGames/Terrain3D | Production-ready | Stable 1.x releases, active |
| Zylann/godot_voxel | Production-ready | Long-lived, five CI build targets, 1.x releases |
| limbonaut/limboai | Production-ready | Clear version matrix, active, documented |
| bitbrain/beehave | Production-ready | Mature 2.x releases |
| ramokz/phantom-camera | Mature experimental | Widely used, still 0.x |
| nathanhoad/godot_dialogue_manager | Production-ready | Major version 4, 2 open issues |
| HungryProton/scatter | Mature experimental | Pushed 2026-09 but no release since 2023 |
| TokisanGames/Sky3D | Production-ready | 2.x, supports all three renderers |
| GuilhermeGSousa/godot-motion-matching | Proof-of-concept | 0.2.x; needs a large motion data set |
| bitwes/Gut | Production-ready | Version matrix maintained per Godot release |

**D. Three.js and web games**

| Repository | Class | Reason |
|---|---|---|
| brunosimon/folio-2025 | Mature experimental | Finished public site by one author; not a framework, no tests |
| bridge-mind/leonida | Proof-of-concept | 8 commits over two days; own docs mark most systems as done but untested |
| StarKnightt/jungle-trail | Proof-of-concept | Single showpiece scene |
| Kevin-Liu-01/Claude-of-Tanks | Proof-of-concept (ambitious) | Built by an AI pipeline per README; repository is about 11 GB, do not clone in full |
| swift502/Sketchbook | Abandoned | Archived; author announced the end in 2023 |

**E. Three.js and web building blocks**

| Repository | Class | Reason |
|---|---|---|
| pmndrs/ecctrl | Mature experimental | Released npm package with docs; no automated tests found, 53 open issues |
| isaac-mason/navcat | Mature experimental | Active and documented, still 0.x |
| Mugen87/yuka | Mature experimental | Pushed 2026-12 but last release 2021 |
| gkjohnson/three-mesh-bvh | Production-ready | Frequent releases, wide use |
| agargaro/instanced-mesh | Mature experimental | Active, small team |
| dgreenheck/ez-tree | Mature experimental | 1.x, useful for Godot too through GLB |
| takram-design-engineering/three-geospatial | Mature experimental | Packages labelled beta; WebGPU rewrite under way |
| theatre-js/theatre | Mature experimental | No public push since 2024-08; README says work moved to a private repository |
| dimforge/rapier | Production-ready | Used by three projects inspected here |
| donmccurdy/glTF-Transform | Production-ready | 4.x, frequent releases |

**F. Independent open games on own engines**

| Repository | Class | Reason |
|---|---|---|
| 0ad/0ad | Production-ready | Named stable release in 2026; the GitHub mirror is deprecated, use Gitea |
| supertuxkart/stk-code | Production-ready | Stable 1.x releases |
| CleverRaven/Cataclysm-DDA | Production-ready | Very active; share-alike licence also covers code |
| MovingBlocks/Terasology | Mature experimental | v5.4.0 final came more than two years after its release candidate; 458 open issues |
| Unvanquished/Unvanquished | Mature experimental | Still 0.x after many years, playable |
| pioneerspacesim/pioneer | Mature experimental | Dated releases continue; rejects AI-generated code |

**G. Animation runtime library**

| Repository | Class | Reason |
|---|---|---|
| guillaumeblanc/ozz-animation | Production-ready | Long-lived, focused library |

**H. Asset pipeline, rendering and developer tools**

| Repository | Class | Reason |
|---|---|---|
| KhronosGroup/glTF-Blender-IO | Production-ready | Bundled with Blender 5.3 on this laptop |
| Togira123/Goblend-Export-Addon | Proof-of-concept | Small user base; the tool's licence does not cover art you export (judgement) |
| RodZill4/material-maker | Production-ready | Regular 1.x releases |
| turanszkij/WickedEngine | Mature experimental | 0.x, active; permissive alternative to reading Flax |
| baldurk/renderdoc | Production-ready | Standard tool, regular releases |

## 3. Licence restrictions the badge can hide

| Repository | What GitHub or the badge suggests | What the files say | Consequence for a commercial game |
|---|---|---|---|
| [gdquest third-person controller](https://github.com/gdquest-demos/godot-4-3d-third-person-controller/blob/main/LICENSE) | "Other" | Code MIT, art CC BY-NC-SA 4.0 | Use the scripts, replace every model and texture |
| [chickensoft GameDemo](https://github.com/chickensoft-games/GameDemo/blob/main/README.md) | MIT | README says most 3D assets are GDQuest's | Use the code; do not ship the art without written clearance |
| [Cogito](https://codeberg.org/Phazorknight/Cogito/wiki/Credits%2C-Contributors%2C-License) | MIT | Credits list a fire sound under Attribution-NonCommercial 4.0 and others needing attribution | Delete or replace that sound; keep a credits list |
| [tps-demo](https://github.com/godotengine/tps-demo/blob/master/LICENSE.md) | "Other" | Code MIT, assets CC BY 3.0, derived in part from GameTextures.com materials | Attribute; avoid extracting the textures as a stand-alone library |
| [Flax Engine](https://flaxengine.com/wp-content/uploads/2017/11/Flax%20EULA.pdf) | "Other", full source on GitHub | Proprietary EULA with royalty and bans on copyleft content | Not open source; do not copy engine code into another engine |
| [Theatre.js](https://github.com/theatre-js/theatre#license) | Apache-2.0 | Runtime core Apache-2.0, editor AGPL-3.0 | Ship only the core package |
| [leonida](https://github.com/bridge-mind/leonida#license) | MIT | Code MIT; names and setting belong to Take-Two, "non-commercial fan project" | Reuse systems only, never the theme |
| [Cataclysm-DDA](https://github.com/CleverRaven/Cataclysm-DDA/blob/master/LICENSE.txt) | "Other" | CC BY-SA 3.0 for the whole game | Treat code and data as copyleft |

## 4. Ranked shortlist by purpose

| Rank | Purpose | Study | Then use |
|---:|---|---|---|
| 1 | Third-person action in Godot | gdquest controller, then tps-demo | Own code, Kenney CC0 or own art |
| 2 | Melee combat | Cat's souls-like template | Veloren's data model as an idea only |
| 3 | First-person, survival, interaction | Cogito | Cogito as a base, after the sound clean-up |
| 4 | NPC behaviour | LimboAI docs, Cogito NPC | LimboAI |
| 5 | Large outdoor areas | OpenMW paging, Terrain3D docs | Terrain3D |
| 6 | Voxel or destructible worlds | Luanti | godot_voxel, or a Luanti game |
| 7 | Browser game | folio-2025, Strada, leonida | ecctrl, Rapier, three-mesh-bvh, glTF-Transform |
| 8 | Testing and code structure | GameDemo | GUT for GDScript |
| 9 | Scripted Blender assets | Strada `art/` | Blender's glTF exporter |

## 5. Screened but left out

Searched and set aside to keep the table useful: Mindustry, Endless Sky, Stunt Rally 3, Tabletop Club, Infinigen, building_tools, Filament, Tracy, ALS-Community, EpicSurvivalGame, Unity open-project-1, orangeduck/Motion-Matching, Advanced-Movement-System-Godot, Quick_3D_MMORPG, Hyperfy, Hyperforge (no licence detected through the API), Red Eclipse (licence not confirmed). Blender Studio's DOGWALK is hosted off GitHub and is covered in the research report.

## 6. Limits

- Nothing was compiled, run or profiled. Performance on the RTX 3050 is untested for every entry.
- Asset licences were checked per repository, not per file. Check each file before shipping it.
- Contributor counts were not collected. Activity is judged from push dates, releases and recent commits.

## Sources

- Statistics: `https://api.github.com/search/repositories`, [Codeberg API](https://codeberg.org/api/v1/repos/Phazorknight/Cogito), [Wildfire Games Gitea](https://gitea.wildfiregames.com/0ad/0ad), GitLab project API for [Veloren](https://gitlab.com/veloren/veloren) and [OpenMW](https://gitlab.com/OpenMW/openmw), all read 2026-12-24.
- Releases: each repository's `releases.atom` feed.
- Licences: the files linked in the tables above and in section 3.
