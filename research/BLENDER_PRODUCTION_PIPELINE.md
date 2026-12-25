# Blender Production Pipeline

Date: 2026-12-24. Blender 5.3.0 (build 02f0899d78e3), Rigify (bundled), MPFB 2.0.18, on the laptop in [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md) (RTX 3050 4 GB, 19.7 GB usable RAM).

Evidence labels: **TESTED** = I ran it headless here and checked the output file. **READ** = official documentation or release notes. **JUDGEMENT** = my engineering opinion. No game engine is installed, so nothing below was loaded into Godot, Unity, Unreal or Three.js; GLB checks were made by re-importing into Blender and by parsing the file.

## Bottom line

1. **Blender 5.3 to GLB can be driven almost entirely by scripts on this laptop.** Props, UVs, bakes, LODs, a rigged human, a Rigify rig, retargeting, flipbooks, vertex animation textures and a rendered shot all worked headless, each in under 40 seconds. (High confidence, TESTED.)
2. **Do not export a stock Rigify rig straight to an engine.** Its "deform bones only" GLB had **98 root bones** and no connected limbs-to-spine hierarchy. Rebuild a single-root skeleton first; a 1.5-second script does it with 0.001 mm error (section 11.3). (High, TESTED.)
3. **For humanoid game characters start with MPFB and its `game_engine` rig** (53 bones, Unreal-style names, one root). Exported models are CC0. Avoid MB-Lab: its generated characters inherit AGPL. (High.)
4. **Use GLB for Godot and Three.js, FBX for Unity and Unreal characters.** (Medium-high, READ.)
5. **Four exporter defaults lose data without an error:** Geometry Nodes instances are dropped, "apply modifiers" deletes shape keys, FBX drops shape keys on meshes with a modifier, and object animation is split into one clip per object. Run a validator on every export. (High, TESTED.)
6. **Most tutorials older than Blender 5.0 contain broken Python.** Section 10 lists the traps, checked on this build.
7. **What cannot be automated reliably:** good topology on faces and hands, appealing sculpts, polished acting, final skin-weight quality. Automation produces a usable base and removes repetition; a person must judge the result.

Consider the corrective release **5.3.1** (8 December 2026, 67 fixes, including an FBX re-import fix) [1].

---

## 1. Default pipeline

| Stage | Tool | Output rule |
|---|---|---|
| Blockout | Blender primitives, Geometry Nodes | 1 unit = 1 m, applied scale |
| High poly | Multires sculpt or modifiers | Keep under a few million triangles |
| Low poly | Hand retopology for faces; QuadriFlow or Decimate for props | Budget set before starting |
| UV | Smart Project for props, hand seams for characters | One 0 to 1 set, plus UV2 if lightmapped |
| Bake | Cycles on OptiX | Normal (OpenGL +Y), AO, roughness, base colour |
| Pack | Script | One ORM texture: red AO, green roughness, blue metallic |
| Rig | MPFB `game_engine`, or Rigify plus clean export skeleton | One root, at most 4 influences |
| Animate | Actions with slots, one action per clip | 30 fps, clip name = action name |
| Export | GLB | Clean file from a script, never by hand |
| Check | `validate.py`, then Khronos glTF Validator | Fail the build on errors |

**4 GB budget (JUDGEMENT).** An uncompressed 2048 x 2048 RGBA texture is about 22 MB with mipmaps; 4096 is about 89 MB. A three-map 2K material is therefore about 67 MB uncompressed in VRAM, or roughly 16 MB with block compression at 8 bits per pixel. File compression (PNG, WebP) does not reduce VRAM; engine block compression (BC7, KTX2/Basis) does.

---

## 2. Modelling

| Area | Recommended workflow | Tools | Game-export pitfalls | 4 GB suitability |
|---|---|---|---|---|
| Hard surface | Boolean blockout, bevel modifier, weighted normals, then bake or use mid-poly with bevels | Built-in Boolean (Float, Exact, Manifold), Bevel, Weighted Normal; Loop Tools now built in [2] | N-gons triangulate differently per tool: triangulate before baking and exporting. Unapplied or negative scale breaks normals and physics | Excellent |
| Organic | Sculpt, retopologise, bake | Multires, Voxel Remesh, Dyntopo | Never export the sculpt | Good at moderate density |
| Character | Start from MPFB base mesh, sculpt changes, keep topology | MPFB, Multires | Changing vertex order loses rig weights and targets | Good; one hero at a time |
| Environment | Modular kit plus instanced scatter plus a few hero pieces | Collections, asset browser, Geometry Nodes | One giant mesh cannot be culled; overlapping modules flicker | Good if instanced |
| Sculpting | Voxel remesh for form, Multires for detail | 5.3 shows textures on Multires meshes [3] | Fine detail belongs in normal maps | Limit is mostly RAM. Interactive density was not tested |
| Retopology | By hand for deforming meshes | Snap to face, Shrinkwrap; QuadriFlow for props; Instant Meshes (BSD-style, last push 2022); QRemeshify (GPL-3.0, last push 2024) | Auto-remeshers do not place edge loops at joints, eyes or mouth | Excellent |
| Geometry Nodes | Generators with exposed inputs, realised at export | Built-in | **Instances vanish from GLB by default (TESTED, section 6.1)** | Excellent |
| Procedural | Python for exact, repeatable parts; Geometry Nodes for artist-tuned parts | bmesh, Geometry Nodes | Record the seed and version | Excellent |
| Modular construction | Fixed grid (for example 2 m), pivots at a corner, trim sheet shared by the kit | Snapping, asset browser | Off-grid pivots, seams from differing vertex normals, no collision mesh | Best choice for this machine |

**TESTED:** an 81,920-triangle displaced rock became 1,430 pure quads with QuadriFlow in 1.1 s (after decimation), then three LODs of 2,860, 1,430 and 572 triangles. Good enough for a prop, not evidence for characters.

**Suggested triangle budgets (JUDGEMENT):** small prop 100 to 1,500; hero prop 3,000 to 10,000; modular wall 50 to 1,000; hero character 15,000 to 35,000; crowd character 3,000 to 10,000.

---

## 3. Texturing

