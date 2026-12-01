## 2026-12-01 — context7 MCP fails to connect inside plant-bot

- Symptom: /mcp showed context7 "failed, Connection closed" in the plant-bot session; `claude mcp list` worked from ~
- Error: EBADDEVENGINES Invalid name "pnpm" does not match "npm" for "packageManager"
- Cause: root package.json devEngines requires pnpm; npm 12 enforces it and refuses to run, including npx, which started context7
- Fix: re-added the server with pnpm: `claude mcp add context7 -- pnpm dlx @upstash/context7-mcp`
- Lesson: when a tool works in one folder but not another, compare the folders; run the failing command directly to see its real error

## 2026-12-01 — `code` command not found

- Symptom: `code ~/.claude/CLAUDE.md` failed in the terminal
- Error: zsh: command not found: code
- Cause: VS Code's `code` shortcut was missing from the PATH (`which code` found nothing)
- Fix: VS Code → Cmd+Shift+P → "Shell Command: Install 'code' command in PATH", then a new terminal window
- Lesson: "command not found" is about the PATH, not the current folder; `which <command>` shows where the shell finds it
