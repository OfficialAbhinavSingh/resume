#!/usr/bin/env bash
# Refresh live numbers, rebuild, and publish. Run by ~/Brain/.tools/brain-update.sh (every 30 min);
# does real work only when the numbers or the merged resume source changed.
#   1. git pull (picks up draft PRs you merged on GitHub)
#   2. live numbers from GitHub with your own gh token (counts private-repo PRs too)
#   3. public PDF (no phone) -> GitHub release 'latest' = the fixed link you share
#   4. private PDF (with phone) -> ~/Downloads/Abhinav_Singh_Resume.pdf
set -euo pipefail
cd "$(dirname "$0")/.."
exec 9>.publish.lock; flock -n 9 || exit 0
git pull -q --ff-only origin main 2>/dev/null || echo "git pull skipped (offline or diverged)" >&2
export GITHUB_TOKEN=$(gh auth token)
python3 -I scripts/update_stats.py > .stats.log
key=$(cat resume.tex stats.tex | sha256sum | cut -c1-16)
[ "$(cat .published 2>/dev/null)" = "$key" ] && [ "${1:-}" != --force ] && exit 0
scripts/build.sh private "$HOME/Downloads/Abhinav_Singh_Resume.pdf"
scripts/build.sh public Abhinav_Singh_Resume.pdf
gh release view latest >/dev/null 2>&1 || gh release create latest --title "Latest resume" --notes "Always the newest build."
gh release upload latest Abhinav_Singh_Resume.pdf --clobber
gh release edit latest --notes "Built $(date '+%Y-%m-%d %H:%M %Z') from $(git rev-parse --short HEAD). Live numbers: $(head -1 .stats.log)"
echo "$key" > .published
echo "published $key"
grep UNCLASSIFIED .stats.log >&2 || true
