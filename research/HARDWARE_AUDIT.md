# Hardware Audit

Date: 2026-12-24. Method: read-only system queries plus small benchmarks written to a temporary folder. Nothing was installed or reconfigured.

Status labels: **VERIFIED** (read or measured directly), **PARTIALLY VERIFIED**, **NOT AVAILABLE**, **NOT TESTED**.

> **The laptop was running on battery during all measurements** (`PowerLineStatus: Offline`, GPU power cap reported as 30 W; the driver reports an 85 W maximum). Benchmark times below are therefore conservative. Repeat them on mains power before treating them as limits.

## 1. Actual specifications

| Item | Value | Status |
|---|---|---|
| Machine | Lenovo laptop, model 82SB | VERIFIED |
| OS | Windows 11 Home Single Language, 26H2, build 26300, 64-bit | VERIFIED |
| CPU | AMD Ryzen 7 6800H, x64, 8 cores / 16 threads, 3.2 GHz base, 16 MB L3 | VERIFIED |
| RAM | 24 GB installed (8 + 16 GB DDR5-4800), 19.7 GB usable by Windows (remainder reserved, consistent with the 4 GB integrated-GPU allocation) | VERIFIED |
| RAM free at audit | 6.3 GB, with chat apps, a browser, Riot Client and Steam open | VERIFIED |
| RAM ceiling | 2 slots, firmware reports 64 GB maximum | PARTIALLY VERIFIED (firmware value) |
| Discrete GPU | NVIDIA GeForce RTX 3050 Laptop, **4 GB VRAM**, driver 621.40, Vulkan 1.4, CUDA UMD 13.5 | VERIFIED |
| Integrated GPU | AMD Radeon 680M, 4 GB reserved from system RAM, driver dated 2024-10-18, Vulkan 1.3 | VERIFIED |
| Storage | One 512 GB Micron NVMe SSD, 475 GB formatted, **145 GB free**, healthy | VERIFIED |
| Display | Internal panel about 34 x 19 cm, 1920 x 1080; adapters report 60 and 120 Hz modes | PARTIALLY VERIFIED (panel maximum refresh not read) |
| Network | Wi-Fi 6, 866.7 Mbps link; one download test ran at about 3.2 MB/s before its 15 s cut-off | VERIFIED (single sample) |

## 2. Software and versions

