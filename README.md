# SpecBoard — Agentic SDLC starter for iOS

<p align="center">
  <img src="docs/screenshots/specboard.png" width="300" alt="SpecBoard app screenshot">
</p>

<p align="center">
  <b>A small SwiftUI app + a public reference for an agentic SDLC loop on iOS.</b><br>
  Spec → Plan → Test → Build → Verify → Review → Done
</p>

SpecBoard is a tiny delivery-pipeline app where every task starts in **Spec**,
carries an explicit **acceptance criterion**, and moves one stage at a time to
**Done**. Around the app, the repository shows how an AI coding agent can work
inside a disciplined loop: repository instructions (`AGENTS.md` / `CLAUDE.md`),
an iOS agent skill, a worked spec and plan, prompts, guardrails, simulator
verification and honest metrics.

It is deliberately small, uses **no third-party dependencies**, and contains no
proprietary code or data — so it is safe to publish as a portfolio piece.

## What this demonstrates

- **Spec-driven work** — testable acceptance criteria and non-goals in
  [`specs/001-specboard-mvp/spec.md`](specs/001-specboard-mvp/spec.md).
- **Agent instructions that set boundaries** — [`AGENTS.md`](AGENTS.md) and
  [`CLAUDE.md`](CLAUDE.md): commands, workflow, Definition of Done, what never to
  touch (signing, secrets, provisioning).
- **An agent skill for iOS** — [`.claude/skills/ios-dev/SKILL.md`](.claude/skills/ios-dev/SKILL.md).
- **Verification the agent cannot skip** — [`scripts/test.sh`](scripts/test.sh)
  selects an available iPhone simulator and runs unit + UI tests.
- **Optional MobileBuildMCP wiring** — [`mcp/mobilebuildmcp.example.json`](mcp/mobilebuildmcp.example.json)
  for agent clients that support MCP.
- **Review and measurement** — [`prompts/review-checklist.md`](prompts/review-checklist.md),
  [`evals/rubric.md`](evals/rubric.md), [`metrics/session-log.md`](metrics/session-log.md).
- **A real iOS app** — SwiftUI, MVVM-style store, Codable persistence behind a
  protocol, unit tests and XCUITest smoke tests.

Full explanation of the loop: [`docs/agentic-sdlc.md`](docs/agentic-sdlc.md).

```
Spec ──▶ Plan ──▶ Build ──▶ Verify ──▶ Review ──▶ Done
  │        │        │         │          │
 spec.md  plan.md  tests    xcodebuild  checklist
          goal     first    + simulator human gate
```

## Quick start

Requirements: **macOS 14.5+**, **Xcode 16+** (verified on Xcode 27.3), and
[XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
# 1. Generate the Xcode project from project.yml
xcodegen generate

# 2. Open in Xcode and run on an iPhone simulator
open SpecBoard.xcodeproj

# 3. Or run the full test suite from the terminal
./scripts/test.sh          # unit + UI tests on an auto-selected simulator
./scripts/verify.sh        # tests + SwiftLint (when installed)
```

Set `VERBOSE=1 ./scripts/test.sh` to see the full `xcodebuild` output.

## Use it with a coding agent

1. Open the repository in **Claude Code**, **Codex**, **GitHub Copilot** or any
   coding agent.
2. The agent reads [`AGENTS.md`](AGENTS.md) (Claude Code also reads
   [`CLAUDE.md`](CLAUDE.md)). The `ios-dev` skill tells it how to build and test.
3. Optional: copy `mcp/mobilebuildmcp.example.json` into your MCP client config
   to let the agent build/test through
   [MobileBuildMCP](https://github.com/getsentry/MobileBuildMCP).
4. Give it a small task, for example:

```text
Read AGENTS.md, specs/001-specboard-mvp/spec.md and prompts/review-checklist.md.
Add a task filter for a single stage (Spec / Build / Verify / Review / Done):
write a failing test first, implement the smallest change, then run
./scripts/test.sh and show me the output. Stay inside the existing files.
```

Then append a row to `metrics/session-log.md` with what actually happened and
score the run with `evals/rubric.md`. The repo already contains two real
self-reported reference runs from 2026-12-30 (spec 002 and spec 003).

## Repository map

```text
SpecBoard/                  SwiftUI app
  App/                      app entry point
  Models/                   DeliveryTask, TaskStage
  Store/                    TaskStore + TaskPersisting (UserDefaults / in-memory)
  Views/                    ContentView, StatsHeaderView, StageFilterBar, TaskRowView, AddTaskView, EditTaskView, EmptyStateView
  Assets.xcassets/          app icon + accent colour
SpecBoardTests/             unit tests (validation, stages, progress, persistence, filtering, editing)
SpecBoardUITests/           XCUITest smoke tests (add/advance, validation, filters, edit)
specs/001-specboard-mvp/    worked spec + plan (reference example)
prompts/                    feature-spec, goal template, review checklist
.claude/skills/ios-dev/     iOS agent skill
mcp/                        MobileBuildMCP example config
scripts/                    test.sh, verify.sh, simulator_udid.py
.github/workflows/ci.yml    macOS GitHub Actions CI (tests)
docs/                       agentic-sdlc guide, screenshot, publishing & post templates
evals/rubric.md             agent-run scoring rubric
metrics/session-log.md      real agent-run metrics (two reference runs, 2026-12-30)
project.yml                 XcodeGen project definition
AGENTS.md / CLAUDE.md       agent instructions for this repository
```

## Honest scope

- This is a **reference starter**, not a production app: the UI is intentionally
  small so it can be reviewed in minutes.
- The five tasks visible on first launch are **demo data** that mirror the
  pipeline stages.
- `metrics/session-log.md` contains two **real self-reported agent runs** from
  2026-12-30 (stage filter and edit task); `evals/rubric.md` holds their
  self-assessed scores. Append a new row for every new run; do not overwrite
  the reference runs or invent numbers.
- No backend, accounts, analytics or third-party dependencies.
- The repository contains no proprietary code, client data or employer metrics.

## Publishing checklist

1. Change the bundle identifier from `com.example.SpecBoard` to your own in
   [`project.yml`](project.yml), then run `xcodegen generate`.
2. Replace `SpecBoard contributors` in [`LICENSE`](LICENSE) with your name.
3. Create a new GitHub repository and push this folder: see
   [`docs/publishing.md`](docs/publishing.md) for exact commands and topics.
4. Wait for the **CI** workflow to pass; add the badge to this README.
5. Append any new real agent runs to `metrics/session-log.md` and score them in
   `evals/rubric.md` (keep the two reference runs from 2026-12-30).
6. Use [`docs/linkedin-post-template.md`](docs/linkedin-post-template.md) to
   write your post — link the repository, not your internal work details.

## License

[MIT](LICENSE). You can fork, adapt and publish this starter.

Built with SwiftUI and XcodeGen. Optional simulator tooling:
[MobileBuildMCP](https://github.com/getsentry/MobileBuildMCP) (MIT, Sentry).
Conceptual inspiration: Anthropic's free
[The AI-native SDLC playbook](https://academy.claude.com/courses/ai-native-sdlc-playbook).
