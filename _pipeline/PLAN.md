# Source-to-site pipeline: plan

Goal: drop a Markdown source (a NotebookLM synthesis, a draft article) into a folder. Agents turn it into (1) a Tufte handout in this project's format and (2) a companion column in a playful, behavioural-economics voice, check both, and publish them to https://toetskoenyn.github.io/.

This file is the brief for every agent that builds or runs the pipeline. The prompts in §9 each point back here.

**Status (2 December 2026):** prompts 1–5 and 7 are built. `CONVENTIONS.md`, `VOICE.md`, the four agents in `.claude/agents/`, `check.sh`, `preview.sh`, `promote.sh`, `run.sh`, the launchd plist, and the `/process-inbox` skill are in place. Processed inbox files move to `_inbox/.processed/`. Still open: the permissions allowlist in `.claude/settings.json`, which headless runs need, and the launchd agent, which isn't loaded yet.

---

## 1. What exists today

| Piece | State |
|---|---|
| Format | `_extensions/tufte` (Typst template, `tufte.lua` filter, tokens). The Markdown conventions are listed at the top of `tufte.lua`. The look is specified in `_design/style-guide.md`. |
| Render + publish | `publish.sh` rebuilds `index.qmd`, renders every root `.qmd` to `docs/`, commits `docs`, root `*.qmd`, `*.bib` and `images/`, pushes, and waits for Pages. `--no-push` renders only. |
| Column voice | `.claude/agents/witty-columnist.md` (untracked). Writes about 800 words and lists its sources as numbered notes. |
| Worked example | `_sources/research-2.md` → `fugger-reformation.qmd` + `.bib` (handout); `_sources/fugger-reformation-column.md` → `fugger-reformation-column.qmd` + `.bib` (column). These are the human-approved reference outputs. |
| Parked | `_sources/research-1.md` → `_sources/ethno-nationalist-education.qmd`, not published, with open TODOs. |

What the manual steps did, and the pipeline has to reproduce:

1. **Editing the handout.** Cut the academic inflation ("PhD-level", "highly predatory", "wealthiest citizen in recorded history"). Write plain British English. Add `title`, `subtitle`, `date`, `running` and `bibliography` front matter, and an opening block (margin note, italic name line, small-caps tags). Use numbered `#` sections, one `[...]{.newthought}` per section, at most one `.verdict` callout, pipe tables, and `[@key]` citations. Extract the source's bibliography into a `.bib`.
2. **Checking.** Anything that couldn't be verified gets a `<!-- TODO: ... -->` comment that says what is unchecked and why.
3. **Column.** The columnist works from the finished handout, not the raw source. The column opens with a margin note linking to the handout and marks section openings with newthoughts. Its citations are `[@key]` with page suffixes, and it has its own `.bib`.

## 2. Risks the design has to handle

- **Anything in the root gets published.** `publish.sh` adds every root `.qmd`, so drafts must live in a folder starting with `_` until they are approved.
- **The repo is public.** A `username.github.io` repo is public, so `_inbox/`, `_drafts/` and `_sources/` must never be committed. Today that rests on `publish.sh` choosing what to `git add`. Make it explicit in `.gitignore`, so a stray `git add -A` by an agent can't leak raw sources.
- **NotebookLM citations can be wrong or invented.** Its bibliographies look plausible. The fact-check is the stage that matters most, and it has to be able to block publication.
- **The voice.** Describe the traits (reframing, the sense in "irrational" choices, everyday openings, a turn at the end) rather than telling the agent "write as Rory Sutherland". Naming him pulls in his catchphrases and stock examples. The column is the site owner's work: it must not be attributed to him, and must not quote him unless it cites a real source.
- **Subagents can't start subagents.** The orchestrator must run in the main Claude Code session (a project skill, or `claude -p` headless), and call the stage agents from there.
- **Preview renders must not touch `docs/`.** Preview in a scratch copy of the project.
- **`publish.sh` refuses to run** while `_extensions`, `_quarto.yml`, `_environment`, `_design` or `publish.sh` have uncommitted changes. Commit pipeline changes before the first publish.

## 3. Folder layout

