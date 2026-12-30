# Session log — agent runs

Real agent runs on SpecBoard. Measurements are self-reported by the agent that
ran the task; only publish numbers you actually measured.

| Date | Task | Agent / model | Time to green PR | Iterations | Approx. cost | Regressions | Notes |
|---|---|---|---|---|---|---|---|
| 2026-12-30 | Stage filter (spec 002) | OpenCode agent / DeepSeek V4.1 Flash | 7 min | 1 | Not metered (subscription) | 0 | First test run green (21 tests, 4 unit + 1 UI added); manual simulator screenshot check of the filter bar; self-review found 0 issues. Tests were added after the implementation, see rubric. |
| 2026-12-30 | Edit a task (spec 003) | OpenCode agent / DeepSeek V4.1 Flash | 8 min | 3 | Not metered (subscription) | 0 | Tests first: red build (no `updateTask`), then UI test failed on text-field replacement, fixed with explicit field clear + retype; 25 tests green (21 unit + 4 UI); SwiftLint warning on test class length cleared with a scoped disable; manual simulator screenshot check of edit buttons. |

## Definitions

- **Time to green PR:** wall-clock time from picking the task to a verified green
  change ready to commit.
- **Iterations:** number of agent loops (prompt → change → test run) until green.
- **Approx. cost:** subscription share or API cost; estimate and label it as an
  approximation.
- **Regressions:** tests or behaviour broken elsewhere after the change.
