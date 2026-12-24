# agent-skills

Shared skills for AI coding agents across **Claude Code**, **OpenAI Codex**, and **Google Antigravity** (used standalone or inside **T3 Code**).

## Skills

- [`idea/`](idea/SKILL.md) — Explore a new feature or design question without building it, ending in a schedulable GitHub issue.
- [`lead/`](lead/SKILL.md) — Coordinate a repository's open issues, independent worker worktrees, cross-model reviews, and merge sequencing.

## Reference reports

Point-in-time benchmark, pricing, and harness research lives under [`docs/reports/`](docs/reports/) so runtime `SKILL.md` files stay compact while workers and future skill updates can inspect the underlying evidence:

- [`2026-12-23-model-and-effort-selection.md`](docs/reports/2026-12-23-model-and-effort-selection.md) — Cross-provider model tiers, effort calibration, domain consensus (Dec 2026), subscription pool mechanics, and T3 Code telemetry findings.

## Local installation across harnesses

Each harness discovers machine-global skills from its user directory:

- **Claude Code:** `~/.claude/skills/<skill>` (and `~/.claude-clean/skills/<skill>` when using a clean T3 Code profile)
- **Codex:** `~/.codex/skills/<skill>`
- **Antigravity / Gemini:** `~/.gemini/config/skills/<skill>`

Link each skill folder as a directory junction on Windows (`mklink /J`) or a directory symlink on macOS/Linux (`ln -s`) pointing into this checkout. Avoid file-level hardlinks: `git pull` replaces updated files atomically and breaks file hardlinks, whereas directory junctions/symlinks stay live whenever `main` updates (including via T3 Code's `autoPull`).