| Topic | Recommendation | Pitfall |
|---|---|---|
| UV | Hand seams on characters; `uv.smart_project` for props | Island margin must survive mipmaps: 8 to 16 px at 2K |
| PBR | Metallic-roughness with Principled BSDF only | Only image textures or constants export. Procedural nodes must be baked |
| Painting | Blender Texture Paint for simple masks; Material Maker (MIT, active) for procedural materials | Ucupaint and ArmorPaint were not evaluated here |
| Normal maps | Tangent space, **+Y (OpenGL)** for glTF, Godot, Unity, Three.js; flip green for Unreal | Set colour space to Non-Color |
| Roughness, metallic, AO | Pack as ORM. Connect AO through a node group named `glTF Material Output` with an `Occlusion` input [4] | Metallic should be close to 0 or 1 |
| Displacement | Bake to normals, or use real geometry | Core glTF has no displacement slot; tessellation is costly on this GPU |
| Atlases | One atlas or trim sheet per kit | Tiling textures cannot sit in an ordinary atlas |
| Optimisation | 1K default, 2K hero, half-size ORM where unnoticed | 4K sets throughout do not fit 4 GB |

**TESTED bake.** Four 2048 maps (normal, AO, roughness, base colour) from the 81,920-triangle rock, 16 samples: **18.7 s on CPU, 6.1 s on RTX 3050 with OptiX** (the GPU run came second and includes kernel loading). ORM packing with NumPy and export produced a GLB that references one image for both occlusion and metallic-roughness. The GLB was 5.4 MB with PNG and 0.45 MB with WebP quality 85.

WebP uses the `EXT_texture_webp` extension, so confirm support in the chosen engine. Blender 5.3 can also write KTX2 (`KHR_texture_basisu`) [5]; not tested.

Bakes that come out empty usually have the wrong active image node, a cage that is too small, or the wrong selection order (high poly selected, low poly active).

---

## 4. Characters

### 4.1 Generators and licence of output

| Tool | State on 2026-12-24 | Licence of what you generate | Verdict |
|---|---|---|---|
| **MPFB 2.0.18** | Active (push 2026-12-20); installed | Code GPL. Core assets CC0 [6]. Asset packs are CC0 **or CC-BY** depending on pack [7] | **Default** |
| MakeHuman | Little activity (push 2024-08-19) | Exports CC0; official FAQ allows selling models [8]. Code AGPL | Use MPFB instead |
| **MB-Lab** | Archived; final version 1.8.1 | Its licence file puts the database under AGPL-3.0 and says generated models default to **AGPL-3.0** [9] | **Avoid for closed games** |
| CharMorph | Active (push 2026-11-16), no tagged releases seen | Repository contains both GPL and AGPL texts; uses MB-Lab base meshes and a separate data repository [10] | Check each character's licence first |
| MetaHuman | Commercial, free under a revenue threshold | Search results from Epic's licence page and trade press say other engines are allowed [11]; the licence text needed a login and **could not be verified** | Too heavy here, and not open source |
| Character Creator, Daz, VRoid | Proprietary | Current terms **could not be verified** | Only with a licence review |

Character Creator alternatives that are open source reduce to **MPFB plus your own sculpting and clothing**. Nothing open source matches Character Creator's wardrobe and hair library.

**MPFB ships without skins, hair, clothes or face units.** On this machine all four counts were zero (TESTED). They come from separate asset packs. The CC0 packs include System assets, Skins 01 to 03, Hair 01, Visemes 01 and 02, and **Faceunits 01 (ARKit-style)** [7]. Packs such as Hair 02 and 03 or Shirts 02 and 03 are CC-BY and require credit.

### 4.2 Craft

| Topic | Recommendation |
|---|---|
| Anatomy | Take proportions from MPFB sliders, correct against reference. Test shoulders, elbows, hips and knees in extreme poses before texturing |
| Facial topology | Closed loops round eyes and mouth, a loop from nose to chin. Keep the MPFB face rather than auto-remeshing it |
| Clothing | Model over the body or use MPFB clothes; transfer weights from the body; delete hidden skin. Cloth simulation is for authoring folds, not runtime |
| Hair | Hair cards or solid stylised meshes for engines. Hair curves are render-only unless converted. Limit overlapping transparency: it is expensive on this GPU |
| Skin | Engine: base colour, normal, roughness, optional thickness. Render: subsurface scattering in Cycles or EEVEE. MPFB's layered skin must be baked |

**TESTED:** MPFB human created, fitted to `game_engine` rig, helpers removed, exported: 26,756 triangles, 53 bones, 1.71 m, no unweighted vertices. An LOD at 9,364 triangles kept its weights. Some vertices had **8 influences**; the exporter kept the strongest 4 and printed a warning. The whole script took 9.4 s including a preview render. The file has no material until a skin pack is installed.

---

## 5. Rigging

### 5.1 Choice of rig

| Need | Choice |
|---|---|
| Humanoid with library or mocap animation | MPFB `game_engine` skeleton |
| Humanoid animated by hand in Blender | Rigify controls driving a clean export skeleton |
| Creatures, vehicles | Rigify modules or a small custom rig |
| Quick test of a mesh | Mesh2Motion (code MIT, animations CC0, GLB in and out) [12] |
| Rigify made for games | GameRig (GPL, single deform hierarchy). Its README says 4.5 LTS and 5.0; **5.3 untested by the author** [13] |

**Auto-weights.** `ARMATURE_AUTO` ran headless in 0.15 s on 5,240 vertices with none left unweighted (TESTED). That shows it runs, not that the deformation is good.

**IK and FK.** Animate with both; **bake to the deform skeleton for export**. Constraints and IK do not travel in glTF or FBX. Runtime foot or look-at IK belongs in the engine.

**Faces.** Engine-friendly options are ARKit-style shape keys (easy to drive, costs memory per vertex) or a small bone face. The full Rigify face adds many deform bones, so remove it for background characters.

### 5.2 What Rigify exports (TESTED)

| Export of the same character | Bones | Root bones | Leg motion preserved | Size |
|---|---|---|---|---|
| Metarig | 159 | - | - | - |
| Generated rig, all bones, GLB | 706 | not counted | not checked | 707 KB |
| Deform bones only, GLB | 160 | **98** | yes | 232 KB |
| Deform bones only, FBX | 278 | 2 | yes | 1,860 KB |
| **Rebuilt skeleton, GLB** | **161** | **1** | yes, 0.001 mm error | 239 KB |

With many roots, animation still plays, but humanoid retargeting, ragdolls, look-at IK and bone masks depend on a connected chain. The FBX variant keeps helper bones as parents, which is why it has more bones.

MPFB also has a Rigify route: `rigify.human_toes` generated a 1,090-bone rig in about 1 s. Calling only the generate operator left the mesh bound to the metarig names (20 of 209 deform bones matched). MPFB's own helper `RigifyHelpers.adjust_children_for_rigify` fixed it (207 of 209; the two left were eye irises).

### 5.3 Format by engine

