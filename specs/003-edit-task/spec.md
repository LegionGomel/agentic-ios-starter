# Spec 003 — Edit a task (implemented)

> Status: **implemented** (2026-12-30, OpenCode agent; red test-first run,
> then green on the third iteration after fixing the UI test's text replacement).

## 1. Problem

A task's title or acceptance criterion may need a correction after creation.
Right now the only way is to delete the task and add it again, losing its stage
and timestamps.

## 2. User story

As a user I want to edit a task's title and acceptance criterion so that I can
fix mistakes without losing its place in the pipeline.

## 3. Acceptance criteria

### Entry point and form

- [x] Each task row has an edit control (pencil icon) with accessibility
      identifier `edit-<title>` and label `Edit <title>`.
- [x] Tapping edit opens a sheet titled `Edit task` pre-filled with the task's
      current title and acceptance criterion.
- [x] The sheet has `Cancel` (`cancelEditButton`) and `Save`
      (`saveEditButton`) actions, with fields identified as `editTitleField` and
      `editAcceptanceField`.

### Validation and saving

- [x] `Save` is disabled while either field is blank or contains only
      whitespace.
- [x] Saving trims leading/trailing whitespace from both fields.
- [x] Saving updates only `title`, `acceptanceCriterion` and `updatedAt`
      (using the store's `dateProvider`); `id`, `stage` and `createdAt` stay
      unchanged.
- [x] The updated task is persisted and survives relaunch.
- [x] Cancelling makes no changes.
- [x] The list immediately shows the updated title and criterion; the stage
      badge and advance action remain correct for the task's current stage.
- [x] Trying to save blank input or editing an unknown task returns no change
      and does not corrupt existing tasks.

## 4. Test plan

Unit tests:

- updating title/criterion trims whitespace and keeps `id`, `stage`,
  `createdAt`, while `updatedAt` changes via `dateProvider`;
- updating with blank title or blank criterion is rejected;
- updating an unknown task id returns `nil`;
- updated values are persisted (reload with a new store shows them);
- existing advance/delete/progress tests still pass.

UI test:

- launch with `-uitest-reset`, add a task, tap edit on it, change the title and
  criterion, save, and assert the new title is visible and the stage badge is
  still `Spec`;
- opening edit and tapping Cancel leaves the title unchanged.

## 5. Non-goals

- Do not allow changing the stage inside the edit sheet.
- Do not add deletion to the edit sheet.
- Do not rename stages, add fields or change the persistence schema.
- No new dependencies; no backend or sync.

## 6. Boundaries and guardrails

- Add a small store method such as
  `updateTask(id:title:acceptanceCriterion:) -> DeliveryTask?` and test it.
- Reuse the visual style of `AddTaskView`; a separate `EditTaskView` is fine.
- Allowed files: `SpecBoard/Store/TaskStore.swift`,
  `SpecBoard/Views/AddTaskView.swift`, `SpecBoard/Views/TaskRowView.swift`,
  `SpecBoard/Views/ContentView.swift`, optional new
  `SpecBoard/Views/EditTaskView.swift`, tests.
- If you add a new Swift file, run `xcodegen generate`.
- Simulator only; no signing, secrets or new dependencies.
- Stop and ask if the change requires a data migration.

## 7. Definition of Done

- [x] Acceptance criteria met.
- [x] Unit and UI tests added and passing via `./scripts/verify.sh`.
- [x] Existing tests still pass; none weakened or deleted.
- [x] Review checklist completed and session logged by the human.