```
_inbox/                    drop zone (git-ignored)
  my-article.md            the source; optional front matter (§4)
  my-article/              optional: images for it
_drafts/<slug>/            work in progress (git-ignored)
  source.md                untouched copy of the input
  <slug>.qmd, <slug>.bib                 handout
  <slug>-column.qmd, <slug>-column.bib   column
  images/                  images used by either
  review.md                fact-check and QA findings
  status.json              stage, timestamps, verdicts
_sources/                  archive of processed sources (git-ignored)
_pipeline/                 this plan, conventions, scripts (committed)
  PLAN.md  CONVENTIONS.md  VOICE.md
  preview.sh  check.sh  promote.sh  run.sh
.claude/agents/            stage agents (committed)
.claude/skills/process-inbox/SKILL.md   orchestrator (committed)
```

## 4. Inbox file options

A dropped file may start with optional YAML. Every key is optional:

```yaml
---
slug: fugger-loan          # default: derived from the title, kebab-case, ≤ 4 words
column: true               # false = handout only
publish: review            # review (default) | auto
title: "..."               # overrides the editor's choice
running: "..."
---
```

`publish: auto` publishes without a human look, but only if the gate (§6) passes. Keep the default at `review` until a few runs have gone through cleanly.

## 5. Stages

| # | Stage | Who | Input → output |
|---|---|---|---|
| 0 | Intake | orchestrator | `_inbox/x.md` → `_drafts/<slug>/source.md`, `status.json`. Refuses a slug that already exists at the root or in `_drafts` (updates come later, §8). |
| 1 | Handout edit | `handout-editor` agent | `source.md` → `<slug>.qmd`, `<slug>.bib`. Follows `CONVENTIONS.md`. Marks every doubtful claim with a TODO. |
| 2 | Source check | `source-checker` agent | Checks every `.bib` entry exists (DOI, ISBN, publisher or library catalogue), and checks numbers, dates and direct quotations against something it can actually read. Fixes what it can confirm. Writes findings to `review.md`, each one **blocking** or **note**. |
| 3 | Column | `witty-columnist` agent (upgraded) | Checked handout → `<slug>-column.qmd`, `.bib`. Uses only facts in the handout plus new sources it verifies itself. |
| 4 | Column check | `source-checker` again | Same checks on the column's new claims and sources. |
| 5 | QA | `proof-checker` agent | Runs `check.sh` and `preview.sh`, reads the warnings, and spot-checks the PDF and HTML against `_design/style-guide.md` §15. Adds findings to `review.md`. |
| 6 | Gate | orchestrator | Pass = no blocking findings, `check.sh` clean, both render without errors. |
| 7 | Promote + publish | orchestrator | `promote.sh <slug>` moves the `.qmd`/`.bib` files and images to the root and `images/`, and archives `source.md` to `_sources/<slug>.md`. Then `./publish.sh`. With `publish: review`, it stops after stage 6 and tells you what to look at. |

**Blocking:** an invented or misattributed source, a quotation not found in its source, a number or date the source contradicts, a defamatory claim about a living person, a render error.
**Note:** a claim that is plausible but unverified (stays as a TODO comment, as in the current column), a style nit.

## 6. Scripts

- `check.sh <slug>`: a fast lint with no AI. It checks: the front matter has `title`, `date`, `running` and `bibliography`; every `@key` resolves in the `.bib`; image paths exist; there's no `**bold**` (it renders as small caps; allow it only if intended); at most one `.verdict`; the slug is free at the root. It counts TODOs. Exit 0/1, with one line per problem.
- `preview.sh <slug>`: rsyncs the project minus `docs/` and `.git/` to a scratch directory, copies the draft files into its root, runs `quarto render <slug>.qmd` (and the column) there, and prints the paths of the PDF and HTML. It never writes to the real `docs/`.
- `promote.sh <slug>`: moves files from `_drafts/<slug>/` into place, rewrites image paths to `images/<slug>-*.jpg`, archives the source and deletes the draft folder. It refuses if a target file exists.
- `run.sh`: the headless entry point (§7). It takes a lock file so two runs can't overlap.

## 7. Triggers

1. **By hand (start here).** In Claude Code, `/process-inbox`, or `/process-inbox <file>`.
2. **Headless.** `_pipeline/run.sh` runs `claude -p "/process-inbox" --permission-mode acceptEdits` with an allowlist in `.claude/settings.json` for `quarto`, `./publish.sh`, the `_pipeline/*.sh` scripts, `git status/add/commit/push`, WebSearch and WebFetch. It logs to `_pipeline/logs/` (git-ignored).
3. **Folder watch (optional, last).** A `launchd` agent (`~/Library/LaunchAgents/…plist`) with `WatchPaths` on `_inbox/` calls `run.sh`. On finishing, the run sends a macOS notification (`osascript -e 'display notification …'`) with the verdict and the preview path.