| Engine | Use | Basis and limits |
|---|---|---|
| **Godot** | **GLB** | Docs recommend glTF 2.0; FBX goes through ufbx since 4.3; `.blend` import needs Blender installed. With shape keys, enable "Export Deformation Bones Only" [14] |
| **Three.js** | **GLB** | Manual recommends glTF; Draco and KTX2 need their loaders set first [15] |
| **Unity** | **FBX** for characters | Unity 6 manual recommends `.fbx`; glTF is not on its built-in list [16]. The glTFast package adds it. Humanoid setup from glTF **could not be verified** |
| **Unreal** | **FBX** for characters, GLB acceptable for props | User reports, not Epic documentation: glTF import limited to 4 influences, and skinned meshes split in 5.8 [17] |

### 5.4 Retargeting and skeleton compatibility

- Matching bone names is not enough. Rest pose and bone roll must match, or be compensated.
- Godot's importer has BoneMap, `SkeletonProfileHumanoid` and a rest fixer. It expects a T-pose; MPFB is closer to an A-pose, so expect to use *Fix Silhouette* [18].
- **TESTED:** a 32-line script copied a walk from the Rigify-derived skeleton to the MPFB skeleton using rest-relative rotations: 31 frames in 1.4 s. Front-to-back foot travel was 0.70 m against 0.83 m on the source, consistent with different leg lengths. I viewed four frames and they were correct in stride. It copies rotation only: no hip translation, foot locking or finger mapping.

---

## 6. Export behaviour that loses data (all TESTED)

### 6.1 Results

| Case | Result | Fix |
|---|---|---|
| Geometry Nodes scatter, 400 instances, `export_apply=True` | GLB held only the ground, 200 triangles. **No error** | `export_gn_mesh=True` (401 nodes, shared mesh), add `export_gpu_instances=True` for `EXT_mesh_gpu_instancing` (2 nodes, 23 KB), or Realize Instances |
| Shape key plus Subdivision, `export_apply=True` | **0 morph targets**, yet the shape-key animation was still written | Apply modifiers first, or export with `export_apply=False` |
| Same object to FBX | 0 shape keys after re-import | Same |
| 27 animated objects, mode `SCENE`, defaults | 27 clips; after re-import only one object moved | `export_anim_scene_split_object=False` gives one clip |
| `bpy.ops.rigidbody.bake_to_keyframes` headless | Fails inside its keyframe operator | Step frames and key the matrices (section 11.5) |
| Rigify enabled with `default_set=False` | Registration fails; generation reports a missing `make_custom_pivot` | `addon_utils.enable("rigify", default_set=True)`; this does not save preferences |
| New clip at 24 fps scene rate | Times convert correctly but land on fractional frames | Set `scene.render.fps` before import and export |

### 6.2 Standing export rules

Apply scale. Triangulate. One material per surface type. Name actions as you want the clips named. Export to a new file from a script. Do not include cameras or lights. Leave the exporter axis settings at their defaults; never compensate by rotating the model.

---

## 7. Animation

**Clip specification.** 30 fps. Loops share first and last pose. Locomotion is authored in place or with root motion, chosen once for the whole project. One naming scheme: `Loco_Walk_F`, `Atk_Light_01`.

| Clip | Typical length (JUDGEMENT) | Key points | Loop |
|---|---|---|---|
| Idle | 2 to 6 s | Breathing, weight shift, no popping | Yes |
| Walk | 0.9 to 1.2 s | Contact, down, passing, up; measure stride to set speed | Yes |
| Run | 0.6 to 0.8 s | Flight phase, forward lean | Yes |
| Sprint | 0.45 to 0.6 s | Longer stride, stronger arms | Yes |
| Jump | 0.1 to 0.3 s anticipation | Keep anticipation short for responsiveness | No |
| Fall | 0.5 to 1 s | Loop, additive sway | Yes |
| Land | 0.2 to 0.5 s | Light and heavy versions, cancellable | No |
| Climb | 0.8 to 1.2 s per cycle | Hands and feet on fixed spacing; runtime IK for uneven walls | Yes |
| Dodge | 0.4 to 0.8 s | Root motion or code-driven, invulnerability event | No |
| Attack | 0.4 to 1.2 s | Anticipation, contact, recovery; events for hit window | No |
| Block | 0.15 s in, then hold | Upper-body layer | Hold |
| Parry | 0.2 to 0.4 s | Event window, readable silhouette | No |
| Hit reaction | 0.2 to 0.6 s | Four directions, additive for small hits | No |
| Death | 1 to 3 s | End pose usable as ragdoll start | No |

**Sources of motion**

| Method | Verdict |
|---|---|
| CC0 libraries (Quaternius Universal Animation Library, KayKit, Mesh2Motion) | Start here; see [ASSET_ECOSYSTEM.md](ASSET_ECOSYSTEM.md) |
| Mixamo | Good for prototypes; raw files must not go in a public repository |
| 100STYLE mocap | CC BY 4.0, 60 fps BVH; the best open locomotion set found |
| Hand animation | Best for attacks and personality; the slowest |
| Video mocap (FreeMoCap, AGPL code, active) | Cheap; expect foot sliding and noisy hands. Not tested |
| Procedural | Code for breathing, look-at, recoil, simple creatures. A sine-wave walk (TESTED) proves the export, not quality |

**Locomotion blending.** Build a speed blend (idle, walk, run) with matched foot phase, then a 2D directional blend. Blender supplies clips; the blend tree lives in the engine.

**Motion matching.** It needs a large, clean, root-motion data set and careful tuning. A Godot plugin exists (274 stars, push 2026-11-10); its README targets Godot 4.4, requires root motion and a foot-level root bone, and the repository reports MIT [19]. For one developer, begin with blend trees. LAFAN1, the set most demonstrations use, is **CC BY-NC-ND** and cannot ship in a commercial game.

**4 GB suitability.** Animation costs CPU and RAM, not VRAM.

---

## 8. Visual effects

"To engine" states what leaves Blender.

| Effect | Best method | To engine? |
|---|---|---|
| Particles | Engine particle system; Blender supplies meshes and textures | Meshes and flipbooks. Blender particle systems do **not** export |
| Geometry Nodes effects | Animate, then bake | Mesh, or vertex animation texture (VAT). The node graph does not export |
| Shader effects | Rebuild in the engine | Only textures: noise, gradients, flow maps |
| Fire | Simulate small, render flipbook | Flipbook 4x4 to 8x8, plus light flicker in engine |
| Smoke | Same, with soft-particle shader | Flipbook. OpenVDB is render-only for this pipeline |
| Magic | Meshes with scrolling textures, plus particles | Mesh and textures |
| Lightning | Several jagged strip meshes swapped quickly | Mesh, or engine-generated |
| Beams | Stretched cylinder or crossed quads, scrolling texture | Mesh and texture |
| Weapon trails | Engine trail along two weapon bones | Only the gradient texture and bone names |
| Impacts | Flipbook, debris meshes, decal | All three |
| Destruction | Pre-fracture, simulate, key the pieces | GLB object animation, or one bone per piece; or engine physics on the pieces |
| Fluid | Simulate for film; for games use a shader | Render-only, or VAT or Alembic for short hero shots |
| Cloth | Simulate, then bake to shape keys, bones or VAT | Prefer bones; Alembic files grow fast |
| Hair | Cards or bones | Simulated strands are render-only |
| Rigid bodies | Bake to keyframes | GLB clip (TESTED) |

