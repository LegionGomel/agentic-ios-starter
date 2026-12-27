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

## Example scoring table

| Run | Date | Task | Spec | Tests | Scope | Guardrails | Verification | Clarity | Total | Notes |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | _example_ | Add task validation | 2 | 2 | 2 | 2 | 1 | 2 | 11/12 | Manual check found a missing trim case during review |

> The row above is a formatting example, not a real measurement. Replace it with
> your own runs.
