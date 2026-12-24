# Cross-Provider Model and Effort Selection — Intelligence Report (2026-12-23)

**Date:** December 23, 2026  
**Purpose:** Reference evidence for designing and maintaining a shared `choose-model` skill used by `/lead` and worker agents in **T3 Code** across **Anthropic Claude (`claudeAgent`)**, **Google Antigravity / Gemini (`antigravity`)**, and **OpenAI Codex (`codex`)**.  
**Design rule:** Keep this background research out of runtime `SKILL.md` context; distill only actionable decision rules into the skill itself, and re-verify model IDs, defaults, and benchmark priors when providers ship new generations.

---

## 1. Active T3 Code Provider Lineups, Pricing & Effort Knobs (Dec 2026)

In T3 Code, `orchestrator_capabilities` exposes enabled provider instances, model IDs, and provider-specific option keys. Callers must query `orchestrator_capabilities` (passing `search` when looking for omitted catalog models such as `gpt-6-luna`) rather than hardcoding stale slugs.

### 1.1 Model catalog, API list rates & T3 option defaults

API list rates below do **not** bill directly on subscription plans, but they closely track relative subscription quota burn per token. Thinking tokens bill as **output tokens** (typically 5× the input rate).

| Provider (`providerInstanceId`) | Model ID | Vendor positioning | API list price (Input / Output per 1M tok) | Effort option key & values in T3 | T3 catalog default vs. vendor guidance |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Claude** (`claudeAgent`) | `claude-fable-5-2` | Demanding reasoning & multi-hour horizon | $8.00 / $40.00 *(cache read $0.20)* | `effort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultrathink` | T3 default `medium` (Messages API default `high`). Mostly superseded on cost/intelligence by `claude-opus-5-6`; see §3.1. |
| **Claude** (`claudeAgent`) | `claude-opus-5-6` *(launched 2026-12-21)* | Long-running agentic coding & deep engineering | $4.00 / $20.00 *(cache read $0.20)* | `effort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultrathink` | T3 & API default `medium`. Use `medium`/`high` for engineering, `low`/`medium` for PR review; avoid routine `max` (§3.5). |
| **Claude** (`claudeAgent`) | `claude-sonnet-5-6` *(launched 2026-12-21)* | Balanced speed & intelligence for scoped agent work | $2.00 / $10.00 *(cache read $0.10)* | `effort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultrathink` | T3 & API default `medium` *(changed from `high` on `claude-sonnet-5-5`)*. Keep at `low`–`high`; never `xhigh`/`max` (§3.5). |
| **Claude** (`claudeAgent`) | `claude-haiku-5-5` | High-volume, low-latency extraction, triage, routing | $0.10 / $0.50 *(5× cliff >100K prompt tok)* | `effort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultrathink` | T3 & API default `medium`. Use `medium` for agent tool loops (`low` tends to skip searches/checks in long prompts). |
| **Antigravity** (`antigravity`) | `gemini-4-carbon` | Long-horizon async verification, audits, root-cause isolation | $4.00 / $20.00 *(95% implicit cache discount ≥4K tok)* | `thought_level`: `low`, `medium`, `high` | T3 default `high` (AI Studio API default `medium`). |
| **Antigravity** (`antigravity`) | `gemini-4-neon` | Interactive multi-file engineering, architecture & planning | $3.00 / $15.00 | `thought_level`: `low`, `medium`, `high`, `xhigh` | T3 & AI Studio default `high`. Escalate to `xhigh` before switching to `gemini-4-carbon`. |
| **Antigravity** (`antigravity`) | `gemini-helium` *(launched 2026-12-18)* | Fast execution, parallel worker subagents, computer use, multimodal | $1.50 / $7.50 | `thought_level`: `low`, `medium`, `high`, `xhigh` | T3 & AI Studio default `high` (AI Studio API also offers `minimal`, not listed in T3). Use `low`/`medium` for routine tasks. |
| **Antigravity** (`antigravity`) | `gemini-pro-orchestrator-neon` / `gemini-pro-orchestrator` | Single-turn planner (`Neon` or `Carbon`) + fast executor (`Helium`/`Hydrogen`) | Subscription / plan-routed | Fixed inside `/model` (no effort option in T3) | Good interactive default when one thread needs both planning and fast tool execution without spawning subagents. |
| **Antigravity** (`antigravity`) | `claude-opus-5-5` / `claude-sonnet-5-5` | Partner Claude models inside Antigravity | Partner quota card | `thought_level`: `low`, `medium`, `high` | T3 default `medium`. Separate quota card on eligible paid Antigravity plans. |
| **Codex** (`codex`) | `gpt-6.3-astra` *(launched 2026-12-11)* | Flagship coding, UI/3D design, multimodal & scientific reasoning | $8.00 / $40.00 ≤272K; $16.00 / $60.00 >272K *(cache read $0.40/$0.80)* | `reasoningEffort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultra`, `persistent` | T3 & API default `medium`. `persistent` enables multi-hour staged testing; `ultra` fans out internal Codex subagents. |
| **Codex** (`codex`) | `gpt-6.2-sol` | Everyday software engineering, bug fixes & multi-step workflows | $2.00 / $10.00 ≤272K; $4.00 / $15.00 >272K *(cache read $0.10/$0.20)* | `reasoningEffort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultra` | **T3 default is `low`**, whereas OpenAI recommends **`medium`** for everyday coding. Always set explicitly. |
| **Codex** (`codex`) | `gpt-6.1-terra` | Visual reasoning, desktop/browser computer use & concise fixes/reviews | $1.00 / $5.00 ≤272K; $2.00 / $7.50 >272K *(cache read $0.05/$0.10)* | `reasoningEffort`: `low`, `medium`, `high`, `xhigh`, `max`, `ultra` | **T3 default is `low`**, whereas OpenAI recommends **`medium`** for browser/app navigation and verifiable fixes. |
| **Codex** (`codex`) | `gpt-6-luna` / `gpt-5.6-luna` | Frequent, bounded edits, field extraction, routine triage | $0.10 / $0.50 (`6-luna`); $0.20 / $1.20 (`5.6-luna`) | `reasoningEffort`: `low`..`max` | Omitted from short `orchestrator_capabilities` list until searched; `default` `medium`. |

