# Codex starter

Prompts, rules and scripts for setting up [Codex](https://developers.openai.com/codex) on a Windows
desktop and a Linux server.

## Install

You need Git and Codex on both machines. Log in to Codex once with `codex login`.

**Linux**

```bash
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/mmoyles87/codex-starter.git
cd codex-starter && ./install.sh
```

**Windows** (PowerShell)

```powershell
mkdir ~\projects -Force; cd ~\projects
git clone https://github.com/mmoyles87/codex-starter.git
cd codex-starter; powershell -ExecutionPolicy Bypass -File .\install.ps1
```

The installer adds global rules in `~/.codex/AGENTS.md`, a `critic` agent, and two skills. It never
replaces an `AGENTS.md` you already have. Run it again after a `git pull` to update the agent and
skills.

## Set up, in this order

Each page has prompts to paste into Codex. Replace anything in `<angle brackets>`.

| Step | Where | Time |
|---|---|---|
| 1. [Fill in your global rules](prompts/01-global-rules.md) | Either machine | 15 min |
| 2. [Document your machines](prompts/02-homedocs-discovery.md) | Both | 1 hour |
| 3. [Set up memory](prompts/03-memory.md) | Server, then desktop | 45 min |
| 4. [Build something with a critic](prompts/04-build-with-critic.md) | Either machine | Per project |

Add these when you need them:

- [Design a page or an app](prompts/05-design.md)
- [Make text sound like you](prompts/06-humanize.md)
- [Run a coding loop from GitHub issues](prompts/07-coding-loop.md), after step 4 works well by hand

## Which machine to use

- **Windows desktop:** interactive work and design. Codex runs natively there. Use WSL2 for projects
  that need Linux tools.
- **Linux server:** the memory server and the coding loop, because it is always on.

## Habits that help

- Start a new session for each task. Long sessions get slower and less accurate.
- Say how you will check the result. "Add login" is weaker than "a wrong password shows an error and
  the test suite passes".
- When Codex makes the same mistake twice, add a rule to `AGENTS.md`.
- Keep Codex's sandbox and approvals on while you learn. Read a command before you approve it.
- Never paste a password or API key into a chat.
