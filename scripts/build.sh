#!/usr/bin/env bash
# Build the resume PDF. Usage: scripts/build.sh [public|private] [out.pdf]
#   public : no phone number (what GitHub publishes)
#   private: includes the phone from private.tex (local only, gitignored)
# Fails if stats.tex is missing or the PDF is not exactly 1 page.
set -euo pipefail
cd "$(dirname "$0")/.."
variant=${1:-public}; out=${2:-Abhinav_Singh_Resume.pdf}
[ -f stats.tex ] || { echo "stats.tex missing: run scripts/update_stats.py first" >&2; exit 1; }
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
cp resume.tex stats.tex "$work"/
[ "$variant" = private ] && cp private.tex "$work"/
( cd "$work" && pdflatex -interaction=nonstopmode -halt-on-error resume.tex >/dev/null && pdflatex -interaction=nonstopmode -halt-on-error resume.tex >/dev/null ) \
  || { echo "LaTeX build failed; log:" >&2; tail -30 "$work/resume.log" >&2; exit 1; }
pages=$(pdfinfo "$work/resume.pdf" | awk '/^Pages:/{print $2}')
[ "$pages" = 1 ] || { echo "resume is $pages pages, must be 1. Not publishing." >&2; exit 1; }
if [ "$variant" = public ] && pdftotext "$work/resume.pdf" - | grep -q 'Phone'; then echo "phone leaked into public build" >&2; exit 1; fi
cp "$work/resume.pdf" "$out"
echo "built $variant ($pages page) -> $out"