### 1.2 Hidden cost & quota-burn cliffs

1. **Speed / priority multipliers (keep opt-in only):**
   - Codex `serviceTier: "priority"` (*Fast mode*) burns **2×–2.5×** subscription allowance and API rates; *Ultrafast* burns **6×–8×** included usage.
   - Claude `fastMode: true` (available on `opus-5-5` and `fable-5-2`) bills **2×** standard token prices for up to 2.5× output tok/s, and toggling speed mid-session invalidates the prompt cache.
2. **Long-context cliffs:**
   - OpenAI GPT-6 models double input and 1.5× output rates once total input (including cached tokens) exceeds **272,000 tokens** (Codex defaults `gpt-6.3-astra` context to 272K and `gpt-6.2-sol` to 500K).
   - `claude-haiku-5-5` bills **5× on every token (input and output)** once prompt length (including cache reads/writes) passes **100,000 tokens**—compact before 90K tokens.
3. **T3 Code option-inheritance trap on `delegate_task`:**
   - In T3 Code, `delegate_task` inherits the **parent thread's `options`** when delegating within the same provider unless `target.options` overrides or clears (`{}`) them. An `Opus 5.6 (xhigh)` parent delegating to `Sonnet 5.6` or `Haiku 5.5` without setting `target.options: { effort: "medium" }` silently runs the child at `xhigh`.
   - Conversely, cross-provider delegation (e.g., Antigravity `thought_level` → Codex `reasoningEffort`) drops mismatched option keys and falls back to `~/.codex/config.toml` (`model_reasoning_effort`) or T3's catalog default (`"low"` on `Sol` and `Terra`).

---

## 2. Structural Methodology: What Official Guides & Prior Literature Agree On

