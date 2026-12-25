# Engine Comparison

Date: 2026-12-24. Target machine: the laptop in [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md) (RTX 3050 Laptop with 4 GB VRAM, Ryzen 7 6800H, 19.7 GB usable RAM, 145 GB free, no compiler or engine installed).

> **No engine has been installed, run or benchmarked on this machine.** Every statement about how an engine will perform here is a judgement from published requirements and documentation. The scores are reasoned opinions, not measurements.

Evidence labels: **[S]** read in source code or a repository file, **[D]** read in official documentation or on a vendor page, **[2]** secondary source or search excerpt, **[J]** my judgement or general engine knowledge, not rechecked for this report.

## Bottom line

**Use Godot 4.8 with the Forward+ renderer, GDScript, and Blender as the asset source.** Confidence: medium-high for this machine and an open-source preference; medium for 3D work in general.

| Category | Best in principle | Best on this laptop | Confidence |
|---|---|---|---|
| Overall | depends on team and hardware | **Godot 4.8** | Medium-high |
| Lightweight | Godot (67 MB editor download) | **Godot**; Three.js if the target is a web page | High |
| Realistic 3D | **Unreal 5.9** | **Unity 6.7 URP** with baked light; Godot with LightmapGI if it must be open source | Medium |
| Open source | **Godot** | **Godot** | High |
| Web | **Babylon.js** for a full game; Three.js for custom or small work | same | Medium |
| Procedural worlds | Unreal (PCG, World Partition) | **Godot** with Terrain3D or godot_voxel | Medium |
| Action gameplay | Unreal (animation tools) | **Unity 6.7** on capability; **Godot** if open source matters and character counts are modest | Medium-low |
| Cinematic production | Unreal, among engines | **Blender** (EEVEE, or Cycles for selected shots), not a game engine | High |

Three findings drive this:

