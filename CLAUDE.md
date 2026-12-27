# Claude Code instructions — SpecBoard

@AGENTS.md

## Working in this repo

- Use the `ios-dev` skill in `.claude/skills/ios-dev/SKILL.md` for build, test
  and simulator verification steps.
- An optional MobileBuildMCP configuration example lives in
  `mcp/mobilebuildmcp.example.json`.
- Before editing, read the relevant spec in `specs/` and state the acceptance
  criteria you are implementing.
- After editing, run `./scripts/test.sh` and report the exact result. Never
  claim a pass without fresh test output.
