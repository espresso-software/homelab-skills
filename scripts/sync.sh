#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIVE="${OPENCODE_DIR:-$HOME/.config/opencode}"
# Explicit allowlist (relative to both roots). Nothing else is synced.
ALLOW=(skills/homelab-ops skills/ansible-authoring skills/pr-comment-resolution references/model-routing)

usage() { echo "usage: $0 <pull|install> [--dry-run] [--prune]" >&2; exit 2; }

[ $# -ge 1 ] || usage
cmd="$1"; shift
flags=(-a --itemize-changes --exclude='.env' --exclude='*.key' --exclude='.vault_password' --exclude='.secret/' --exclude='FINDINGS.md')
for a in "$@"; do
  case "$a" in
    --dry-run) flags+=(--dry-run) ;;
    --prune) flags+=(--delete) ;;
    *) usage ;;
  esac
done

case "$cmd" in
  pull) src="$LIVE"; dst="$REPO" ;;
  install) src="$REPO"; dst="$LIVE" ;;
  *) usage ;;
esac

for p in "${ALLOW[@]}"; do
  [ -d "$src/$p" ] || { echo "skip (missing in source): $p" >&2; continue; }
  mkdir -p "$dst/$p"
  echo "== $p"
  rsync "${flags[@]}" "$src/$p/" "$dst/$p/"
done
