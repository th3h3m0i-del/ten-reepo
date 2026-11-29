# Termux APK RE Toolkit

A practical, tested set of tools + workflows for reverse-engineering Android APKs on **Termux (aarch64, Android 16, no root)**.

Every flag in `tools/*.md` was executed on this device against real APKs.

## What's inside
- `llms.txt` — AI agent entry point (llmstxt.org standard)
- `SKILL.md` — instructions for AI agents using this repo
- `install.sh` — idempotent installer for all tools
- `tools/` — one markdown per tool, with tested flags
- `workflows/` — step-by-step procedures
- `cheatsheets/` — quick flag reference

## Quick start
```bash
git clone https://github.com/th3h3m0i-del/ten-reepo.git
cd ten-reepo
bash install.sh
```
