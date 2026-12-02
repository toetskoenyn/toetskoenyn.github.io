#!/bin/sh
# check.sh: fast lint of a draft handout and its column, no AI involved.
#
#   _pipeline/check.sh <slug>                 check _drafts/<slug>/
#   _pipeline/check.sh <slug> --dir <folder>  check the files in <folder>
#
# Checks <slug>.qmd and, if present, <slug>-column.qmd: front matter fields,
# that every @key is in the .bib, that images exist, no **bold**, at most two
# callouts, that the column links the handout, and that the slug is still free
# in the project root. Prints one line per problem and a TODO count.
# Exits 1 if there are errors (lines starting "ERROR"), 0 otherwise.
set -eu
cd "$(dirname "$0")/.."

[ $# -ge 1 ] || { echo "usage: $0 <slug> [--dir <folder>]" >&2; exit 2; }
slug=$1; shift
dir=_drafts/$slug
if [ "${1:-}" = "--dir" ]; then dir=${2:?--dir needs a folder}; fi
[ -d "$dir" ] || { echo "ERROR: no folder $dir" >&2; exit 1; }

python3 - "$slug" "$dir" <<'PY'
import os, re, sys

slug, folder = sys.argv[1], sys.argv[2]
errors, notes = [], []
draft = os.path.abspath(folder) != os.path.abspath(".")

def front_matter(text):
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    meta = {}
    for line in (m.group(1).splitlines() if m else []):
        k = re.match(r'([A-Za-z_-]+):\s*"?(.*?)"?\s*$', line)
        if k:
            meta[k.group(1)] = k.group(2)
    return meta, (text[m.end():] if m else text)

def strip_code_and_comments(body):
    body = re.sub(r"<!--.*?-->", "", body, flags=re.S)
    body = re.sub(r"^```.*?^```", "", body, flags=re.S | re.M)
    return body

def bib_keys(path):
    text = open(path, encoding="utf-8").read()
    return {k for t, k in re.findall(r"@(\w+)\s*\{\s*([^,\s]+)\s*,", text) if t.lower() != "comment"}

files = [f"{slug}.qmd"]
if os.path.exists(os.path.join(folder, f"{slug}-column.qmd")):
    files.append(f"{slug}-column.qmd")
elif draft:
    notes.append(f"NOTE: no {slug}-column.qmd")

for name in files:
    path = os.path.join(folder, name)
    if not os.path.exists(path):
        errors.append(f"ERROR: {name}: missing")
        continue
    text = open(path, encoding="utf-8").read()
    meta, body = front_matter(text)
    for field in ("title", "date", "running", "bibliography"):
        if not meta.get(field):
            errors.append(f"ERROR: {name}: front matter has no {field}")
    if meta.get("date") and not re.fullmatch(r"\d{4}-\d{2}-\d{2}", meta["date"]):
        errors.append(f"ERROR: {name}: date '{meta['date']}' is not YYYY-MM-DD")
    if len(meta.get("running", "")) > 70:
        notes.append(f"NOTE: {name}: running head is {len(meta['running'])} characters (aim for under 60)")

    clean = strip_code_and_comments(body)
    keys = set(re.findall(r"(?<![\w.@/])@([A-Za-z][\w:-]*[A-Za-z0-9])", clean))
    bib = meta.get("bibliography")
    if bib:
        bib_path = os.path.join(folder, bib)
        if not os.path.exists(bib_path):
            errors.append(f"ERROR: {name}: bibliography {bib} not found")
        else:
            missing = sorted(keys - bib_keys(bib_path))
            for k in missing:
                errors.append(f"ERROR: {name}: @{k} is not in {bib}")

    images = re.findall(r"!\[[^\]]*\]\(([^)\s]+)", clean) + re.findall(r'image\("([^"]+)"', body)
    for img in images:
        candidates = [os.path.join(folder, img), img]
        if not any(os.path.exists(c) for c in candidates):
            errors.append(f"ERROR: {name}: image {img} not found")
        elif draft and not os.path.basename(img).startswith(slug + "-"):
            notes.append(f"NOTE: {name}: image {img} will be renamed to {slug}-{os.path.basename(img)} on promotion")

    if "**" in clean:
        errors.append(f"ERROR: {name}: uses **bold** (renders as small caps; don't use it for emphasis)")
    callouts = len(re.findall(r"^:::\s*\{\.verdict", clean, re.M))
    if callouts > 2:
        errors.append(f"ERROR: {name}: {callouts} verdict callouts (at most 2)")
    for bad in re.findall(r"^#{3,} .*", clean, re.M):
        errors.append(f"ERROR: {name}: heading deeper than ##: {bad.strip()}")

    if name.endswith("-column.qmd") and f"{slug}.html" not in body:
        errors.append(f"ERROR: {name}: doesn't link the handout ({slug}.html)")

    todos = len(re.findall(r"<!--\s*TODO", text))
    words = len(re.findall(r"\w+", clean))
    notes.append(f"NOTE: {name}: about {words} words, {todos} TODO(s)")

if draft:
    for name in files:
        if os.path.exists(name):
            errors.append(f"ERROR: {name} already exists in the project root")

for line in errors + notes:
    print(line)
print("check: " + ("FAIL" if errors else "ok") + f" ({len(errors)} error(s))")
sys.exit(1 if errors else 0)
PY
