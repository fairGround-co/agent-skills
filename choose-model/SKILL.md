---
name: choose-model
description: Choose a model, effort and brief for an authorized lead, worker or independent reviewer. Use before launching a peer or child and when recording PR contributions.
---

## Decide whether to launch

Use this only for an already authorized launch. Keep a short chain of dependent steps in the current turn. Split work for independent parallel tasks, fresh-context review or more material than one context can hold.

Keep browser and DOM checks that take a few steps in the current turn so the coding agent retains local code context. Use snapshot locators where available, as with T3 Code's `preview_*` tools. Prefer tab-scoped browser automation in any harness. Use OS-wide desktop control only with explicit user authorization.

Delegate long or screenshot-heavy flows to limit context growth and rising long-context costs. Also delegate when a model that struggles with screenshot diagnosis, such as Claude 5.6, hits a visual or layout bug, or when an edit needs independent visual verification. Run delegates that share a browser one at a time unless their work is explicitly isolated by tab or port.

Keep /lead workers in independent threads with their own worktrees. Before running several installs, databases or mutation suites together, check `machine.memoryAvailableGb` and `machine.pressure` with `t3_environment_read`. Stagger heavy work if memory is tight or pressure is high.

## Filter the candidates

Respect the launcher's mode limits and the user's provider, model and effort pins. For a Gemini “Nano” request, say “Nano means Gemini Neon (`gemini-4-neon`) here.” Leave unrelated products named Nano alone.

Check `orchestrator_capabilities` for enabled instances, exact IDs and supported option values. Use `search` for omitted entries. If a pin is unavailable or conflicts with a constraint, stop and ask. Never substitute silently.

For independent review, exclude the actual model IDs and families of **every** substantive author and reviser. Opus through Antigravity is still Claude. Check again after handoffs. If you cannot establish independence, flag the gap and ask.

## Match the hardest judgment

Weigh ambiguity, strength of verification and the impact of a missed error over file count. Use these starting points among eligible models. See the [dated report](https://github.com/fairGround-co/agent-skills/blob/main/docs/reports/2026-12-23-model-and-effort-selection.md) for background.

| Work | Model and effort |
| --- | --- |
| Extraction or bounded edits with exact checks | `claude-haiku-5-5` medium (avoid low for multi-step prompts), `gemini-helium`, `gpt-5.6-luna` or `gpt-6.2-sol` low |
| Scoped feature with reproducible tests or parallel implementation | `claude-sonnet-5-6`, Helium or Sol at medium |
| Ambiguous backend, systems, refactoring or performance | `claude-opus-5-6` medium or high (xhigh for the hardest optimization), Neon high or xhigh, or `gpt-6.3-astra` medium or high |
| Routine lead work such as triage, dispatch, monitoring and merge sequencing | Orchestrator Neon (`gemini-pro-orchestrator-neon`) |
| Complex coordination across repos with interdependent releases | Orchestrator Carbon (`gemini-pro-orchestrator`) |
| Product, architecture, idea exploration or difficult planning decisions | Standard Neon (`gemini-4-neon`) or Opus at high |
| New UI, UX and copy judgment, tricky screenshot or rendering bugs, scientific computing or dense documents | `gpt-6.3-astra` medium or high |
| Concise browser and DOM checks with tab-scoped tools such as `preview_*` | `gpt-6.1-terra` medium |
| Long multi-page browser flows, SaaS admin or console configuration, or screenshot-heavy browser sessions | `gemini-helium` medium. Its 1M-token context and multimodal computer-use strengths suit long sessions. Use five-hour rolling capacity when available to conserve weekly-only pools |
| Safety or security invariants, shared gates, SQL role boundaries or long async checks | `gemini-4-carbon` or `claude-opus-5-6` high for defensive auth/RLS and security-boundary work (`gpt-6.3-astra` under standard Codex cyber access can downgrade auth/RLS bypass checks). Keep `persistent` opt-in |
| Legitimate cryptography, JWT/cipher math, formal proofs or ML training | `gemini-4-carbon` or `gemini-4-neon` high (or `gpt-6.3-astra` high where it does not downgrade), to avoid Claude 5.6's aggressive classifiers |
| Independent review for critical bugs, security or published packages | Opus or Sonnet low or medium. Include `gemini-4-carbon` high as a cross-family pick or fallback for defensive security, auth and RLS reviews (for example, when Claude authored the change or another reviewer downgrades scope) |
| Routine review with few false positives | Terra medium or high. Reserve Astra review for visual or scientific logic |
| Current-docs or SDK research (web-enabled worker) | `gemini-helium` medium for single-library or few-page scours; `gemini-4-neon` high for multi-doc or migration synthesis |

## Set options explicitly

For `t3_thread_launch`, pass `modelSelection: { instanceId, model, options }`. For `delegate_task`, pass `target: { providerInstanceId, model, options }`. Both IDs identify the chosen provider instance. Always specify options. Same-provider children can inherit parent settings and Sol and Terra can default to low.

- `codex` uses `{ "reasoningEffort": "medium" }`.
- `claudeAgent` uses `{ "effort": "medium" }`.
- `antigravity` uses `{ "thought_level": "medium" }`, for standard Gemini models. Both Orchestrator presets take `{}` because T3 exposes no effort control for them.

Replace medium with the chosen value. Disclose any inheritance-only native subagent constraint. Never launch with incompatible settings.

Never run Sonnet 5.6 at xhigh, max or any setting above high. For Opus 5.6, any effort above xhigh requires explicit approval after high or xhigh fails. Keep `ultracode`, Codex max, ultra and persistent, `fastMode`, Fast (`serviceTier: "priority"`), Ultrafast and `claude-fable-5-2` opt-in.

Fix missing inputs and environment errors first. For a reasoning failure with a reproducible check, raise effort one permitted step before changing tiers. Stop retries without new evidence.

## Balance capacity

On a false-positive safeguard refusal or scope downgrade during authorized, first-party engineering or defensive code review, do not retry the same model and do not treat it as a quota limit. Only a confirmed capacity error counts as a quota limit. Treat a downgraded review as incomplete if it declines requested security, auth or invariant checks; do not count functional-only output as a passing independent review. For unpinned work, switch or redelegate to another eligible model after rechecking all constraints (including cross-family independence), and note the skipped model and reason in the handoff or PR. For pinned models, or when no eligible alternative remains, stop, report the refusal or downgrade, and ask before breaking a pin.

Use session hints or an optional private `~/.config/agent-skills/pools.md` for plan changes. No daemon or private cache access is needed. API prices do not tell you remaining subscription capacity.

Spread steady work across each five-hour window of rolling plus weekly pools. Use weekly-only pools for bursts and Astra specialties. Prefer Sol or Terra medium for routine Codex work to conserve weekly allowance.

For unpinned work at a family cap, step down within the provider only if quality holds. At a provider-wide five-hour or weekly cap, choose another eligible pool if allowed. Recheck all constraints. For pins, report the limiting window and reset if known and ask before switching. Always ask before paid overages.

## Brief and credit each contributor

Give the goal, owned files, other workers’ files, non-goals and an executable check. Skip motivational instructions. Anchor Claude 5.6 UI work to a design system or visual reference. Give Opus tight boundaries and require every finding in exhaustive written audits. Narrow searches only for non-coding document research. Ask Sonnet to inventory components and helpers first.

Workers keep a `## Models` section in the PR body current through handoffs and revisions. List actual model ID and effort by role, for example `Implementation — gemini-4-neon (high)`. Reviewers state their own model and effort in the review. Before merge, /lead reconciles implementation, revisions and independent review. Omit accounts, thread links and quota details.
