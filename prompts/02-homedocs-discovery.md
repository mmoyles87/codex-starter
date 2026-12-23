# Document your machines

This creates a private `homedocs` repository that tells Codex, and you, what runs where.

## On the Linux server

```text
Create a private git repository at ~/projects/homedocs that documents my home setup. Start from the
files in ~/projects/codex-starter/homedocs-template.

Discover this server first. Rules for discovery:
- Read only. Don't install, restart, change or delete anything.
- Ask before you use sudo, and tell me what the command reads.
- Never open or print secrets: .env files, private keys, tokens, password stores. Record where a
  secret is kept, never its value. Container environment variables often hold secrets, so list
  their names only.
- Don't scan the network. Ask me about other devices.

Find out: hardware, OS version, disks and mounts, network addresses, listening ports and what owns
each one, systemd services that I added, timers and cron jobs, containers and compose files,
reverse proxies and domains, firewall rules, backups, and how updates happen.

Then:
1. Show me a one-screen summary and a list of what you could not determine.
2. Interview me about the gaps, one question at a time: what each service is for, who uses it, what
   breaks if it stops.
3. Write servers/<hostname>.md and one page in services/ for each service that matters. Mark
   anything you didn't verify as "unverified".
4. List the three biggest risks you saw, such as no backup or an exposed port. Don't fix them yet.
5. Show me the full diff and check it for secrets. After my OK, commit it, then create the GitHub
   repository as PRIVATE and push.
```

## On the Windows desktop

Clone `homedocs` first, then start Codex in it:

```text
Read this repository. Add this Windows desktop as servers/<hostname>.md, following
servers/_template.md.

Read only: don't install or change anything, and never print secrets. Find out the hardware, GPU and
driver, Windows version, disks, whether WSL is installed and which distributions, developer tools
and their versions, startup programs and scheduled tasks that I added, and how this machine reaches
the Linux server.

Ask me about what you can't determine, one question at a time. Show me the diff, then commit and
push after my OK.
```

## Keep it current

Once a month:

```text
Check homedocs against this machine. Read only. List every statement that is no longer true and
everything new that is missing, then update the pages and show me the diff.
```
