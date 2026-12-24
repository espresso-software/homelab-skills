# homelab-skills
Versioned copy of OpenCode skills/references. See README.md. Operating rules: `homelab-ops` skill (`skills/homelab-ops/SKILL.md`) and the global AGENTS.md. Project config: `opencode.json` (skills, references, permissions) and `.opencode/commands/` (`/sync-dry`, `/release-check`).

## Public repo rules
- This repo is public. Never add secrets, auth files, `.env*`, keys, vault values or tokens. Refer to secrets by name only.
- Never commit `FINDINGS.md` (local-only, git-ignored, excluded from sync).
- Only self-written skills and references; no imported third-party skills.
- Internal IPs, hostnames and VLANs are fine to include.
- Never copy the global `~/.config/opencode/opencode.json`, providers or MCP config. The project `opencode.json` is the only config tracked here.
- Only `skills/` and `references/` are synced; run `scripts/sync.sh ... --dry-run` first.

## Release flow
1. Add notes under `[Unreleased]` in `CHANGELOG.md` (run `/release-check` for the secret scan).
2. `scripts/release.sh <major|minor|patch>` bumps `VERSION` and the changelog; review the diff.
3. Commit, tag `vX.Y.Z`, then push `main --follow-tags`. Ask before each of these steps.

## Git
- Commit author: `Ty Foster (<Model>)` via `GIT_AUTHOR_NAME`/`GIT_COMMITTER_NAME`; `<Model>` is your own display name.
- Ask before commit, push, tag or release. Ask before any force-push.
- No history rewrites (amend, rebase, reset, filter) without explicit approval; never amend commits written under another name.
