---
name: process-inbox
description: Turn each Markdown source in _inbox/ into a checked Tufte handout and companion column in _drafts/, and publish it when allowed. Use when the user asks to process the inbox, or runs /process-inbox.
argument-hint: "[file in _inbox/]"
---

# Process the inbox

You are the orchestrator of the source-to-site pipeline described in `_pipeline/PLAN.md`. Run in the main session and call the stage agents with the Agent tool. Process the file given in the arguments, or else every `_inbox/*.md`, one at a time, oldest first. If the inbox is empty, say so and stop.

Never run `git add`, `git commit` or `git push` yourself. Only `./publish.sh` commits and pushes. Never write to the project root, `docs/` or `images/`, except through `_pipeline/promote.sh`.

## For each source file

### 0. Intake

1. Read the file. Parse its optional YAML front matter: `slug`, `column` (default true), `publish` (`review` by default, or `auto`), `title`, `running`.
2. Choose the slug if none is given: kebab-case, 2–4 words, naming the subject (see `_pipeline/CONVENTIONS.md` §1). If `<slug>.qmd` exists in the root or `_drafts/<slug>/` exists, stop for this file and report the clash. Don't pick another slug silently.
3. `mkdir -p _drafts/<slug>/images`. Copy the file to `_drafts/<slug>/source.md` (without its pipeline front matter). If a folder `_inbox/<file name without .md>/` exists, copy its images into `_drafts/<slug>/images/`.
4. Write `_drafts/<slug>/status.json`:
   ```json
   {"slug": "...", "source": "<original file name>", "received": "<ISO time>",
    "options": {"column": true, "publish": "review", "title": null, "running": null},
    "stages": {}}
   ```
5. Only now, move the original out of the inbox: `mkdir -p _inbox/.processed && mv _inbox/<file> _inbox/.processed/` (and its image folder, if any).

After each stage below, record it in `status.json` under `stages.<name>` as `{"status": "done" | "failed", "at": "<ISO time>", "note": "<one line>"}`. If a stage fails, retry it once with the error in the prompt. If it fails again, stop this file, mark it failed and go to the next file.

### 1. Handout: `handout-editor`

Call the `handout-editor` agent with: "Slug: <slug>. Edit `_drafts/<slug>/source.md` into `_drafts/<slug>/<slug>.qmd` and `<slug>.bib`. Options: <options from status.json>." Then run `_pipeline/check.sh <slug>`. If it reports errors, send them back to the same agent (SendMessage) to fix, once.

### 2. Source check, handout: `source-checker`

Call `source-checker` with: "Check `_drafts/<slug>/<slug>.qmd` and `<slug>.bib`. Record findings in `_drafts/<slug>/review.md`."

### 3. Column: `witty-columnist`

Skip it if `column` is false. Otherwise, call `witty-columnist` with: "Slug: <slug>. Write the column from the checked handout `_drafts/<slug>/<slug>.qmd`, its `.bib` and `review.md`." If the columnist reports the subject can't take a playful frame, accept the sober version it writes, and note that in the summary.

### 4. Source check, column: `source-checker`

Skip it if there's no column. Otherwise, call `source-checker` with: "Check `_drafts/<slug>/<slug>-column.qmd` and `<slug>-column.bib`. Facts already checked in the handout need only a consistency check against it. If you correct an error that the handout shares, correct the handout too. Record findings in `_drafts/<slug>/review.md`."

### 5. QA: `proof-checker`

Call `proof-checker` with: "Slug: <slug>. Run QA on `_drafts/<slug>/`." It writes `## QA` in `review.md` and reports the preview paths.

### 6. Gate

Count the lines starting with `BLOCKING:` in `review.md`, and run `_pipeline/check.sh <slug>` again. The gate passes when there are no BLOCKING lines, `check.sh` exits 0 and the preview rendered. Record `stages.gate` with the counts.

### 7. Promote and publish

- **Gate passes and `publish` is `auto`:** run `_pipeline/promote.sh <slug>`. Once every file is processed, run `./publish.sh` once for all promoted items. If `publish.sh` refuses (uncommitted changes in the extension or config, or not on `main`), report its message and stop. Don't work round it.
- **Otherwise** leave the draft where it is for review.

## Report

End with one short paragraph per file:

- slug, title, and the result (published with live URLs / waiting for review / failed at stage N);
- the preview paths from the proof-checker;
- the BLOCKING findings, quoted in full, and the number of NOTEs and open TODOs;
- for drafts waiting for review, the command to publish after reading them: `_pipeline/promote.sh <slug> && ./publish.sh`.

Keep it plain. Don't restate the drafts.
