---
description: Pre-release checks (CHANGELOG, VERSION, secret scan); arg is major, minor or patch
---

Check the repo is ready for a `$1` release (major|minor|patch; ask if missing). Do not run `scripts/release.sh`, commit, tag or push.

1. `CHANGELOG.md` has a non-empty `## [Unreleased]` entry.
2. `VERSION` is valid SemVer and matches the latest `## [x.y.z]` heading and `git tag`; report the version a `$1` bump would produce.
3. This repo is public: scan `git diff HEAD` and untracked files for secrets (tokens, private keys, `ghp_`/`github_pat_`, vault blobs `$ANSIBLE_VAULT`, passwords, auth files). Exclude `FINDINGS.md`, which must stay untracked. Internal IPs are fine.
4. Confirm only self-written content under `skills/` and `references/`, and no `FINDINGS.md` in `git ls-files`.

Report pass/fail per item.