**Alembic.** Unity and Unreal can take it through packages or importers; I found no Godot or Three.js route in the sources I read (**could not be verified**). Treat it as a Blender-to-Blender and cinematic format.

**TESTED results**

- **Flipbook:** 16 EEVEE frames at 128 px, assembled into a 512 px sheet with alpha, 5.2 s. The first version clipped to flat yellow: keep emission near 1 or render linear EXR for fire.
- **VAT:** 642 vertices by 16 frames as an EXR of offsets, 121 KB, read back with zero error. `Image.save()` wrote 32-bit float, not 16-bit. The matching engine shader is not written. The mesh needs constant topology and one UV column per vertex. Alembic of the same clip was 899 KB.
- **Gas simulation:** domain resolution 48, 20 frames, baked headless in about 4 s to 20 VDB files. Interactive or high-resolution simulation was not tested; memory rises roughly with the cube of resolution.
- **Rigid bodies:** 27 pieces over 60 frames, exported as one 98 KB clip and re-imported with the same drop height.

---

## 9. Cinematics

| Topic | Recommendation |
|---|---|
| Storyboards | Grease Pencil drawings in the Video Sequencer; lock timing before animating |
| Camera rigs | Camera parented to a dolly Empty, plus Track To target. Keep animation on few channels |
| Camera animation | Fewer keys, eased; add slight noise only for handheld shots |
| Tracking (matchmove) | Built-in motion tracking for live-action plates. Not tested |
| Depth of field | Focus on an Empty or object; f/2 to f/4 at character scale |
| Lighting | One motivated key, soft fill, rim. Area lights and an HDRI |
| Composition and staging | Clear silhouette, one idea per shot, respect the 180-degree line |
| Motion graphics | Text objects, Geometry Nodes, simple shaders |
| Rendering | **EEVEE by default**, Cycles for hero shots with OptiX and denoising. Image sequence for finals, not video, so a crash costs one frame |
| Grading | AgX view, compositor node group for grading, FFmpeg for encoding |

**TESTED:** a 40-frame 640 x 360 EEVEE shot with a moving tracked camera, depth of field, AgX and a compositor Glare group was rendered directly to H.264 in 17.9 s, about 0.36 s per frame once running.

**4 GB suitability:** EEVEE at 1080p is comfortable (1.9 s per frame in the audit scene). For Cycles use Simplify to cap texture size, instancing and persistent data. When VRAM runs out, a render becomes slow or fails.

**In-engine cinematics:** a glTF file carries camera and transform animation, but not depth of field, compositor effects or most light settings.

---

## 10. Traps in Blender 5.x against older tutorials

Each row marked T was run on this build; R was read in the official release-note source.

| Old | What happens now | Use | Basis |
|---|---|---|---|
| `action.fcurves`, `action.groups` | AttributeError | `anim_utils.action_ensure_channelbag_for_slot(action, slot).fcurves` | T, [20] |
| Assigning only `animation_data.action` in scripts | May leave no slot bound | Also set `animation_data.action_slot` | Judgement; setting it explicitly was tested |
| `'BLENDER_EEVEE_NEXT'` | TypeError | `'BLENDER_EEVEE'` | T, [20] |
| `scene.node_tree` for compositing | AttributeError | `scene.compositing_node_group` with a **Group Output** node; the Composite node is gone | T, [20][21] |
| `file_format = 'FFMPEG'` | TypeError | Set `image_settings.media_type = 'VIDEO'` first | T, [20] |
| `modifier["Socket_2"] = x` on Geometry Nodes | TypeError | `modifier.properties.inputs.Socket_2.value = x` (5.2 and later) | T, [22] |
| `node_group.inputs.new` | AttributeError | `node_group.interface.new_socket(...)` | T |
| Boolean solver `'FAST'` | TypeError | `'FLOAT'`, `'EXACT'` or `'MANIFOLD'` | T, [20] |
| `mesh.use_auto_smooth`, `calc_normals()` | AttributeError | Shade Auto Smooth; normals are automatic | T |
| Passing a context dictionary to an operator | ValueError | `with bpy.context.temp_override(...)` | T |
| `export_scene.obj` | Not found | `wm.obj_export` | T (old name fails) |
| Collada | Removed | glTF or FBX | T, [23] |
| `sequence_editor.sequences` | AttributeError | `sequence_editor.strips` | T |
| Strip `frame_start`, `frame_final_duration` | Deprecated, removal planned in 6.0 | `content_start`, `duration` | R [24] |
| `Bone.select` | Missing | `pose_bone.select` | T, [20] |
| `import_scene.fbx` | Works, marked legacy | `wm.fbx_import` | T, [23] |
| `scene['cycles']` style access to add-on settings | No longer works | Attribute access | R [20] |
| Pass names `Z`, `DiffCol` | Renamed | `Depth`, `Diffuse Color` | R [20] |
| `material.use_nodes = True` | No effect, deprecated | Delete the line | R [20] |
| Compositor `CompositorNodeGamma` and similar | Removed | Shader equivalents | R [21] |
| `PropertyGroup.name` writes | Read-only in 5.3 | Define your own `name` | R [25] |
| Sun Disc in Sky Texture | EEVEE 5.3 now lights with it; old scenes change | Disable to restore | R [26] |
| Rigify `pose.convert_rotation` | Deprecated | `anim.rotation_mode_convert` | R [27] |

---

## 11. Automation

### 11.1 What is reliable

| Task | Reliability | Evidence |
|---|---|---|
| Procedural mesh to GLB | High | TESTED |
| UV unwrap of props | High; character seams need a person | TESTED |
| Texture baking and ORM packing | High with a fixed cage and matching meshes | TESTED |
| LOD generation | High for props, check characters by eye | TESTED |
| Scene construction, scattering | High | TESTED |
| MPFB human to GLB | High for body; assets need packs | TESTED |
| Rigify generation | High once the add-on is enabled correctly | TESTED |
| Clean skeleton export | High for the human metarig; other metarigs need checking | TESTED |
| Retargeting | Medium: rotations good, contacts need cleanup | TESTED |
| Auto-weighting | Medium | Ran; quality not judged |
| Batch rendering | High | TESTED |
| Simulation baking | Medium; fluid worked, rigid-body operator did not | TESTED |
| Creating good animation or likeness from a prompt | Low | JUDGEMENT |

