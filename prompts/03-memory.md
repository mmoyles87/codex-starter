# Set up memory (mem0)

One small server on the Linux machine holds the memories. Codex on both machines connects to it. It
runs in Docker, stores everything locally and needs no paid API key.

It needs about 1 GB of disk and an address your desktop can reach: a LAN address, or a
[Tailscale](https://tailscale.com) address when the server is somewhere else.

## On the Linux server

```text
Set up the memory server in ~/projects/codex-starter/mem0. Read its files first.

1. Check that Docker and the compose plugin work and that port 8780 is free. If something is
   missing, tell me the fix and wait.
2. Create .env from .env.example with mode 600. Generate MEM0_TOKEN with openssl rand -hex 32 and
   write it straight into the file. Never print it.
3. Show me this machine's private addresses and ask which one my desktop uses. Set MEM0_BIND to it.
   Refuse a public address. If this is a VPS with only a public address, help me set up Tailscale
   first.
4. Start it with docker compose up -d --build. Confirm that a request without the token gets a 401.
5. Connect Codex on this machine:
   - Add a line to ~/.profile that exports MEM0_TOKEN by reading it from the .env file.
   - Run: codex mcp add memory --url http://<address>:8780/mcp --bearer-token-env-var MEM0_TOKEN
6. Schedule backup.sh every night with a systemd timer. Ask me where the backups go. Another disk or
   machine is best. The server stops for a few seconds during a backup.
7. If ~/projects/homedocs exists, add a page for this service.

Then tell me to log in again and start a new Codex session, which loads the token.
```

## On the Windows desktop

Copy the token across yourself, so that it never appears in a chat. On the server, in your own
terminal, run `grep ^MEM0_TOKEN= ~/projects/codex-starter/mem0/.env`. In PowerShell on the desktop:

```powershell
$t = Read-Host 'Token' -AsSecureString
[Environment]::SetEnvironmentVariable('MEM0_TOKEN', [Net.NetworkCredential]::new('', $t).Password, 'User')
codex mcp add memory --url http://<address>:8780/mcp --bearer-token-env-var MEM0_TOKEN
```

Paste only the part after `MEM0_TOKEN=`. Then close and reopen the terminal and the Codex app.

## Test it

On one machine:

```text
Save this to memory: my test phrase is purple walrus. Then search for it and show me the result.
```

On the other machine, in a new session:

```text
What is my test phrase? Look in memory. Then delete that memory.
```

## Give it something to remember

```text
Interview me for ten minutes, one question at a time, about what would help you in every future
session: my projects, tools, preferences, and decisions I don't want to explain twice. Save each
durable fact as its own memory. Don't save secrets. Show me the list at the end so I can correct it.
```
