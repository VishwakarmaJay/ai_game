# Cinematic, Video and Audio Pipeline

Date: 2026-12-24. Target machine: [HARDWARE_AUDIT.md](HARDWARE_AUDIT.md) (RTX 3050 4 GB, Ryzen 7 6800H, 19.7 GB usable RAM, 145 GB free). Blender 5.3 and FFmpeg 9.1 are installed. Nothing was installed for this report.

Evidence labels: **[T]** tested on this laptop, **[D]** official documentation, vendor page or repository, **[2]** secondary source or search excerpt, **[J]** judgement.

## Bottom line

1. **Start with what is installed: Blender 5.3 plus FFmpeg 9.1.** Blender's sequencer rendered a cut with a cross-fade, title and sound headlessly, and exported OpenTimelineIO, both by script. FFmpeg covered every automation task tested. [T] Confidence: high.
2. **Add one audio editor. Reaper** is the best for scripting (US$60 discounted licence, 60-day trial, 17 MB). If it must be open source, use **Ardour**, or Audacity for simple edits. Confidence: medium-high.
3. **Add Kdenlive only if hand-editing long timelines in Blender becomes slow.** Free, active, modest requirements. Confidence: medium.
4. **DaVinci Resolve free is no longer an automation tool.** Version 21.1 (September 2026) moved Python scripting to the paid Studio edition; the new built-in MCP server is also Studio only. The 4 GB GPU meets the stated minimum exactly, and 32 GB RAM is advised for Fusion, which this laptop lacks. Use it, if at all, for manual grading. Confidence: high.
5. **Do not plan automation around Audacity 4.** Version 4.0 shipped without the scripting pipe and Macro Manager. [2]
6. **No AV1 hardware encoding here.** Both GPUs refused it. H.264 and HEVC hardware encoding work. [T]

## 1. Applications

| App | Version (date) | Licence | Needs, against this laptop | State |
|---|---|---|---|---|
| **Blender VSE** | 5.3.0, installed | GPL | Fits [T] | Very active |
| **FFmpeg** | 9.1, installed; latest on ffmpeg.org | This build is GPLv3 (`--enable-gpl --enable-version3`) | Fits [T] | Very active |
| DaVinci Resolve | 21.1 readme read; 21.1.1 reported 2026-10-06 [2]; a search excerpt mentions Studio 21.1.2 | Proprietary, free edition; Studio US$295 | Windows minimum: 16 GB RAM (32 with Fusion), integrated GPU or 4 GB VRAM. AI tools: 16 GB VRAM. Background rendering: 32 GB RAM and 12 GB VRAM [D]. **Borderline** | Very active |
| Kdenlive | 26.12.0 (2026-12-04) | GPL-3.0 | HD: 4 cores, 8 GB RAM. Playback is CPU-based [D]. Fits | Very active |
| Shotcut | 26.11.15 (2026-12-05) | GPL-3.0 | HD: 4 cores, 8 GB RAM [D]. Fits | Active |
| OpenShot | 4.3.0 (2026-12-12) | GPL (GitHub reports a custom licence file; exact terms not verified) | 4 GB RAM, 16+ recommended [D]. Fits | Active |
| Natron | Last stable 2.5.0 (2022) [2]; weekly 2.6 builds (2026-12-20) | GPL-2.0 | Fits [J] | Commits continue, but no stable release in four years |
| OpenTimelineIO | Beta 18.1 (2025-11-09) | Apache-2.0 | A library, bundled in Blender [T] | Active; still labelled beta |

### Resolve free edition in detail

- Blackmagic lists the free edition at up to Ultra HD and 60 fps, and limited to 8-bit formats. Studio adds 10-bit, temporal and AI noise reduction, multiple GPUs, and accelerated H.264/H.265. [D]
- The 21.1 readme says "Advanced scripting now requires DaVinci Resolve Studio." [D]
- Reports conflict on whether a limited console or Lua remains in the free edition. Puget Systems says scripting was removed entirely. [2] **Treat free Resolve as manual only.**
- Free 21.0 still had scripting [2], but staying on an old version is a poor foundation.
- Which H.264/H.265 variants the free Windows edition decodes in hardware could not be verified. Transcode to DNxHR first.
- On 4 GB: 1080p timelines, proxies, few Fusion nodes, no AI tools, other GPU programs closed. [J]