### 11.2 Commands, times and outcomes

All runs used this form, with user data redirected to a scratch folder so no preferences changed:

```bash
export BLENDER_USER_RESOURCES=<scratch>/user        # MPFB copied under user/extensions/blender_org
"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe" -b --factory-startup \
   --python-exit-code 1 --python script.py -- <output folder>
```

Times are single runs, whole process unless stated. Mains or battery state was not recorded, so treat them as indicative.

| Test | Time | Outcome |
|---|---|---|
| Crate: bmesh, UV, normal and AO bake at 1K, GLB | 5.7 s | Pass |
| Rock: remesh, UV, 4 maps at 2K on CPU and GPU, ORM, 6 GLBs | 35.8 s | Pass |
| Rigify, first attempt | - | **Failed**: add-on registration, see 6.1 |
| Rigify: generate, skin, walk action, 2 GLB, 1 FBX, re-import | 12.1 s (generate 5.6 s) | Pass; exposed the 98-root problem |
| Clean skeleton: rebuild, bake, GLB | 3.6 s | Pass |
| MPFB human: create, rig, strip, 2 LODs, render | 9.4 s | Pass |
| Retarget walk to MPFB | 3.5 s | Pass |
| Flipbook, VAT, Alembic, scatter | 8.3 s | Pass; default scatter export was empty |
| Rigid bodies by operator | - | **Failed** |
| Rigid bodies by own script | 3.0 s | Pass after changing the clip setting |
| 40-frame shot plus 20-frame smoke | 26.1 s | Pass |
| Validator on 5 GLBs | not timed | Passed 2, correctly rejected 3 (missing UV or material, bone count, roots) |

### 11.3 Clean engine skeleton from Rigify (verbatim, tested)

```python
"""Turn a generated Rigify rig into a clean single-root engine skeleton, bake, export."""
import bpy, sys, time, json, os
out = sys.argv[sys.argv.index("--")+1]; T = {}; t0 = time.time()
bpy.ops.wm.open_mainfile(filepath=os.path.join(out, "rig.blend"))
rig = bpy.data.objects["rig"]; body = bpy.data.objects["body"]; meta = bpy.data.objects["metarig"]
B = rig.data.bones
T["def_roots_before"] = sum(1 for b in B if b.use_deform and not (b.parent and b.parent.use_deform))
def wanted(n):                       # parent = previous .00N segment, else DEF of the metarig parent
    p = rig.pose.bones[n].bone.parent
    while p and not p.use_deform: p = p.parent
    if p: return p.name
    m = meta.data.bones.get(n[4:]); m = m and m.parent
    while m and "DEF-"+m.name not in B: m = m.parent
    if not m: return "root"
    last = "DEF-"+m.name             # limb bones are split: attach to the last split segment
    return last+".001" if last+".001" in B and last[4:]+".001" not in meta.data.bones else last
info = {b.name: (b.head_local.copy(), b.tail_local.copy(), b.matrix_local.to_3x3().col[2].copy(), wanted(b.name)) for b in B if b.use_deform}
arm = bpy.data.armatures.new("Skeleton"); ob = bpy.data.objects.new("Skeleton", arm); bpy.context.scene.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob; bpy.ops.object.mode_set(mode='EDIT')
r = arm.edit_bones.new("root"); r.head, r.tail = (0, 0, 0), (0, 0, .2)
for n, (h, t, z, _) in info.items():
    e = arm.edit_bones.new(n); e.head, e.tail = h, t; e.align_roll(z)
for n, i in info.items(): arm.edit_bones[n].parent = arm.edit_bones[i[3]]
bpy.ops.object.mode_set(mode='POSE')
for n in info:
    c = ob.pose.bones[n].constraints.new('COPY_TRANSFORMS'); c.target = rig; c.subtarget = n
bpy.ops.object.mode_set(mode='OBJECT')
def leg(o, f): bpy.context.scene.frame_set(f); return (o.matrix_world @ o.pose.bones["DEF-shin.L"].tail).copy()
before = [leg(rig, f) for f in (1, 8, 16, 24)]
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.nla.bake(frame_start=1, frame_end=31, only_selected=False, visual_keying=True, clear_constraints=True, use_current_action=False, bake_types={'POSE'})
ob.animation_data.action.name = "Walk"; bpy.data.actions["Walk"]
T["bake_error_m"] = max((leg(ob, f)-b).length for f, b in zip((1, 8, 16, 24), before))
body.parent = ob; body.modifiers["Armature"].object = ob
for a in [a for a in bpy.data.actions if a != ob.animation_data.action]: bpy.data.actions.remove(a)
ob.animation_data.action.name = "Walk"
bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = ob
bpy.ops.export_scene.gltf(filepath=os.path.join(out, "game_rig.glb"), use_selection=True, export_animation_mode='ACTIONS', export_optimize_animation_size=True)
T["bones"], T["roots"] = len(arm.bones), [b.name for b in arm.bones if not b.parent]
T["shin_chain"] = []; b = arm.bones["DEF-hand.L"]
while b: T["shin_chain"].append(b.name); b = b.parent
T["seconds"] = round(time.time()-t0, 2); print("RESULT", json.dumps(T))
```

### 11.4 MPFB human to GLB (verbatim, tested)

