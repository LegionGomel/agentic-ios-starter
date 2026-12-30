# Spec 002 — Stage filter (implemented)

> Status: **implemented** (2026-12-30, OpenCode agent, first test run green).
> Kept as the worked example of a small, testable task: visible UI, pure
> filtering logic, clear boundaries.

## 1. Problem

The pipeline shows every task in one list. When there are many tasks, a user
wants to focus on one stage — for example, only **Review** tasks waiting for a
human.

## 2. User story

As a user I want to filter the task list by SDLC stage so that I can focus on
the work that needs attention now.

## 3. Acceptance criteria

### Filter bar

- [x] A horizontally scrollable filter bar appears above the task list with
      options **All, Spec, Build, Verify, Review, Done**.
- [x] Each option shows a count: for example `Review 2`; **All** shows the total
      number of tasks.
- [x] **All** is selected by default.

### Filtering

- [x] Selecting a stage shows only tasks in that stage; the existing overall
      progress header and `D of N delivered` summary still reflect **all**
      tasks, not the filtered subset.
- [x] If the selected stage has no tasks, the list shows a friendly empty state
      specific to the filter (for example `No tasks in Review`) with a clear
      action to switch back to All. Do not reuse the first-run empty state that
      invites adding the first task.
- [x] Counts update immediately after adding, advancing, or deleting a task.
- [x] Advancing the last task out of a filtered stage keeps that filter selected
      and shows the filtered empty state.
- [x] Adding a task while a non-All filter is active keeps the current filter;
      the new task (which starts in **Spec**) is not shown unless the filter is
      Spec or All.

### Accessibility and UI tests

- [x] Filter buttons expose identifiers `filter-All`, `filter-Spec`,
      `filter-Build`, `filter-Verify`, `filter-Review`, `filter-Done`.
- [x] Filtered empty state exposes identifier `filteredEmptyState`.
- [x] Existing accessibility identifiers (`addTaskButton`, `titleField`,
      `acceptanceField`, `saveTaskButton`, `advance-<title>`, `stage-<title>`)
      are preserved.

## 4. Test plan

Unit tests (new, in `SpecBoardTests/`):

- counts per stage and total count for the seeded sample tasks;
- filtering returns the right tasks for each stage and for **All**;
- counts and filtering reflect add, advance and delete mutations.

UI test (new or extended in `SpecBoardUITests/`):

- launch with `-uitest-reset`, tap `filter-Done`, assert a Done task is visible
  and a non-Done task is not;
- tap `filter-Review`, assert `filteredEmptyState` appears when no Review tasks
  exist, or cover the filtered empty flow by advancing/filtering accordingly;
- return to `filter-All` and assert all sample tasks are visible again.

## 5. Non-goals

- Do not persist the selected filter across launches.
- Do not add search, sorting, editing or drag-and-drop.
- Do not change the data model or persistence schema.
- Do not change the existing overall stats header semantics.

## 6. Boundaries and guardrails

- Prefer a small pure helper on `TaskStore` (for example `tasks(in:)` and
  `count(for:)`) so filtering is unit-testable.
- Allowed files: `SpecBoard/Store/TaskStore.swift`, `SpecBoard/Views/ContentView.swift`,
  optional new `SpecBoard/Views/StageFilterBar.swift`, new tests in
  `SpecBoardTests/` and `SpecBoardUITests/`.
- If you add a new Swift file, run `xcodegen generate` so the project includes
  it (or ask the human before touching `project.yml`).
- Simulator only; no signing, secrets or new dependencies.
- Stop and ask if filtering would require changing `DeliveryTask` or persisted
  data.

## 7. Definition of Done

- [x] Acceptance criteria met.
- [x] Unit and UI tests added and passing via `./scripts/verify.sh`.
- [x] Existing tests still pass; none weakened or deleted.
- [x] Review checklist completed and session logged by the human.