## 2. What can be controlled by script

| App | CLI | Script or API | MCP | Limits |
|---|---|---|---|---|
| FFmpeg | Full | Any language calls it | Not needed | None found |
| Blender | `blender -b -P script.py` [T] | Full Python, sequencer and compositor included [T] | Installed on this machine | Some operators need a window context (section 6) |
| Resolve free | No | No reliable route since 21.1 | No | Manual only |
| Resolve Studio | No headless mode confirmed | Python and Lua; asynchronous calls from 21.1.1 [2] | Built in from 21.1 [2] | Paid; Resolve must be running |
| Kdenlive | Renders saved scripts from a terminal [D] | No stock editing API found; projects are XML | Third-party servers need a **patched Kdenlive** [2] | Good for batch renders, not remote editing |
| Shotcut | Through its MLT engine (`melt`) [J], not tested | None found | None found | Project files are MLT XML |
| OpenShot | Through its Python library `libopenshot` [J], not tested | Python library | Not checked | Automate the library, not the app |
| Natron | `NatronRenderer` [J], not tested | Python [J] | Not checked | Release risk above |
| Reaper | Batch and render switches [J], not tested | ReaScript: Lua, EEL2, Python [D] | Several third-party, small [2] | Best scripting of the audio editors |
| Ardour | Not checked | Lua scripts [D] | Not checked | Smaller scripting community |
| Audacity | None in 4.0 | Pipe **missing in 4.0** [2]; present in 3.x [D] | Depends on the pipe | Check 4.1 when final |
| LMMS | Command-line render [J], not tested | None found | Not checked | Music only |

**OpenTimelineIO (OTIO)** moves *cuts*, not looks: clips, trims, tracks and markers. Do not expect effects, grades or titles to survive. In the Blender test, the export skipped the cross-fade with a warning. [T] Kdenlive's File menu has import and export [D], with user reports of reversed track order into Resolve and lost effects. [2]

## 3. Recommended set