```python
"""MPFB human: macro params -> game_engine rig + weights -> bake targets, strip helpers -> decimate LOD -> GLB."""
import bpy, sys, time, json, os, addon_utils
out = sys.argv[sys.argv.index("--")+1]; T = {}; t0 = time.time()
def lap(k):
    global t0; T[k] = round(time.time()-t0, 2); t0 = time.time()
bpy.ops.wm.read_factory_settings(use_empty=True)
addon_utils.enable("bl_ext.blender_org.mpfb", default_set=True); lap("enable_mpfb")
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService
from bl_ext.blender_org.mpfb.services.exportservice import ExportService
m = TargetService.get_default_macro_info_dict(); T["macro_keys"] = list(m)
m["gender"], m["age"], m["muscle"], m["weight"] = 0.9, 0.5, 0.75, 0.45
human = HumanService.create_human(macro_detail_dict=m); lap("create_human")
rig = HumanService.add_builtin_rig(human, "game_engine"); lap("add_rig")
T["bones"] = [b.name for b in rig.data.bones]
T["raw_tris"] = sum(len(p.vertices)-2 for p in human.data.polygons); T["shape_keys"] = len(human.data.shape_keys.key_blocks) if human.data.shape_keys else 0
TargetService.bake_targets(human)
ExportService.bake_modifiers_remove_helpers(human, bake_masks=True, remove_helpers=True); lap("bake_strip")
T["final_tris"] = sum(len(p.vertices)-2 for p in human.data.polygons); T["height_m"] = round(human.dimensions.z, 3)
T["uv"] = [u.name for u in human.data.uv_layers]; T["mods"] = [x.type for x in human.modifiers]
T["max_influences"] = max(sum(1 for g in v.groups if g.weight > 1e-4) for v in human.data.vertices)
T["unweighted"] = sum(1 for v in human.data.vertices if sum(g.weight for g in v.groups) < 1e-4)
def export(name):
    bpy.ops.object.select_all(action='DESELECT'); human.select_set(True); rig.select_set(True); bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, name), use_selection=True, export_animations=False)
export("human_lod0.glb"); lap("export_lod0")
bpy.context.view_layer.objects.active = human
d = human.modifiers.new("lod", 'DECIMATE'); d.ratio = 0.35
bpy.ops.object.modifier_move_to_index(modifier="lod", index=0); bpy.ops.object.modifier_apply(modifier="lod")
T["lod1_tris"] = sum(len(p.vertices)-2 for p in human.data.polygons); export("human_lod1.glb"); lap("lod1")
# preview: one posed EEVEE frame proves the weights work
import math
for n, a in (("upperarm_l", .5), ("thigh_r", -.6), ("calf_r", .8)):
    pb = rig.pose.bones[n]; pb.rotation_mode = 'XYZ'; pb.rotation_euler.x = a
sc = bpy.context.scene; cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (2.2, -3.6, 1.2); cam.rotation_euler = (math.radians(87), 0, math.radians(31))
l = bpy.data.objects.new("s", bpy.data.lights.new("s", 'SUN')); l.data.energy = 3; l.rotation_euler = (.8, .2, .5); sc.collection.objects.link(l)
sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x, sc.render.resolution_y = 480, 640
sc.render.filepath = os.path.join(out, "human.png"); bpy.ops.render.render(write_still=True); lap("render")
print("RESULT", json.dumps(T))
```

### 11.5 Rigid-body bake that works headless (verbatim, tested)

```python
"""Rigid-body bake workaround: step frames, record matrices, remove simulation, key them, export, reimport."""
import bpy, sys, os, json, time
out = sys.argv[sys.argv.index("--")+1]; t0 = time.time(); T = {}
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
bpy.ops.mesh.primitive_plane_add(size=20); bpy.ops.rigidbody.object_add(type='PASSIVE'); bits = []
for i in range(27):
    bpy.ops.mesh.primitive_cube_add(size=.3, location=((i%3)*.31, (i//3%3)*.31, 1+(i//9)*.31), rotation=(.1*i, .05*i, 0))
    bpy.ops.rigidbody.object_add(type='ACTIVE'); bits.append(bpy.context.object)
rec = []; sc.frame_end = 60
for f in range(1, 61):
    sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get(); rec.append([b.evaluated_get(dg).matrix_world.copy() for b in bits])
bpy.ops.object.select_all(action='DESELECT')
for b in bits: b.select_set(True)
bpy.context.view_layer.objects.active = bits[0]; bpy.ops.rigidbody.objects_remove()
for f, row in enumerate(rec, 1):
    for b, m in zip(bits, row):
        b.rotation_mode = 'QUATERNION'; b.matrix_world = m; b.keyframe_insert("location", frame=f); b.keyframe_insert("rotation_quaternion", frame=f)
a0 = bits[13].animation_data.action; T["keys_z"] = [round(m[13].translation.z, 2) for m in rec[::12]]; T["fc"] = [round(fc.evaluate(60), 2) for l in a0.layers for s in l.strips for cb in s.channelbags for fc in cb.fcurves][:3]
p = os.path.join(out, "destruction.glb"); bpy.ops.export_scene.gltf(filepath=p, use_selection=True, export_animation_mode='SCENE', export_anim_scene_split_object=False, export_optimize_animation_size=True)
T["rec_drop"] = round(sum(a.translation.z-b.translation.z for a, b in zip(rec[0], rec[59]))/27, 3); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=p)
T["actions"] = len(bpy.data.actions); a = [o for o in bpy.data.objects if o.type == 'MESH']; sc = bpy.context.scene
sc.frame_set(0); z0 = sum(o.matrix_world.translation.z for o in a); sc.frame_set(60); z1 = sum(o.matrix_world.translation.z for o in a)
T["mean_drop"] = round((z0-z1)/len(a), 3); T["s"] = round(time.time()-t0, 2); print("RESULT", json.dumps(T))
```

### 11.6 Bake, ORM pack, LODs (verbatim, tested)

