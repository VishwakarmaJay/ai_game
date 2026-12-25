# Final Technology Stack

Date: 2026-12-24. **Status: approved and installed (Stage A); the Godot benchmark passed on 2026-12-25** ([results](TESTING_RESULTS.md)).

## Bottom line

**Blender 5.3 to Godot 4.8 through GLB files, with FFmpeg for media and Claude Code driving all three from scripts.** Blender and FFmpeg are already installed and were tested. The only essential new application is Godot, a 67 MB download.

Confidence: high for the Blender and FFmpeg half (tested here); medium-high for Godot (documentation and requirements only). The benchmark has since passed.

## Primary stack

| Layer | Selected technology | Reason | Evidence |
|---|---|---|---|
| Engine | **Godot 4.8**, standard build | Exceeds its published recommended hardware; MIT; text files and headless commands suit an AI agent | [Engines](ENGINE_COMPARISON.md) |
| Rendering | Forward+; baked lightmaps for fixed levels, optional half-resolution SDFGI outdoors | Best quality for 4 GB of VRAM | [Performance](PERFORMANCE_STRATEGY.md) |
| Language | **GDScript**; Python for tools | No compiler or SDK needed | [Engines](ENGINE_COMPARISON.md) |
| 3D modelling | **Blender 5.3** (installed) | Procedural modelling, UVs, baking and LODs tested headless | [Blender](BLENDER_PRODUCTION_PIPELINE.md) |
| Character creation | **MPFB 2.0.18** (installed) | Tested: 53 bones, one root, CC0 output | [Blender](BLENDER_PRODUCTION_PIPELINE.md) |
| Rigging | MPFB `game_engine` rig; Rigify plus the tested clean-skeleton script for custom creatures | A stock Rigify export produced 98 root bones | [Blender](BLENDER_PRODUCTION_PIPELINE.md) |
| Animation | Quaternius Universal Animation Library (CC0, already downloaded), retargeted in Blender; Godot `AnimationTree` | Free, safe licence, native blending | [Assets](ASSET_ECOSYSTEM.md), [Combat](ACTION_ANIMATION_COMBAT.md) |
| Physics | Jolt, built into Godot | Default for new 3D projects | [Combat](ACTION_ANIMATION_COMBAT.md) |
| Combat | Own small GDScript system driven by data | No suitable maintained framework found | [Combat](ACTION_ANIMATION_COMBAT.md) |
| Enemy AI | Godot navigation plus **LimboAI 1.9** when enemies are needed | MIT; supports 4.8; behaviour trees and states | [Combat](ACTION_ANIMATION_COMBAT.md) |
| VFX | Godot GPU particles, trails, flipbooks and vertex animation from Blender | Flipbook and vertex-animation export tested | [Blender](BLENDER_PRODUCTION_PIPELINE.md) |
| Shaders | Godot text shaders | Editable and reviewable as text | [Engines](ENGINE_COMPARISON.md) |
| Cinematics | Blender EEVEE; Cycles for chosen shots | 1.9 s and 6.9 s per test frame | [Hardware](HARDWARE_AUDIT.md) |
| Video editing | Blender sequencer plus **FFmpeg 9.1** (installed) | Both tested by script | [Cinematic](CINEMATIC_VIDEO_AUDIO_PIPELINE.md) |
| Audio | FFmpeg now; **Reaper** (paid after trial) or Ardour when real mixing starts; Godot 3D audio in game | Reaper has the best scripting | [Cinematic](CINEMATIC_VIDEO_AUDIO_PIPELINE.md) |
| Version control | Git and Git LFS (installed) | Large binary assets | [Tools](EXISTING_TOOLS_AUDIT.md) |
| Automation | Headless Blender, Godot and FFmpeg command lines | Repeatable and versioned | All |
| Claude Code skills | Five adapted, one written; three more for the first character | Inspected singly, pinned by commit | [Skills](RECOMMENDED_SKILLS.md) |
| MCP | Blender Lab server, repaired. No other at first | Command lines are more reliable for repeatable work | [MCP](MCP_INTEGRATION_REPORT.md) |
| Testing | Godot headless test runner; Blender export validator | No extra framework needed | [Skills](RECOMMENDED_SKILLS.md) |

### Version decision

One report advised Godot 4.7 because add-on support for 4.8 was mixed. Checked directly: LimboAI 1.9.0 **requires** 4.8, Terrain3D 1.1.0 supports it, and Phantom Camera 0.12.1.1 supports 4.6 and later. The laggard, the GUT test framework, is not in this stack. Choose **4.8**, move to 4.8.1 when released, and fall back to 4.7.2 with LimboAI 1.8.1 if a blocking bug appears. Godot 4.8 is only two weeks old, and regressions are being reported against it.

## Alternative stacks

| | Alternative 1: Unity | Alternative 2: Web |
|---|---|---|
| Core | Unity 6.7 LTS, URP, C# | Babylon.js 9 (or Three.js r188 for small work), TypeScript |
| Blender route | FBX for characters | GLB, same as the primary |
| Strengths | Better animation tools, DLSS, asset store, consoles today | Opens from a link; Node already installed |
| Costs | Closed source; about 21 GB; slower iteration; free only below $200,000 | Browser memory and performance limits; downloadable assets; most systems self-written |
| Choose it if | The Godot benchmark fails, or combat animation quality matters most | The browser is the main platform |

**Why the primary suits this laptop better.** The constraints are 4 GB of VRAM, about 20 GB of usable RAM, 145 GB of disk and no compilers. Godot is the lightest on every one. Unity would also run and scores higher when visuals and animation dominate the weighting. The web route gives up performance and storage for reach.

**Why not Unreal:** Epic recommends 32 GB of RAM and 8 GB or more of VRAM. Running it here means switching off the features that justify choosing it.

## Applications

| Group | Items |
|---|---|
| **Essential** | Blender, FFmpeg, Git, Git LFS, Python with uv, VS Code (all present); **Godot 4.8 (missing)** |
| **Optional, when needed** | Reaper or Ardour; Kdenlive for long manual edits; Terrain3D; Phantom Camera; MPFB CC0 asset packs |
| **Do not install** | Unreal, O3DE, Flax; DaVinci Resolve for automation; Natron; ComfyUI and local image or 3D generators; whole skill collections; a second Blender MCP; a Godot MCP before a project exists; Visual Studio, CUDA toolkit |
| **Keep as they are** | Personal skills `trio`, `ponytail`, `i-have-adhd`; Node; JDK; Docker (stopped); ACE-Step (unused) |

**Missing dependencies:** Godot; the Blender Lab add-on; the `BLENDER_PATH` setting. MPFB has no skin, hair or clothing packs installed, so its humans currently export without materials.

## Possible upgrades, by value

| Upgrade | Benefit | Note |
|---|---|---|
| External SSD, 1 TB or more | Backups (none exist now) and render output | Most useful, least disruptive |
| Replace the 8 GB module to reach 32 GB | Editor, game and Blender together | Two slots; firmware reports 64 GB maximum. Confirm the exact module type first |
| AMD graphics driver update | Newer HIP support | Low value. Not needed for the primary stack |
| Desktop GPU with 12 GB or more | Unreal, high-quality profile, local AI | The laptop GPU cannot be upgraded |
| Rented GPU time | Long Cycles sequences | Only for a finished film |

## What could change this decision
1. The Godot benchmark misses 60 fps or 3 GB of VRAM after ordinary optimisation.
2. The game concept, not yet chosen, turns out to be browser-first, mobile-first or console-first in 2027.
3. Crowds of skinned characters become central.