Don't use GitHub Actions for the editing. It would mean pushing raw sources to the public repo, and installing Typst 0.15 + Quarto on CI.

## 8. Later

- Updates: re-running on an existing slug, producing a diff for review instead of refusing.
- One `.bib` per pair instead of two.
- A rule for images, captions and credits when the source has none (currently: no images rather than invented ones).

---

## 9. Prompts

Run them in order, one per Claude Code session, and review each before starting the next. Each one is self-contained.

### Prompt 1: Housekeeping

```
Read _pipeline/PLAN.md, §2–3.

1. Add to .gitignore: _inbox/, _drafts/, _sources/, _pipeline/logs/.
   Check that git status still shows nothing from _sources/ as untracked.
2. Create _inbox/ and _drafts/. They are ignored, so nothing to commit; the
   scripts must also mkdir -p them.
3. Revert the whitespace-only change to tufte-typst.code-workspace.
4. Commit .gitignore, _pipeline/PLAN.md and .claude/agents/witty-columnist.md
   on main with a plain message. Don't push.
Report what changed.
```

### Prompt 2: Conventions and voice guides

```
Read _pipeline/PLAN.md, then _extensions/tufte/tufte.lua (header comment),
_design/style-guide.md, and the two published handouts with their .bib files:
fugger-reformation.qmd and fugger-reformation-column.qmd. Compare them with
their raw sources in _sources/ (research-2.md and fugger-reformation-column.md)
to see what the human editing changed.

Write two files, each short enough for an agent to hold in mind (aim < 250 lines):

_pipeline/CONVENTIONS.md: the contract for any handout or column .qmd:
- front matter fields and their style (title in sentence case, subtitle,
  running "Title · short theme", ISO date, bibliography)
- the opening block (margin note, italic name line, small-caps tag line)
- every supported construct from tufte.lua, with a one-line example each
- citation rules: [@key, page] in the margin, @key in prose, .bib entry style
  (biblatex fields actually used in the existing .bib files)
- TODO comment rule for unverified claims
- prose rules shown by the edits: British spelling, plain words, no academic
  inflation, no bold for emphasis, short paragraphs, numbered # sections
- image rules (images/<slug>-name.jpg, alt text, credit and licence in caption)
- a before/after table of 6–8 real edits from research-2.md → handout.

_pipeline/VOICE.md: the column voice, described by traits, not by naming any
real writer: everyday opening anecdote, one central reframing, the sense in
the apparently irrational choice, short paragraphs, dry asides, a closing
line that turns the argument. Length 800–1,200 words. Structure seen in
fugger-reformation-column.qmd (margin note linking the handout, italic
standfirst, newthoughts). Hard rules: no claim that isn't in the handout or
newly sourced and checked; never imitate or attribute lines to real
columnists; no lists.

Commit both files.
```

### Prompt 3: Stage agents

```
Read _pipeline/PLAN.md §5, _pipeline/CONVENTIONS.md and _pipeline/VOICE.md.
Create or update these Claude Code subagents in .claude/agents/ (frontmatter:
name, description, tools; keep the system prompts tight and point at the two
guides rather than copying them):

1. handout-editor (Read, Write, Edit, Grep, Glob)
   In: _drafts/<slug>/source.md. Out: <slug>.qmd and <slug>.bib in the same
   folder. Restructures the source into the handout form, keeps every claim
   tied to a citation, extracts or rebuilds the bibliography (from a BibTeX
   block, a numbered list or inline mentions), and adds a TODO comment for
   any claim or source it doubts. Never invents a source or a page number.
   Ends by listing the TODOs it left.

2. source-checker (Read, Edit, Write, WebSearch, WebFetch, Grep)
   In: a .qmd + .bib. Checks each .bib entry against a real record (DOI
   resolver, publisher, WorldCat or library catalogue, archive.org). Checks
   numbers, dates and quotations against a page it actually read; a search
   snippet alone counts as unverified. Corrects .bib details it confirms.
   Appends findings to review.md as "BLOCKING:" or "NOTE:" lines with the
   claim, the location (section heading), what it found and the URL. Doesn't
   rewrite prose beyond fixing a confirmed fact or adding a TODO.

3. witty-columnist (update the existing file)
   In: the checked handout + review.md. Out: <slug>-column.qmd + .bib,
   following VOICE.md and CONVENTIONS.md directly (no intermediate numbered
   notes). Reuses handout .bib keys; any new source must be one it has read.
   Links the handout in the opening margin note as <slug>.html.

4. proof-checker (Read, Bash, Grep, Glob, Write)
   Runs _pipeline/check.sh and _pipeline/preview.sh for the slug, reads all
   warnings, opens the PDF text (pdftotext if available) to check the
   opening block, sections and citations rendered, and records findings in
   review.md. Doesn't edit the .qmd.

Commit the agents.
```