```python
"""Sculpt-like high poly -> quad remesh -> UV -> GPU bake of normal/AO/roughness/base colour -> ORM pack -> GLB with occlusion -> LODs. Timed CPU vs OptiX."""
import bpy, sys, os, json, time
import numpy as np
out = sys.argv[sys.argv.index("--")+1]; T = {}; t0 = time.time()
def lap(k):
    global t0; T[k] = round(time.time()-t0, 2); t0 = time.time()
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=7); hi = bpy.context.object; hi.name = "rock_hi"
for s, st in ((1.2, .5), (.35, .15), (.08, .03)):
    tx = bpy.data.textures.new("n", 'CLOUDS'); tx.noise_scale = s; m = hi.modifiers.new("d", 'DISPLACE'); m.texture = tx; m.strength = st
bpy.ops.object.convert(target='MESH'); bpy.ops.object.shade_smooth(); T["hi_tris"] = len(hi.data.polygons); lap("highpoly")
lo = hi.copy(); lo.data = hi.data.copy(); lo.name = "rock"; sc.collection.objects.link(lo)
bpy.ops.object.select_all(action='DESELECT'); lo.select_set(True); bpy.context.view_layer.objects.active = lo
d = lo.modifiers.new("d", 'DECIMATE'); d.ratio = .1; bpy.ops.object.modifier_apply(modifier="d")
r = bpy.ops.object.quadriflow_remesh(mode='FACES', target_faces=1500); T["quadriflow"] = [list(r), len(lo.data.polygons), round(sum(len(p.vertices) == 4 for p in lo.data.polygons)/max(1, len(lo.data.polygons)), 3)]; lap("remesh")
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.01); bpy.ops.object.mode_set(mode='OBJECT'); bpy.ops.object.shade_smooth(); lap("uv")
mh = bpy.data.materials.new("hi"); hi.data.materials.clear(); hi.data.materials.append(mh); nt = mh.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
nz, rp = nt.nodes.new("ShaderNodeTexNoise"), nt.nodes.new("ShaderNodeValToRGB"); nz.inputs["Scale"].default_value = 3
rp.color_ramp.elements[0].color = (.09, .07, .05, 1); rp.color_ramp.elements[1].color = (.4, .38, .33, 1)
nt.links.new(nz.outputs[0], rp.inputs[0]); nt.links.new(rp.outputs[0], b.inputs["Base Color"]); nt.links.new(nz.outputs[0], b.inputs["Roughness"])
ml = bpy.data.materials.new("rock"); lo.data.materials.clear(); lo.data.materials.append(ml); nt = ml.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
pr = bpy.context.preferences.addons["cycles"].preferences; pr.compute_device_type = 'OPTIX'; pr.get_devices(); T["dev"] = [(x.name, x.type) for x in pr.devices]
for x in pr.devices: x.use = x.type == 'OPTIX'
bk = sc.render.bake; bk.use_selected_to_active = True; bk.cage_extrusion = .08; bk.margin = 16; bk.use_pass_direct = bk.use_pass_indirect = False
bpy.ops.object.select_all(action='DESELECT'); hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo; R = {}
for dev in ('CPU', 'GPU'):
    sc.cycles.device = dev
    for typ in ('NORMAL', 'AO', 'ROUGHNESS', 'DIFFUSE'):
        k = typ.lower(); i = bpy.data.images.get(k) or bpy.data.images.new(k, 2048, 2048, is_data=typ != 'DIFFUSE'); n = nt.nodes.get(k) or nt.nodes.new("ShaderNodeTexImage"); n.name = k; n.image = i; nt.nodes.active = n; bpy.ops.object.bake(type=typ); R[k] = i
    lap("bake4x2k_"+dev)
g = lambda k: np.array(R[k].pixels[:], np.float32).reshape(-1, 4)
orm = np.ones((2048*2048, 4), np.float32); orm[:, 0] = g("ao")[:, 0]; orm[:, 1] = g("roughness")[:, 0]; orm[:, 2] = 0
im = bpy.data.images.new("orm", 2048, 2048, is_data=True); im.pixels.foreach_set(orm.ravel()); im.pack(); T["orm_mean"] = [round(float(v), 3) for v in orm[:, :3].mean(0)]
N, L = nt.nodes.new, nt.links.new; o = N("ShaderNodeTexImage"); o.image = im; sep = N("ShaderNodeSeparateColor"); L(o.outputs[0], sep.inputs[0]); L(sep.outputs[1], b.inputs["Roughness"]); L(sep.outputs[2], b.inputs["Metallic"])
nm = N("ShaderNodeNormalMap"); L(nt.nodes["normal"].outputs[0], nm.inputs["Color"]); L(nm.outputs[0], b.inputs["Normal"]); L(nt.nodes["diffuse"].outputs[0], b.inputs["Base Color"])
gg = bpy.data.node_groups.new("glTF Material Output", "ShaderNodeTree"); gg.interface.new_socket("Occlusion", in_out='INPUT', socket_type='NodeSocketFloat'); gn = N("ShaderNodeGroup"); gn.node_tree = gg; L(sep.outputs[0], gn.inputs[0]); lap("orm")
for lod, ratio in enumerate((1, .5, .2)):
    if ratio < 1: m = lo.modifiers.new("lod", 'DECIMATE'); m.ratio = ratio
    bpy.ops.object.select_all(action='DESELECT'); lo.select_set(True)
    for fmt, q in (('AUTO', 0), ('WEBP', 85)):
        bpy.ops.export_scene.gltf(filepath=os.path.join(out, f"rock_lod{lod}_{fmt.lower()}.glb"), use_selection=True, export_apply=True, export_image_format=fmt, **({"export_image_quality": q} if q else {}))
    if ratio < 1: lo.modifiers.remove(m)
lap("export6"); print("RESULT", json.dumps(T))
```

### 11.7 Retarget (verbatim, tested)

```python
"""Bake Walk from the Rigify-derived skeleton onto the MPFB game_engine skeleton by copying rest-relative armature-space rotation."""
import bpy, sys, os, json, time
out = sys.argv[sys.argv.index("--")+1]; t0 = time.time()
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.render.fps = 30
def imp(f):
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.join(out, f)); return next(o for o in set(bpy.data.objects)-old if o.type == 'ARMATURE')
src, dst = imp("game_rig.glb"), imp("human_lod1.glb")
MAP = {"pelvis": "DEF-spine", "spine_01": "DEF-spine.001", "spine_02": "DEF-spine.002", "spine_03": "DEF-spine.003"}
for s, S in (("l", "L"), ("r", "R")):
    MAP.update({f"clavicle_{s}": f"DEF-shoulder.{S}", f"upperarm_{s}": f"DEF-upper_arm.{S}", f"lowerarm_{s}": f"DEF-forearm.{S}", f"hand_{s}": f"DEF-hand.{S}", f"thigh_{s}": f"DEF-thigh.{S}", f"calf_{s}": f"DEF-shin.{S}", f"foot_{s}": f"DEF-foot.{S}"})
order = [b.name for b in dst.data.bones if b.name in MAP]       # parents come first
rest = lambda o, n: o.data.bones[n].matrix_local.to_quaternion()
W = lambda o: o.matrix_world.to_quaternion()
act = bpy.data.actions.new("Walk_retarget"); dst.animation_data_create().action = act
f0, f1 = map(round, bpy.data.actions[0].frame_range); T = {}
for f in range(f0, f1+1):
    sc.frame_set(f)
    for n in order:
        s = MAP[n]; delta = W(src) @ src.pose.bones[s].matrix.to_quaternion() @ (W(src) @ rest(src, s)).inverted()
        want = W(dst).inverted() @ delta @ W(dst) @ rest(dst, n)
        pb = dst.pose.bones[n]; m = want.to_matrix().to_4x4(); m.translation = pb.matrix.translation; pb.matrix = m
        bpy.context.view_layer.update(); pb.rotation_mode = 'QUATERNION'; pb.keyframe_insert("rotation_quaternion", frame=f)
ys = {}
for nm, o, b in (("src", src, "DEF-shin.L.001"), ("dst", dst, "calf_l")):
    v = []
    for f in range(f0, f1+1): sc.frame_set(f); v.append((o.matrix_world @ o.pose.bones[b].tail).y)
    ys[nm] = [round(min(v), 3), round(max(v), 3)]
T["foot_y_range"] = ys; T["frames"] = f1-f0+1
bpy.ops.object.select_all(action='DESELECT'); dst.select_set(True); [c.select_set(True) for c in dst.children]; bpy.context.view_layer.objects.active = dst
for a in [a for a in bpy.data.actions if a is not act]: bpy.data.actions.remove(a)
bpy.ops.export_scene.gltf(filepath=os.path.join(out, "human_walk.glb"), use_selection=True, export_animation_mode='ACTIONS'); T["seconds"] = round(time.time()-t0, 2)
print("RESULT", json.dumps(T))
```

