# agent-skills

Shared cross-harness agent skills (`*/SKILL.md`) and supporting reference reports (`docs/reports/`).

- **This repository is public.** Never commit secrets, tokens, account identifiers, local usernames, machine hostnames, or private client/project details in skills, scripts, reports, commit messages, or issues. Write portable scripts against `$HOME` / `$env:USERPROFILE`.
- **Keep runtime `SKILL.md` files lean.** Skills load into active agent sessions on demand; put dated benchmark surveys, pricing tables, and long citations in `docs/reports/` instead of `SKILL.md`.
- **Changes to skill and instruction files wait for Kyle's read** before merging.
- **The PR title is the change record.** Pull requests are squash-merged, so titles must use conventional-commit format (`type(scope)?: subject`). Give single-commit pull requests the same commit subject.
- **Every PR body must reference an issue** (`Closes #N`, or `Part of #N` when the issue stays open). Do not write a GitHub closing keyword followed by `#N` inside tracked `*.md` files (write "see #N" instead) so quoted prose never closes an issue by accident.
