# Session log — agent runs

Template for recording real agent runs on SpecBoard. The first row is a clearly
marked example; replace it with your own measurements. Only publish numbers you
actually measured.

| Date | Task | Agent / model | Time to green PR | Iterations | Approx. cost | Regressions | Notes |
|---|---|---|---|---|---|---|---|
| _example (not real)_ | Add task validation | Claude Code | 22 min | 3 | ~$0.40 | 0 | Review caught a missing trim test |

## Definitions

- **Time to green PR:** wall-clock time from picking the task to opening a PR
  with green CI.
- **Iterations:** number of agent loops (prompt → change → test run) until green.
- **Approx. cost:** subscription share or API cost; estimate and label it as an
  approximation.
- **Regressions:** tests or behaviour broken elsewhere after the change.