| Stage | Tool | Why |
|---|---|---|
| Shot creation | Blender (EEVEE first, Cycles for chosen shots) | Measured: 1.9 s against 6.9 s per frame on the test scene |
| Edit, titles, simple grade | Blender sequencer | Installed, scriptable, same file as the shots |
| Compositing, keying | Blender compositor | Natron's release state is a risk |
| Encode, proxies, checks | FFmpeg | Tested below |
| Dialogue, foley, mix | Reaper (or Ardour) | Real multitrack editing |
| Speech to text | FFmpeg's `whisper` filter or [whisper.cpp](https://github.com/ggml-org/whisper.cpp) 1.9.6 | The filter is in the installed build; it needs a model file. Not tested |
| Shot detection on long footage | FFmpeg `scene`; [PySceneDetect](https://github.com/Breakthrough/PySceneDetect) 0.7.4 if needed | Optional |
| Hand-made edits over about 10 minutes | Kdenlive | Optional |

Skip for now: Natron, OpenShot, Shotcut, Resolve and LMMS. None fills a gap in the set above.

## 4. Craft: practical rules

These are working conventions [J], not sourced claims.

### Plan first

1. Write one sentence per shot: *what does the viewer learn or feel here?* If there is no answer, cut the shot.
2. Make a grey-box animatic with rough audio. Fix timing here; it is free to change.
3. Lock the edit before rendering finals. At 6.9 s per frame, one unused 5-second Cycles shot at 24 fps wastes about 14 minutes.

### Camera and lens

| Intent | Full-frame equivalent | Notes |
|---|---|---|
| Scale, unease | 18-24 mm | Distorts faces when near |
| Natural environment | 28-35 mm | Good default for action |
| Neutral conversation | 40-50 mm | Safe choice |
| Portrait, isolation | 75-100 mm | Compresses depth |
| Threat, surveillance | 135 mm and longer | Movement appears slower |

- **Move for a reason**: follow, reveal or intensify. Otherwise hold still.
- Give computer cameras limits: eye or tripod height, eased starts and stops, slight handheld noise. A perfectly smooth floating camera looks artificial.
- Shutter: 180 degrees (motion blur 0.5 in Blender). Lower it for harsh action.
- Depth of field: f/2.8-5.6 for people. Extreme blur makes sets look like miniatures.
- Compose with one focal point, headroom, look-room, and foreground, middle and background layers. Check the frame as a small thumbnail: if it is unclear there, simplify.

### Lighting

- Decide the motivated source, then key, then separation from the background. Fill last and less than expected.
- Judge in greyscale: the subject should be the strongest contrast in frame.
- Start at key-to-fill 2:1 for friendly, 4:1 for dramatic, 8:1 or more for noir.
- Use one warm-cool contrast per scene. Light haze gives cheap depth, but volumetrics cost render time.

### Cutting and continuity

- Stay on one side of the line between two characters. Cross it only on a visible move or a neutral shot.
- Change angle by 30 degrees or more, or change shot size clearly, or the cut looks like an error.
- Cut on action, on a look, or on sound. Let dialogue lead or lag the picture by 5-15 frames.
- Hard cuts by default. Dissolve for time, fade for chapters. Avoid novelty transitions.
- Track continuity in a shot table: prop hand, wardrobe, light direction, weather, eyeline, screen direction.

### Colour

- **Work in scene-linear, view through one transform, deliver Rec.709.** Blender 5.3 starts with AgX [T]. Choose it before lighting and never change it mid-project.
- Save PNG for finished-look frames, and EXR for shots that will be graded or composited. EXR normally does not contain the AgX look; do not feed it straight into FFmpeg and expect a match.
- Grade in order: exposure, white balance, contrast, saturation, match shots, then the look. Most amateur grades fail at matching, not at the look.
- Check waveform or histogram, not only the panel. This laptop screen is uncalibrated. Keep skin believable and avoid crushed blacks for web compression.

### Titles, compositing, green screen

- Titles: one or two typefaces, inside the central 90%, ease over 8-15 frames, on screen long enough to read twice.
- Composite match checklist: black level, white level, colour temperature, grain, blur, edge softness, light direction, contact shadow.
- For computer-generated shots, **render with transparency instead of keying**. Green screen is only for real footage.
- Green screen: light the screen evenly and separately, keep the subject 2 m away, use a fast shutter, record 4:2:2 or better. Key, choke slightly, remove spill, then match. 4:2:0 phone footage gives rough edges.

## 5. Audio

### Applications

| App | Version (date) | Licence and price | Use |
|---|---|---|---|
| **Reaper** | 7.86 (2026-11-13) | Proprietary. US$60 discounted (personal use, or commercial use with gross revenue up to US$20,000 a year), US$225 commercial. 60-day trial. Covers up to 8.99 [D] | Main recommendation |
| Ardour | 9.12 (2026-12-21) | Open source, GPL. Ready-made builds from US$1; US$45 covers the next major version. The free demo goes silent after 10 minutes [D] | Open-source multitrack |
| Audacity | 4.0.2 (2026-11-02); 4.1.0 Beta 1 (2026-12-18) | GPL-3.0 [2] | Quick single-file edits. New `.aup4` projects cannot be saved back to `.aup3` [2] |
| LMMS | 1.2.2 stable (2020); 1.3.0-alpha.2 (2026-09-06) | GPL-2.0 | Loop-based music. Stable is old |

### Sound libraries

| Source | Licence position |
|---|---|
| [Freesound](https://freesound.org/help/faq/) | **Per file**: CC0, CC-BY (credit required), CC-BY-NC (**no commercial use**), and some old Sampling+ files. Filter to CC0 or CC-BY [D] |
| [Sonniss GDC bundles](https://rekkerd.org/sonniss-releases-gdc-2026-game-audio-bundle/) | 2026 bundle about 7.5 GB. Reported royalty-free for unlimited projects, no credit, **no AI or machine-learning training** [2]. Read the licence in the download |
| Kenney audio | Believed CC0 [J]; could not be verified from the page. Check the file in each pack |
| Own recordings | Cleanest rights. A phone in a quiet room is enough for cloth, footsteps and props |

Keep a `sound_credits.csv` from the first file: file name, source link, author, licence, date. It cannot be rebuilt later.

### Workflow

1. **Dialogue first.** Cut breaths carefully, never to pure silence: lay room tone underneath. High-pass at 80 Hz, light noise reduction, compression near 3:1, de-ess, limit.
2. **Ambience.** One continuous bed per location plus occasional details. Cross-fade 0.5-2 s over cuts, so picture edits feel smooth.
3. **Foley.** Record in passes while watching: feet, cloth, props.
4. **Effects.** Layer transient, body and tail. For a sword hit: metal edge, low thump, cloth or debris.
5. **Music last, mixed under speech.** Cut on musical phrases. Remove music before a big moment; silence is the cheapest impact effect.
6. **Mix.** Dialogue sets the level, then loudness is normalised.

Loudness targets: **-23 LUFS with true peak at or below -1 dBTP** for European broadcast ([EBU R 128](https://tech.ebu.ch/docs/r/r128v4_0.pdf)) [D]. About **-14 LUFS** is widely quoted for online video, but no official YouTube source was found [2].

### Spatial and in-game audio

- For video, mix stereo and check in mono. Surround is not justified here.
- In Godot, use `AudioStreamPlayer3D`, reverb areas and buses natively. Vary 3-5 samples per event with small pitch changes. Footsteps and impacts choose by surface tag.
- [Steam Audio](https://github.com/ValveSoftware/steam-audio) 4.8.1 is Apache-2.0 and adds occlusion and reflections. The [Godot extension](https://github.com/stechyo/godot-steam-audio) (0.3.1, 2025-12-28) targets Godot 4.4 and its author says it is not actively maintained. **Avoid as a foundation.** Ray-tested low-pass filtering is a simple substitute.

## 6. Tested commands

All ran on this laptop on synthetic 1920x1080, 24 fps clips. [T] Times are for a 10-second clip. They show that the commands work; real footage will be slower.

**Proxy (CPU, 0.6 s)**
```
ffmpeg -y -i master.mov -vf "scale=-2:540" -c:v libx264 -preset veryfast -crf 23 -g 12 -pix_fmt yuv420p -c:a aac -b:a 128k proxy.mp4
```

**Proxy (GPU, 1.5 s; the first call took 12.5 s).** Not faster on short clips. Consider it for long files.
```
ffmpeg -y -hwaccel cuda -hwaccel_output_format cuda -i master.mov -vf "scale_cuda=-2:540:format=yuv420p" -c:v h264_nvenc -preset p4 -cq 26 -g 12 -c:a aac proxy.mp4
```

**Editing master**
```
ffmpeg -y -i in.mp4 -c:v dnxhd -profile:v dnxhr_hq -pix_fmt yuv422p -c:a pcm_s16le out.mov
```
DNxHR HQ made 217 MB for 10 s against 67 MB for ProRes HQ (`-c:v prores_ks -profile:v 3 -pix_fmt yuv422p10le`). At that rate one hour of DNxHR is about 78 GB. **With 145 GB free, use proxies, not intermediates, for long material.**

**Transparent overlay**: `-c:v prores_ks -profile:v 4444 -pix_fmt yuva444p10le`. Alpha was kept.

**Loudness, two passes.** One pass uses dynamic mode, which can change the balance; the second pass reported "Linear".
```
ffmpeg -i in.mov -af "loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json" -vn -f null -
ffmpeg -y -i in.mov -af "loudnorm=I=-14:TP=-1.5:LRA=11:measured_I=-35.98:measured_TP=-34.14:measured_LRA=4.70:measured_thresh=-46.01:offset=0.01:linear=true,aresample=48000" -c:v copy -c:a pcm_s16le out.mov
```
Replace the `measured_` values with those from pass one. Input was -36.0 LUFS; an independent `ebur128` check of the result read -14.0. Linear mode is not guaranteed when the gain would break the peak limit.

**Burn in subtitles**
```
ffmpeg -y -i in.mov -vf "subtitles=subs.srt:force_style='FontName=Arial,FontSize=22,Outline=2,MarginV=40'" -c:v libx264 -crf 18 -c:a aac out.mp4
```
The frame was checked by eye. `MarginV=40` sits fairly high; try 20. On Windows, escape the drive colon in absolute paths: `subtitles='C\:/path/subs.srt'`.

**Selectable subtitles**
```
ffmpeg -y -i in.mov -i subs.srt -map 0:v -map 0:a -map 1 -c:v libx264 -crf 18 -c:a aac -c:s mov_text -metadata:s:s:0 language=eng out.mp4
```

**PNG sequence to video.** The colour tags matter, or players may shift the colours. 96 images gave 96 frames.
```
ffmpeg -y -framerate 24 -start_number 1 -i f_%04d.png -vf "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p" -c:v libx264 -crf 16 -preset slow -colorspace bt709 -color_primaries bt709 -color_trc bt709 -movflags +faststart out.mp4
```

**Linear EXR sequence to video.** The `-apply_trc` option in many online guides **was rejected by this 9.1 build**. This works, but applies plain Rec.709, not AgX:
```
ffmpeg -y -framerate 24 -i e_%04d.exr -vf "zscale=transferin=linear:primariesin=709:matrixin=gbr:transfer=709:primaries=709:matrix=709:range=limited,format=yuv420p" -c:v libx264 -crf 16 out.mp4
```

**Black, frozen picture and silence in one pass**
```
ffmpeg -nostats -i in.mov -vf "blackdetect=d=0.5:pix_th=0.10,freezedetect=n=-60dB:d=1" -af "silencedetect=n=-50dB:d=0.5" -f null -
```
It found the planted 2 s of black and the 2 s silent gap (4.01-6.02 s).

**Quality against the master (VMAF)**
```
ffmpeg -nostats -i proxy.mp4 -i master.mov -lavfi "[0:v]scale=1920:1080:flags=bicubic,setpts=PTS-STARTPTS[d];[1:v]setpts=PTS-STARTPTS[r];[d][r]libvmaf=log_fmt=json:log_path=vmaf.json:n_threads=8" -f null -
```

| Encode of the synthetic clip | Size | VMAF |
|---|---|---|
| 540p proxy, scaled up | 1.0 MB | 83.1 (lowest frame 75.2) |
| HEVC, NVENC, 10-bit, `-cq 24` | 8.0 MB | 97.6 |
| AV1, SVT on CPU, preset 8, CRF 32 | 6.4 MB | 97.0 |
| H.264, x264, CRF 18 | 8.3 MB | 98.5 |

The distorted file must be the **first** input. For delivery, aim above about 93-95 and check the worst frame too [J]. Synthetic patterns do not predict scores on real footage.

**Scene cuts**: `-vf "select='gt(scene,0.3)',showinfo" -f null -` found both planted cuts at exactly 1.5 s and 3.0 s.

**Green screen**
```
ffmpeg -y -i fg.mp4 -i bg.mp4 -filter_complex "[0:v]chromakey=0x00FF00:0.12:0.06,despill=type=green[fg];[1:v][fg]overlay=shortest=1,format=yuv420p" out.mp4
```
Clean on a synthetic flat green. Real footage needs a proper keyer.

**Other commands that ran correctly**

| Task | Core of the command |
|---|---|
| Lower music under speech | `[music][speech]sidechaincompress=threshold=0.03:ratio=8:attack=20:release=400` (5 dB reduction measured) |
| Shift late or early audio | `-i a.mov -itsoffset 0.120 -i a.mov -map 0:v -map 1:a -c copy` |
| Cross-fade | `xfade=transition=fade:duration=0.5:offset=3.5`, after matching size, `fps` and `settb` |
| Join files with equal settings | `-f concat -safe 0 -i list.txt -c copy` |
| Apply a LUT | `lut3d=look.cube:interp=tetrahedral` |
| Dialogue chain | `highpass=f=80,afftdn=nf=-30,acompressor=threshold=-18dB:ratio=3,deesser,alimiter=limit=0.84` |
| Stabilise, two passes | `vidstabdetect=result=t.trf`, then `vidstabtransform=input=t.trf:smoothing=15` |
| Contact sheet | `fps=1,scale=320:-1,tile=4x3 -frames:v 1` |
| Reduce flashing | `photosensitivity` (not a certified test) |
| Decode check | `ffmpeg -v error -xerror -i out.mp4 -f null -` |

**Failed here:** `av1_nvenc` ("No capable devices found") and `av1_amf`. Use `libsvtav1`. The `siti` summary printed zero frames in this build and was not pursued.

**Batch encode (PowerShell pattern; the FFmpeg command inside was tested, the loop was not)**
```powershell
Get-ChildItem .\in -Filter *.mov | ForEach-Object {
  ffmpeg -hide_banner -loglevel error -y -i $_.FullName -vf scale=-2:540 -c:v h264_nvenc -cq 26 -c:a aac ".\proxy\$($_.BaseName).mp4"
  if ($LASTEXITCODE -ne 0) { Write-Warning "Failed: $($_.Name)" }
}
```

### Blender as a scripted editor

- `blender -b --factory-startup -P edit.py` built a sequence with two movies, a cross-fade, a title and sound, then rendered 130 frames at 640x360 in under 4 seconds including start-up. [T]
- In 5.3: `scene.sequence_editor_create().strips.new_effect(..., length=12, input1=a, input2=b)`, and `image_settings.media_type = 'VIDEO'` before `file_format = 'FFMPEG'`. [T] Older tutorials use different names.
- `bpy.ops.wm.otio_export()` failed at first with "No sequencer scene". Setting `bpy.context.window.workspace.sequencer_scene = scene` fixed it. [T]
- Blender's bundled Python can `import opentimelineio`, so timelines can be generated **without installing anything**. A two-clip timeline was written and read back correctly. [T]

## 7. Automated pipeline

```
project/
  00_plan/   shots.csv, animatic
  10_shots/  sh010/v003/sh010_v003_%04d.png (or .exr)
  20_audio/  dialogue, foley, sfx, music, sound_credits.csv
  30_edit/   edit.blend, cut.otio, subs.srt
  40_out/    master, web, proxy, reports
```

1. **Render** each shot as an image sequence, never straight to video. A crash then costs one frame, not the shot.
2. **Check the sequence**: frame count equals the shot list, no zero-byte files, no gaps.
3. **Assemble** from `shots.csv` through Blender Python. Picking a new version is then a data change.
4. **Mix** in Reaper; export one stereo WAV at 48 kHz.
5. **Master**, then make deliverables from the master, never from another deliverable.
6. **Run the gate** below and write a report.

| Check | Tool | Pass rule (starting values [J]) |
|---|---|---|
| Size, rate, codec, colour tags | `ffprobe` | Match the specification exactly |
| Duration and frame count | `ffprobe -count_frames` | Within 1 frame of the edit |
| Audio against video length | `ffprobe` | Difference under 40 ms |
| Unplanned black, freeze, silence | Detection command above | None outside an allowed list |
| Loudness and true peak | `ebur128=peak=true` | Target ±1 LU, at or below -1 dBTP |
| Encode quality | `libvmaf` | Mean 93+, minimum 80+ |
| Decodes cleanly | `-xerror` | Exit code 0 |
| Looks right | Contact sheet, then a full viewing | **A person decides** |

Automated checks find faults, not bad storytelling. Always watch the final file once at full length with headphones.

**Subtitles:** transcribe, correct by hand, then burn in or attach. Machine transcripts still need checking for names and timing. Keep to two lines, about 42 characters each, 1-6 seconds [J].

**Audio sync:** clap at the start of each take. For constant offset use `-itsoffset`. If the drift grows over time the recorder clocks differ, and the audio must be resampled.

## 8. Licences and delivery

- GPL editors do not restrict the videos made with them. Shipping an FFmpeg binary *inside a game* is different: this build is GPL. Use an LGPL build or the engine's own video support.
- H.264 and HEVC involve patent pools. Get advice before selling software that encodes them. AV1 is designed to be royalty-free. [J, not legal advice]
- Music and sample licences for *video* and for *games* can differ. Confirm the licence covers both, and streaming.
- Delivery default: H.264 High, 1080p, CRF 16-18, AAC 320 kb/s, `+faststart`. Archive the master and the project; there is **no second drive on this machine**, so an external backup is needed.

## Limitations

- All clips were synthetic. Speed and quality on real footage will differ.
- Only FFmpeg and Blender were tested. Every other app is assessed from documentation and release data.
- The `whisper` filter needs a model download and was not run.
- Resolve's behaviour on 4 GB VRAM is inferred from Blackmagic's stated minimum, not measured.
- Power state during these tests was not recorded.

## Sources

- Resolve: [21.1 readme](https://www.blackmagicdesign.com/us/support/content/readme/59dd4eef1f4941c29fb8dc48b33f5c87) · [21.0.1 Studio readme](https://www.blackmagicdesign.com/support/content/readme/a7be1e5732fd4edfb804af3d1f29cf61) · [Studio comparison](https://www.blackmagicdesign.com/products/davinciresolve/studio) · [CineD on 21.1](https://www.cined.com/davinci-resolve-21-1-released-ai-assistant-integration-via-mcp-individual-hdr-trims-and-python-scripting-moves-to-studio/) · [Puget Systems on scripting](https://www.pugetsystems.com/blog/2026/09/10/how-davinci-resolve-free-v21-1-scripting-changes-affect-puget-bench/) · [Digital Production on 21.1.1](https://digitalproduction.com/2026/10/06/davinci-resolve-21-1-1.md)
- Editors: [Kdenlive requirements](https://docs.kdenlive.org/en/getting_started/installation.html) · [Kdenlive rendering](https://docs.kdenlive.org/en/exporting/render.html) · [Kdenlive File menu](https://docs.kdenlive.org/user_interface/menu/file_menu.html) · [OTIO track-order bug](https://bugs.kde.org/show_bug.cgi?id=503692) · [Shotcut FAQ](https://www.shotcut.org/FAQ/) · [Shotcut releases](https://github.com/mltframework/shotcut/releases) · [OpenShot guide](https://www.openshot.org/static/files/user-guide/introduction.html) · [Natron releases](https://github.com/NatronGitHub/Natron/releases) · [OpenTimelineIO](https://github.com/AcademySoftwareFoundation/OpenTimelineIO)
- Audio: [Reaper download](https://www.reaper.fm/download.php) · [Reaper licence](https://www.reaper.fm/purchase.php) · [ReaScript](https://www.reaper.fm/sdk/reascript/reascript.php) · [Ardour FAQ](https://ardour.org/faq.html) · [Ardour Lua](https://manual.ardour.org/lua-scripting/) · [Audacity 4 review](https://digitalproduction.com/2026/09/08/audacity-4-rebuilds-the-fast-audio-editor.md) · [Audacity releases](https://github.com/audacity/audacity/releases) · [LMMS releases](https://github.com/LMMS/lmms/releases) · [EBU R 128](https://tech.ebu.ch/docs/r/r128v4_0.pdf)
- FFmpeg: [filters documentation](https://ffmpeg.org/ffmpeg-filters.html) · [releases](https://ffmpeg.org/releases/)
