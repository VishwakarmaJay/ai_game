# MCP Integration Report

Date: 2026-12-24. Repository figures come from the GitHub API on that date. "Source" means files in the repository were read; no server except the installed Blender one was run.

## Bottom line

Use **command lines first and one or two MCP servers at most**.

1. **Blender:** headless `blender.exe -b -P script.py` for anything repeatable. Repair the already-installed Blender Lab MCP for interactive work.
2. **Godot:** the engine's own CLI first. Trial one editor MCP only when seeing the running game becomes useful: `hi-godot/godot-ai` with telemetry turned off.
3. **Everything else** (GitHub, files, browser, video, audio, builds, tests): existing tools or CLIs are sufficient.

An MCP server that can execute scripts has the same power as running a program under the user's account. Treat each one that way.

## Decision table

| Area | Candidate | Official? | Direct alternative | Decision |
|---|---|---|---|---|
| Blender | Blender Lab MCP 1.0.1 | **Yes**, by Blender Lab | Headless Blender | **Fix and keep** |
| Blender | `ahujasid/mcp-for-blender` | No (its README says so) | Same | Do not run both |
| Godot | `hi-godot/godot-ai` | No | Godot CLI, test framework | **Trial later, one only** |
| GitHub | `github/github-mcp-server` | **Yes** | `git`, web, optional `gh` | Skip |
| Files | reference filesystem server | Yes (MCP project) | Claude Code file tools | Skip: duplicate |
| Documentation | `upstash/context7` | Vendor's own | Engine docs; Blender MCP bundles its API and manual | Skip at first |
| Browser | `microsoft/playwright-mcp` | **Yes** | Built-in browser; Playwright CLI | Skip |
| Video | several FFmpeg servers | No | FFmpeg CLI | Skip |
| Video | `samuelgursky/davinci-resolve-mcp` | No | Blender VSE plus FFmpeg | Skip unless Resolve Studio is bought |
| Audio | Reaper servers | No | FFmpeg; Reaper's own scripting | Skip |
| Images | ComfyUI servers | No | None needed yet | Skip: 4 GB VRAM and asset-licence questions |
| Sound search | Freesound servers | No | Website or API | Skip: very low adoption |
| Unity, Unreal | several | see below | Engine CLI | Only if that engine is chosen |
| Tests, builds | none needed | n/a | Engine CLI, scripts | Skip |

## Detailed findings

