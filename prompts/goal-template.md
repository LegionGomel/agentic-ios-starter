/goal
outcome: <one observable behaviour the app must have after this run>
verification: ./scripts/test.sh && <any focused test or simulator check>
constraints: <what must not change: signing, secrets, dependencies, unrelated files>
boundaries: <folders/files the agent may touch>
stop_when: <conditions that require a human: ambiguous UX, architecture change, missing access>
