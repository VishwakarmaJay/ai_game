# Testing Results

Stage A: 2026-12-24. Stage C: 2026-12-25. Stage B: 2026-12-25.

**Verdict: Godot passes. Keep it.** The balanced scene runs at about 205 fps with a 1% low of 160 at 1080p, using 2.0 GB of VRAM. The limits were 60 fps and 3 GB.

# Stage C

## Benchmark

`python tests/benchmark/run.py`. Mains power, Windows "Balanced" plan, driver 621.40, RTX 3050 confirmed in use, 1920x1080 full screen, V-Sync off. Each row covers the same 5-second camera circle after 2 seconds of settling. VRAM is Godot's own count; `nvidia-smi` shows about 0.4 to 0.5 GB more.

Scene: 1 km terrain, 1,500 rocks with 160 materials (about 1.25 GB of 2K textures), 20 animated MPFB humans, sun with 4 shadow splits, SSAO, light fog, MSAA 2x.

| Variant | FPS (median) | 1% low | Median ms | VRAM MB | Draw calls | Triangles |
|---|---|---|---|---|---|---|
| Baseline, run 1 / run 2 | 334 / 329 | 64 / 230 | 3.0 / 3.0 | 1,545 | 939 | 1.0 M |
| 10 characters | 343 | 268 | 2.9 | 1,545 | 914 | 0.9 M |
| 50 characters | 300 | 234 | 3.3 | 1,545 | 1,015 | 1.2 M |
| 4 shadowed lights | 241 | 197 | 4.2 | 1,589 | 1,166 | 1.6 M |
| 8 shadowed lights | 204 | 167 | 4.9 | 1,596 | 1,375 | 2.2 M |
| 1,000 particles | 337 | 269 | 3.0 | 1,596 | 939 | 1.0 M |
| 10,000 particles | 332 | 267 | 3.0 | 1,598 | 939 | 1.1 M |
| 30,000 particles | 313 | 255 | 3.2 | 1,551 | 940 | 1.2 M |
| FSR2 at 77% | 221 | 195 | 4.5 | 1,604 | 959 | 1.0 M |
| FSR2 at 67% | 247 | 162 | 4.0 | 1,577 | 959 | 1.0 M |
| SDFGI, half resolution | 237 | 87 | 4.2 | 1,949 | 938 | 1.0 M |
| **Profile A** | 448 | 336 | 2.2 | 1,464 | 788 | 0.9 M |
| **Profile B, balanced** | **203** | **162** | **4.9** | **1,630** | 1,166 | 2.1 M |
| **Profile C, high** | 121 | 56 | 8.3 | 2,074 | 1,377 | 5.3 M |

**Heat:** Profile B for 3 minutes at full load stayed at 205 to 209 fps. The GPU levelled at 71 C and 60 W, 2,037 MB in `nvidia-smi`. Peak for Profile C was 2,588 MB.

What this means:
- **FSR2 makes this scene slower than native.** Its fixed cost outweighs the saving at these frame times. Do not turn it on by default.
- Shadowed lights cost most among the ordinary features; characters and particles are cheap.
- Profile C averages well but has slow frames (1% low 56 fps), mostly from SDFGI.
- One 177 ms hitch occurred in the first run. It was not traced; first-use pipeline compilation is the likely cause. Plan a loading-screen warm-up.

**Read these numbers as an upper limit.** The scene has no foliage, transparent layers, complex shaders, physics, AI or game code. Particles are small. A real game will be much slower. The result shows headroom, not a promise.

## Other tests

