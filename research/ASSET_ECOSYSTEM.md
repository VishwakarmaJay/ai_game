# Asset Ecosystem: 3D, Animation, Audio, Textures

Date: 2026-12-24. This is a practical reading of public licence pages, not legal advice.

How each row was checked: **P** = the provider's own page was read today (through automated extraction). **S** = the page refused automated access, so the row rests on search results quoting it. **A** = checked against the live API. Rows marked S need one manual look before you rely on them.

## Bottom line

1. **Safe default set:** Poly Haven, ambientCG, Kenney, KayKit, Quaternius packs *marked CC0*, Mesh2Motion, 100STYLE (with credit), and Freesound filtered to CC0. All allow commercial games. All except 100STYLE need no attribution.
2. **Three recent changes break older advice:**
   - **Quaternius is no longer uniformly CC0.** Each kit is CC0 or the new Quaternius Asset License (28 August 2026), which forbids redistributing the assets [1][2].
   - **Sonniss GDC audio has a new version 2.0 licence** (27 August 2026) that bans AI training [3].
   - **BlenderKit is now called Blendkit**, at blendkit.com [4].
3. **A public repository is redistribution.** Only CC0, and CC-BY or CC-BY-SA with their conditions met, are safe there as raw files. Royalty-free marketplace files, Mixamo and Sonniss are not.
4. **Popular mocap research sets cannot ship in commercial games:** LAFAN1, Bandai-Namco and AMASS are all non-commercial.
5. **Record provenance on download.** Licences change; your proof is the copy saved on the day.

## 1. Rules used in the tables

| Term | Meaning for a game |
|---|---|
| CC0 | Any use, no credit, raw files may be republished. Trademarks and people's rights are not waived |
| CC-BY | Commercial use allowed, credit and note of changes required. Extra technical restrictions such as DRM can conflict with the licence |
| CC-BY-SA | As CC-BY, and adaptations of the asset must use the same licence |
| CC-BY-NC | Not for a commercial game |
| Royalty-free | Allowed inside a finished game, never as extractable files or in a public repository |

**Extractability matters by engine.** Web builds (Three.js) serve GLB files that anyone can download, and Godot packs are easily unpacked. Licences requiring that assets "cannot be extracted" (Blendkit royalty-free, CGTrader) are therefore a poor fit for browser games.

## 2. 3D models

| Source | Commercial | Credit | Raw files in public repo | AI training | Formats, resolution | Quality and access | Check |
|---|---|---|---|---|---|---|---|
| **Kenney** | Yes, CC0 | No | Yes | Not addressed | Low-poly models plus 2D, UI, audio; usual formats could not be verified today | Very consistent, stylised | S [5] |
| **Poly Haven** | Yes, CC0 | No | Yes | Not restricted on the page; says AI researchers use the assets | 522 models, 877 textures, 1,006 HDRIs; glTF, FBX, USD, .blend; often up to 8K or more | Excellent, realistic; **download 1K or 2K**. Free API, needs an identifying user agent; scraping the site is barred | P, A [6][7] |
| **ambientCG** | Yes, CC0 | No | Yes; page says raw files may ship in a game | Not addressed | Mostly materials (2,075 listed) | Excellent; public API, no guarantee of reliability | P, A [8][9] |
| **Quaternius** | Yes, CC0 **or** QAL | No | **CC0 kits only.** QAL forbids redistribution, even modified | Not addressed | FBX and .blend; animation pack also GLB | Consistent, stylised, rigged. Read the `.txt` in every download | P [1][2] |
| **KayKit** | Yes, CC0 | No | Yes; author asks you not to resell unmodified copies | Not stated | FBX, glTF; .blend in paid tier | Consistent, stylised, animated | P [10] |
| **OpenGameArt** | Depends on file: CC0, OGA-BY, CC-BY, CC-BY-SA, GPL | Often | Per licence | No policy found | Mixed | Uneven, and uploads may be mislabelled. Prefer CC0 and OGA-BY; CC-BY can conflict with DRM stores; avoid GPL art in closed games | S [11] |
| **Sketchfab** | Depends on model: CC types or Standard | CC: yes, author and Sketchfab | CC-BY yes with credit; Standard no | "NoAI" is binding under the Standard licence; probably not enforceable on CC models | Usually glTF, FBX and originals | Uneven: scans can be huge, and fan art infringes. API needs user login. Migration to Fab is under way; 2026 status could not be verified | P [12][13][14] |
| **Fab** | Yes | Not stated in what I read | No: no standalone redistribution; private repository for collaborators | Not addressed in the page read | FBX, glTF, Unreal formats vary | High; usable outside Unreal, except "Reference-Only" items | P [15] |
| **Blendkit** (was BlenderKit) | Yes: Royalty Free or CC0 | No | CC0 only | Not addressed | .blend; Godot, Maya and Rhino plugins in alpha | Good, but heavy procedural materials need baking. Assets "shouldn't be directly extractable" from the game | P [4][16] |
| **CGTrader** | Yes, inside a product that prevents extraction | No | **No** | Prohibited on free downloads, subscriptions and "No AI" items; otherwise listed as an approved use | FBX, OBJ, .blend vary | Uneven. **Editorial** items cannot be used in games | P [17] |
| Poly Pizza | CC0 or CC-BY per model | CC-BY: yes | Per licence | Not verified | Low-poly; API key needed | About 69% are CC-BY according to the blender-mcp README | S [18] |

