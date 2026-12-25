# Changelog

All notable changes to this project are documented here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning: [SemVer](https://semver.org/).

## [Unreleased]

## [0.3.0] - 2026-12-25

### Added
- Skill `pr-comment-resolution`: validate human and automated PR feedback, fix substantiated causes in code, test, and rerun the relevant review/scanner on the changed revision where feasible; require explicit human approval before each GitHub comment reply or review-thread resolution.

## [0.2.0] - 2026-12-24

### Added
- Skill `ansible-authoring`: rules, new-role and review checklists, per-repo conventions, best practices with sources, and copy-paste skeletons for Ansible in the espresso-software repos.

## [0.1.4] - 2026-12-24

### Added
- Project `opencode.json` (skills, references, instructions, permissions) and `/sync-dry`, `/release-check` commands in `.opencode/commands/`.

### Changed
- `.gitignore` no longer ignores `opencode.json`/`.opencode/`; auth, env, keys and secrets stay ignored.
- Expanded `AGENTS.md` (public-repo rules, release flow, git rules) and README.

## [0.1.3] - 2026-12-24

### Removed
- Imported third-party skills; repo now contains only self-written skills.

## [0.1.2] - 2026-12-24

### Changed
- Topology resolved cloud-desk==developer, hypervisors VLAN 31, guest IP lookup result.

## [0.1.1] - 2026-12-24

### Removed
- FINDINGS.md from the public repo (kept local-only).

## [0.1.0] - 2026-12-24

### Added
- Initial import of skill `homelab-ops` and the `model-routing` reference.
- `scripts/sync.sh` and `scripts/release.sh`.
