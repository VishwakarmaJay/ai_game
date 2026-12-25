# Performance Strategy

Date: 2026-12-24. Engine: Godot 4.8 Forward+ (see [ENGINE_COMPARISON.md](ENGINE_COMPARISON.md)). Machine: [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md).

> **Benchmark passed on 2026-12-25:** Profile B ran at about 205 fps, 1% low 160, 2.0 GB of VRAM, in a simple test scene ([results](TESTING_RESULTS.md)). Numbers marked (J) are still budgets to keep: a real game adds foliage, transparency, physics and code. FSR2 upscaling was slower than native here. Blender figures marked (M) were measured on battery.

## Bottom line

Build to **Profile B, Balanced**, at 1080p and 60 fps, with total video memory below 3 GB. Keep Profile A as the low setting. Use Profile C only for contained scenes, screenshots and pre-rendered cinematics.

## 1. The three profiles

| | A: Lightweight | B: Balanced (default) | C: High quality |
|---|---|---|---|
| **Recommended here?** | Yes, as the low preset | **Yes** | **Only in small scenes at 30 fps or offline** |
| Resolution and rate | 1080p, 60 fps, room for 90+ | 1080p, 60 fps | 1080p, 30 fps, possibly with upscaling |
| Frame budget | 16.7 ms, target 10 | 16.7 ms, target 13 | 33.3 ms, target 27 |
| Models | Low-poly | Medium-poly, detailed heroes | Detailed characters |
| Visible triangles (J) | up to 300 k | up to 1 M | up to 2 M |
| Draw calls (J) | under 500 | under 1,500 | under 2,500 |
| Texture sizes | 512 px to 1K, shared atlases | 1K; 2K for heroes and terrain | 2K; 4K only for one-off close-ups |
| Texture memory (J) | under 0.6 GB | under 1.3 GB | under 1.8 GB |
| Total VRAM (J) | under 1.5 GB | under 3.0 GB | under 3.4 GB |
| Global illumination | Baked lightmaps or ambient only | LightmapGI in fixed levels; half-resolution SDFGI outdoors, optional | SDFGI or VoxelGI plus reflection probes |
| Shadowed lights (J) | Sun, 2 splits | Sun, 2 to 4 splits, plus up to 4 local | Sun, 4 splits, plus up to 8 local |
| Screen effects | None or FXAA | Half-resolution SSAO, glow, light fog, MSAA 2x | Adds SSR and volumetric fog |
| Animated characters near camera (J) | 20 simple | 10 to 20 | 3 to 5 detailed |
| Particles alive (J) | up to 2 k | up to 10 k | up to 30 k, watching overdraw |
| Environment | Small | Medium, chunked, instanced | Small and dense |

**Why C is not the default:** 4 GB of VRAM. Godot's documentation lists a GTX 1050-class GPU as recommended ([requirements][req]) but also says real needs depend on the project. The laptop clears that bar for ordinary scenes, not for high-end ones.

## 2. Budgets for Profile B

### Frame time, 13 ms target (J)

| GPU work | ms | | CPU work (runs in parallel) | ms |
|---|---|---|---|---|
| Shadows | 2.0 | | Gameplay scripts | 2.0 |
| Opaque geometry and lighting | 5.0 | | Animation and IK | 2.5 |
| GI and reflections | 2.0 | | Physics | 2.0 |
| Transparency and particles | 1.5 | | Navigation and AI | 1.5 |
| Post-processing | 1.5 | | Rendering submission | 2.0 |
| Interface | 0.5 | | Reserve | 3.0 |
| Reserve | 0.5 | | | |

### Video memory, 3 GB limit (J)

| Item | Budget |
|---|---|
| Textures | 1.3 GB |
| Render targets and post-processing | 0.4 GB |
| Shadow maps | 0.2 GB |
| Meshes, including skinned copies | 0.5 GB |
| GI data | 0.3 GB |
| Reserve | 0.3 GB |

Arithmetic for planning, using BC7 at one byte per pixel plus one third for mipmaps:

| Texture | Memory each | A three-map PBR set |
|---|---|---|
| 1K | 1.3 MB | 4 MB |
| 2K | 5.3 MB | 16 MB |
| 4K | 21.3 MB | 64 MB |

