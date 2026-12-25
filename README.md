# homelab-skills

OpenCode skills and references from `~/.config/opencode`, kept in git.

## Layout
- `skills/<id>/` – skills (`homelab-ops`, `ansible-authoring`, `pr-comment-resolution`; self-written only)
- `references/<name>/` – references (currently `model-routing`)
- `scripts/sync.sh`, `scripts/release.sh`, `VERSION`, `CHANGELOG.md`

`skills/homelab-ops/references/FINDINGS.md` is intentionally kept local-only (git-ignored, excluded from sync) because this repo is public. SKILL.md still references it; it exists only in the live copy.

Only `skills/` and `references/` are ever synced. Secrets, `opencode.json` and auth files are never touched.

## Sync
```
scripts/sync.sh pull    [--dry-run] [--prune]   # live ~/.config/opencode -> repo
scripts/sync.sh install [--dry-run] [--prune]   # repo -> ~/.config/opencode
```
Without `--prune` nothing is deleted. Only the dirs in the `ALLOW` list are synced; edit `ALLOW` in `sync.sh` to add more. Always `--dry-run` first. Override the live dir with `OPENCODE_DIR`.

## Versioning
SemVer, tags `vX.Y.Z`. Skill/reference content changes: minor (new content) or patch (fixes). Breaking layout changes: major.
Release: add notes under `[Unreleased]` in CHANGELOG.md, run `scripts/release.sh <major|minor|patch>`, review, then run the printed git commands.

## Working on this repo with OpenCode
The project `opencode.json` registers `./skills` (so the repo copy of `homelab-ops` loads here and overrides the live one), the `model-routing` reference, `AGENTS.md` as instructions, and permissions: git status/diff/log and `sync.sh --dry-run` are allowed; commit, tag, push, non-dry-run sync, `release.sh` and `gh` ask first; secrets, global `opencode.json`, `auth.json` and vault files are denied. Project commands in `.opencode/commands/`:
- `/sync-dry` – dry-run `sync.sh pull` and summarise.
- `/release-check <major|minor|patch>` – check CHANGELOG, VERSION and scan the diff for secrets before releasing.
