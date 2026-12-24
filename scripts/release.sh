#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

part="${1:-}"
case "$part" in major|minor|patch) ;; *) echo "usage: $0 <major|minor|patch>" >&2; exit 2 ;; esac

# Require non-empty [Unreleased] section
body="$(awk '/^## \[Unreleased\]/{f=1;next} /^## \[/{f=0} f' CHANGELOG.md | grep -v '^[[:space:]]*$' || true)"
[ -n "$body" ] || { echo "CHANGELOG.md has no entry under [Unreleased]" >&2; exit 1; }

IFS=. read -r maj min pat < VERSION
case "$part" in
  major) maj=$((maj+1)); min=0; pat=0 ;;
  minor) min=$((min+1)); pat=0 ;;
  patch) pat=$((pat+1)) ;;
esac
new="$maj.$min.$pat"
today="$(date +%F)"

echo "$new" > VERSION
sed -i "s/^## \[Unreleased\]/## [Unreleased]\n\n## [$new] - $today/" CHANGELOG.md

echo "VERSION bumped to $new and CHANGELOG updated. Review, then run:"
echo "  git add VERSION CHANGELOG.md skills references"
echo "  GIT_AUTHOR_NAME=\"Ty Foster (<Model>)\" GIT_COMMITTER_NAME=\"Ty Foster (<Model>)\" git commit -m \"release: v$new\""
echo "  git tag -a v$new -m \"v$new\""
echo "  git push origin main --follow-tags   # only after asking"
