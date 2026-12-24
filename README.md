# homelab-skills

OpenCode skills and references from `~/.config/opencode`, kept in git.

## Layout
- `skills/<id>/` – skills (currently `homelab-ops`; self-written only)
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
