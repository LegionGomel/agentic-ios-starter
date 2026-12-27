# Spec 001 — SpecBoard MVP

> Status: **implemented in this starter** (reference example of a spec that an
> agent can execute against). Use this format for new tasks and copy it into a
> new folder such as `specs/002-<feature>/spec.md`.

## 1. Problem

Small software tasks are hard to track when the "definition of done" lives only
in a chat or in someone's head. SpecBoard makes the delivery pipeline visible:
every task starts in **Spec**, carries an explicit **acceptance criterion**, and
moves through **Build → Verify → Review → Done** one step at a time.

The app itself is deliberately small. Its purpose is to be a public, runnable
example of an **agentic SDLC loop** on iOS: specs, tests, agent instructions and
guardrails live in the repository next to the code.

## 2. Users and jobs

| User | Job to be done |
|---|---|
| Developer / AI engineer | Capture a small task with a clear acceptance criterion and see how far it has progressed. |
| Agent (Claude Code, Codex, Copilot, etc.) | Read the repo, pick a task with clear boundaries, write tests first, implement, verify and report. |
| Reviewer | Check a change against acceptance criteria, tests and the review checklist. |

## 3. User stories and acceptance criteria

### US-1 — Add a task

As a user I want to add a task with a title and an acceptance criterion so that
the work starts with a clear definition of done.

- Given I open the "New task" sheet, when both fields are blank, then **Add** is
  disabled.
- Given I enter a title and an acceptance criterion, when I tap **Add**, then the
  task appears at the top of the list in the **Spec** stage.
- Given I enter leading/trailing whitespace, when the task is saved, then the
  title and criterion are trimmed.
- Given I enter only whitespace in either field, when I try to save, then no
  task is created.

### US-2 — Advance a task through the SDLC pipeline

As a user I want to move a task to the next stage so that the pipeline reflects
reality.

- Given a task in **Spec**, when I tap **Advance to Build**, then its stage badge
  becomes **Build**.
- Stages advance strictly in order: **Spec → Build → Verify → Review → Done**.
- Given a task is **Done**, then no advance action is shown and it stays in Done.
- Advancing a task updates its `updatedAt` timestamp.

### US-3 — Delete a task

As a user I want to remove a task so that the board stays relevant.

- Given a task row, when I swipe left and tap **Delete**, then the task
  disappears from the list and from persistence.

### US-4 — Progress summary

As a user I want to see delivery progress so that I know how many tasks are
done.

- Given N tasks with D in **Done**, the header shows `D of N delivered` and a
  ring with `D / N` percent (0% when empty).
- Progress updates immediately after a task advances or is added or deleted.

### US-5 — Persistence

As a user I want my tasks to survive relaunching the app.

- Given saved tasks, when the app launches again, then every task keeps its
  title, criterion, stage and timestamps.
- Given the user deleted every task, when the app launches again, then the
  board stays empty (sample tasks are not re-seeded over saved state).

### US-6 — First launch and empty state

- On the very first launch (no saved state), the app seeds five sample tasks —
  one per stage — so the pipeline is visible immediately.
- With zero tasks, the app shows an empty state explaining the pipeline and a
  button to add the first task.

## 4. Non-goals

- No backend, accounts, sync or analytics.
- No third-party dependencies or packages.
- No device builds, TestFlight or App Store submission in this starter.
- No drag-and-drop reordering, editing existing tasks, due dates or reminders.
- No custom persistence beyond `UserDefaults` JSON behind `TaskPersisting`.

## 5. Technical constraints

- iOS 17+, SwiftUI, Swift 5 language mode; XcodeGen project definition.
- State mutations live in `TaskStore` on the main actor.
- Persistence is abstracted by `TaskPersisting`; unit tests use
  `InMemoryTaskStore`.
- UI tests depend on stable accessibility identifiers.

## 6. Test plan

| Area | Test |
|---|---|
| Seeding / saved state | `TaskStoreTests.testSeedsSampleTasksWhenThereIsNoSavedState`, `testDoesNotReseedWhenSavedStateIsEmpty`, `testLoadsSavedTasksInsteadOfSeeding` |
| Add + validation | `testAddTaskTrimsWhitespaceAndStartsInSpec`, `testAddTaskRejectsBlankInput` |
| Advance rules | `testAdvanceMovesThroughEveryStageInOrder`, `testAdvanceUpdatesTimestampUsingDateProvider`, `testAdvanceUnknownTaskReturnsNil` |
| Delete | `testDeleteRemovesTaskAndPersists` |
| Progress | `testProgressAndCounts`, `testSampleTasksHaveValidCriteria` |
| Persistence | `testDeliveryTaskCodableRoundTrip`, `testUserDefaultsStoreRoundTripAndClear`, `testSavedStateIsReloadedByANewStore` |
| UI smoke | `SpecBoardUITests.testAddTaskAndAdvanceOneStage`, `testBlankTaskCannotBeSaved` |

## 7. Definition of Done

- [x] All acceptance criteria are implemented.
- [x] Unit and UI tests cover the behaviour and pass locally.
- [x] `./scripts/verify.sh` passes.
- [x] Agent instructions, spec and review checklist are present in the repo.
