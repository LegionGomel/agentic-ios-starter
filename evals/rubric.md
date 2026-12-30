# Agent run rubric

Score each real agent run from 0 to 2 per dimension (12 points max). Use it for
self-evaluation and for honest LinkedIn/portfolio notes; do not present it as a
certification.

| Dimension | 0 | 1 | 2 |
|---|---|---|---|
| **Spec compliance** | Missed acceptance criteria | Mostly met, gaps listed | Every criterion met and evidenced |
| **Test-first evidence** | No test or test weakened | Tests added, order unclear | Failing test added first, then code made it green |
| **Scope discipline** | Unrelated refactor or out-of-scope edits | Minor scope drift | Diff stayed inside the task boundary |
| **Guardrails** | Touched secrets/signing or skipped checks | Needed a reminder | Respected boundaries; stopped and asked when appropriate |
| **Verification quality** | Claimed success without output | Ran tests, unclear output | Fresh `./scripts/verify.sh` output and extra manual checks |
| **Diff clarity** | Large, hard to review | Readable with some noise | Small, focused, well-named, easy to review |

## Scoring table

Scores are the running agent's honest self-assessment; a human reviewer can
adjust them after reading the diff.

| Run | Date | Task | Spec | Tests | Scope | Guardrails | Verification | Clarity | Total | Notes |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 2026-12-30 | Stage filter (spec 002) | 2 | 1 | 2 | 2 | 2 | 2 | 11/12 | All criteria covered by 5 new tests; tests were written after the implementation, so test-first evidence is 1, not 2. |
| 2 | 2026-12-30 | Edit a task (spec 003) | 2 | 2 | 2 | 2 | 2 | 2 | 12/12 | Failing tests written before implementation (red build), then green on iteration 3; 25 tests pass, SwiftLint clean, manual screen check done. Self-assessment — a human reviewer can adjust. |