| Software | Version | Status |
|---|---|---|
| Blender | 5.3.0 (built 2026-11-10, Python 3.13) | VERIFIED, ran headless |
| Python | 3.12.10, only `pip` installed; `uv` 0.13.13 | VERIFIED |
| Node.js / npm / pnpm | 26.13.1 / 11.20.0 / 12.23.0 | VERIFIED |
| Git / Git LFS | 2.56.1 / 3.8.1 | VERIFIED |
| FFmpeg | 9.1 full build | VERIFIED, encoded test clips |
| .NET | Desktop runtime 9.0.23 only, **no SDK** | VERIFIED |
| Java | JDK 17.0.12 | VERIFIED |
| VS Code | 1.151.0 | VERIFIED |
| Docker Desktop | 4.100.1, daemon not running | PARTIALLY VERIFIED |
| Claude Code | 2.1.341 | VERIFIED |
| Game engine (Godot, Unity, Unreal, others) | none found | NOT AVAILABLE |
| C++ toolchain, CMake, Rust | none found | NOT AVAILABLE |
| CUDA toolkit, ROCm | none found (the driver's CUDA runtime is present and sufficient for Blender) | NOT AVAILABLE |
| Audio or video editors | only Clipchamp (Store); no Resolve, Kdenlive, Audacity or Reaper | NOT AVAILABLE |
| GitHub CLI | not found | NOT AVAILABLE |

Details and recommendations: [EXISTING_TOOLS_AUDIT.md](EXISTING_TOOLS_AUDIT.md).

## 3. GPU capabilities

- Vulkan 1.4 and DirectX 12 class hardware with ray-tracing and Tensor cores: VERIFIED for Vulkan and OptiX; ray tracing inside a game engine is NOT TESTED.
- Hardware encoders: H.264 and HEVC worked on NVENC and AMF (VERIFIED). AV1 encoding failed on both GPUs (NOT AVAILABLE); software AV1 with SVT-AV1 works (VERIFIED).
- 4 GB of VRAM is the hard ceiling. It is shared by geometry, textures, shadow maps, render targets and acceleration structures.

## 4. Blender capabilities (measured)

Scene: nine subdivided meshes, 566,786 evaluated triangles, nine PBR materials, one area light, 1920 x 1080, factory settings.

| Test | Result (battery) |
|---|---|
| Cycles, OptiX on RTX 3050, 64 samples, no denoiser | **6.9 s** (second render; kernels warm) |
| Cycles, CPU, 64 samples | **31.1 s** (first render) |
| EEVEE, Vulkan backend | 5.3 s first, 4.2 s second, **1.9 s** third (shader compilation warm-up) |
| Export GLB / FBX | 4.8 s / 0.6 s |
| Cycles on Radeon 680M (HIP) | device listed, but Blender warns "HIP driver version is too old"; NOT TESTED |

Build features present: FBX, glTF, USD, Alembic, OpenVDB, fluid simulation, Bullet, OpenSubdiv, OpenColorIO, OpenTimelineIO. Rigify and the MPFB human generator are installed.

Not tested: sculpting at high polygon counts, viewport frame rate, large simulations. These need an interactive session.

## 5. Storage analysis

145 GB free of 475 GB on a single drive. Several commercial games are installed and are the obvious space to reclaim if required (sizes NOT TESTED: folder scan timed out). A Godot and Blender pipeline needs little; an Unreal installation with its derived-data cache would take a large part of what is left. Reserve at least 50 GB free for swap, caches and render output. There is no second drive, so **no local backup target exists**.

## 6. Development environment status

Ready for web and Python work. Not ready for native C++, C# or Rust engine work: no compiler or SDK. Godot with GDScript needs none of these.

## 7. Bottlenecks, in order

1. **VRAM: 4 GB.** Limits texture resolution, Lumen/Nanite-class features, Cycles scene size and local AI models.
2. **Available RAM.** 19.7 GB usable, and only 6.3 GB free with normal background apps.
3. **Laptop power and heat.** The GPU cap was 30 W on battery against an 85 W maximum.
4. **Storage.** One drive, 145 GB free.
5. CPU is not a bottleneck.

## 8. Performance limitations

- Keep a game's total VRAM use below about 3 GB at 1080p so the desktop and driver have headroom (engineering judgement).
- Heavy ray tracing at 1080p is not a sound baseline; treat it as experimental.
- Final Cycles frames must fit in 4 GB or fall back to slower shared memory or CPU.

## 9. Supported pipelines

| Pipeline | Verdict |
|---|---|
| Blender to Godot, stylised or semi-realistic 3D | Good fit; Godot itself NOT TESTED |
| Blender to Three.js/Babylon.js | Good fit; toolchain already present |
| Unity URP | Feasible; NOT TESTED |
| Unreal Engine 5 with Lumen/Nanite | Poor fit for comfortable development; NOT TESTED |
| EEVEE cinematics at 1080p | Good fit |
| Cycles cinematics at 1080p | Feasible for short shots |

## 10. Recommended graphical quality levels

- **Default target:** 1080p, 60 fps, stylised or semi-realistic PBR, mostly 1K textures with 2K hero assets, baked or low-cost global illumination.
- **Ceiling:** one or two detailed hero characters in a small, well-optimised scene at 30 to 60 fps.
- **Not realistic:** photoreal open worlds, 4K texture sets throughout, real-time path tracing.

## Questions answered

| Question | Answer | Basis |
|---|---|---|
| What development is realistic? | Small to medium 3D games: action, exploration, survival, sandbox; any 2D game | Hardware; engine NOT TESTED |
| Blender sculpting and rendering? | Rendering yes (measured). Sculpting of moderate density expected; prefer Multires and decimation | PARTIALLY VERIFIED |
| Realistic characters? | Semi-realistic yes, a few on screen; film-quality skin and hair in real time no | Judgement |
| Complex animation and particles? | Skeletal animation yes; moderate GPU particles yes; large fluid simulations should be baked | NOT TESTED |
| Large environments? | Stylised, streamed and instanced yes; dense photoreal no | Judgement |
| Unreal comfortably? | No. See the engine comparison for Epic's published requirements | NOT TESTED |
| Unity, Godot or Three.js? | Godot is the most practical default; Three.js for browser delivery | See [ENGINE_COMPARISON.md](ENGINE_COMPARISON.md) |
| Cinematic rendering level? | 1080p EEVEE comfortably; Cycles with denoising for selected shots | Measured |
| Local or cloud? | Local for everything except long Cycles sequences and large AI models | Judgement |

### Render-time arithmetic

At the measured 6.9 s per frame, a 10-second shot at 24 fps (240 frames) takes about 28 minutes in Cycles; at 1.9 s it takes about 8 minutes in EEVEE. Real scenes will be heavier than the test scene.

## Confidence

High for specifications and measured numbers. Medium for the fit judgements until an engine has been profiled on this machine.
