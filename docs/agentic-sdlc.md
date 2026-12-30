# The agentic SDLC loop in this starter

SpecBoard is not a product demo — it is a compact, readable example of how an
agent (Claude Code, Codex, GitHub Copilot, or any similar coding agent) can work
inside a disciplined software delivery loop on iOS.

```
        ┌──────────────┐
        │    SPEC      │  specs/001-.../spec.md
        │ problem + AC │  prompts/feature-spec.md
        └──────┬───────┘
               │
        ┌──────▼───────┐
        │    PLAN      │  specs/001-.../plan.md
        │ files + tests│  /goal prompt with completion contract
        └──────┬───────┘
               │
        ┌──────▼───────┐
        │    BUILD     │  AGENTS.md / CLAUDE.md / .claude/skills/ios-dev
        │ tests → code │  Claude Code / Codex / Copilot + MobileBuildMCP
        └──────┬───────┘
               │
        ┌──────▼───────┐
        │   VERIFY     │  ./scripts/test.sh
        │ unit + UI    │  xcodebuild + iOS Simulator (or MobileBuildMCP)
        └──────┬───────┘
               │
        ┌──────▼───────┐
        │   REVIEW     │  prompts/review-checklist.md
        │ human gate   │  small diff, no secrets, tests not weakened
        └──────┬───────┘
               │
        ┌──────▼───────┐
        │    DONE      │  metrics/session-log.md + evals/rubric.md
        └──────────────┘
```

The same stages are visible in the demo app: a task starts in **Spec** and moves
one step at a time to **Done**. The app is a mirror of the process, not just a
pretty UI.

## Stages, artifacts and gates

| Stage | Input | Artifacts in this repo | Gate to leave the stage |
|---|---|---|---|
| Spec | Problem + user story | `specs/001-specboard-mvp/spec.md`, `prompts/feature-spec.md` | Acceptance criteria are testable; non-goals listed |
| Plan | Spec | `specs/001-specboard-mvp/plan.md`, `prompts/goal-template.md` | Files and tests named; stop conditions explicit |
| Build | Plan + failing test | `AGENTS.md`, `CLAUDE.md`, `.claude/skills/ios-dev/SKILL.md` | Small change; tests added first; no secrets or signing touched |
| Verify | Code + tests | `scripts/test.sh`, `scripts/verify.sh`, `.github/workflows/ci.yml` | Fresh command output shows all tests green |
| Review | Diff + test output | `prompts/review-checklist.md` | Checklist satisfied; human approves the PR |
| Done | Approved change | `metrics/session-log.md`, `evals/rubric.md` | Result and lessons recorded honestly |

## Why the agent is not given the whole repository for free

`AGENTS.md` and `CLAUDE.md` give the agent a narrow, explicit contract:

- **Read first** — spec, plan and review checklist.
- **Commands** — one supported path to regenerate the project and run tests.
- **Boundaries** — simulator only; never touch signing, provisioning, Apple ID,
  App Store Connect keys or `.env` files; no new dependencies without approval.
- **Definition of Done** — criteria met, tests cover behaviour, `verify.sh`
  passes, checklist complete, session log updated.

This turns "ask the model for code" into a repeatable workflow that a reviewer
can audit.

## MobileBuildMCP and simulator verification

On macOS, agents can build and test iOS projects through
**[MobileBuildMCP](https://github.com/getsentry/MobileBuildMCP)** (MIT): it is an
MCP server and CLI for simulator builds, tests, logs and simulator control.

- Example generic MCP client configuration:
  `mcp/mobilebuildmcp.example.json` (`npx -y mobilebuildmcp@latest mcp`).
- CLI examples:
  ```bash
  mobilebuildmcp simulator build --scheme SpecBoard --project-path SpecBoard.xcodeproj
  mobilebuildmcp tools   # exact test/simulator commands for your installed version
  ```
- This repository's scripts use plain `xcodebuild` so they work even without an
  MCP server. Use MobileBuildMCP when your agent client supports MCP, or let the
  agent call `./scripts/test.sh` as a shell tool.

Tool choice is not the point: Claude Code, Codex, Copilot and Hermes Agent can
all follow the same spec → plan → test → code → verify → review loop.

## Guardrails in practice

1. **No secrets or signing assets in the agent's context.** Signing,
   provisioning profiles, Apple ID and App Store Connect keys are off-limits
   and excluded from `.gitignore`.
2. **Simulator-only workflow.** Device builds and TestFlight require signing and
   are outside the loop.
3. **Scope boundary.** One task = one small branch/PR limited to named files.
4. **Tests are the contract.** Write a failing test first; never delete or
   weaken a test just to get green.
5. **Evidence, not claims.** The agent must show fresh command output from
   `./scripts/test.sh`. "It should work" is not a result.
6. **Human review gate.** The reviewer checks spec compliance, diff size,
   guardrails, accessibility identifiers and test coverage.

## Measuring a run (honest metrics)

`metrics/session-log.md` contains two real self-reported agent runs from
2026-12-30 (stage filter and edit task). Append a row for each new run with:

| Metric | How to measure |
|---|---|
| Time to green PR | Wall-clock time from task start to a PR with green tests |
| Iterations | Number of agent loops (prompt → change → test) until green |
| Review findings | Issues caught in human review (spec drift, missing edge case, style) |
| Cost | Subscription share or API cost for the run (approximate) |
| Regressions | Tests or behaviour broken elsewhere after the change |

The `evals/rubric.md` file scores an agent run from 0 to 2 on six traits:
spec compliance, test-first evidence, scope discipline, guardrails, verification
quality, and diff clarity. Score your own runs (and the agent's).

## Honest scope and limitations

- This is a **reference starter**, not a production app. The sample UI is small
  on purpose so a reviewer can read the whole repository in a few minutes.
- The sample tasks in the app mirror the pipeline stages; they are demo data.
- The rows in `metrics/session-log.md` are **self-reported** measurements of the
  two reference runs on 2026-12-30. Add your own runs; never invent numbers.
- The repository contains no proprietary code, client data or work metrics.
- Architecture and UX trade-offs are documented in `specs/001-specboard-mvp/`.

## References

- [The AI-native SDLC playbook](https://academy.claude.com/courses/ai-native-sdlc-playbook) — free Anthropic course (14 lessons, 1.5 h)
- [Spec-driven development](https://github.com/github/spec-kit) — GitHub Spec Kit
- [Superpowers](https://github.com/obra/superpowers) — spec/plan/test workflow for coding agents
- [OpenSpec](https://github.com/Fission-AI/OpenSpec) — spec-driven workflow
- [MobileBuildMCP](https://github.com/getsentry/MobileBuildMCP) — iOS/macOS build & test MCP server (MIT)
- [OpenAI Codex](https://github.com/openai/codex) — alternative coding agent
- [Hermes Agent](https://github.com/NousResearch/hermes-agent) — MIT agent loop/runner