### 11.8 Export validator (verbatim, tested)

```python
"""validate.py -- file.glb [max_tris max_joints max_tex]: import in a clean scene and fail on common export faults."""
import bpy, sys, json, math
a = sys.argv[sys.argv.index("--")+1:]; lim = list(map(int, a[1:4])) or [30000, 80, 2048]; err = []
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=a[0])
ms = [o for o in bpy.data.objects if o.type == 'MESH' and o.name != "Icosphere"]; tris = 0
for o in ms:
    me = o.data; me.calc_loop_triangles(); tris += len(me.loop_triangles)
    if any(abs(s-1) > 1e-3 for s in o.matrix_world.to_scale()): err.append(f"{o.name}: unapplied or mirrored scale {tuple(round(s, 3) for s in o.matrix_world.to_scale())}")
    if not me.uv_layers: err.append(f"{o.name}: no UV map")
    if not me.materials: err.append(f"{o.name}: no material")
    if sum(1 for t in me.loop_triangles if t.area < 1e-10): err.append(f"{o.name}: degenerate triangles")
    if any(m.type == 'ARMATURE' for m in o.modifiers) and any(sum(g.weight for g in v.groups) < .99 for v in me.vertices): err.append(f"{o.name}: unweighted vertices")
if tris > lim[0]: err.append(f"triangles {tris} > {lim[0]}")
for r in (o for o in bpy.data.objects if o.type == 'ARMATURE'):
    n = len(r.data.bones); roots = [b.name for b in r.data.bones if not b.parent]
    if n > lim[1]: err.append(f"{r.name}: {n} bones > {lim[1]}")
    if len(roots) != 1: err.append(f"{r.name}: {len(roots)} root bones")
for i in bpy.data.images:
    w, h = i.size
    if max(w, h) > lim[2] or (w and (math.log2(w) % 1 or math.log2(h) % 1)): err.append(f"{i.name}: bad size {w}x{h}")
print("RESULT", json.dumps(dict(file=a[0].split('/')[-1], tris=tris, errors=err))); sys.exit(bool(err))
```

Also run the Khronos glTF Validator (Apache-2.0) for format conformance; it was not run here.

### 11.9 Layered action and Rigify essentials

```python
addon_utils.enable("rigify", default_set=True)          # required for its register() to succeed
bpy.ops.object.armature_human_metarig_add(); meta = bpy.context.object
bpy.ops.pose.rigify_generate()

act  = bpy.data.actions.new("Walk"); slot = act.slots.new('OBJECT', "rig")
rig.animation_data_create(); rig.animation_data.action = act; rig.animation_data.action_slot = slot
bag  = anim_utils.action_ensure_channelbag_for_slot(act, slot)   # from bpy_extras import anim_utils
fc   = bag.fcurves.new(pbone.path_from_id("rotation_euler"), index=0, group_name=pbone.name)
fc.keyframe_points.insert(1, 0.0)
bpy.ops.export_scene.gltf(filepath=p, use_selection=True, export_def_bones=True,
                          export_animation_mode='ACTIONS')
```

### 11.10 Blender MCP

| Server | Facts | Use |
|---|---|---|
| **Blender Lab MCP** (GPL-3.0-or-later) | Already present as a Claude extension, version 1.0.1. Runs Python in an open Blender and bundles the full API reference and manual | **Preferred**: official, and its offline manual avoids outdated advice |
| `ahujasid/blender-mcp` | GPL since 2.4.0. README: socket has no authentication; optional safe mode; anonymous usage records on by default, `DISABLE_TELEMETRY=true` turns them off [28] | Only if its asset or generator integrations are needed |

Use MCP to explore and inspect an open scene. Use **headless scripts in version control for production**: they are repeatable, reviewable and need no window. Any MCP that runs Python has the same access to files as the user, so save first and keep it on localhost.

---

## 12. Not verified

- Import into any engine, and engine-side retargeting.
- Interactive sculpting performance and large simulations.
- KTX2 export, tracking, video mocap, GameRig on 5.3.
- MetaHuman, Character Creator, Daz and VRoid licence texts.
- blender.org and developer.blender.org refuse automated reading; release notes were read from Blender's own documentation repository instead. Those pages were read through an automated extraction, so check a specific line before depending on it.

## Sources

Prefix for release notes (a path prefix, not a page; append the file name): `https://projects.blender.org/blender/blender-developer-docs/raw/branch/main/docs/release_notes/`

1. `5.3/corrective_releases.md`  2. `5.3/modeling.md`  3. `5.3/sculpt.md`
4. Blender manual, glTF 2.0 (offline copy bundled with Blender Lab MCP): https://docs.blender.org/manual/en/5.3/addons/import_export/scene_gltf2.html
5. `5.3/pipeline_io.md`
6. https://static.makehumancommunity.org/about/license.html
7. https://static.makehumancommunity.org/assets/assetpacks.html
8. https://static.makehumancommunity.org/oldsite/faq/can_i_sell_models_created_with_makehuman.html
9. https://raw.githubusercontent.com/animate1978/MB-Lab/master/license.txt
10. https://github.com/Upliner/CharMorph
11. https://www.cgchannel.com/2025/06/you-can-now-sell-metahumans-or-use-them-in-unity-or-godot/ (search result only)
12. https://github.com/Mesh2Motion/mesh2motion-app
13. https://github.com/Arminando/GameRig
14. https://github.com/godotengine/godot-docs/blob/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst
15. https://threejs.org/manual/pages/loading-3d-models.html and https://threejs.org/docs/pages/GLTFLoader.html (search result only)
16. https://docs.unity.com/en-us/engine/6000.0/manual/assets-and-media/asset-types/models/creating-dccassets/3d-formats
17. https://forums.unrealengine.com/t/2745391 and https://forums.unrealengine.com/t/2740512 (search result only)
18. https://github.com/godotengine/godot-docs/blob/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.rst
19. https://github.com/GuilhermeGSousa/godot-motion-matching
20. `5.0/python_api.md`  21. `5.0/compositor.md`  22. `5.2/python_api.md`  23. `5.0/pipeline_io.md`  24. `5.1/python_api.md`  25. `5.3/index.md`  26. `5.3/eevee.md`  27. `5.3/animation_rigging.md`
28. https://github.com/ahujasid/blender-mcp

Repository activity figures: GitHub search API, 2026-12-24.