1. **Filter out non-agent work first (Wilkins, Feb 2026):** Before picking a model, decide between **deterministic automation** (scripts, linters, hooks, CI gates), **human-checked workflow**, and **autonomous agent**. Model names in early-2026 articles (`Opus 4.5`, `GPT-5`, `Gemini 3`) are obsolete, but the complexity dimensions—input predictability, ambiguity, horizon length, and blast radius of an uncaught mistake—remain sound. File count alone is a weak proxy: a 5-line edit to a shared CI gate or SQL role check carries higher blast radius than a 40-file mechanical rename.
2. **Tune effort before jumping model tiers (Anthropic, Google AI Studio, OpenAI):** All three official selection guides now recommend sweeping reasoning effort on one model before moving up a tier or building a multi-model pipeline.
3. **Compare cost per solved task, not cost per token (Anthropic *Optimizing for Cost & Intelligence*):** A stronger model or better-calibrated effort setting often finishes in half the tool rounds and avoids failed retries.
4. **Checkable-work escalation (~40% measured savings):** When an automated verifier exists (unit/integration/mutation tests, typecheck, reproducible build), starting at `low`/`medium` effort and re-running only failures at `high` matched an all-`high` pass rate (~97% on Anthropic's SWE-bench Pro subset) at ~40% lower total spend, trading only wall-clock latency on the ~13% of tasks that needed a second pass.
5. **When subagent delegation actually beats a single model:** Anthropic's internal benchmarks found orchestrator-to-worker delegation outperformed a single calibrated model in **only two shapes**:
   - Work **exceeding a single context window** (e.g., repository-wide or multi-corpus audits split into independent slices).
   - **Genuinely independent fan-out** with a long cost tail.  
   For a **single dependent chain** that fits in one context window, a single strong model at calibrated effort consistently beat an orchestrator delegating to cheaper subagents (and substituting `Haiku 5.5` subagents on coupled coding tasks lost ~4 percentage points of pass rate—no better than simply lowering Opus's effort).
6. **Fresh-context, cross-model verification (*Rethinking Claude Code Best Practices*, Dec 2026):** Authoring, reviewing, and merge-gating are three distinct jobs. Never count a provider switch as independent if both providers run the same underlying model family (e.g., `claudeAgent` `claude-opus-5-5` vs. `antigravity` `claude-opus-5-5`).

---

## 3. Cross-Provider Domain Consensus (Dec 21–23, 2026 Evaluations)

Following OpenAI's **GPT-6.3 Astra** launch (Dec 11), Google's **Gemini Helium** release (Dec 18) alongside **Gemini 4 Neon / Carbon**, and Anthropic's **Claude Opus 5.6 / Sonnet 5.6** launch (Dec 21), independent evaluation labs and practitioners published direct 3-way comparisons. Across those evaluations, the three frontier families are **not** interchangeable tie-breakers—each leads specific domains and carries distinct failure modes.

### 3.1 Deep backend, terminal, systems & performance engineering
- **Leaders:** **`claude-opus-5-6` (`medium`–`high`, `xhigh` for hardest optimization)** and **`gemini-4-neon` (`high`–`xhigh`)**.
- **Evidence:**
  - *Artificial Analysis (Dec 21, 2026):* `Opus 5.6` took #1 on the Intelligence Index (65 at `max`, 61 at `high`), `Terminal-Bench 4.1` (73%), `FrontierCode-AA 2.0` (51% vs. `Fable 5.2` 49%), and `AutomationBench-AA` (92% vs. `Gemini 4 Neon` 89%). On the **Coding Agent Index**, `Opus 5.6` in Claude Code scored **60**, just **1 point ahead of `Gemini 4 Neon (xhigh)` at 59** in Antigravity CLI—making `Opus 5.6` and `Neon` near-peers on agentic repository work.
  - *Theo / t3.gg & Latent Space (Dec 21, 2026):* Reported `Opus 5.6` (`high`/`xhigh`) as the first model to edge out `Gemini 4 Neon` on grinding low-level Rust compiler/runtime performance fixes (`tsc-rs`).
  - *`claude-fable-5-2` vs. `claude-opus-5-6` (Vals AI Dec 22 & Artificial Analysis Dec 21):* `Fable 5.2` leads `Opus 5.6` by only **0.3 points** on the GDP-weighted Vals Index (70.35% vs. 70.03%, within statistical noise), while `Opus 5.6` costs ~40% less on Vals and ~90% less at matched intelligence (`Opus 5.6 xhigh` $3.35/task vs. `Fable 5.2 max` $32.63/task on Artificial Analysis). `Opus 5.6` also beat `Fable 5.2` by +8.2 pts on `Legal Research Bench v2` and +6.2 pts on `Tax Agent Bench` because it omitted fewer required clauses. Reserve `Fable 5.2` only for rare multi-hour reasoning tasks where `Opus 5.6` hits a safeguard refusal (§3.6) or measurably stalls.

### 3.2 Pull request code review
- **High-recall critical-bug net:** **`claude-opus-5-6` or `claude-sonnet-5-6` at `low` or `medium` effort**.
- **Low-noise, high-precision review:** **`gpt-6.1-terra` at `medium` or `high` effort**.
- **Evidence (*CodeRabbit PR Review Benchmark*, Dec 21, 2026):**
  - **"Low effort is the new xHigh" on Claude 5.6:** `Opus 5.6` at `low` caught **73.0%** of all known issues and **82.5% of critical bugs** (outperforming `Opus 5.5` at `xhigh`, 64.5%). Raising effort from `low` to `xhigh` on `5.6` changed total recall by only **1.3 percentage points** (`73.0%` → `75.5%` on Opus; `70.3%` → `71.6%` on Sonnet), so running Claude 5.6 reviewers at `high`/`xhigh` wastes ~2×–3× tokens for minimal extra catches.
  - **Claude 5.6 vs. OpenAI Codex models on review:** At `high` effort, `Opus 5.6` and `gpt-6.2-sol` tied on overall recall (75.5%), but `Opus 5.6` caught **+6.1 pts more critical bugs** (85.1% vs. 79.0%), achieved higher precision (38.5% vs. 27.5%), and posted **~1/3 fewer comments per PR** (20.3 vs. 31.3). `gpt-6.3-astra` was the **least precise (noisiest)** PR reviewer of the frontier trio.
  - **`claude-sonnet-5-6` vs. `gpt-6.1-terra`:** Opposite precision/recall trade. At `medium`, `Sonnet 5.6` caught +11.7 pts more total issues and +11.8 pts more critical bugs, whereas `gpt-6.1-terra` posted **~40% fewer comments** and beat Sonnet on precision (`45.0%` vs. `38.4%` at `high`) and F1—making `Terra` well suited for routine diffs where comment fatigue matters, and `Opus 5.6`/`Sonnet 5.6` (`low`–`medium`) better for security, data-integrity, and published-package diffs.
  - **What single-model reviews still miss:** Cross-file repository collisions outside the diff (e.g., case-insensitive path collisions), broken CI/build/test-helper logic that fails silently green, and outage/retry/timeout paths. A second pass from a *different* model family catches bugs that cranking effort on one model misses.

### 3.3 Frontend UI, UX/copy taste, multimodal/screenshot bugs & scientific/document tasks
- **Leaders:** **`gpt-6.3-astra` (`medium`–`high`)** and **`gpt-6.1-terra` (`medium`–`high` for browser/DOM computer use)**.
- **Evidence:**
  - *UI/UX & copywriting gap on Claude 5.6:* Both **Claire Vo** (*How I AI / Lenny's Newsletter*, Dec 21: *"Great code, terrible taste"*) and **Theo / t3.gg** (Dec 21: warning `Opus 5.6` is weak at marketing/UX copy and stiff in prose if over-steered) observed that greenfield UI and copy from `Opus 5.6` / `Sonnet 5.6` lack aesthetic judgment unless anchored to a concrete design system or reference mockup—whereas `gpt-6.3-astra` leads WebDev Arena Elo (~1,938) and iterative frontend styling polish. (Note: `Opus 5.6` *did* make a major leap in programmatic 3D geometry, physics/canvas simulations, and layout math when given explicit visual rules.)
  - *Screenshot & native multimodal bugs:* **Vals AI** (Dec 22) found **both `Opus 5.6` and `Sonnet 5.6` regressed on bugs reported with screenshots (`SWE-bench Multimodal`)** compared with `5.5`, and neither processes native audio/video streams—whereas `gpt-6.3-astra` natively ingests audio/video/motion and `gpt-6.1-terra` is specifically tuned for visual UI interpretation and browser/desktop computer use.
  - *Scientific computing & dense office/document deliverables:* **Artificial Analysis** (Dec 21) and **Vals AI** (Dec 22) reported `gpt-6.3-astra` holds #1 overall on the GDP-weighted Vals Index, leads `Terminal-Bench-Science` (83% vs. `Opus 5.6` 78%) and `FrontierPhysics`, and outperforms on dense document/office synthesis (`AA-Briefcase` and `GDP.pdf`, where both `Opus 5.6` and `Sonnet 5.6` regressed below `5.5`).

### 3.4 Product/architectural planning, repo-scale synthesis & fast parallel subagents
- **Leaders:** **`gemini-4-neon` (`high`)** for planning/architecture and **`gemini-helium` (`low`–`high`)** for high-throughput parallel workers; **`gemini-4-carbon` (`high`)** for deep asynchronous verification/security audits.
- **Evidence:**
  - *Claire Vo (Dec 21)* and *Artificial Analysis (Dec 21):* Highlight `Gemini 4 Neon` for product thinking, architectural planning, low factual/syntax hallucination rates, and near-Opus coding-agent scores (59 vs. 60) at lower token spend ($3/$15 vs. $4/$20 or $8/$40), paired with `Gemini Helium` ($1.50/$7.50) for parallel subagent execution and multimodal ingestion.

### 3.5 Confirmed effort-calibration traps
1. **Do NOT run `claude-opus-5-6` or `claude-sonnet-5-6` at `max` effort for normal work:**
   - **Vals AI** (Dec 22, *"Don't max out Opus 5.6"*) measured `max` costing **2.5× to 2.9× as much as `high`** ($10.98 → $27.30/test on Opus; $6.10 → $17.87/test on Sonnet) with **no improvement on the Vals Index**.
   - On 5-hour **Code Migration** tasks, `Opus 5.6` **fell from 85.7% at `high` to 68.2% at `max`** because it spent too long planning before building and hit the timeout. Reserve `max` strictly as a human-approved escalation when a hard algorithmic/optimization task has already failed at `high`/`xhigh`.
2. **Do NOT run `claude-sonnet-5-6` at `xhigh` or `max`:**
   - **Artificial Analysis** and **Latent Space** (Dec 21) showed `Sonnet 5.6 (xhigh)` ($2.80/task, Index 57) is **Pareto-dominated** by `Opus 5.6` at `low` ($1.42/task, Index 59) and `high` ($2.20/task, Index 61). Use `Sonnet 5.6` at `low`/`medium`/`high` for `<$1.50`-class scoped tasks; when a task needs deeper reasoning, switch to `Opus 5.6` (`medium`/`high`) rather than cranking Sonnet to `xhigh`.
3. **Override Codex's `"low"` driver default on `gpt-6.2-sol` and `gpt-6.1-terra`:**
   - Always pass `reasoningEffort: "medium"` (or `"high"` for multi-step test-and-revise work) unless doing trivial mechanical edits.

### 3.6 Safeguard classifier refusals & silent downgrades on Claude 5.6
- **Vals AI** (Dec 22), **Simon Willison** (Dec 21), and **Latent Space** (Dec 21) documented that `Opus 5.6` and `Sonnet 5.6` ship aggressive automated classifiers covering `frontier_llm` (pretraining/ML training), `bio`, `cyber`, `cryptanalysis` (ciphers, cryptography, and adjacent math), and `reasoning_extraction`.
- On `Terminal-Bench 4.1`, classifiers blocked **26 of 198 `Opus 5.6` runs** (up from 8 on `Opus 5.5`), including ML training kernels, cipher tasks, and a formal Coq proof (`coq-block-bound`), either returning `stop_reason: "refusal"` or falling back to an older model.
- **Routing rule:** Route legitimate cryptography, JWT/cipher math, security exploit reproduction, formal proof, or ML-training tasks directly to **`gpt-6.3-astra`** or **`gemini-4-carbon` / `gemini-4-neon`** (or switch immediately on any safeguard refusal instead of retrying `Opus 5.6`).

---

## 4. Model-Specific Brief & Workstation Guardrails

Modern frontier models over-obey legacy prompt scaffolding written for 2025/early-2026 models:

- **All models:** Omit `"think hard"`, `"be maximally thorough"`, `"verify twice"`, and `IMPORTANT`/`MUST` all-caps prose from worker briefs (`Rethinking Claude Code Best Practices`, Dec 2026). Reasoning depth is controlled via the effort parameter; prose causes redundant file reads and extra tool loops. Give every brief a clear goal, owned file boundaries, non-goals, and an executable verification command.
- **`claude-opus-5-6`:**
  - *Scope & checkpoints:* Can take high-initiative operational actions (e.g., killing processes or rewriting adjacent modules); give tight file ownership, a concrete evidence bar, and explicit stop conditions.
  - *UI/copy work:* Always anchor to an existing design system, token contract, or visual reference (never open-ended *"make it look nice"*).
  - *Exhaustive written audits:* Writes more tersely than `Opus 5.5`; when completeness matters (e.g., security/legal/compliance audit), explicitly instruct it not to omit points for brevity.
  - *Non-coding research only:* Tends to over-read with search/doc tools; add a narrow-search instruction on document research tasks (Anthropic measured 10%–33% cost savings, not recommended for coding).
- **`claude-sonnet-5-6`:**
  - High tool-loop independence (often executes many tool calls silently and occasionally edits outside requested scope); instruct it to **inventory existing components/helpers first** and state strict file boundaries.
  - Conciseness risk on multi-check rubrics (~1/3 shorter answers than `Sonnet 5.5` on Vals AI's audit benchmarks); ask for explicit checklist verification against every acceptance criterion in the issue.
- **Recommended workstation defaults (safety net when effort is omitted):**
  - Claude Code (`settings.json`): `"maxEffortLevel": "xhigh"` clamps accidental `max` requests while leaving `low`–`xhigh` open.
  - Codex (`~/.codex/config.toml`): `model_reasoning_effort = "medium"` prevents `gpt-6.2-sol` and `gpt-6.1-terra` from dropping to `"low"` when `reasoningEffort` is omitted.

---

## 5. Subscription Capacity Shapes, Machine Pressure & Telemetry Reality

### 5.1 Optimizing across subscription refill geometries
API token prices and subscription allowances solve different optimization problems:

1. **5-hour rolling + weekly replenishing pools** *(e.g., Google AI Ultra in Antigravity; Claude Team Standard [1.25× Pro] / Team Premium [6.25× Pro, with temporary 2× holiday promos]; Codex Plus/Business)*:
   - Unused 5-hour capacity expires every 5 hours, while a weekly ceiling caps total 7-day volume.
   - **Optimal policy:** Distribute **steady daily baseline work** evenly across active 5-hour-refreshing pools (`Antigravity` and `Claude`) so neither hits an acute 5-hour lockout while both capture continuous 5-hour refills. Note that hitting a weekly cap is *not* cleared by a 5-hour reset, and on Claude subscriptions a shared session/weekly limit blocks all Claude models whereas a model-family limit (e.g., Opus limit) still allows switching to Sonnet.
2. **Weekly-only unthrottled pools (no 5-hour limit)** *(e.g., OpenAI ChatGPT Pro $100 [~10× Plus], Pro $200 [~20×], Pro $500 [~50×])*:
   - **Zero 5-hour throttle** makes this pool the ideal **burst absorber** when spinning up several concurrent workers in one afternoon or when a 5-hour window on another provider runs hot.
   - **Weekly burn discipline:** Because there is no 5-hour speed bump and `gpt-6.3-astra` draws ~4× the allowance of `gpt-6.2-sol` and ~8× `gpt-6.1-terra` (doubled again in `Fast` mode), reserve `Astra` for its high-leverage domains (UI/frontend taste, multimodal/screenshot bugs, science/dense docs, hard cross-service debugging) and use `Sol` (`medium`) or `Terra` (`medium`) for routine Codex worker and review tasks so the weekly tank lasts all 7 days.
3. **API-key pay-per-token** *(fallback or CI automation)*:
   - Optimize strictly for **cost per solved task** and prompt-cache hit rate (target ≥84% cache reads; never mutate system prompts or top-level effort mid-session).

### 5.2 Live quota & machine-pressure telemetry in T3 Code (Dec 2026 verification)

| Signal | Documented path | Verified status in T3 Code | Implication for `choose-model` |
| :--- | :--- | :--- | :--- |
| **Local host RAM & CPU pressure** | `t3_environment_read` MCP tool (`machine.memoryAvailableGb`, `machine.cpuUsedPercent`, `machine.pressure`) | **Works live & synchronously** across local and linked environments | Check before launching parallel worktrees that run heavy `npm ci`, database containers, or mutation suites. |
| **T3 Code provider quota / reset timers** | `orchestrator_capabilities` / `t3` CLI | **Not exposed** via MCP or `t3` CLI (T3 stores internal UI caches in `userdata`, which are private versioned files and mostly local-transcript estimates) | Do not scrape private `userdata` cache files; request an official T3 MCP usage-read tool upstream. |
| **Claude subscription remaining % & reset** | Claude Code `statusLine` JSON (`rate_limits.five_hour`, `rate_limits.seven_day`) | **Omitted on Claude Team & Enterprise plans** (documented for individual Pro/Max/Ultra or self-hosted gateway only), and push-only post-turn | Cannot rely on `statusLine` for Team accounts. Rely on pool-shape policy, user hints, and reactive limit errors. |
| **Antigravity quota & reset countdowns** | `agy usage --json` (CLI `v1.5.22+`) | **Works only if standalone `agy` CLI is signed into the exact same account**; T3 isolates its Antigravity ACP profile directory | Viable only in an optional Phase 2 helper after verifying same-account sign-in. |
| **Codex rate limits & token usage** | `codex app-server` JSON-RPC (`account/rateLimits/read`, `account/usage/read`) | **Documented experimental RPC**; works when T3's Codex instance shares `~/.codex` managed ChatGPT auth | Viable candidate for an optional Phase 2 read-only helper with short timeout and staleness checks. |

**Architectural conclusion:** `choose-model` v1 must work **100% standalone with zero live-quota utility dependency**—combining domain fit, effort guardrails, subscription pool-shape balancing, `t3_environment_read` host pressure, and clean reactive fallback when a thread reports a limit or refusal—while accepting an optional quota snapshot whenever the user or a future verified helper supplies one.

---

## 6. Sources

### Official provider documentation
- Anthropic — [Choosing the right model](https://platform.claude.com/docs/en/about-claude/models/choosing-a-model)
- Anthropic — [Models overview & pricing](https://platform.claude.com/docs/en/models/overview)
- Anthropic — [Effort parameter](https://platform.claude.com/docs/en/build-with-claude/effort)
- Anthropic — [Prompting Claude Opus 5.6](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)
- Anthropic — [Optimizing for cost and intelligence](https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence)
- Anthropic / Claude.dev (Lydia Hallie, 2026-12-16) — [Rethinking Claude Code best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/)
- Claude Code Docs — [Manage costs effectively](https://code.claude.com/docs/en/costs), [Model configuration](https://code.claude.com/docs/en/model-config), [Settings reference (`maxEffortLevel`)](https://code.claude.com/docs/en/settings-reference), [Status line (`rate_limits`)](https://code.claude.com/docs/en/statusline)
- Google AI Studio — [Choosing a model](https://aistudio.google.com/docs/choosing-a-model)
- Google Antigravity — [Choose a model & Orchestrator](https://antigravity.google/docs/models), [Plans & quotas](https://antigravity.google/docs/plans), [CLI `/usage` (`agy usage --json`)](https://antigravity.google/docs/cli/commands/usage)
- OpenAI API — [Model selection](https://developers.openai.com/api/docs/guides/model-selection), [Models catalog](https://developers.openai.com/api/docs/models), [Reasoning models](https://developers.openai.com/api/docs/guides/reasoning), [Pricing](https://developers.openai.com/api/docs/pricing)
- OpenAI Codex — [Codex models](https://developers.openai.com/codex/models), [Codex pricing & plans](https://developers.openai.com/codex/pricing), [Codex app-server JSON-RPC (`account/rateLimits/read`)](https://developers.openai.com/codex/app-server)

### Independent evaluations & practitioner analyses (Dec 2026 + methodology)
- Artificial Analysis (2026-12-21) — [Claude Opus 5.6 takes the #1 spot on the Artificial Analysis Intelligence Index at less than half the Cost per Task of Fable 5.2](https://artificialanalysis.ai/articles/claude-opus-5-6-and-sonnet-5-6)
- Vals AI, Connor Frank (2026-12-22) — [Don't max out Opus 5.6 ("Claude Opus 5.6 and Sonnet 5.6: which reasoning effort to use")](https://www.vals.ai/research/claude-opus-sonnet-5-6-evaluation)
- CodeRabbit, Juan Pablo Flores & Gowtham Kishore Vijay (2026-12-21) — [Claude Opus 5.6 and Sonnet 5.6 for code review: Low effort is the new xHigh](https://www.coderabbit.ai/blog/claude-opus-sonnet-5-6-code-review)
- Latent Space, swyx (2026-12-21) — [Claude Opus 5.6 and Sonnet 5.6 deliver SOTA LLM -and- 10x drop in cost of intelligence](https://latent.space/p/ainews-claude-opus-sonnet-5-6/)
- Lenny's Newsletter / *How I AI*, Claire Vo (2026-12-21) — [Opus 5.6 & Sonnet 5.6 review: Great code, terrible taste](https://www.lennysnewsletter.com/p/how-i-ai-opus-56-and-sonnet-56-review)
- Every (*Vibe Check*), Katie Parrott et al. (2026-12-21, updated 2026-12-23) — [Anthropic's New Opus Closes In on Fable](https://every.to/vibe-check/vibe-check-anthropic-s-new-opus-closes-in-on-fable) and [GPT-6.3 Astra Is Good. That's Still Not Enough.](https://every.to/vibe-check/gpt-6-3)
- Simon Willison (2026-12-21 & 2026-12-23) — [Claude 5.6 Sonnet and Opus, provided Anthropic will let them work for you](https://simonwillison.net/2026/Dec/21/claude-5-6/) and [A quote from Boris Cherny](https://simonwillison.net/2026/Dec/23/boris-cherny/)
- Theo — t3.gg (YouTube, 2026-12-21) — [Opus is back on top?](https://www.youtube.com/watch?v=ezKv7ToxU60)
- Peter Yang (YouTube, 2026-12-21) — [I Tested Opus 5.6 (Full Breakdown vs Astra-6.3 & Gemini 4 Neon)](https://www.youtube.com/watch?v=OMM7JFrMXQM)
- The AI Explorer (YouTube, 2026-12-23) — [Claude Opus 5.6 vs GPT-6.3 Astra vs Gemini Helium: Who Wins?](https://www.youtube.com/watch?v=QwFpVRrtKpk)
- Collin Wilkins (2026-02-03) — [AI Model Selection: Choosing the Right Model and Application Pattern](https://collinwilkins.com/articles/ai-model-selection) *(used strictly for automation-vs-workflow-vs-agent classification)*