| Test | Result |
|---|---|
| Walk clip, Rigify to MPFB human to Godot | Pass. 18 assertions in `tests/bridge/run.py`: name, looping, one root, thigh turns about 1 rad. Seen walking in frames. Rotation only: no hip bob or foot locking |
| Particle effect | Pass. Visible in captured frames |
| Video and audio | Pass. Godot Movie Maker to 152 frames plus WAV, then MP4 at 1080p30, H.264 (NVENC), BT.709, AAC, **-14.0 LUFS**, peak -9.9 dB. The sound was a synthetic tone, and FFmpeg reported "dynamic" normalisation when measuring |
| `researcher` agent | Pass. Terrain3D 1.1.0 supports Godot 4.5 to 4.8; checked against the GitHub API |
| `blender-artist` agent | Pass. Barrel of 1,344 triangles, exactly 0.6 x 0.9 m, one collider; validated and imported into Godot independently. Weak points: stave grooves are not visible, bottom edge looks faceted, and it skipped the Godot import step |
| `qa-performance` agent | Pass, partly. It found all four planted faults (2x scale, floating, no UVs, misspelt collision suffix) by reading the file. It could not run Blender or Godot: see below |

Agents ran on Sonnet, one task each, costing about $0.10 to $0.32 apiece. One task each is a smoke test, not proof of reliability.

**Permission limit:** in unattended runs, commands that start with a quoted path such as `"$BLENDER_EXE"` were refused by the allow list used here. In a normal session Claude Code asks instead. `run_in_blender.py` was accepted.

**Fixed during testing:** the retargeted clip arrived as `Walk_001` because the source clip still held its name.

# Stage B: Blender live link

| Check | Result |
|---|---|
| Add-on | Blender Lab `mcp` 1.0.3 (GPL-3.0-or-later, 18 KB), installed through Blender's own extension client. SHA-256 `a7a9da81...` matches the index. All code read first in a separate profile; installed files identical |
| Network | Listens on 127.0.0.1:9876 only. No outgoing connections in the code |
| Read scene, run Python, window screenshot | Pass, on a copy of the barrel |
| Background tools (`_for_cli`) | Pass, after adding Blender to the user `PATH` and restarting the Claude app. `BLENDER_PATH` alone did not work: the connector does not receive it |
| Asset bridge afterwards | Pass |

**Security:** the server starts with Blender, has no password, and runs any Python it is sent. Any program on this laptop can use it while Blender is open. To stop that, clear Auto Start in the add-on's preferences and start it only when needed.

# Stage A

## Passed

| Check | Evidence |
|---|---|
| Godot 4.8 download | SHA-512 matches the published file; `4.8.stable.official.6b1d9928d` |
| Forward+ on the NVIDIA GPU | Vulkan 1.4.357 on the RTX 3050; captured frame inspected: crate and human upright, lit, same ground level, human facing the camera |
| Asset bridge, `python tests/bridge/run.py` | All steps pass: size, origin, convex collider, material, one skeleton root, facing, looping clip |
| The Godot test can fail | A deliberate failure returns exit code 1 |
| `validate_glb.py` rejects faults | Unapplied scale, no UVs, no material, too many triangles, stock Rigify export (160 bones, 98 roots) |
| `clean_skeleton.py` | 1 root, no measurable bake drift |
| `blender-core`, `blender-asset-qa`, `blender-export-pipelines` | Runner, `qa_check`, `review_shots`, `export_asset`, `check_export` all ran; bad mesh rejected |
| `godot-3d-essentials` | `check_3d_scene.gd` passes the good scene, rejects one with no camera |
| `godot-gdscript-headless-testing` | Its runner pattern is used by the bridge test |
| Discovery | Skills pass `claude plugin validate`; a new Claude Code session lists all 6 skills and 3 agents |

## Failed first, then fixed

| Fault | Cause and fix |
|---|---|
| Godot import error on `.blend` files | Godot tried to import the sources. Set `filesystem/import/blender/enabled=false` |
| Clip `Swing-loop` not found | Godot strips `-loop`. The contract was wrong and is corrected |
| "Hand does not move" | Faulty test: Rigify hands use IK and stay planted. It now measures the spine against the authored angle |

## Known limits

- A cleaned full Rigify human has **161 bones**, over the 80-bone limit. Use the MPFB `game_engine` skeleton, or remove face bones first.
- `check_export --require materials` also rejects collision meshes without a material. Use `validate_glb.py` for files with collision.
- `review_shots --mode material` drew the untextured crate grey: it uses Workbench, not the real shader.

## Not tested

- Whether each skill improves Claude's results compared with not having it.
- Performance on battery, in a real game level, or in an exported build.
