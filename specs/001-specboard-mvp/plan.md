# Plan 001 — SpecBoard MVP (reference implementation)

> This plan records how the starter is structured. For new work, create
> `specs/002-<feature>/plan.md` before editing code.

## Architecture

- **Model** — `DeliveryTask` (value type, `Codable`, `Sendable`) and `TaskStage`
  (`Spec`, `Build`, `Verify`, `Review`, `Done`, with `next` and `order`).
- **State** — `TaskStore` (`@MainActor final class ... ObservableObject`):
  owns `[DeliveryTask]`, validates and trims new tasks, advances one stage at a
  time, deletes, computes `completedCount`, `activeCount`, `progress`, and
  persists after every mutation.
- **Persistence** — `TaskPersisting` protocol with:
  - `UserDefaultsTaskStore` (JSON-encoded array under one key; `clear()` removes
    the key so a fresh state is `nil`, while a saved empty array stays empty).
  - `InMemoryTaskStore` for previews and tests.
- **Views** — `ContentView` (List + toolbar), `StatsHeaderView` (progress ring
  and stage legend), `TaskRowView` (task card + stage badge + advance button),
  `AddTaskView` (sheet form), `EmptyStateView`.
- **App entry** — `SpecBoardApp`: creates the store; `-uitest-reset` launch
  argument clears persisted tasks before UI tests start.

## Files

| File | Responsibility |
|---|---|
| `SpecBoard/Models/DeliveryTask.swift` | Codable task model |
| `SpecBoard/Models/TaskStage.swift` | Stage enum and `next` transition |
| `SpecBoard/Store/TaskPersisting.swift` | Persistence boundary + UserDefaults/in-memory stores |
| `SpecBoard/Store/TaskStore.swift` | Business rules, progress, sample data |
| `SpecBoard/Views/ContentView.swift` | Main list, add sheet, swipe-to-delete |
| `SpecBoard/Views/StatsHeaderView.swift` | Progress ring + stage capsules |
| `SpecBoard/Views/TaskRowView.swift` | Task card, badge, advance action |
| `SpecBoard/Views/AddTaskView.swift` | New task form with validation |
| `SpecBoard/Views/EmptyStateView.swift` | Empty state |
| `SpecBoard/Views/TaskStage+UI.swift` | Stage colours, icons, action titles |
| `SpecBoardTests/TaskStoreTests.swift` | Unit tests for store, stages, persistence |
| `SpecBoardUITests/SpecBoardUITests.swift` | UI smoke tests for add + validation |

## Test plan

1. **Store rules (unit):** seeding, blank rejection, trimming, stage order,
   terminal Done, timestamping, delete, progress, sample data.
2. **Persistence (unit):** Codable round-trip, UserDefaults save/load/clear,
   relaunch with a new store instance.
3. **UI smoke (XCUITest):**
   - adding a task and advancing it from Spec to Build;
   - Add disabled for blank fields and after filling only the title.
4. **Verification gate:** `./scripts/verify.sh` (tests + SwiftLint when installed).

## Agent guardrails

- Boundaries: views + store + tests, simulator only, no secrets/signing.
- Stop and ask a human when: the behaviour is ambiguous, a new dependency or
  target is needed, or a test appears wrong.

## Task list (completed for this starter)

- [x] Define `DeliveryTask`, `TaskStage`, and stage transitions.
- [x] Implement `TaskStore` with validation, advancement, deletion, progress.
- [x] Add `TaskPersisting` with UserDefaults + in-memory implementations.
- [x] Build SwiftUI screens and accessibility identifiers.
- [x] Add unit tests for rules and persistence.
- [x] Add UI smoke tests for add/validation/advance.
- [x] Add XcodeGen project, scripts, CI workflow, agent instructions and docs.

## Out of scope

- Editing existing tasks, reordering, backend sync, analytics, App Store
  submission, custom design system.
