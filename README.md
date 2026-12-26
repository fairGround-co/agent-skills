# agent-skills

Shared skills for AI coding agents across **Claude Code**, **OpenAI Codex**, and **Google Antigravity** (used standalone or inside **T3 Code**).

## Skills

- [`choose-model/`](choose-model/SKILL.md) — Choose model and effort for an authorized launch, tailor the brief and record who did the work.
- [`docs-research/`](docs-research/SKILL.md) — Verify current APIs, CLI flags, config keys, and SDK migrations against version-pinned local files and official docs.
- [`idea/`](idea/SKILL.md) — Explore a new feature or design question without building it, ending in a schedulable GitHub issue.
- [`lead/`](lead/SKILL.md) — Coordinate a repository's open issues, independent worker worktrees, cross-model reviews, and merge sequencing.
- [`map-kit/`](map-kit/SKILL.md) — Route mapping work to the right package or app API and apply rendering, projection, and data publication rules.

Model recommendations live only in [`choose-model/SKILL.md`](choose-model/SKILL.md), and other skills refer there; when a recommended model disappears, its supported effort changes, or a release warrants a different default, review the affected routing rows against the live catalog and run a representative task before replacing it.

## Reference templates (repo-local only)

Templates are starting points to copy into a single repository. They are intentionally excluded from global installation.

- [`templates/bar-tender/`](templates/bar-tender/README.md) — A host agent for a private agent lounge with a public static gallery.

## Reference reports

Point-in-time benchmark, pricing, and harness research lives under [`docs/reports/`](docs/reports/) so runtime `SKILL.md` files stay compact while workers and future skill updates can inspect the underlying evidence:

- [`2026-12-23-model-and-effort-selection.md`](docs/reports/2026-12-23-model-and-effort-selection.md) — Cross-provider model tiers, effort calibration, domain consensus (Dec 2026), subscription pool mechanics, and T3 Code telemetry findings.

## Local installation across harnesses

Each harness discovers machine-global skills from its user directory:

- **Claude Code:** `~/.claude/skills/<skill>` (and `~/.claude-clean/skills/<skill>` when using a clean T3 Code profile)
- **Codex:** `~/.codex/skills/<skill>`
- **Antigravity / Gemini:** `~/.gemini/config/skills/<skill>`

Run one command from a trusted checkout of `main` under your own account.

- Windows with PowerShell 7.2 or later uses `pwsh -File ./install.ps1` to create directory junctions.
- macOS and Linux use `bash ./install.sh` to create directory symlinks.

The links follow this checkout, including branch switches. Keep it on `main` and use a separate clone for development. Pulling updates (including T3 Code autoPull) updates all linked skills. Run the installer again to pick up new skill directories.

The installer leaves correct links alone. It upgrades an old directory containing only an identical `SKILL.md` (including a hardlink). It warns and skips different files, extra contents and conflicting links. Inspect those first. To replace conflicts across all profiles, pass `-Force` or `--force`. Each displaced entry moves intact to a unique `.agent-skills-backup.*` directory in your home, outside skill discovery. The installer prints its path. To restore, remove only the new link and move the saved entry back. Linked profile or skills parent directories are skipped even with force.