## 3. Animation

| Source | Commercial | Credit | Raw files in public repo | AI training | Format | Notes | Check |
|---|---|---|---|---|---|---|---|
| **Quaternius Universal Animation Library** | Yes, CC0 | No | Yes | Not addressed | FBX, GLB, .blend | 120+ clips in the full kit, part free; one humanoid rig for Godot, Unity, Unreal. **Best first choice** | P [19] |
| **Mesh2Motion** | Yes, art CC0, code MIT | No | Yes | Not addressed | GLB in and out | Browser auto-rig and animate; the open Mixamo alternative | P [20] |
| **KayKit Character Animations** | Yes, CC0 | No | Yes | Not stated | FBX, glTF | Free companion to KayKit characters | P [10] |
| **100STYLE** | Yes, **CC BY 4.0** | Yes: "The 100STYLE Dataset - Ian Mason" | Yes, with credit | CC BY terms | BVH, 60 fps, 28 bones; retargeted FBX exists | Over 4 million frames, 100 locomotion styles, one actor. Files begin and end in T-pose: use `Frame_Cuts.csv` | P [21] |
| **CMU Motion Capture** | Described as "free for all uses" | Requested, not verified | Unclear: resale limits **could not be verified** | Not verified | ASF/AMC, C3D; conversions to BVH and FBX | Large but noisy. Conversions may carry other terms: one FBX version is **CC BY-NC** | S [22] |
| **Mixamo** | Yes, inside a project | No | **No** raw character or animation files | **Prohibited** | FBX | Large, familiar. Free Adobe account, no public API, future uncertain | S [23] |
| **Rokoko free assets** | Yes, including games | Not stated | Not stated: treat as no | Not stated | Not listed on the page | 263 clips, professional quality | P [24] |
| Bandai-Namco Research | **No**, CC BY-NC 4.0 | Yes | Non-commercial only | Non-commercial | BVH | About 421,600 frames | P [25] |
| LAFAN1 (Ubisoft) | **No**, CC BY-NC-ND 4.0 | Yes | Unmodified, non-commercial | Non-commercial, no derivatives | BVH, 30 fps, 137 MB | 77 sequences, 4.6 hours. Standard motion-matching demo data | P [26] |
| AMASS | **No** | Yes | No | Commercial training prohibited | SMPL parameters | Research only | P [27] |

