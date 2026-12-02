#!/bin/sh
# preview.sh: render a draft handout and its column without touching the
# real site. Copies the project (minus docs/, .git/ and the working folders)
# to a scratch folder, puts the draft files in its root, and renders them
# there with the real extension.
#
#   _pipeline/preview.sh <slug>
#
# Prints the paths of the PDFs and HTML files. The scratch folder is
# ${TMPDIR:-/tmp}/tufte-preview/<slug> and is replaced on each run.
set -eu
cd "$(dirname "$0")/.."
project=$(pwd)

[ $# -eq 1 ] || { echo "usage: $0 <slug>" >&2; exit 2; }
slug=$1
draft=_drafts/$slug
[ -f "$draft/$slug.qmd" ] || { echo "No $draft/$slug.qmd" >&2; exit 1; }

scratch=${TMPDIR:-/tmp}
scratch=${scratch%/}/tufte-preview/$slug
rm -rf "$scratch"
mkdir -p "$scratch"

# The project, minus the site, history and working folders. Root handouts are
# left out too, so only the draft renders.
rsync -a \
  --exclude .git --exclude docs --exclude .quarto --exclude .DS_Store \
  --exclude _drafts --exclude _inbox --exclude _sources --exclude _pipeline \
  --exclude '/*.qmd' --exclude '/*.bib' \
  "$project/" "$scratch/"

for f in "$draft/$slug.qmd" "$draft/$slug.bib" "$draft/$slug-column.qmd" "$draft/$slug-column.bib"; do
  [ -f "$f" ] && cp "$f" "$scratch/"
done
if [ -d "$draft/images" ]; then
  mkdir -p "$scratch/images"
  cp -R "$draft/images/." "$scratch/images/"
fi

cd "$scratch"
status=0
for qmd in "$slug.qmd" "$slug-column.qmd"; do
  [ -f "$qmd" ] || continue
  echo "== Rendering $qmd"
  quarto render "$qmd" 2>&1 || status=1
done

echo
for out in docs/"$slug".pdf docs/"$slug".html docs/"$slug"-column.pdf docs/"$slug"-column.html; do
  [ -f "$out" ] && echo "Preview: $scratch/$out"
done
[ "$status" = 0 ] || echo "preview: render FAILED" >&2
exit $status
