---
name: docs-research
description: Verify current APIs, CLI flags, config keys, auth flows, and SDK migrations against version-pinned local declarations and official docs. Use for unfamiliar or fast-moving SDKs/APIs, major dependency upgrades or migrations, deprecation warnings, or unexpected "unknown flag / missing export / invalid option" errors.
---

Ground API, SDK, and CLI details in version-pinned local files and current official docs instead of memory.

## Check local truth first

Before fetching web docs, check what is actually pinned and installed in the workspace so newer online docs do not introduce version skew:

- Read repo manifests and lockfiles (`package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, or equivalent) to get the pinned version.
- Inspect installed type definitions, docstrings, or source (`node_modules`, site-packages, vendored crates) when present.
- Run `<cli> --help` (or the relevant subcommand `--help`) and `--version` for local CLI flags and defaults.

Only fetch live web docs for details missing from local truth, when planning an upgrade or migration, or when troubleshooting version mismatches. Prefer official documentation, API references, and release changelogs matching the pinned or target version.

## Inline vs. delegated web scour

- **Single-flag or single-page lookup:** read it inline.
- **Multi-page docs, changelogs, or migration guides:** delegate the scour so raw fetched pages stay out of the coding thread's context (when delegation is available and authorized; see [choose-model](../choose-model/SKILL.md) for current model and effort picks).
  - Use a fast, large-context worker for single-library or few-page doc scours.
  - Use a stronger synthesis worker for multi-doc, cross-library, or migration guides.
- Use a worker with web search and fetch access. Do not delegate web research to offline read-only subagent sandboxes.
- In standalone or offline harnesses without delegation or live web access, fall back directly to local inspection and whatever fetch tools you have.

## Output contract

Return a concise, cited brief (about 20 lines) covering:

- **Version:** verified package or tool version, and whether it matches the repo's pinned version.
- **Exact interface:** imports, symbols, signatures, CLI flags, or config keys needed for the task.
- **Pitfalls:** deprecations, renames, breaking changes, and sharp edge cases.
- **Sources:** a URL or repo-relative local path for every claim.
- **Unverified:** anything blocked by JS-rendered docs, auth/paywalls, CAPTCHAs, or offline limits. Never backfill unverified API details from memory; stop and report the gap.