1. **Unreal's published recommendation is 32 GB RAM and 8 GB or more of GPU memory** ([Epic][ue-hw]). This laptop has 19.7 GB and 4 GB. Unreal has the strongest toolset here, but the features that justify choosing it are the ones this GPU is least able to run.
2. **Godot's recommended GPU is a GTX 1050-class card with 8 GB RAM** ([Godot docs][gd-req]). The laptop exceeds that. Godot 4.8 (10 December 2026) also added texture streaming with a VRAM budget, aimed directly at VRAM-bound projects, though it is **experimental** ([docs][gd-stream]).
3. **Godot does not win on everything.** If visual quality and animation outweigh openness and hardware fit, Unity scores higher (see [sensitivity](#sensitivity)).

## 1. Facts: native engines

| Engine | Current stable | Licence and fees |
|---|---|---|
| **Unreal Engine** | 5.9, 10 Dec 2026 ([announcement][ue59]). Epic called 5.8 the last planned major UE5 release [2], yet 5.9 followed; UE6 is in preparation | Proprietary, source available. **5% royalty** on a product's lifetime gross revenue above **$1 million**; **3.5%** for eligible "Launch Everywhere with Epic" releases. No seat licence below **$10 million** company gross revenue in 12 months; above that $1,850 per seat per year (price from an older Epic page). Film, video and image renders free. EULA changed 10 Dec 2026 and now allows public redistribution of engine source with conditions ([GamingOnLinux][ue-eula-gol], [Epic][ue-eula], [2]: Epic's licence pages blocked direct reading) |
| **Unity** | 6.7 LTS (6000.7.0f1), 9 Dec 2026, two years of fixes ([Unity][un67]) | Proprietary. **Personal: free** below **$200,000** revenue and funding in the prior 12 months. **Pro** required above that: $210 per month, or from $2,310 per year. **Enterprise** above $25 million ([pricing][un-price]). Runtime Fee cancelled ([Unity][un-fee]) |
| **Godot** | 4.8, 10 Dec 2026 ([releases][gd-rel]) | **MIT, no fees**. Include the licence notice when shipping |
| **Flax** | 1.13 (1.13.7015.2), 25 Nov 2026 ([releases][fx-rel]) | Source available, **not open source**. **4% royalty** on earnings above **$250,000 per calendar quarter**; non-commercial and educational use free ([licence][fx-lic]) |
| **Stride** | 4.4.4, 16 Dec 2026 ([NuGet][st-nuget]); 4.5.12 is a beta | **MIT, no fees** |
| **O3DE** | 26.10 (tag 2610.0), 20 Nov 2026 ([releases][o3-rel]) | **Apache-2.0 or MIT**, no fees; some third-party parts, such as Qt (LGPL-3.0), carry their own terms [S] |
| **Bevy** | 0.20.1, 28 Oct 2026 ([releases][bv-rel]) | Open source, no fees (GitHub reports Apache-2.0; the project also offers MIT [J]) |
| **Custom C++** | n/a | Yours, plus each library. Example: Jolt Physics is MIT |

| Engine | Official minimum | Official recommended | Download / install size | SDKs needed (none are installed here) |
|---|---|---|---|---|
| **Unreal** | Windows 10 22H2; no minimum GPU memory found | Windows 11, quad-core 2.5 GHz, **32 GB RAM, 8 GB+ VRAM**, DX12 ([Epic][ue-hw]) | No official size found. Users report about 30 to 115 GB [2] | None for Blueprint; Visual Studio 2026 recommended for C++ |
| **Unity** | X64 with SSE2, DX10-class GPU, "minimum of 8 GB RAM is recommended" ([docs][un-req]) | Not published on that page | Editor installer **3.85 GB**, IL2CPP module 0.28 GB (HTTP headers). One tester measured about **21 GB** installed [2] | Bundled for C#; Visual Studio C++ tools and Windows SDK for IL2CPP |
| **Godot** | SSE4.2 CPU, integrated Vulkan 1.0 GPU, 4 GB RAM, 200 MB | 4 cores, **GTX 1050 class, 8 GB RAM, 2 GB** ([docs][gd-req]) | **66.8 MB** zip; .NET build 96.6 MB; all export templates 1.26 GB | **None** for GDScript; .NET 10 SDK for C# |
| **Flax** | 4 GB RAM, 1 GB DX11 GPU, 1 GB disk | 8 GB RAM, **8 GB GPU**, 5 GB SSD ([docs][fx-req]) | Not verified | .NET 10 SDK; Visual Studio 2026 recommended |
| **Stride** | D3D10+ GPU, 4 GB RAM, 5 GB disk | 8 GB RAM ([docs][st-req]) | 5 GB per the docs | .NET SDK, fetched by its installer |
| **O3DE** | 4 cores, 16 GB RAM, **2 GB VRAM**, 40 GB disk (installer) or 100+ GB | 6 cores, **32 GB RAM, 6 GB VRAM, 1 TB SSD** ([docs][o3-req]) | Source with assets 1.8 GB; 40 GB disk minimum | Visual Studio with C++ workload; CMake is bundled |
| **Bevy** | Not published | Not published | Libraries through Cargo; build-folder size not verified | Rust plus Visual C++ Build Tools ([setup][bv-setup]) |
| **Custom C++** | Your choice | n/a | Compiler and SDKs | Visual C++ Build Tools, CMake, Vulkan SDK or Windows SDK |

## 2. Facts: web

| Option | Current stable | Licence | Size (npm, unpacked) | Notes |
|---|---|---|---|---|
| **Three.js** | r188 (0.188.0), 21 Dec 2026 | MIT | 19.2 MB | Rendering library, not a game engine. `WebGPURenderer` is still labelled **experimental** and falls back to WebGL 2 ([manual][three-gpu]) |
| **Babylon.js** | 9.40.0, 14 Dec 2026 | Apache-2.0 | 75.7 MB (`@babylonjs/core`) | Full engine. Version 9 added clustered lighting, frame graph and large-world floating origin ([Microsoft][bab9]) |
| **PlayCanvas** | 2.25.0, 17 Dec 2026 (2.26 in beta) | MIT engine; **hosted editor is a paid service** for private projects: $15/month Personal, $50/seat/month Organization ([plans][pc-plans]) | 54.6 MB | Clustered lighting on by default; docs excerpt labels WebGPU beta [2] |
| **React Three Fiber** | 9.8.2, Oct 2026; 10.0 is in beta | MIT | 2.4 MB plus Three.js and React 19 | A React layer over Three.js, so it inherits its renderer and limits |
| **WebGPU** | W3C **Candidate Recommendation Draft** ([spec][w3-gpu]) | Open standard | 0 | About 87% full global support ([caniuse][caniuse]). Firefox status is unclear: caniuse, as fetched, showed it off by default, while Mozilla reports describe it shipping on Windows from version 141. **Keep a WebGL 2 fallback** |
| **WebGL** | WebGL 2.0 ([Khronos][khr]) | Open standard | 0 | The safe baseline |
| **Custom WebGL/WebGPU** | n/a | Yours | Minimal | You write scene, assets, animation, physics and tools yourself |

npm versions, dates, licences and sizes come from the npm registry. None of these projects publishes minimum hardware that I found; the browser and GPU decide. Node.js, already installed, is the only toolchain needed.

**Godot also exports to the web**, but only through WebGL 2 with its least advanced renderer. There is no WebGPU export, and C# projects cannot target the web ([docs][gd-web]).

## 3. Rendering techniques

"Here" means sensible on this laptop at 1080p. All verdicts in that column are [J].

| Technique | Where it exists | Here |
|---|---|---|
| **Deferred shading** | Unreal default; Unity, Flax, Bevy. Not in Godot, where a deferred renderer is only a listed priority ([Godot][gd-prio]) | Fine, but its G-buffer takes VRAM. Not a reason to choose an engine |
| **Forward / Forward+** | Godot (clustered), O3DE (Forward+), Unity URP, Babylon.js, PlayCanvas; Unreal forward path without Lumen, Nanite or virtual shadow maps ([Epic][ue-path]) | **Recommended.** Allows MSAA and many small lights |
| **PBR** | All engines; hand-written in custom ones | **Yes**, with mostly 1K textures and 2K hero assets |
| **Baked GI (lightmaps)** | Unreal, Unity, Godot, Flax, O3DE, Bevy (display), PlayCanvas | **Best quality per millisecond.** Godot's own docs say baked techniques often look better than real-time ones ([docs][gd-gi]). Unsuitable for levels generated at run time |
| **Lumen** (Unreal) | Needs DX12 and, for the current path, RTX 2000-class or newer ([Epic][ue-hw]). Epic budgets **4 ms at 1080p for 60 fps on current consoles** ([Epic][ue-lumen]) | Will start; not a sound baseline on 4 GB. Use the Medium preset or baked light |
| **SDFGI** (Godot) | No baking and works with run-time generated levels; moving objects receive but do not contribute light; leaks and cascade shifts documented | **Try at half resolution** for outdoor or procedural scenes; offer an off switch |
| **VoxelGI** (Godot) | Fully dynamic; bake usually under 10 s; leaks through thin walls | Small interiors only |
| **Surface Cache GI** (Unity 6.7) | URP; replaces lightmaps and probe volumes on opaque surfaces and needs static batching off ([docs][un-sc]) | New; test before relying on it. Memory cost not found |
| **DDGI** (Flax), **probe grid** (O3DE) | Flax traces in software; O3DE's real-time mode needs a ray-tracing GPU and otherwise falls back to baked | Flax plausible at half resolution; O3DE use baked |
| **Voxel cone tracing** (Stride), **RSM GI** (Babylon.js) | Documented; Babylon says its version suits small scenes and cannot match full engines ([docs][bab-rsm]) | Small scenes only |
| **Hardware ray tracing** | Unreal and O3DE integrated; Unity through some features; Bevy through Solari. **Godot 4.8 has only an experimental low-level API**, not a ray-traced renderer ([source][gd-rd]) | Experiments only. Acceleration structures share the same 4 GB |
| **Path tracing** | Unreal Path Tracer; Bevy Solari in real time; NVIDIA's separate Godot fork, source only [2]; `three-gpu-pathtracer` | **Not for gameplay.** Use Blender Cycles, measured at 6.9 s for a test frame |
| **Screen-space reflections** | Unreal (deferred), Godot Forward+ (rewritten in 4.6, half-resolution mode), Bevy, Unity | **Yes**, half resolution, with reflection probes |
| **Volumetrics** | Unreal, Godot Forward+, Bevy, Unity HDRP | **Yes**, low-resolution froxel grid |
| **Dynamic shadows** | All full engines. Virtual shadow maps are Unreal only and need a tuned memory pool | **One sun with 2 to 4 splits**, plus a few shadowed local lights |
| **Ambient occlusion** | All; O3DE 26.10 added GTAO; Godot 4.8 added a multi-bounce approximation | **Yes**, half resolution |
| **Terrain** | Built in: Unreal, Unity, Flax, O3DE. **Not in Godot's feature list** [S]; use [Terrain3D][t3d] (MIT, v1.1.0, Nov 2026) or [godot_voxel][gvox] (MIT) | **Yes**, with instanced foliage and distance culling |
| **Water** | Unreal plugin, Unity HDRP. Godot needs a shader or add-on; [GodotOceanWaves][gow] is MIT but last updated April 2025 | A simple shader with depth fade and probe reflections; FFT oceans at low resolution |
| **Atmospheric scattering** | Unreal, Bevy, Unity HDRP; Godot offers a physical sky material | **Yes**, low cost |
| **Shader authoring** | Text and graph: Godot, Unity. Graph first: Unreal, Flax. Text: Stride (SDSL), O3DE (AZSL), Bevy (WGSL), Three.js (TSL or GLSL) | Text shaders suit an AI coding agent best |
| **Upscalers** | Unreal: TSR built in, DLSS and FSR plugins. Unity: STP, FSR, DLSS by pipeline. Flax: TAAU, FSR 4 plugin. **Godot: FSR 1 and FSR 2.2 only; no DLSS** ([docs][gd-scale]). Bevy: DLSS through a crate | Useful at 67 to 77% scale. Godot's docs warn FSR2 may cost too much on slow GPUs. Missing DLSS is a real loss on an RTX card |

**Unity pipeline note:** HDRP will receive no new features and the Built-In pipeline is deprecated; URP is the only sensible choice for new work ([Unity][un-rp]).

## 4. Scoring

### Rubric

| Score | Meaning |
|---|---|
| 5 | Leading, documented, needs no significant workaround |
| 4 | Strong, minor gaps |
| 3 | Usable, gaps need add-ons or care |
| 2 | Weak, substantial work required |
| 1 | Missing, or conflicts with this project's constraints |

How the less obvious criteria were judged:

- **Visual quality:** highest built-in ceiling, ignoring this laptop. 5 needs virtual geometry and high-end dynamic GI; 4 a strong dynamic GI option; 3 full PBR with limited or caveated GI.
- **Performance:** maturity of culling, streaming, instancing and skinning, with browser overhead for web. **Not a measured frame rate.**
- **Hardware needs:** published requirements against this laptop. 5 is comfortably above recommended, 1 is far below.
- **Fit for this machine:** what remains after that: disk, missing SDKs, whether the engine's headline features are usable on 4 GB.
- **Open source:** 5 is a recognised open licence without fees; 2 is source available with royalties; 1 is closed.
- **Agent control:** how well an AI coding agent can work through text files, command line and headless runs.

### Weights and scores

Weights sum to 100. Totals are weighted averages on a 100-point scale.

| Criterion | Weight | Godot | Unity | Unreal | Flax | Stride | O3DE | Bevy | C++ |
|---|---|---|---|---|---|---|---|---|---|
| Visual quality | 10 | 3 | 4 | 5 | 4 | 3 | 4 | 3 | 2 |
| Performance | 8 | 3 | 4 | 2 | 4 | 3 | 3 | 4 | 3 |
| Hardware needs | 8 | 5 | 4 | 1 | 4 | 5 | 2 | 4 | 5 |
| Open source | 8 | 5 | 1 | 2 | 2 | 5 | 5 | 5 | 5 |
| Community | 5 | 5 | 5 | 5 | 2 | 2 | 2 | 3 | 1 |
| Documentation | 5 | 4 | 5 | 4 | 3 | 3 | 3 | 2 | 1 |
| Asset compatibility | 6 | 4 | 4 | 4 | 3 | 3 | 3 | 3 | 1 |
| Blender integration | 7 | 5 | 4 | 3 | 3 | 3 | 3 | 3 | 1 |
| Animation | 8 | 3 | 4 | 5 | 4 | 2 | 4 | 3 | 1 |
| Physics | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 2 | 3 |
| Game AI | 3 | 3 | 4 | 5 | 3 | 2 | 3 | 2 | 1 |
| Agent control | 10 | 5 | 4 | 3 | 3 | 4 | 3 | 4 | 3 |
| Procedural generation | 5 | 4 | 4 | 5 | 3 | 3 | 4 | 4 | 3 |
| Build and deploy | 5 | 4 | 4 | 2 | 3 | 3 | 2 | 3 | 1 |
| Fit for this machine | 8 | 5 | 3 | 1 | 3 | 4 | 2 | 3 | 2 |
| **Weighted total** | **100** | **83.4** | **75.6** | **64.8** | **65.0** | **67.6** | **63.4** | **67.0** | **47.2** |

| Criterion | Weight | Babylon.js | Three.js | R3F | PlayCanvas | Raw WebGL/WebGPU |
|---|---|---|---|---|---|---|
| Visual quality | 10 | 3 | 3 | 3 | 3 | 2 |
| Performance | 8 | 2 | 2 | 2 | 2 | 2 |
| Hardware needs | 8 | 5 | 5 | 5 | 5 | 5 |
| Open source | 8 | 5 | 5 | 5 | 5 | 5 |
| Community | 5 | 4 | 5 | 4 | 3 | 3 |
| Documentation | 5 | 4 | 4 | 3 | 4 | 3 |
| Asset compatibility | 6 | 4 | 4 | 4 | 4 | 1 |
| Blender integration | 7 | 4 | 4 | 4 | 4 | 1 |
| Animation | 8 | 3 | 2 | 2 | 3 | 1 |
| Physics | 4 | 4 | 2 | 3 | 3 | 1 |
| Game AI | 3 | 3 | 2 | 2 | 2 | 1 |
| Agent control | 10 | 5 | 5 | 5 | 4 | 3 |
| Procedural generation | 5 | 4 | 4 | 4 | 3 | 3 |
| Build and deploy | 5 | 4 | 4 | 4 | 4 | 3 |
| Fit for this machine | 8 | 5 | 5 | 5 | 4 | 3 |
| **Weighted total** | **100** | **79.4** | **76.6** | **75.4** | **72.4** | **51.6** |

Compare web options with each other, not with native engines. Their totals benefit from zero installation and open licences; no criterion captures the memory limits, download size and storefront packaging a large browser game must handle.

### Sensitivity

| Weighting | Godot | Unity | Unreal | Babylon.js |
|---|---|---|---|---|
| As above | **83.4** | 75.6 | 64.8 | 79.4 |
| All criteria equal | **82.7** | 77.3 | 68.0 | 78.7 |
| Open source ignored | **82.0** | 80.4 | 67.0 | 77.6 |
| Performance, hardware needs and fit ignored | **82.4** | 76.3 | 76.8 | 79.2 |
| Visuals 25, animation 15; hardware, fit and open source 3 each | 76.3 | **79.6** | 77.4 | 72.5 |

Godot leads in four of five cases. A gap under about five points is within the uncertainty of these scores, so with openness ignored Godot and Unity are effectively tied.

## 5. Published performance evidence

- **No trustworthy same-scene benchmark of Godot, Unity and Unreal together was found.**
- Designer Thomas Grové built one small prototype in Godot and Unity (May 2026). Godot was far quicker to work with: project load about 13.5 s against 80 s, export 2 s against 53 s, install 164 MB against 21 GB. Peak frame rates were similar and far above 60 fps ([Outlook Respawn][grove]). Test hardware was not stated, so treat this as evidence about iteration speed, not rendering.
- Another article quotes Unity URP at 198 fps against Godot at 138 fps in one scene. The original test could not be located, so I gave it little weight, though it points the same way as my performance scores.
- Notebookcheck search excerpts list *Lords of the Fallen*, an Unreal 5 game, at 44.7 fps at **1080p low** on this GPU model. The page blocked direct reading. This is weak evidence, but consistent with Unreal 5 being demanding here.

## 6. Reasoning by engine

**Godot 4.8.** Meets or exceeds every published requirement and installs nothing but itself. It imports `.blend` files directly by calling the installed Blender ([docs][gd-blend]), though Blender 5.3 with Godot 4.8 is NOT TESTED. Scenes, resources, shaders and scripts are text, and `--headless`, `--import`, `--script`, `--check-only` and `--export-release` are documented ([CLI][gd-cli]), so an agent can edit, check and build without the editor. Jolt is the default physics engine for new 3D projects since 4.6, and inverse kinematics returned in the same version.

**Unity 6.7.** The strongest alternative. Better animation, documentation and asset store, and a free tier most solo developers will never outgrow. The Unity CLI drives the editor and headless builds, gives structured output, is free, and replaces the older in-editor MCP server ([docs][un-cli]). Against it: closed source, a roughly 21 GB install, slower iteration, and a move to Unity 7 with a new runtime expected in early 2027.

**Unreal 5.9.** Best visuals, animation, procedural and cinematic tools. Epic now ships its own MCP server, on by default but labelled **Experimental** and without authentication ([docs][ue-mcp]), plus Python automation. Most assets remain binary, which limits text-based review. The case against it here is hardware, not quality: half the recommended VRAM and about 60% of the recommended RAM. It can be run with Lumen, Nanite and virtual shadows off, but that gives up most of the reason to pick it.

**Flax 1.13.** Technically impressive: dynamic GI, occlusion culling, and a claimed 5,000 animated characters at 60 fps on an RTX 2080 Ti ([notes][fx-113]). Small community, royalty licence, and it recommends an 8 GB GPU.

**Stride 4.4.** Clean MIT licence, all C#, and a command-line tool that creates and runs projects without an editor. Small community, thinner animation tools.

**O3DE 26.10.** Genuinely open and capable, with current effort leaning towards robotics simulation. Its 40 GB minimum, 32 GB RAM recommendation and C++ toolchain are a poor match.

**Bevy 0.20.** Excellent for programmers. Its own README warns that "important features are missing" and breaking releases arrive about every three months. No official scene editor yet.

**Custom C++.** Only sensible if learning engine programming is the goal.

**Web.** Babylon.js includes physics integration, navigation and an inspector, so more of a game is ready-made. Three.js has the larger ecosystem and is better for bespoke visuals. React Three Fiber suits an existing React application. Raw WebGL or WebGPU is for learning or very small products.

## 7. Known weak points of the winner

| Area | Weakness | Evidence | Mitigation |
|---|---|---|---|
| **Animation** | Large crowds of skinned characters are costly. A forum user reports about 50 units, or over 200 after disabling off-screen animation | [Forum thread][gd-crowd], anecdotal. In 4.8 source, neither `skeleton_3d.cpp` nor `animation_mixer.cpp` contains a visibility or culling check [S] | Disable distant `AnimationPlayer` nodes, reduce bones, profile early |
| **Animation** | No built-in motion matching found; the community plugin is small (274 stars) | [Plugin][gd-mm] | State machines, root motion and IK; choose Unity or Unreal if combat animation is the main feature |
| **Large worlds** | No built-in level streaming tools; the proposal has been open since July 2020 | [Proposal 1197][gd-1197] | Threaded loading in your own chunks; Terrain3D regions |
| **Large worlds** | Recommended range is about 4 km from the origin in first person and 8 km in third person at normal precision. More needs origin shifting or a double-precision build, which needs a compiler | [Docs][gd-lwc] | Keep maps under 8 km across, or shift the origin |
| **Dense geometry** | No Nanite equivalent | [Proposal 2793][gd-2793], open | Automatic LOD, visibility ranges, occlusion culling, MultiMesh |
| **4 GB VRAM** | Texture streaming is experimental, off by default, and its budget (512 MB default) excludes meshes, shadows and render targets | [Docs][gd-stream] | Start near 1 GB [J], watch the monitor, keep whole-game VRAM under about 3 GB |
| **Lighting** | GI leaks and cascade shifts; SDFGI overhaul is a stated priority | [GI docs][gd-gi], [priorities][gd-prio] | Prefer LightmapGI for fixed levels |
| **Upscaling and ray tracing** | No DLSS; no integrated ray-traced lighting | [Docs][gd-scale] | FSR, or plain MSAA with a lower scale |
| **Transparency** | Sorted per object; no order-independent option | [Docs][gd-limits] | Alpha scissor or hashing |
| **Consoles** | Not in the free download today. On 4 December 2026 W4 Games **donated its porting technology to the Godot Foundation**; free tools for authorised developers are expected **in 2027**. Until then ports use paid providers | [Announcement][gd-console], [status page][gd-console2] | Do not plan a near-term console launch around the free tools. Platform approval is needed with any engine |
| **Web** | WebGL 2 only, no C# | [Docs][gd-web] | Use Babylon.js or Three.js when the browser is the main target |

## 8. Cinematics

Blender is the better tool on this laptop. It is installed, and the audit measured 1.9 s per EEVEE frame (warm) and 6.9 s per Cycles frame for a test scene. Godot can record frame-perfect video with `--write-movie`, but its documentation notes that Cycles and EEVEE can produce better visuals ([docs][gd-movie]). Use Godot's recorder for trailers and in-engine cutscenes. Unreal's Sequencer and Movie Render Queue are the strongest engine option on a stronger PC, and Epic's current terms make rendered film and video free [2].

## 9. What would change the choice

| If this becomes true | Choose |
|---|---|
| Photoreal visuals are essential and the PC has 32 GB RAM and 8 to 12 GB VRAM or more | Unreal 5.9 |
| Combat animation or large crowds are the core of the game | Unity 6.7 now; Unreal on better hardware |
| A console release is needed during 2027 | Unity or Unreal, unless Godot's free tools have shipped by then |
| The game must open instantly from a link | Babylon.js, or Three.js if small |
| Mobile with adverts and purchases is the business model | Unity |
| The worlds are planet-sized | Unreal, or Godot built with double precision |
| C# is required and openness matters | Godot .NET, then Stride |
| Godot fails the test below | Unity 6.7 URP |

## 10. Recommended next step

Spend one or two days on a test before committing. Everything needed is a 67 MB download plus existing Blender assets.

1. Build one scene: 1 km terrain, 20 animated characters, a sun with shadows, SSAO and fog, at 1080p on mains power.
2. Record frame time and VRAM with SDFGI off, SDFGI at half resolution, and LightmapGI.
3. Repeat with texture streaming on and off.
4. **Pass: 60 fps (16.7 ms) with total VRAM below 3 GB.** If it fails after ordinary optimisation, build the same scene in Unity URP and compare.

## 11. Could not be verified

- Performance of any engine on this laptop.
- Epic's EULA and licence pages directly (HTTP 403). Terms come from search excerpts of Epic pages and press coverage that agree on 5%, $1 million and $10 million. An EULA changelog excerpt says the "Launch Everywhere" terms moved to separate royalty-reduction programme terms. **Read the live EULA before a commercial release.**
- Official install sizes for Unreal, Flax and Bevy, and the installed size of Unity.
- Whether NVIDIA's Godot path-tracing fork will be merged.
- Current WebGPU defaults in Firefox on each operating system.
- Uncited "where it exists" entries in section 3, notably upscalers, water, atmosphere, terrain and SSR in Unity and Unreal, come from general knowledge, not a fresh check. So do the animation, game AI and procedural scores where no source is linked.

Licences here cover engine **code**. Assets from Fab, the Unity Asset Store, the Godot Asset Store or elsewhere have separate licences, checked per asset. This is a summary, not legal advice.

## Sources

Local data: Godot documentation (branch 4.8) and engine source (tag 4.8-stable), O3DE, Stride, Flax and Bevy documentation repositories, npm and NuGet registries, GitHub release feeds and API statistics, all read 2026-12-24.

[ue-hw]: https://dev.epicgames.com/documentation/en-us/unreal-engine/hardware-and-software-specifications-for-unreal-engine
[ue59]: https://forums.unrealengine.com/t/unreal-engine-5-9-released/2880274
[ue-eula-gol]: https://www.gamingonlinux.com/2026/12/epic-games-get-more-generous-with-the-new-unreal-engine-5-9-eula/
[ue-eula]: https://www.unrealengine.com/news/whats-changing-in-the-unreal-engine-eula-with-5-9
[ue-lumen]: https://dev.epicgames.com/documentation/en-us/unreal-engine/lumen-performance-guide-for-unreal-engine
[ue-path]: https://dev.epicgames.com/documentation/en-us/unreal-engine/supported-features-by-rendering-path-for-desktop-with-unreal-engine
[ue-mcp]: https://dev.epicgames.com/documentation/unreal-engine/unreal-mcp-in-unreal-editor?lang=en-US
[un67]: https://unity.com/blog/unity-6.7-lts-is-now-available
[un-price]: https://unity.com/products/pricing-updates
[un-fee]: https://unity.com/blog/unity-is-canceling-the-runtime-fee
[un-req]: https://docs.unity.com/en-us/engine/6000.7/manual/get-started/install-and-upgrade/getting-started-installing-unity/system-requirements
[un-sc]: https://docs.unity.com/en-us/engine/6000.7/manual/lighting-overview/lighting/surface-cache-gi/set-up
[un-rp]: https://unity.com/topics/render-pipelines-strategy-for-2026
[un-cli]: https://docs.unity.com/en-us/unity-cli/replace-mcp-server-unity-cli
[gd-rel]: https://github.com/godotengine/godot/releases/tag/4.8-stable
[gd-req]: https://github.com/godotengine/godot-docs/blob/4.8/about/system_requirements.rst
[gd-stream]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/rendering/texture_streaming.rst
[gd-gi]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/3d/global_illumination/introduction_to_global_illumination.rst
[gd-scale]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/3d/resolution_scaling.rst
[gd-limits]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/3d/3d_rendering_limitations.rst
[gd-lwc]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/physics/large_world_coordinates.rst
[gd-web]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/export/exporting_for_web.rst
[gd-cli]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/editor/command_line_tutorial.rst
[gd-blend]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst
[gd-movie]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/animation/creating_movies.rst
[gd-rd]: https://github.com/godotengine/godot/blob/4.8-stable/doc/classes/RenderingDevice.xml
[gd-prio]: https://godotengine.org/priorities/
[gd-console]: https://godotengine.org/article/godot-foundation-receives-donation-of-console-porting-technology-from-w4-games
[gd-console2]: https://godotengine.org/consoles/
[gd-crowd]: https://forum.godotengine.org/t/performance-of-crowds-of-animated-rigged-characters-in-3d/130409
[gd-mm]: https://github.com/GuilhermeGSousa/godot-motion-matching
[gd-1197]: https://github.com/godotengine/godot-proposals/issues/1197
[gd-2793]: https://github.com/godotengine/godot-proposals/issues/2793
[t3d]: https://github.com/TokisanGames/Terrain3D
[gvox]: https://github.com/Zylann/godot_voxel
[gow]: https://github.com/2Retr0/GodotOceanWaves
[fx-rel]: https://github.com/FlaxEngine/FlaxEngine/releases
[fx-lic]: https://flaxengine.com/licensing/
[fx-req]: https://github.com/FlaxEngine/FlaxDocs/blob/master/manual/get-started/requirements.md
[fx-113]: https://docs.flaxengine.com/manual/release-notes/1_13/index.html
[st-nuget]: https://www.nuget.org/packages/Stride.Engine
[st-req]: https://github.com/stride3d/stride-docs/blob/master/en/manual/install-and-update/requirements.md
[o3-rel]: https://github.com/o3de/o3de/releases/tag/2610.0
[o3-req]: https://github.com/o3de/o3de.org/blob/main/content/docs/welcome-guide/requirements.md
[bv-rel]: https://github.com/bevyengine/bevy/releases/tag/v0.20.1
[bv-setup]: https://bevy.org/learn/quick-start/getting-started/setup
[three-gpu]: https://threejs.org/manual/pages/webgpurenderer.html
[bab9]: https://blogs.windows.com/windowsdeveloper/2026/03/26/announcing-babylon-js-9-0
[bab-rsm]: https://doc.babylonjs.com/features/featuresDeepDive/lights/rsmgi
[pc-plans]: https://playcanvas.com/plans
[w3-gpu]: https://www.w3.org/TR/webgpu/
[caniuse]: https://caniuse.com/webgpu
[khr]: https://registry.khronos.org/webgl/specs/latest/2.0/
[grove]: https://respawn.outlookindia.com/gaming/gaming-news/godot-outpaces-unity-in-direct-engine-test-by-indie-developer
