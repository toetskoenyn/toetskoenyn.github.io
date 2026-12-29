# Handout and column conventions

The contract for every `.qmd` the pipeline writes. Where this file and the code disagree, the code wins: `_extensions/tufte/tufte.lua` (Markdown → Typst) and `_design/style-guide.md` (the look). The reference outputs are `fugger-reformation.qmd` (handout) and `fugger-reformation-column.qmd` (column). Read one before writing.

## 1. Files

| File | Holds |
|---|---|
| `<slug>.qmd`, `<slug>.bib` | Handout |
| `<slug>-column.qmd`, `<slug>-column.bib` | Column (its own `.bib`; copy the entries it reuses) |
| `images/<slug>-<name>.jpg` | Images (in drafts: `_drafts/<slug>/images/`) |

Slug: kebab-case, 2–4 words, the subject not the thesis (`fugger-reformation`, not `bankers-who-started-the-reformation`).

## 2. Front matter

```yaml
---
title: "The loan behind the indulgence"
subtitle: "Banking, church finance and the controversy of 1517"
date: "2026-11-26"
running: "The loan behind the indulgence · Fugger, Albrecht and 1517"
bibliography: fugger-reformation.bib
---
```

- `title`: sentence case, short (2–6 words), concrete. No colon. Not the source's title.
- `subtitle`: sentence case, says what the piece is about.
- `date`: ISO, the day the draft was written.
- `running`: `Title · short theme`, under about 60 characters. It prints at the foot of every page.
- `bibliography`: the matching `.bib`.
- Nothing else unless needed (`reference-list: false` drops the list at the end).

## 3. Opening block (handout)

Everything before the first `#` heading is the opening block. Its first line, up to the `\` line break, is the name line.

```markdown
[A financial-historical synthesis built on ... Full references at the end.]{.marginnote}*Jacob Fugger, Albrecht of Brandenburg and the indulgence of 1517*\
Augsburg · Mainz · Rome · Wittenberg, 1514–1517\
[Financial history · Reformation · church finance]{.smallcaps}
```

1. A margin note: one sentence on what kind of piece this is and what it rests on, ending "Full references at the end."
2. The name line, in italics: the people or subject.
3. Places and dates, joined with ` · `.
4. Two or three subject tags in `{.smallcaps}`.

A person's surname may be set in capitals on the name line ("Given-name SURNAME"); the style doesn't change case itself.

## 4. Body constructs

| Markdown | Use |
|---|---|
| `# 1. Summary` | Numbered sections. Write the number yourself. First section is always `# 1. Summary`. |
| `## A. ...` | Sub-heading, italic. Rarely needed. |
| `[The Fuggers began]{.newthought}` | Small-caps opening of a section's first paragraph: the first 2–4 words. At most one per section. Not in `# 1. Summary`. |
| `::: {.verdict label="Main argument"}` ... `:::` | Callout: one or two sentences at heading size. At most two per handout: the main argument (in §1) and optionally a caveat near the end. |
| `[text]{.marginnote}` | Unnumbered margin note: glosses, abbreviations, cross-references. Place it at the start of the paragraph it belongs to. |
| `[^1]` footnote | Numbered sidenote. Use sparingly; prefer prose. |
| `[@key]`, `[@key, 104]`, `[@a; @b]` | Citation in the margin. Put it after the punctuation it follows: `...in 1514.[@Schulte1904]` |
| `@key asks whether ...` | Author (Year) in the sentence; the full entry goes in the margin the first time. |
| Pipe table | Small type, hairline under the header only. Short cells. |
| `1.` lists with `*Italic lead-in.*` | For 2–5 parallel items. Never bulleted fragments; each item is full sentences. |
| `> quotation` | Block quotation, for 40+ words. |
| `::: {lang="af"}` ... `:::` | Passages in another language (sets hyphenation). |
| `::: {.image-grid}` with images + a caption paragraph | A row of equal-height images. |
| Raw Typst `#figure(image(...), numbering: none, caption: [...])` in a ```` ```{=typst} ```` block | A single figure; see the column for a full example. |

Never use: `**bold**` (it renders as small caps; not emphasis), headings deeper than `##`, horizontal rules, HTML, ASCII diagrams (use a table, as §5 of the handout does), emoji.

## 5. Citations and the .bib

- Every factual claim that isn't common knowledge carries a citation, in the margin, at the end of the sentence or clause it supports.
- Page numbers go in the suffix: `[@Schulte1904, 143–44]`. Never invent one. No page if you haven't seen the page.
- Keys: `AuthorYear` (`Schulte1904`, `KahnemanTversky1979`), or a short name for institutional web pages (`FuggerRich`, `LoCTheses`). Letters only, then the year.
- Entry types and fields actually used:

```bibtex
@book{Schulte1904,
  author    = {Aloys Schulte},
  title     = {Die Fugger in Rom, 1495--1523},
  publisher = {Duncker \& Humblot},
  address   = {Leipzig},
  year      = {1904},
  url       = {https://archive.org/details/diefuggerinrom1400schuuoft}
}

@article{Key, author, title, journal, volume, number, year, pages, doi}
@inbook{Key, author, title, booktitle, editor, translator, publisher, address, year, pages, isbn, doi}

@misc{FuggerRich,
  author       = {{Princely and Comital Fugger Foundation Administration}},
  title        = {Just How Rich Was Jakob Fugger Really?},
  shorttitle   = {Just How Rich},
  howpublished = {Official website of the Fugger family},
  url          = {https://www.fugger.de/en/history/just-how-rich-was-jakob-fugger-really},
  note         = {Accessed 26 November 2026}
}
```

