---
description: Dry-run a pull of the live OpenCode skills/references into this repo
---

Run `scripts/sync.sh pull --dry-run` and summarise the output: which files in `skills/homelab-ops`, `skills/ansible-authoring`, `skills/pr-comment-resolution` and `references/model-routing` would be added, changed or (without `--prune`) left alone. Flag anything that looks like a secret, a third-party skill, or `FINDINGS.md`. Do not run sync without `--dry-run`.
