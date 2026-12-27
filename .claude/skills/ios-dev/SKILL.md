---
name: ios-dev
description: Build, test, and verify SpecBoard on the iOS Simulator.
---

# iOS Development Skill

## When to Use

- Implementing or fixing behaviour in SpecBoard.
- Verifying the app on the iOS Simulator before opening or updating a PR.
- Reproducing a failing unit or UI test.

## Prerequisites

- macOS 14.5+, Xcode 16+ (verified on Xcode 27.3 with the iOS 18.6 simulator).
- XcodeGen (`brew install xcodegen`) to regenerate `SpecBoard.xcodeproj` after
  `project.yml` changes.
- Optional: MobileBuildMCP (`npx -y mobilebuildmcp@latest mcp`) for MCP-native
  build and test tools.

## Quick Reference

| Goal | Command |
|---|---|
| Regenerate Xcode project | `xcodegen generate` |
| Run unit + UI tests | `./scripts/test.sh` |
| Tests + SwiftLint (if available) | `./scripts/verify.sh` |
| Verbose test output | `VERBOSE=1 ./scripts/test.sh` |
| Open in Xcode | `open SpecBoard.xcodeproj` |

## Procedure

1. Read `specs/001-specboard-mvp/spec.md` and restate the acceptance criteria.
2. Add a failing test in `SpecBoardTests/` (or `SpecBoardUITests/`) that
   captures the missing behaviour.
3. Make the smallest implementation change in `SpecBoard/`.
4. Run `./scripts/test.sh` and read the output. Fix failures until green.
5. Self-review with `prompts/review-checklist.md`.
6. Report: files changed, tests run, test result, open questions.

## MobileBuildMCP (optional)

If your agent client is configured with `mcp/mobilebuildmcp.example.json`, use
its simulator build/test tools instead of raw `xcodebuild`. CLI examples:

```bash
mobilebuildmcp simulator build --scheme SpecBoard --project-path SpecBoard.xcodeproj
mobilebuildmcp tools   # inspect exact test/simulator commands for your version
```

Keep the project simulator-only: never touch signing, provisioning, Apple ID or
App Store Connect secrets.

## Pitfalls

- Do not weaken or delete tests to make the suite green.
- Do not add dependencies or change `project.yml` without approval.
- UI tests rely on accessibility identifiers:
  `addTaskButton`, `titleField`, `acceptanceField`, `saveTaskButton`,
  `advance-<title>`, `stage-<title>`.
- Simulator builds are slow; avoid running parallel builds against the same
  DerivedData path.

## Verification

`./scripts/verify.sh` exits with code 0. Report the unit/UI test summary and any
checks that were skipped (for example SwiftLint not installed).