### Blender Lab MCP (installed)
- **Authenticity:** the installed manifest names Blender Lab and `projects.blender.org/lab/blender_mcp`, GPL-3.0-or-later. The repository page could not be opened directly.
- **Operations:** run Python in the live or background Blender, summarise files and objects, screenshots, thumbnail and viewport renders, search the bundled API reference and manual.
- **Security:** search results quote blender.org as warning that generated code runs "without any guards in place" ([Blender Lab page](https://www.blender.org/lab/mcp-server/), which could not be read directly: it blocks automated access). Use saved copies of files and keep originals in Git.
- **State here:** not functional. Cause and fix are in the [existing tools audit](EXISTING_TOOLS_AUDIT.md#the-blender-mcp-fault).
- **CLI more reliable?** Yes for exports, batch renders and validation, because a script can be versioned and repeated. MCP is better for looking at a scene and adjusting it.

### MCP for Blender (community)
[Repository](https://github.com/ahujasid/mcp-for-blender): 41,136 stars, 3,894 forks, last push 2026-12-21, GPL-3.0; [PyPI](https://pypi.org/project/mcp-for-blender/) version 2.7.0. Formerly `blender-mcp`. Adds asset-service integrations such as Poly Haven. Its README describes content telemetry as opt-in and a separate minimal usage record that needs an environment variable to disable. Good project, but redundant beside the official one.

### Godot
Searches turned up **no official Godot MCP server** (absence could not be proved).

| Server | Stars / forks | Last push | Licence | Depth | Findings |
|---|---|---|---|---|---|
| [hi-godot/godot-ai](https://github.com/hi-godot/godot-ai) `2e4e560` | 4,326 / 239 | 2026-12-24 | MIT | Source | Release 4.6.2 (2026-12-15). README asks for Godot 4.7+ and `uv` (already here), and describes authenticated HTTP and WebSocket links. Exact dependency pins, 475 files under `tests/`. **Telemetry on by default**; opt out with `GODOT_AI_DISABLE_TELEMETRY` and `--disable-telemetry` ([details](https://github.com/hi-godot/godot-ai/blob/main/docs/TELEMETRY.md)). Includes a `game_eval` operation |
| [satelliteoflove/godot-mcp](https://github.com/satelliteoflove/godot-mcp) `aba0394` | 205 / 27 | 2026-12-18 | MIT | Source | Release 4.3.0. Can freeze and step game time and read live state, which is valuable for testing. Binds to 127.0.0.1 by default over unencrypted WebSocket; its docs call the script denylist "an accident guard, not a security boundary" |
| [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp) `1209744` | 7,312 / 601 | 2026-04-16 | MIT | Source | Most starred, but no push for eight months. About 14 operations, mostly wrappers over the Godot CLI; launches Godot with argument arrays, which avoids shell injection. Little gain over the CLI |
| [yurineko73/Godot-MCP-Native](https://github.com/yurineko73/Godot-MCP-Native) `c237a70` | 915 / 77 | 2026-12-22 | MIT | Partial source | Runs inside the editor with no extra runtime; optional token authentication; pre-release versions |
| [youichi-uda/godot-mcp-pro](https://github.com/youichi-uda/godot-mcp-pro) | 660 / 83 | 2026-12-24 | not a standard licence | Stats | Paid server according to its listing; avoid while free options suffice |

**Recommendation:** start with the CLI (`--headless`, `--import`, `--script`, `--export-release`). Trial `godot-ai` once a project exists, because it combines activity, tests and authentication; consider `satelliteoflove/godot-mcp` instead if deterministic playtesting matters more. Confidence: medium, since neither was run.

### GitHub
[github-mcp-server](https://github.com/github/github-mcp-server): official, MIT, 35,515 stars, release 2.4.2 (2026-12-22). It needs an account token or OAuth, and public research plus `git` do not. Add only if issue and pull-request work becomes routine, with the narrowest toolset and read-only access.

### Browser
[Playwright MCP](https://github.com/microsoft/playwright-mcp): official Microsoft, Apache-2.0, 41,418 stars. Its own README says coding agents may be better served by [Playwright CLI](https://github.com/microsoft/playwright-cli) because it uses fewer tokens. The desktop app already has a browser.

### Documentation
[Context7](https://github.com/upstash/context7): MIT, 66,908 stars, active. Sends queries to a hosted service. Engine documentation is public and the Blender server already bundles its own. Reconsider if wrong API usage becomes a recurring problem.

### Video and audio
- FFmpeg wrappers add a layer over a tool Claude Code can already call. `kajisho5/ffmpeg-skill` (18,666 stars, MIT) describes itself as 41 FFmpeg tools for coding agents; it was not inspected in this report.
- [davinci-resolve-mcp](https://github.com/samuelgursky/davinci-resolve-mcp): MIT, 4,960 stars, release 11.11.3 on 2026-12-24. Its README states that external scripting is limited to Resolve **Studio**, and that free version 21.1 moved Python scripting to Studio, leaving an unsupported workaround. Automating the free edition is therefore a poor foundation.
- Reaper servers: `bonfire-systems/reaper-mcp` (224 stars, MIT) and `xDarkzx/Reaper-MCP` (164, Apache-2.0) are active but small. Not inspected.

### Images
[artokun/comfyui-mcp](https://github.com/artokun/comfyui-mcp) (1,035 stars, MIT) controls a local ComfyUI. Modern image models are a poor match for 4 GB of VRAM, and commercial terms vary by model. Not recommended now.

### Unity and Unreal (not selected)
[CoplayDev/unity-mcp](https://github.com/CoplayDev/unity-mcp) (16,951 stars, MIT, active) and [ChiR24/Unreal_mcp](https://github.com/ChiR24/Unreal_mcp) (1,131, MIT, active) are the most active in their searches. The better-known `chongdashu/unreal-mcp` has had no push since 2025-04-22 and reports no licence. Not inspected.

Both vendors now offer their own route, according to the [engine comparison](ENGINE_COMPARISON.md): Epic ships an [MCP server with Unreal](https://dev.epicgames.com/documentation/unreal-engine/unreal-mcp-in-unreal-editor?lang=en-US), labelled experimental and without authentication, and Unity's free [Unity CLI](https://docs.unity.com/en-us/unity-cli/replace-mcp-server-unity-cli) replaces its earlier in-editor server. Prefer those over community servers if either engine is ever chosen.

## Rules for any MCP server added later
1. Read its source and pin an exact version or commit.
2. Add it at project scope (`.mcp.json`), which Claude Code asks the user to approve ([documentation](https://code.claude.com/docs/en/mcp)).
3. Bind to 127.0.0.1, disable telemetry, store no secrets in the file.
4. Commit work before letting it write.
5. Remove it if it was not used in a month.

## Could not be verified
Live operation of every server except the two failed Blender calls; the Blender Lab page and repository; adoption quality behind star counts.
