# Publishing this starter on GitHub

## 1. Make it yours

- Replace `com.example.SpecBoard` in `project.yml` with your own bundle id,
  then run:
  ```bash
  xcodegen generate
  ./scripts/test.sh
  ```
- Replace `SpecBoard contributors` in `LICENSE` with your name.
- Optionally rename the app/scheme (if you rename `SpecBoard`, update README,
  scripts and AGENTS.md references accordingly).
- Do **not** add employer code, client data, internal screenshots or secrets.

## 2. Create the repository and push

Create an empty repository on GitHub (no README, no .gitignore), then:

```bash
cd agentic-ios-starter
git init -b main
git add .
git commit -m "feat: SpecBoard — agentic SDLC starter for iOS"
git remote add origin git@github.com:<your-handle>/agentic-ios-starter.git
git push -u origin main
```

(Use the HTTPS remote URL if you do not use SSH keys.)

## 3. Finish the repo page

1. **About → Description:**
   `Small SwiftUI app + agentic SDLC starter for iOS: spec → plan → test → verify → review, with AGENTS.md, an iOS agent skill, guardrails and honest metrics.`
2. **Topics:** `ios`, `swiftui`, `swift`, `ai-agents`, `agentic-ai`, `sdlc`,
   `spec-driven-development`, `mcp`, `xcodegen`, `claude-code`, `copilot`,
   `agentic-sdlc`.
3. Check **Actions** — the `CI` workflow runs unit + UI tests on a macOS runner.
4. Add the CI badge to README after the first green run:
   ```markdown
   ![CI](https://github.com/<your-handle>/agentic-ios-starter/actions/workflows/ci.yml/badge.svg)
   ```
5. Pin the repository on your GitHub profile.

## 4. Keep the demo real (recommended before posting)

1. Review the two reference runs already recorded in `metrics/session-log.md`
   and `evals/rubric.md` (2026-12-30: stage filter and edit task).
2. Run one more small task with your coding agent and append a new row to
   `metrics/session-log.md`; score it in `evals/rubric.md`.
3. Commit the updated metrics and link the PR in the post as proof of the loop.
4. Do not overwrite the reference rows — append new ones.

## 5. Safety check before publishing

- [ ] `git log` / `git status` show no secrets, `.env`, `.p8`, `.p12`, or
      provisioning profiles.
- [ ] No employer code, client names, internal tickets or private screenshots.
- [ ] All metrics are honest and labelled (self-reported / approximate where applicable).
- [ ] Bundle id and copyright are updated.
- [ ] CI is green.

## 6. LinkedIn

Use `docs/linkedin-post-template.md`. Put the GitHub link in the first
comment or in the post body, attach the screenshot or a short screen recording,
and avoid claiming any certification you have not earned.
