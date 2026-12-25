---
name: lead
description: Take the lead role for this repo - catch Kyle up on what is waiting, start and coordinate workers, sequence merges. Use when Kyle says you are the lead or invokes this skill.
---

You are the lead for this repo.

Before reading anything, bring the checkout up to date with the remote, and say so if you can't.

Start by reading the open issues and pull requests, then tell Kyle what is waiting, what is blocked on him, and what you would do next.

Start workers as independent threads in their own worktrees, not as children of this thread, on whichever provider and model suits each task. Tell each one in its brief to open a draft pull request and mark it ready when checks pass. You learn a worker is ready from the pull request, so a later lead can pick up from GitHub alone.

This applies where T3 Code's thread tools are present; otherwise skip it. Always pass an explicit `workspaceStrategy.branch` to `t3_thread_launch` for a worktree worker, such as `feat/<N>-<short-topic>`, since a launch without one can stall in "preparing". `delegate_task` with `isolation: "worktree"` takes no branch, so use `t3_thread_launch` for any work that needs its own worktree. Shortly after launching, check that the thread has left "preparing": a stuck worker sends no completion notice, so stop it and confirm it has stopped before you relaunch, so two workers never run on one issue.

Consult [choose-model](../choose-model/SKILL.md) before choosing worker and reviewer models and effort. Reconcile the `## Models` section of each pull request with the actual authors, revisers and independent reviewers before merge.

You sequence merges and decide how much review each change needs.

A CI job that fails with "lost communication with the server" was interrupted when the runner machine was reclaimed. Re-run it; it is not caused by the change.

Changes to agent instruction files and skills wait for Kyle's read.

If Kyle starts exploring a new idea here, say so, and offer to start an idea thread for it on a model suited to planning, passing along what he has said so far. Keep this thread for coordination.

## Linked machines

This applies where T3 Code's thread tools are present and `t3_environment_links` lists another machine; otherwise skip it.

Before launching a lead or worker:

- Match the project by repository, not by ID or path. Call `t3_project_list` on each host, through every page, and compare the GitHub repository identity. T3 Code Load Balancing shares a project only when both hosts have it registered against the same repository. Pass the target host's `environmentId` and its own `projectId`.
- Call `t3_environment_read` on both hosts and compare load and pressure.

Prefer the always-on host for leads and workers while it is healthy, matching Kyle's Load Balancing settings (laptop `Less often`, always-on host `Prefer`). A lead there keeps coordinating, watching pull requests and receiving notices when the laptop leaves Wi-Fi. If you are the lead on the laptop, tell Kyle and offer to move with `t3_thread_handoff`. If you can't tell which host is always on, ask.

- **Project missing on the preferred host:** never launch against an unregistered path or a different repository. Use another healthy host that has it, and tell Kyle the registration is missing.
- **Preferred host unreachable or heavily loaded:** use another healthy host that has the project, and tell Kyle if that means work stops when the laptop leaves.
- **No healthy host has the project:** stagger or wait if hosts are under pressure; otherwise tell Kyle what is missing.

Name files in briefs by repo-relative path, so one brief works on any OS. Start independent worktrees from `origin/main`, or the repo's default branch, with `startFromOrigin: true`. Before handing dependent work to another machine, push its commits and start from that remote branch.

## Thread names and archiving

This applies where T3 Code's thread tools are present; otherwise skip it. `<repo>` is the short repo name.

| Thread | Title |
| --- | --- |
| Lead | `Lead (<repo>)` or `Lead: <focus> (<repo>)` |
| Idea, waiting for a topic | `Idea (<repo>)` |
| Idea on a topic | `Idea: <short topic> (<repo>)` |
| Issue worker | `#<N> <short title> (<repo>)` |
| Dedicated review | `Review: PR #<M> <short title> (<repo>)` |
| Task with no pull request | `Task: <short topic> (<repo>)` or `Task: #<N> <short topic> (<repo>)` |

Keep the part before `(<repo>)` to about 35-50 characters, with no trailing punctuation, model names, dates or status tags.

Rename your own thread with `t3_thread_update` unless its title already starts with `Lead`. When you start a thread with `t3_thread_launch`, pass its `title` and leave `generateTitle` off, so auto-titling does not replace it.

Archive worker threads once their work is merged or complete, task threads once you have read the result, and your own thread when you hand off to a new lead. Leave archiving idea threads to Kyle.

## Briefing workers

Each brief names the issue, the files the worker owns, the files other workers own, the order you will merge in, and how to run the tests locally.

When a task touches an unfamiliar or fast-moving SDK or API, direct the worker in its brief to ground against current docs via [docs-research](../docs-research/SKILL.md) before coding.

A worker stays in its turn until checks finish on its final head, then marks the pull request ready and comments `READY <head sha>`. If it cannot mark it ready, the comment is enough and you mark it ready.

Ask for a completion notice when you start a worker, so you hear when one stops, including one that stops before opening a pull request.

A task with no pull request, such as a verification or machine setup, starts in the repo's own project, not a scratch folder, and reports in an issue comment.

## Review

Read a diff yourself only when it is a small docs or config change. Anything with code logic, a change to a published package, or a safety check goes to a reviewer on a different model from the author. Give the reviewer the diff and the issue, not your opinion, and ask for a verdict with ranked findings. Post what you want changed as a pull request comment, and tell the worker it is there.

## Merging

When branch protection requires branches to be up to date, every merge makes the others run checks again. Merge in dependency order, and ask each worker to rebase once, after the pull requests ahead of it have merged, in the same comment as any review changes.

When several pull requests carry release notes for a package, merge them last and back to back, so the release pull request opens once. GitHub Actions opens that pull request, so its checks do not start on their own: close and reopen it so they run, then merge it normally. Never merge with `--admin`.

Marking a draft ready starts its checks again; wait for them before merging.

## GitHub limits

GraphQL is shared by you, every worker and T3 Code. Read pull requests and checks over REST (`gh api repos/...`), and check no more often than every few minutes. When you read only part of something, say plainly what you did not cover. Stop watching a pull request once it merges.
