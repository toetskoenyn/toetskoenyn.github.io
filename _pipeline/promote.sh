#!/bin/sh
# promote.sh: move an approved draft into the project so publish.sh will
# publish it.
#
#   _pipeline/promote.sh <slug>
#
# Moves <slug>.qmd/.bib and <slug>-column.qmd/.bib to the project root and
# the draft's images to images/ (renamed to <slug>-<name> if needed, with the
# references updated). Archives source.md and review.md to _sources/ as
# <slug>.md and <slug>-review.md, and moves anything else left in the draft
# folder (such as supplied PDFs) to _sources/<slug>-materials/.
# Refuses to overwrite anything. Doesn't commit or publish: run ./publish.sh.
set -eu
cd "$(dirname "$0")/.."

[ $# -eq 1 ] || { echo "usage: $0 <slug>" >&2; exit 2; }
slug=$1
draft=_drafts/$slug
[ -f "$draft/$slug.qmd" ] || { echo "No $draft/$slug.qmd" >&2; exit 1; }

_pipeline/check.sh "$slug" >/dev/null || {
  echo "check.sh fails for $slug; fix it first:" >&2
  _pipeline/check.sh "$slug" | grep '^ERROR' >&2
  exit 1
}

# ---- 1. Work out every move first, and refuse if any target exists ----------
moves=""
for f in "$slug.qmd" "$slug.bib" "$slug-column.qmd" "$slug-column.bib"; do
  [ -f "$draft/$f" ] || continue
  [ -e "$f" ] && { echo "Refusing: $f already exists" >&2; exit 1; }
  moves="$moves $f"
done
if [ -d "$draft/images" ]; then
  for img in "$draft"/images/*; do
    [ -f "$img" ] || continue
    name=$(basename "$img")
    case $name in "$slug"-*) target=$name ;; *) target=$slug-$name ;; esac
    [ -e "images/$target" ] && { echo "Refusing: images/$target already exists" >&2; exit 1; }
  done
fi
for f in "_sources/$slug.md" "_sources/$slug-review.md"; do
  [ -e "$f" ] && { echo "Refusing: $f already exists" >&2; exit 1; }
done

# ---- 2. Images, renaming references in the .qmd files ------------------------
if [ -d "$draft/images" ]; then
  mkdir -p images
  for img in "$draft"/images/*; do
    [ -f "$img" ] || continue
    name=$(basename "$img")
    case $name in "$slug"-*) target=$name ;; *) target=$slug-$name ;; esac
    if [ "$name" != "$target" ]; then
      for q in "$draft/$slug.qmd" "$draft/$slug-column.qmd"; do
        [ -f "$q" ] || continue
        python3 - "$q" "images/$name" "images/$target" <<'PY'
import sys
path, old, new = sys.argv[1:]
text = open(path, encoding="utf-8").read()
open(path, "w", encoding="utf-8").write(text.replace(old, new))
PY
      done
    fi
    mv "$img" "images/$target"
    echo "images/$target"
  done
fi

# ---- 3. Handout and column ---------------------------------------------------
for f in $moves; do
  mv "$draft/$f" "$f"
  echo "$f"
done

# ---- 4. Archive the source and the review, drop the draft --------------------
mkdir -p _sources
[ -f "$draft/source.md" ] && mv "$draft/source.md" "_sources/$slug.md"
[ -f "$draft/review.md" ] && mv "$draft/review.md" "_sources/$slug-review.md"
# Anything else left in the draft (supplied PDFs, extracted texts, status.json)
# is kept, not deleted: it may be the user's only copy.
rmdir "$draft/images" 2>/dev/null || true
if [ -n "$(ls -A "$draft")" ]; then
  keep=_sources/$slug-materials
  [ -e "$keep" ] && keep=$keep-$(date +%Y%m%d%H%M%S)
  mv "$draft" "$keep"
  echo "Kept the rest of the draft folder in $keep/"
else
  rmdir "$draft"
fi
echo "Promoted $slug. Run ./publish.sh to publish."
