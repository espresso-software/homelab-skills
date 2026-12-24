# Model routing reference

Used by the Auto and Orchestrator agents to pick the most cost-effective model for a task.
Edit this file to change routing; no agent config changes are needed.

Prices are USD per million tokens (input / output) from the provider catalog as of 2026-12-20.
Re-check with the `models` tool (provider `github-copilot`) before relying on them.

## Tiers

| Tier | Model | Price in/out | Variants | Good for |
| --- | --- | --- | --- | --- |
| Economy | github-copilot/gpt-6-luna | 0.1 / 0.5 | none..max | search, file mapping, docs edits, summaries, simple mechanical edits |
| Economy | github-copilot/claude-haiku-5.5 | 0.1 / 0.5 | low..max | same as above; alternative when luna struggles |
| Economy | github-copilot/mai-code-2-flash | 0.1 / 0.5 | low..max | small, well-specified code edits |
| Standard | github-copilot/claude-sonnet-5.5 | 2 / 10 | low..max | everyday implementation, tests, bug fixes (default) |
| Standard | github-copilot/gpt-6.2-sol | 2 / 10 | low..max | debugging, test writing, second opinion |
| Standard | github-copilot/gemini-4-hydrogen | 1.5 / 7.5 | low..xhigh | research, web/primary-source lookup |
| Premium | github-copilot/claude-opus-5.5 | 4 / 20 | low..max | complex refactors, cross-module changes, hard design |
| Premium | github-copilot/gemini-4-carbon | 4 / 20 | low..high | careful review |
| Premium | github-copilot/gpt-6.3-astra | 8 / 40 | low..max | architecture, adjudication, hardest reasoning |

## Rules

1. Start at the cheapest tier that can plausibly do the task well. Escalate only when the task needs it
   (ambiguity, wide blast radius, subtle correctness, previous failure at a lower tier).
2. Prefer a lower reasoning variant (`#low`, `#medium`) before moving to a more expensive model.
3. Cost is not only price: a cheap model that fails and gets rerun costs more. Use Standard for anything
   that edits production code unless the change is trivial and mechanical.
4. Read-only discovery (explorer, simple lookups) and docs-only edits default to Economy.
5. Reserve Premium for: complex refactors, architecture/migration planning, adjudication, security-sensitive
   review. Never use Premium for routine edits.
6. If the user names a model, use it.

## Default model per role (starting point, override per task)

| Subagent | Default | Cheaper when | More capable when |
| --- | --- | --- | --- |
| explorer | gpt-6-luna | always fine | huge or ambiguous codebase: gpt-6.2-sol |
| documentarian | gpt-6-luna | always fine | nuanced technical writing: claude-sonnet-5.5 |
| engineer | claude-sonnet-5.5 | trivial edit: gpt-6-luna or mai-code-2-flash | repeated failure: claude-opus-5.5 |
| test-engineer | claude-sonnet-5.5 | simple unit tests: gpt-6-luna | tricky concurrency/fixtures: gpt-6.2-sol |
| debugger | gpt-6.2-sol | obvious stack trace: claude-sonnet-5.5#low | elusive root cause: claude-opus-5.5 |
| researcher | gemini-4-hydrogen | quick fact check: gpt-6-luna | contested comparison: claude-sonnet-5.5 |
| reviewer | gemini-4-carbon | small diff: claude-sonnet-5.5 | risky or security-sensitive: claude-opus-5.5 |
| senior-engineer | claude-opus-5.5 | scoped refactor: claude-sonnet-5.5 | very large change: gpt-6.3-astra |
| architect | gpt-6.3-astra | small design question: claude-opus-5.5 | n/a |
| adjudicator | gpt-6.3-astra | simple tie-break: claude-opus-5.5 | n/a |
