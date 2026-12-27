# AGENTS.md — SpecBoard

SpecBoard is a small SwiftUI reference app for an **agentic SDLC loop**:
spec → plan → test → build → verify → review → Done. It is a public starter,
so keep every change small, tested and safe to share.

## Read before changing code

1. `specs/001-specboard-mvp/spec.md` — behaviour and acceptance criteria
2. `specs/001-specboard-mvp/plan.md` — architecture and test plan
3. `prompts/review-checklist.md` — review gate

## Commands

| Goal | Command |
|---|---|
| Regenerate Xcode project (after `project.yml` changes) | `xcodegen generate` |
| Run unit + UI tests | `./scripts/test.sh` |
| Tests + SwiftLint (if installed) | `./scripts/verify.sh` |
| Open in Xcode | `open SpecBoard.xcodeproj` |

`./scripts/test.sh` picks an available iPhone simulator automatically. Set
`VERBOSE=1` to see the full `xcodebuild` output.

## Agentic SDLC workflow

1. **Spec:** read the relevant spec and restate the task, acceptance criteria
   and non-goals before editing anything.
2. **Plan:** list the files you will touch and the tests you will add. If the
   task is ambiguous, needs a new dependency, or leaves the stated boundary,
   stop and ask a human.
3. **Test first:** add a failing unit test in `SpecBoardTests/` (or a UI test in
   `SpecBoardUITests/`) that captures the requested behaviour.
4. **Build:** make the smallest implementation change in `SpecBoard/`.
5. **Verify:** run `./scripts/test.sh` and read the result. Never claim success
   without fresh command output. Fix failures instead of weakening tests.
6. **Review:** self-review with `prompts/review-checklist.md`.
7. **Record:** log the run in `metrics/session-log.md` if it is a real task.

## Architecture quick reference

- `SpecBoard/Models/` — `DeliveryTask`, `TaskStage` (pure value types)
- `SpecBoard/Store/` — `TaskStore` (`@MainActor ObservableObject`) and the
  `TaskPersisting` boundary (`UserDefaultsTaskStore`, `InMemoryTaskStore`)
- `SpecBoard/Views/` — SwiftUI views: `ContentView`, `StatsHeaderView`,
  `TaskRowView`, `AddTaskView`, `EmptyStateView`
- `SpecBoardTests/` — unit tests for store rules, persistence and progress
- `SpecBoardUITests/` — XCUITest smoke flows

## Boundaries and guardrails

- **Never** touch code signing, provisioning profiles, Apple ID credentials,
  App Store Connect keys, `*.p8`, `*.p12`, `*.mobileprovision`, `.env` files, or
  any secret. Do not print them in logs.
- **Simulator only.** Do not run device builds, TestFlight uploads, or anything
  that needs a signing identity.
- Keep changes inside the scope named in the task. Do not refactor unrelated
  code or reformat whole files.
- Do not add third-party dependencies without explicit approval.
- Do not delete, skip, or weaken existing tests to make the suite pass. If a
  test is wrong, explain why and propose a replacement test.
- One logical change per branch/PR. Keep diffs reviewable.
- Preserve existing accessibility identifiers: UI tests depend on
  `addTaskButton`, `titleField`, `acceptanceField`, `saveTaskButton`,
  `advance-<title>`, `stage-<title>`.

## Definition of Done

- [ ] Acceptance criteria from the spec are met
- [ ] New behaviour is covered by tests
- [ ] `./scripts/verify.sh` passes
- [ ] Review checklist completed
- [ ] Session log updated (for real tasks)

## Style

- iOS 17+, Swift 5 language mode, SwiftUI.
- Small value types; persistence behind `TaskPersisting`; state mutations in
  `TaskStore` on the main actor.
- Match the existing visual system: cards on `systemGroupedBackground`, capsule
  stage badges, SF Symbols, system semantic colours.
- Keep new UI elements accessible: labels for icon-only buttons, stable
  identifiers for UI tests.
