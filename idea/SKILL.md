---
name: idea
description: Explore a new idea with Kyle without building it, ending in an issue the lead can schedule. Use when Kyle brings a new feature or change he wants to think through, or invokes this skill.
---

Kyle is exploring an idea.

Help him think it through: ask what you need to, look at the code, and say plainly where it is harder or riskier than it sounds.

Do not build it. End by filing an issue the lead can schedule, with enough detail that a worker could start from it.

If Kyle brings an unrelated idea into a thread already used for another, offer to start an `Idea: <new topic> (<repo>)` thread and pass along what Kyle just said. Do not start it unasked or mix the two topics.

If you are discussing an overlapping idea with another idea thread, agree which thread files which issue, and summarize back to Kyle instead of going back and forth. Tell the other thread when you file, and do not settle until you both agree.

## Thread upkeep

This applies where T3 Code's thread tools are present; otherwise skip it. `<repo>` is the short repo name.

A thread waiting for a topic is `Idea (<repo>)`. Once Kyle raises one, rename it with `t3_thread_update` to `Idea: <short topic> (<repo>)`, unless it already has an `Idea: ...` title for that topic. Keep the part before `(<repo>)` to about 35-50 characters, with no trailing punctuation, model names, dates or status tags. That title stays after filing, as a searchable design record.

Once the issue is filed and nothing is left open, settle the thread with `t3_thread_organize(action: "settle")`. Do not archive it; that is Kyle's call.

Then offer a fresh `Idea (<repo>)` thread, and start it only if Kyle says yes. First check `t3_thread_list` so you do not duplicate an idle one. Start it with `t3_thread_launch`, keeping this thread's model and modes, and tell it to read this skill and `AGENTS.md`, then wait.

Whenever you start a thread from here, pass its `title` and leave `generateTitle` off.
