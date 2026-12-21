# Sandboxed Coding Agent

A backup AI coding agent that can only touch the one project folder you start it in.

It runs [OpenCode](https://opencode.ai) inside a Docker container, talks to any OpenAI-compatible model API, and keeps the API key in the macOS Keychain instead of a file. I built it as a fallback for when my main coding assistant hits its usage limit, without handing a second agent access to my whole machine.

## Why it's built this way

| Risk | What this does about it |
|---|---|
| The agent reads private files | It runs in a container. Only the current folder is mounted, at `/work`. The rest of the Mac doesn't exist inside the box. |
| You start it in the wrong place | `bin/oc` refuses your home folder, hidden folders, anything outside home, and a blocklist (`Documents`, `Desktop`, `Downloads`, `Library`...). |
| The API key leaks | The key lives in Keychain, not in `.env`. A `.env` in the project would be readable by the agent itself. It's passed to the container by name, so it doesn't show up in `ps`. |
| The agent runs commands or edits on its own | Shell, edit and web-fetch actions all ask first (`"permission": "ask"`). |
| A surprise update changes behavior | OpenCode is pinned to one version, auto-update is off, and session sharing is disabled. |
| Hidden calls to other models | OpenCode names each chat with a separate "small model" call. `small_model` is set to the same model, so no prompt goes to a provider default you didn't pick. |

## Setup (macOS)

Needs Docker Desktop and an API key from any OpenAI-compatible provider. The config uses [Venice](https://venice.ai); swap `baseURL` and the model IDs in `opencode.json` for another provider.

```bash
git clone https://github.com/lw9841-coder/sandboxed-coding-agent ~/code/sandboxed-coding-agent
cd ~/code/sandboxed-coding-agent
security add-generic-password -a "$USER" -s agent-sandbox-key -w   # paste the key at the prompt
docker build -t agent-sandbox .
ln -s "$PWD/bin/oc" ~/bin/oc                                      # ~/bin must be on your PATH
```

## Use

```bash
cd ~/code/some-project
oc
```

- Ask in plain words. Approve or reject each edit and command.
- `/models` switches models. `Ctrl+C` quits.
- Add your own private folders to the `blocked=(...)` list at the top of `bin/oc`.

## Test it

```bash
tests/selftest.sh
```

It checks that the guard blocks the home folder, `Documents`, `Library`, hidden folders and `/tmp`, that it allows a normal project, and that the container cannot see `/Users`. Current result: 7/7 pass.

## Bonus: chat from your phone, without opening a port

The same model API also powers a chat page I reach from my phone:

- [Open WebUI](https://github.com/open-webui/open-webui) runs on the Mac, bound to `127.0.0.1` only, so nothing on the Wi-Fi can reach it.
- [Tailscale Serve](https://tailscale.com/kb/1312/serve) (`tailscale serve --bg 8080`) gives it an HTTPS address that only my own devices can open.
- No server rental, no public port, no router changes.

## Limits

- macOS only (Keychain, zsh).
- The container can still reach the internet, so the model API works. Web fetches ask first, but a command you approve could send data out. Read what you approve.
- The folder you start in is fully readable and writable by the agent. Use git so you can undo.

## License

MIT
