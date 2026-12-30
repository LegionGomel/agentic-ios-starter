# LinkedIn post templates

Replace every `<placeholder>` with your real details. Only include metrics you
actually measured and are allowed to share. Do not publish employer code,
client names, proprietary screenshots or internal numbers.

## English

> **I built a tiny iOS app to show how I run an agentic SDLC loop**
>
> SpecBoard is a small SwiftUI app where every task starts with a clear
> acceptance criterion and moves through **Spec → Build → Verify → Review →
> Done**.
>
> The app is small on purpose. What I really wanted to share is the workflow
> around it:
>
> 🔹 `specs/` — testable acceptance criteria before any code
> 🔹 `AGENTS.md` / `CLAUDE.md` — commands, boundaries and Definition of Done for the agent
> 🔹 `.claude/skills/ios-dev/` — an iOS skill for building and testing on the simulator
> 🔹 Unit + XCUITest + CI — the agent must show green test output, not just claim success
> 🔹 Guardrails — simulator only, no signing/secrets, no weakened tests, small reviewable diffs
> 🔹 Honest run log — time to green PR, iterations, review findings, approximate cost
>
> In my first real agent run on this repo (`<task>`), the loop took `<time>`
> across `<n>` iterations and `<n>` review findings; the PR is here: `<link>`.
>
> Repo (MIT, no third-party dependencies): `<repo link>`
>
> Next step: `<what you plan to test next>`.
>
> #iOS #Swift #SwiftUI #AIAgents #AgenticAI #SDLC #SpecDrivenDevelopment #MCP

## Русский

> **Собрал маленькое iOS-приложение, чтобы показать свой агентный SDLC-цикл**
>
> SpecBoard — небольшое SwiftUI-приложение, где каждая задача начинается с
> критерия приёмки и проходит путь **Spec → Build → Verify → Review → Done**.
>
> Само приложение намеренно маленькое. Главное — процесс вокруг него:
>
> 🔹 `specs/` — проверяемые критерии приёмки до написания кода
> 🔹 `AGENTS.md` / `CLAUDE.md` — команды, границы и Definition of Done для агента
> 🔹 `.claude/skills/ios-dev/` — iOS-скилл для сборки и тестов на симуляторе
> 🔹 Unit + XCUITest + CI — агент обязан показать зелёный вывод тестов, а не просто сказать «готово»
> 🔹 Guardrails — только симулятор, без signing/секретов, тесты не ослабляем, диффы маленькие
> 🔹 Честный журнал запусков — время до зелёного PR, итерации, замечания ревью, примерная стоимость
>
> В первом реальном запуске агента на этом репозитории (`<задача>`) цикл занял
> `<время>`, `<n>` итераций и `<n>` замечаний на ревью; PR здесь: `<ссылка>`.
>
> Репозиторий (MIT, без сторонних зависимостей): `<ссылка>`
>
> Что хочу проверить следующим шагом: `<план>`.
>
> #iOS #Swift #SwiftUI #AIAgents #AgenticAI #SDLC #SpecDrivenDevelopment #MCP

## First comment idea

> Built without any employer code or client data — the repo is a clean starter
> I can share publicly. Happy to hear feedback on the guardrails and metrics.

## What not to write

- ❌ "Certified in AI-native SDLC" — unless you actually earned a named credential.
- ❌ "Reduced delivery time by 80%" — without a measured, explainable baseline.
- ❌ Employer/client names or screenshots without written permission.
- ❌ Invented metrics, or numbers not backed by the real runs in `metrics/session-log.md`.
