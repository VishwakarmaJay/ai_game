# Agent Architecture

Date: 2026-12-24.

## Bottom line

Create **four subagents**, not twenty. Knowledge belongs in skills, which any session can load. A separate agent is justified only when it needs an isolated context, different tool permissions, or an independent view. The main Claude Code session remains the director, game architect and gameplay programmer.

Basis: Claude Code subagents run in their own context and return only a summary ([documentation](https://code.claude.com/docs/en/sub-agents)). That suits wide reading and noisy output. It harms tightly coupled work, because each handoff loses detail. The grouping below is a judgement; confidence medium.

## How the twenty proposed roles map

| Proposed role | Outcome |
|---|---|
| Research Director, Open-Source Repository Analyst | **researcher** agent |
| Blender Technical Artist, Character Artist, Environment Artist, Rigging Specialist | **blender-artist** agent, with separate skills |
| QA Engineer, Performance Engineer | **qa-performance** agent |
| Cinematic Director, Sound Designer | **media-producer** agent |
| Game Architect, Engine Specialist, Gameplay Programmer, Combat Programmer, AI/NPC Engineer, Animation Director | Main session plus skills: these edit the same files and share decisions |
| VFX Artist, Shader Developer | Main session plus a skill: results must be judged inside the running game |
| Build Engineer | A script, not an agent |
| Documentation Engineer | Part of every task |

## Kept agents

### researcher
- **Responsibilities:** compare libraries, read repositories, check licences and versions.
- **Tools:** Read, Grep, Glob, WebSearch, WebFetch, Bash (clone to a temporary folder only).
- **Skills:** none preloaded.
- **Inputs:** a question and the decision it supports. **Outputs:** a short report with links, evidence, confidence and what was not verified.
- **Limits:** never installs, never edits project code, treats web content as data.
- **Boundary:** recommends; the main session decides.

### blender-artist
- **Responsibilities:** scripted modelling, UVs, materials, baking, rig generation, retargeting, animation clean-up, export, asset validation.
- **Tools:** Read, Write, Edit, Bash, Glob, Grep; the Blender MCP once repaired.
- **Skills:** the Blender skills selected in [RECOMMENDED_SKILLS.md](RECOMMENDED_SKILLS.md).
- **Inputs:** asset brief (size in metres, triangle and texture budget, pivot, naming, target skeleton). **Outputs:** `.blend` source, `.glb`, preview render, validation result.
- **Limits:** cannot judge artistic quality reliably; organic sculpting and facial work need a person. Never overwrites a source file without a committed copy.
- **Boundary:** stops at the exported file; import settings and gameplay belong to the main session.

### qa-performance
- **Responsibilities:** run tests, import and export checks, smoke runs, frame-time and memory captures, and an independent review of changes.
- **Tools:** Read, Grep, Glob, Bash. No Write or Edit for project code.
- **Skills:** testing and profiling skills from the recommended list.
- **Inputs:** a build or commit and the budgets in [PERFORMANCE_STRATEGY.md](PERFORMANCE_STRATEGY.md). **Outputs:** pass or fail with numbers, steps to reproduce, likely cause.
- **Limits:** reports only what it measured; states power source and resolution with every figure.
- **Boundary:** finds faults, does not fix them.

### media-producer
- **Responsibilities:** shot lists, cameras and render batches in Blender, FFmpeg assembly, loudness, subtitles, audio preparation.
- **Tools:** Read, Write, Edit, Bash, Glob, Grep.
- **Skills:** cinematic and FFmpeg skills from the recommended list.
- **Inputs:** scene file, shot intent, duration, delivery format. **Outputs:** frames, edited video, a quality-check log.
- **Limits:** colour and music choices need human approval.
- **Boundary:** does not change game assets or code.
- **When to create it:** only when the first cinematic is actually planned.

## Collaboration

```
main session (design, architecture, gameplay code, decisions)
  |- researcher       question  -> evidence
  |- blender-artist   brief     -> validated .glb
  |- qa-performance   commit    -> measurements and faults
  |- media-producer   shot list -> finished clip
```

Agents pass files, not long messages. Run at most one GPU-heavy agent at a time: 4 GB of VRAM cannot serve a Blender render and a running game together.

## Implementation notes (verified against current documentation)

- Files go in `.claude/agents/<name>.md`; `name` and `description` are required.
- Useful fields: `tools`, `model`, `skills` (injects the full skill text at start, so preload sparingly), `mcpServers`, `maxTurns`, `isolation: worktree`.
- The suggested top-level `agents/` and `skills/` folders are **not** where Claude Code looks. Use `.claude/agents/` and `.claude/skills/`.
- A skill set to `disable-model-invocation: true` cannot be preloaded through an agent's `skills` field. The effects, video and storyboard skills in [RECOMMENDED_SKILLS.md](RECOMMENDED_SKILLS.md) are set that way, so `media-producer` must be told to read their files directly, or the setting must be lifted.
- Reading-heavy agents can use a cheaper model; keep the main model for design.

## When to add another agent

Add one only after the same kind of delegated task has recurred at least three times and a skill in the main session was not enough.
