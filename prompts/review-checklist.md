# Review checklist — SpecBoard

Use this as a self-review gate before opening or updating a PR.

## Spec compliance

- [ ] Every acceptance criterion from the spec is met, or gaps are listed.
- [ ] Non-goals were not changed.
- [ ] Behaviour matches the UI copy and stage names (Spec, Build, Verify, Review, Done).

## Tests and evidence

- [ ] New behaviour is covered by a unit or UI test.
- [ ] `./scripts/verify.sh` was run on the final code and passed.
- [ ] No tests were deleted, skipped or weakened without explanation.
- [ ] Test output is quoted in the PR description or agent report.

## Scope and clarity

- [ ] Diff stays inside the task boundary; unrelated refactors are out.
- [ ] No new dependencies without approval.
- [ ] Naming and structure match the existing codebase.
- [ ] No dead code, debug prints or commented-out blocks.

## Safety and guardrails

- [ ] No signing assets, Apple ID credentials, App Store Connect keys, `.env`
      files or secrets were read, printed or modified.
- [ ] Simulator-only workflow; no device or TestFlight actions.
- [ ] Persistence stays behind `TaskPersisting`; no sensitive data written to
      `UserDefaults`.

## Accessibility and UX

- [ ] Icon-only buttons have accessibility labels.
- [ ] Existing accessibility identifiers are preserved.
- [ ] Text scales without clipping at larger Dynamic Type sizes (spot-check).

## Process

- [ ] Session logged in `metrics/session-log.md` (for real tasks).
- [ ] Open questions and follow-ups are listed explicitly.