So 1.3 GB holds roughly 80 sets at 2K or 20 at 4K. That is why 4K sets are not used by default.

### System memory
Game under 4 GB; editor, game and Blender together under 14 GB. Only 6.3 GB was free at audit time with normal background applications, so close game launchers, chat apps and Docker first.

## 3. Asset budgets (J)

| Asset | Triangles | Textures |
|---|---|---|
| Hero character | 15 to 35 k, one or two materials | 2K |
| Common enemy or crowd character | 3 to 10 k, one material | 1K to 2K |
| Weapon in close view | 3 to 8 k | 1K to 2K |
| Medium prop | 0.5 to 3 k | shared 1K atlas |
| Modular building piece | 0.2 to 2 k | shared trim sheet |
| Tree | 3 to 8 k near, LODs, distant card | 1K atlas |
| Character skeleton | 50 to 80 bones; fewer for crowds | n/a |

## 4. Rules, in order of value

1. **Share meshes and materials.** Godot automatically instances identical opaque meshes ([3D optimisation][opt]); use MultiMesh for thousands of copies, split into regions, because one MultiMesh is culled as a whole ([MultiMesh][mm]).
2. **Bake light where the level is fixed.**
3. **Limit shadowed lights** before lowering anything else.
4. **Use automatic mesh LOD and visibility ranges** ([docs][vis]); add occluders indoors.
5. **Stop animating what is far away or unseen.** The engine report found no built-in culling check in the 4.8 animation code, so do this in the game.
6. **Avoid layered transparency** in smoke, foliage and magic effects.
7. **Pool** projectiles and effects.
8. **Prevent shader stutter.** Forward+ uses ubershaders and pipeline precompilation, but some changes at run time still trigger compilation ([docs][pipe]). Show each effect once during loading.
9. **Texture streaming** in 4.8 is experimental and off by default, and its memory budget must be enabled separately ([docs][stream]). Test it; do not depend on it.
10. **Upscale last.** Try 77% scale before removing features.

## 5. Other targets

| Metric | Target | Status |
|---|---|---|
| 1% low frame time | under 22 ms in Profile B | NOT TESTED |
| Level load from the internal SSD | under 10 s | NOT TESTED |
| Visible shader hitch | none over 50 ms after loading | NOT TESTED |
| EEVEE, 1080p | under 5 s per frame | 1.9 s warm in a simple scene (M) |
| Cycles, 1080p, 64 samples | under 20 s per frame with denoising | 6.9 s in a simple scene, no denoiser (M) |
| Blender scene VRAM for GPU rendering | under 3 GB | NOT TESTED |

## 6. How to measure

Run on **mains power**, at 1080p, with other applications closed, after a two-minute warm-up. Record the median and 1% low.

1. Baseline scene: 1 km terrain, 20 animated characters, sun with shadows, SSAO, light fog.
2. Vary one item at a time: GI mode, characters (10, 20, 50), shadowed lights (0, 4, 8), particles (1 k, 10 k, 30 k), render scale (100%, 77%, 67%).
3. Collect data with the editor's profiler and video-memory monitor, `--print-fps`, `--gpu-profile` and `--benchmark-file` ([command line][cli]), plus `nvidia-smi` for power and memory.
4. Confirm that the game runs on the NVIDIA GPU, not the Radeon. This laptop has two.
5. Save results with the commit hash and repeat for each milestone.

**Pass:** 60 fps with VRAM below 3 GB. If ordinary optimisation cannot reach that, build the same scene in Unity URP before committing further.

### Safe reductions, in order
Volumetric fog, SSR, GI resolution, local shadows, shadow distance, particles, render scale, texture size.

## Confidence
High for the VRAM arithmetic and documented engine behaviour. Low to medium for the triangle, draw-call and millisecond budgets until they are measured.

[req]: https://github.com/godotengine/godot-docs/blob/4.8/about/system_requirements.rst
[opt]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/performance/optimizing_3d_performance.rst
[mm]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/performance/using_multimesh.rst
[vis]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/3d/visibility_ranges.rst
[pipe]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/performance/pipeline_compilations.rst
[stream]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/rendering/texture_streaming.rst
[cli]: https://github.com/godotengine/godot-docs/blob/4.8/tutorials/editor/command_line_tutorial.rst