**Procedural animation repositories.** `orangeduck/Motion-Matching` (MIT, learned motion matching example) and `GuilhermeGSousa/godot-motion-matching` (MIT, Godot) provide code. **A code licence does not cover the mocap used in the demo**; check the data separately.

**Compatibility.** MPFB's `game_engine` skeleton uses Unreal-style bone names. FBX and BVH libraries differ in rest pose, so retarget in the engine or with the tested script in [BLENDER_PRODUCTION_PIPELINE.md](BLENDER_PRODUCTION_PIPELINE.md).

## 4. Audio

| Source | Commercial | Credit | Raw files in public repo | AI training | Format, quality | Access | Check |
|---|---|---|---|---|---|---|---|
| **Freesound** | CC0 and CC-BY yes; **CC-BY-NC no**; old Sampling+ avoid | CC-BY: title, author, link, licence | CC0 yes; CC-BY with credit | Allowed within each CC licence; uploaders can state a generative-AI preference | Mixed formats, uneven quality | Account to download. API free for non-commercial use, **commercial API use is negotiated** | P [28][29][30] |
| **Sonniss GDC bundles** | Yes | No | **No**, even modified | **Prohibited** | Professional WAV | Large downloads; the licence version on your download date applies. Keep a copy | P [3] |
| **Kenney audio** | Yes, CC0 | No | Yes | Not addressed | UI and simple effects | Direct download | S [5] |
| **OpenGameArt** | Per file | Often | Per licence | No policy found | Uneven | Filter by licence | S [11] |
| **BBC Sound Effects** | **No** under the free RemArc licence: personal, educational, research | Yes | No | Sources report it as not allowed | WAV, about 33,000 recordings | Commercial licences through Pro Sound Effects. Official page could not be read | S [31] |
| **Pixabay** | Yes | No | **No** standalone redistribution | Not addressed in the summary | Mostly compressed | Convenient; uploader claims are hard to verify | P [32] |

## 5. Textures and HDRIs

| Source | Commercial | Credit | Raw files in public repo | AI training | Maps and resolution | Check |
|---|---|---|---|---|---|---|
| **Poly Haven** | Yes, CC0 | No | Yes | See above | Full PBR sets and HDRIs, 1K upward | P [6] |
| **ambientCG** | Yes, CC0 | No | Yes | Not addressed | Full PBR sets, commonly 1K to 8K; DirectX and OpenGL normals | P [8] |
| **cgbookcase** | "100% free, no restrictions" | No | Probably; exact licence not named on the page read | Not addressed | PBR sets | P [33] |
| **ShareTextures** | Yes | No | **No**: calls itself CC0-based but bans redistribution and automated download | Not addressed | PBR sets | P [34] |

**For this laptop:** download 1K by default and 2K for hero surfaces. Choose OpenGL normals for Godot, Unity, Three.js and Blender; DirectX for Unreal. Use 1K or 2K HDRIs for lighting.

## 6. Recommended sets

### Safe defaults

| Need | Source |
|---|---|
| Realistic props, HDRIs, surfaces | Poly Haven, ambientCG |
| Stylised kits | Kenney, KayKit, CC0-marked Quaternius |
| Characters | MPFB with CC0 asset packs |
| Animation | Quaternius Universal Animation Library, Mesh2Motion; 100STYLE with credit |
| Sound | Freesound CC0 filter, Kenney; Sonniss if the raw files stay private |

### Use with care

Sketchfab and OpenGameArt (check each file), CC-BY material (keep credits), Quaternius QAL kits, Mixamo, Rokoko, Fab, Blendkit, CGTrader, Pixabay. Keep all of these out of public repositories.

### Avoid

