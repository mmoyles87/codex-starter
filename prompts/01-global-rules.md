# Fill in your global rules

Run the installer first. Then start Codex in this folder and paste:

```text
Help me fill in ~/.codex/AGENTS.md. It is the file you read at the start of every session.

1. Read it and list the {{PLACEHOLDERS}} that are still empty.
2. Interview me, one question at a time, to fill them in. Then ask me these, also one at a time:
   - What do AI answers do that annoys you?
   - Which languages, tools and package managers do you prefer?
   - What should you never do without asking me first?
3. Show me the changes as a diff and wait for my OK before you write the file.

Keep the file under 120 lines. Every line must change how you behave. Drop any rule you would follow
anyway. Don't put secrets in it.
```

Start a new Codex session afterwards, because the file is only read at startup. To check it, ask:
`List the instruction files you loaded and summarize my rules in five lines.`

Copy the finished file to your other machine, so both follow the same rules.
