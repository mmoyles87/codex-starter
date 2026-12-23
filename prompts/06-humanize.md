# Make text sound like you

The `humanize-text` skill removes machine phrasing. It works much better once it knows how you write.

## Build your voice file, once

Collect 10 to 20 things you wrote yourself, without AI: emails, messages, posts. Remove private details
and other people's messages. Put them in a folder outside any git repository, then:

```text
Read the writing samples in <folder>. Write ~/.codex/voice.md, a guide to how I write that another
model could follow. Cover:
- how I open and how I end
- sentence length and how much it varies, with counts
- punctuation, capitals, contractions, emoji
- words and phrases I use often, and common ones I never use
- how I hedge, disagree, joke, and give credit
- how my writing changes between a message to a friend and a work email

Support each point with a short quote from the samples. Leave out names and private facts. If the
samples don't show something, say so. Keep it under 100 lines.
```

## Use it

```text
$humanize-text
Audience: <who reads it>. Tone: <work or casual>.

<paste the draft>
```

When you change the result before you send it, teach the skill:

```text
Here is your version and what I sent. Work out what I changed and why, and update ~/.codex/voice.md
with anything that would apply again. Show me the diff first.
```

Read the result before you send it. The facts and the opinions are yours to check.