### Prompt 4: Scripts

```
Read _pipeline/PLAN.md §3, §6 and publish.sh. Write, in POSIX sh like
publish.sh (Python 3 inline is fine for parsing), with a header comment in
the same style:

- _pipeline/check.sh <slug> [--dir _drafts/<slug>]
- _pipeline/preview.sh <slug>
- _pipeline/promote.sh <slug>

Follow the behaviour in §6 exactly. preview.sh must not write to the real
docs/ or leave .typ files behind; the scratch copy goes under
${TMPDIR:-/tmp}/tufte-preview/<slug>. promote.sh must refuse to overwrite.

Test them on a fixture: copy fugger-reformation-column.qmd and its .bib into
_drafts/test-fixture/ renamed to test-fixture-column.*, run check.sh and
preview.sh, confirm docs/ and git status are unchanged, then delete the
fixture. Show the output. Commit the scripts.
```

### Prompt 5: Orchestrator skill

```
Read _pipeline/PLAN.md (all of it). Create the project skill
.claude/skills/process-inbox/SKILL.md (frontmatter: name, description,
argument-hint "[file]"). It runs in the main session and:

1. Lists _inbox/*.md (or the file given). For each, in turn:
2. Intake: parse optional front matter (§4), derive the slug, refuse
   collisions, create _drafts/<slug>/, copy the source and images, write
   status.json, and remove the file from _inbox/ only once copied.
3. Runs the stages in §5 by calling the subagents handout-editor,
   source-checker, witty-columnist (skip if column: false), source-checker on
   the column, proof-checker. After each stage, update status.json. If a
   stage fails twice, stop that item and record why.
4. Gate (§5, stage 6): read review.md. Count BLOCKING lines.
5. If the gate passes and publish is auto: promote.sh, then ./publish.sh, and
   report the live URLs. Otherwise stop and report: slug, preview paths,
   blocking findings, TODO count, and the exact command to publish after
   review ("_pipeline/promote.sh <slug> && ./publish.sh").
6. Ends with a one-paragraph summary per item.

The skill must never run git add on anything outside what publish.sh adds,
and never push except through publish.sh.

Commit the skill.
```

### Prompt 6: Dry run against the known answer

```
Test the pipeline on a source whose approved output we already have.

1. Copy _sources/research-2.md to _inbox/ with front matter:
   slug: pipeline-test, publish: review.
2. Run /process-inbox.
3. Compare _drafts/pipeline-test/ with fugger-reformation.qmd and
   fugger-reformation-column.qmd: structure, front matter, citation
   handling, TODOs, tone, length. Did the source-checker catch the problems
   the human edit caught (inflated claims, unverifiable details)?
4. List the gaps and fix them in CONVENTIONS.md, VOICE.md or the agent
   prompts — not in the draft. Re-run once and compare again.
5. Delete _drafts/pipeline-test/ afterwards. Don't publish anything.
Report the comparison and the changes made.
```

### Prompt 7: Headless run and folder watch

```
Read _pipeline/PLAN.md §7.

1. Write _pipeline/run.sh: cd to the project, take a lock
   (_pipeline/.lock via mkdir), run
   claude -p "/process-inbox" --permission-mode acceptEdits
   logging to _pipeline/logs/<timestamp>.log, release the lock, then send a
   macOS notification with the last summary line.
2. Add the narrowest allowlist to .claude/settings.json that lets that run
   finish without prompts (quarto, the _pipeline scripts, ./publish.sh,
   git status/diff/add/commit/push, pdftotext, WebSearch, WebFetch). Show
   me the list before writing it.
3. Write a launchd plist, saved as _pipeline/com.toetskoenyn.tufte-inbox.plist,
   with WatchPaths on the absolute _inbox path and ThrottleInterval 60,
   calling run.sh. Don't load it; print the launchctl command for me.
4. Test run.sh once with an empty inbox and once with a tiny two-paragraph
   test source (publish: review), then clean up.
Commit everything except logs.
```

### Prompt 8 (when ready): First real article

```
I've put <file> in _inbox/. Run /process-inbox. When it stops for review,
summarise review.md for me in plain terms and give me the preview paths.
Don't publish until I say so.
```