- Web pages are `@misc` with `howpublished` (the site), `url` and `note = {Accessed D Month YYYY}`. Add `shorttitle` when the title is long; later citations use it.
- Corporate authors in double braces: `{{Library of Congress}}`.
- Page ranges with `--`. Escape `&` as `\&`.
- The citation style recases English titles. Protect anything that mustn't change with inner braces: a whole non-English title or subtitle (`title = {Die Fugger in Rom, 1495--1523: {Mit Studien zur Geschichte des kirchlichen Finanzwesens jener Zeit}}`), and acronyms and proper nouns inside an English one (`{NATO}`, `{Fugger}`).
- Use curly apostrophes and quotes in titles (`Money’s`, `‘Sponsored by Fugger’`), as the text does.
- An edited volume with no author (`editor` only) prints as "N. P. Tanner." in the reference list. Give the editor as `author` too, surname first: `author = {Tanner, Norman P.}, editor = {Tanner, Norman P.}`.
- No LaTeX commands (`\,`, `\'e`, `\textit`): the citation engine prints them literally. Write Unicode (`é`, `–`, a plain space). `--` for page ranges and `\&` are the only exceptions.
- No "A.D." or other dotted abbreviations at the end of a title: the style adds a full stop and prints "A.D..". Put the date in `year` or drop it.
- Record doubts about an entry in a `@comment{Key: ...}` line above it.
- Weak sources (a YouTube video, an unsourced blog, a tourism site) may stay only for what they alone can show (for example, that a popular account exists). Replace them with scholarship wherever a claim matters.

## 6. TODO comments

Anything not verified gets an HTML comment, on its own line after the paragraph, saying what is unchecked, why, and what would settle it:

```markdown
<!-- TODO: The figure suggested for the Fugger share was 543,585; the Swiss National Museum gives 543,385. Check against Steinmetz (2015) or Cohn (2001). -->
```

- If a claim can't be supported, soften it to what the evidence does show, or cut it, and say so in the TODO. Don't leave a confident sentence with a TODO hanging on it.
- TODOs don't render, but they are public in the repository. Write them for a reader.

## 7. Prose

The handout is plain British English for an intelligent general reader, not a journal article.

- British spelling (`-ise`, `colour`), `en-GB` usage, dates as "26 November 2026", numbers with commas, `%` with figures.
- Short sentences. Plain words. No academic or marketing inflation: no "PhD-level", "rigorous", "seminal", "paradigm", "unprecedented", "highly predatory", "weaponised", "the modern world was born", "it becomes evident".
- Claims no stronger than their source. Say who holds a contested view ("Schulte argues", "according to Peled-Elhanan").
- Prefer the concrete: a date, a sum, a named document, a page.
- Don't describe the piece's method in grand terms. If it began as a check of a popular account, say so once, plainly, near the end.
- Structure: `# 1. Summary` (2–3 paragraphs + the main-argument callout), then 4–7 numbered sections in a logical order, a `Limits of the evidence` section when the evidence is uneven, and a short closing section. No "Abstract", "Introduction", "Conclusion" or "Future research directions" headings.
- Length: as long as the evidence supports. Typically 2,500–4,000 words.

## 8. Before and after (from `_sources/research-2.md` → `fugger-reformation.qmd`)

| Source | Handout | Why |
|---|---|---|
| "The Balance Sheet of Schism: A Financial-Historical Analysis of the 1517 Fugger-Albrecht Loan and the Genesis of the Protestant Reformation" | "The loan behind the indulgence" / "Banking, church finance and the controversy of 1517" | Short concrete title; subtitle carries the scope |
| "Jacob Fugger, the wealthiest private citizen in recorded history" | "Such comparisons illustrate the scale of his power; they are not valuations." | Superlative replaced by sourced estimates and a caveat |
| "a highly predatory 'loan-to-foreclose' strategy" | "In return for capital they took preferential rights to mineral output, mining leases, mortgages on mines and long-term purchase agreements." | Loaded label replaced by what happened |
| "a Fugger representative accompanied him at all times... would unlock the chest on-site" | "An order of the commissioners dated 28 May 1517 gave Jacob Fugger one of the keys to every indulgence chest... opened before a notary and witnesses.[@Schulte1904, 143–44]" | Dramatic story corrected from the archive, with a page |
| "the Protestant Reformation was, at its core, a highly complex credit event" | "It did not cause the Reformation, but it shows how far religious authority, patronage and commercial finance had become entangled" | Causal overclaim cut back to what the evidence carries |
| "Luther was intimately familiar with how the Fugger commodity cartels functioned" | "There is no clear evidence that Luther understood the Fuggers' financial arrangements." | Unsupported inference removed |
| "nearly 50% of total European copper output [@UncoverHistory2024]" | Figure dropped; TODO explains why the 40% alternative wasn't used | No scholarly source, so no number |
| ASCII flow diagram of the chest | Pipe table: Stage / What happened | Tables, not diagrams |
| Nearly every claim cited to one YouTube transcript | Schulte 1904, Häberlein, Cohn, Wilson, institutional pages; the video cited once, for the popular account | Sources upgraded |