| Avoid | Reason |
|---|---|
| LAFAN1, Bandai-Namco, AMASS in a commercial product | Non-commercial |
| BBC Sound Effects free downloads | Non-commercial |
| Any CC-BY-NC or Sampling+ sound | Non-commercial or legacy terms |
| CGTrader or Sketchfab **Editorial** items | Not licensed for games |
| MB-Lab characters | AGPL output |
| Models of recognisable characters, brands or vehicles | The uploader cannot grant those rights |
| Packs re-uploaded by third parties | No proof of the original licence |
| Mixing GPL or CC-BY-SA art into a closed game | Conditions are contested |

## 7. Handling procedure

1. Download into `assets_raw/<source>/<asset>/`, excluded from public version control.
2. Save the licence text or a page copy next to it.
3. Add a row to a manifest: `asset, author, url, licence, version, date, changes, credit text, public_repo_ok`.
4. Commit raw files only when `public_repo_ok` is true. Use Git LFS for binaries.
5. Generate the credits screen from the manifest.
6. **Before any AI training or generative use**, treat Mixamo, Sonniss, and CGTrader free, subscription and "No AI" items as prohibited. Where the table says "not addressed", ask the provider. CC0 imposes no copyright condition.

## 8. Confidence and gaps

- **High:** Poly Haven, ambientCG, Quaternius, Sonniss, Mesh2Motion, 100STYLE, LAFAN1, Bandai-Namco, AMASS, CGTrader.
- **Medium:** Kenney, Mixamo, KayKit, Freesound, Blendkit, Fab, Sketchfab.
- **Low:** CMU exact wording, Rokoko redistribution, BBC exact wording, OpenGameArt's current FAQ.
- Format and resolution entries not tied to a source are general knowledge; the numeric counts for Poly Haven and ambientCG came from their APIs today.
- Quality ratings are judgement. No assets were downloaded or opened.

## Sources

1. https://quaternius.com/faq.html
2. https://quaternius.com/license.html
3. https://sonniss.com/gdc-bundle-license/
4. https://www.blendkit.com/docs/licenses/ and https://www.blenderkit.com/articles/goodbye-blenderkit-hello-blendkit/
5. https://kenney.nl/support
6. https://polyhaven.com/license
7. https://github.com/Poly-Haven/Public-API/blob/master/ToS.md
8. https://docs.ambientcg.com/license/
9. https://docs.ambientcg.com/api/
10. https://kaylousberg.itch.io/kaykit-adventurers
11. https://opengameart.org/content/faq (refused; forum drafts of the FAQ: https://opengameart.org/node/51649)
12. https://sketchfab.com/licenses
13. https://sketchfab.com/blogs/community/restricting-generative-ai-use-of-free-models
14. https://sketchfab.com/developers/download-api/guidelines
15. https://www.fab.com/eula
16. https://www.blendkit.com/docs/licenses/licensing-faq/
17. https://www.cgtrader.com/pages/terms-and-conditions (sections 18.5, 19.2, 19A.19, 21A, 21B, 22)
18. https://github.com/ahujasid/blender-mcp
19. https://quaternius.com/packs/universalanimationlibrary.html
20. https://github.com/Mesh2Motion/mesh2motion-app
21. https://www.ianxmason.com/100style/
22. http://mocap.cs.cmu.edu/ (unreachable); https://data.4tu.nl/datasets/0448aab2-3332-449f-a8e2-d208cb58c7df
23. https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html (refused); https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/td-p/13234775
24. https://www.rokoko.com/mocap/free-mocap-assets
25. https://github.com/BandaiNamcoResearchInc/Bandai-Namco-Research-Motiondataset
26. https://github.com/ubisoft/ubisoft-laforge-animation-dataset
27. https://amass.is.tue.mpg.de/license.html
28. https://freesound.org/help/faq/
29. https://freesound.org/help/developers/
30. https://freesound.org/help/tos_api/
31. https://sound-effects.bbcrewind.co.uk/licensing (not readable); https://freesound.org/forum/legal-help-and-attribution-questions/45079
32. https://pixabay.com/service/license-summary/
33. https://www.cgbookcase.com/
34. https://www.sharetextures.com/p/license
