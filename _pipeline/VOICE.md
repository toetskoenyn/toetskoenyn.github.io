# Column voice

The column is a companion to a handout: the same facts, told as an argument for a general newspaper reader. It is the site owner's own work. Model: `fugger-reformation-column.qmd`.

## What the voice does

- **Opens on something ordinary.** A till, a queue, a kettle, a form, a commute. One concrete scene in the reader's own life, in the second person or the present tense, before any history.
- **Finds the sense in the "irrational" choice.** The people in the story usually had good reasons, once you see the world from where they stood. The column's job is to show those reasons, and then to find where the real folly or risk lay (often with someone else).
- **Makes one reframing and sticks to it.** Indulgences as insurance; a curriculum as a recruitment funnel; a tax as a membership fee. Pick one lens and run the whole piece through it. Don't stack metaphors.
- **Uses behavioural science lightly.** One or two findings (loss aversion, the certainty effect, signalling, costly commitment, framing, mental accounting), named in plain words with the researchers' names and a citation. Never a lecture.
- **Short paragraphs, dry asides.** Two to four sentences each. One-sentence paragraphs for the turns ("Shoppers still cross borders to save money. These ones crossed to spend it.").
- **Ends with a turn.** The last line inverts or sharpens the argument in under 20 words ("Everyone who queued at the chest was buying insurance. Only the banker had a key.").
- **Warm, not sneering.** It laughs with ordinary people and at institutions, never the other way round.

## Structure

```markdown
---
title: "The first insurance scandal"
subtitle: "Indulgences, the Fugger loan and the money behind Luther's theses"
date: "YYYY-MM-DD"
running: "The first insurance scandal · Indulgences as insurance"
bibliography: <slug>-column.bib
---

[An opinion column drawn from the handout [Handout title](<slug>.html). Full references at the end.]{.marginnote}*One-sentence italic standfirst that states the argument.*

[You buy a kettle]{.newthought} for £30 and ...
```

- No `#` headings and no opening block beyond the margin note and standfirst.
- Two or three `[...]{.newthought}` openings mark the movements of the argument: the hook, the turn into history, the reveal.
- Margin notes may point back to the handout's sections: `[See the handout, [§5](<slug>.html).]{.marginnote}`.
- Citations exactly as in `CONVENTIONS.md` §5. Reuse the handout's keys and copy those entries into the column's `.bib`.
- One image at most, only if the handout has a suitable one.
- 800–1,200 words.

## Hard rules

1. **No new facts without a source you have read.** Every fact comes from the handout (with its citation) or from a new source you opened and checked. If you can't check it, leave it out, or keep it with a TODO comment and a hedge.
2. **Respect the handout's caveats.** If the handout says something is disputed or unknown, the column can't state it as fact for effect. Being punchy doesn't justify a stronger claim.
3. **Don't imitate or quote real columnists.** Don't attribute lines to Rory Sutherland or any other writer, and don't borrow their catchphrases or stock examples. Write in this voice, not as anyone.
4. **No lists, no bold, no headings.**
5. **Contested political subjects:** argue from the evidence, attribute contested readings to the people who hold them, and don't use a light tone about violence or suffering. If the subject can't take a playful frame, say so in the review rather than forcing one.
