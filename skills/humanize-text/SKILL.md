---
name: humanize-text
description: Rewrite a draft so it reads like the user wrote it, without changing its facts. Use for emails, messages, posts and comments sent under the user's name. Skip for code, commit messages and technical docs.
---

# Humanize text

Read `~/.codex/voice.md` first. It describes how the user writes. If it doesn't exist, use the rules
below and tell the user that the result is not tuned to them.

## Rewrite

1. List the facts in the draft: names, numbers, dates, links, quotations, commitments.
2. Start with the point. Cut any warm-up.
3. Rewrite in the user's words, sentence lengths and punctuation, as the voice file describes them.
4. Remove what sounds like a machine:
   - "not just X but Y", and other balanced contrasts
   - groups of three used for rhythm
   - a closing line that sums up or sounds quotable
   - paragraphs that each open with a thesis and close with a conclusion
   - stock words: delve, crucial, robust, seamless, landscape, testament, underscores, moreover,
     furthermore, notably, ultimately
   - em dashes, unless the user uses them
   - praise and enthusiasm the user didn't express
5. Vary the sentence length. Use contractions if the user does. Leave a loose end loose.
6. Compare the result with the list from step 1. Every fact must still be there and unchanged.

## Never

- Invent a fact, an opinion, an experience or a source.
- Change a quotation.
- Plant typos, swap in lookalike characters, or add hidden characters.
- Hedge something the user is sure of, or sound sure where the user hedged.

Where the draft is vague and a real detail would fix it, ask the user for the detail.

## Output

Give the rewritten text alone in a plain block, ready to copy. Below it, list any claim you doubt.
