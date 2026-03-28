# Multi-Agent Systems: Foundations

---

## Why Single Agents Have Limits

A single Claude session has a context window — a fixed amount of information it can hold in working memory at any given time. Within that window it can be remarkably capable, but certain classes of problems are too large, too complex, or too multidimensional to fit comfortably into one context. A massive codebase, a research task requiring dozens of sources, a long-running interaction with hundreds of tool calls — these all create pressure on a single agent's capacity.

Beyond raw size, there's also a **focus problem**. When a single agent is responsible for everything — research, analysis, synthesis, decision-making — it has to spread its attention across all of it simultaneously. The more it has to juggle, the less deeply it can engage with any one aspect. This is why agents working alone on large problems sometimes produce results that feel superficial or miss important nuances: they were managing too many concerns at once.

Multi-agent systems address both problems. By distributing work across multiple agents, each one can have a smaller, more focused context, and each can give its full attention to a narrower slice of the problem.

---

## The Coordinator-Subagent Architecture

The most common pattern — and the one the exam focuses on — is the **coordinator-subagent** (hub-and-spoke) model. There is one central coordinator agent that understands the overall goal, and multiple subagents that each handle a specific piece of it. The coordinator doesn't do the detailed work itself; it decomposes the problem, delegates pieces to subagents, collects their outputs, and synthesizes the results.

Think of it like a research team. The coordinator is the project lead who understands the full scope of the research question. The subagents are specialized researchers who each own a specific area — one handles literature review, one handles data collection, one handles expert interviews. Each researcher works independently in their own domain, then hands their findings back to the project lead who combines everything into the final report.

Crucially, **subagents don't talk to each other directly**. All communication flows through the coordinator. Subagent A has no idea what Subagent B is doing — they each receive their assignment from the coordinator and return their results to the coordinator. This isolation is intentional:

- It keeps each subagent's context clean and focused
- It prevents cascading failures where one subagent's confusion infects another's work
- It gives the coordinator full visibility and control over the entire information flow

---

## The Three Major Failure Modes

Understanding multi-agent systems well means understanding how they fail, because the exam tests your ability to recognize failure patterns and choose the correct response.

### 1. Context Pollution

What happens when a subagent's messy intermediate work — all the dead ends, exploratory tool calls, and discarded hypotheses — makes its way into the coordinator's context. The coordinator then has to work around this noise, which degrades its ability to synthesize cleanly.

This is why subagents return **summaries rather than transcripts**, and why skills that do exploratory work run in forked contexts.

### 2. Silent Errors

What happens when a subagent encounters a problem and returns either nothing or a false success signal. The coordinator has no way to know that part of its picture is missing or wrong — it proceeds to synthesize based on incomplete information, producing output that looks complete but isn't.

The remedy is **structured error propagation**: when something goes wrong, the subagent explicitly communicates what happened, what was tried, and what partial progress was made, so the coordinator can make an informed recovery decision.

### 3. Reliability Degradation Across the Pipeline

The most subtle failure mode. When multiple agents work in sequence or in parallel, each one introduces some probability of error — a fact slightly misremembered, a source slightly misattributed, a confidence score that doesn't accurately reflect actual accuracy. These small errors can compound in ways that are hard to detect from the outside, especially when you only look at aggregate output metrics.

This family of problems is what most of Domain 5 is about. The system needs **built-in mechanisms** to surface these issues rather than hide them — confidence calibration, stratified accuracy measurement, and provenance tracking.

---

## Decomposition: The Coordinator's Most Important Job

The coordinator's decomposition defines the **ceiling of what the system can possibly discover**. If the coordinator only creates subagents for topics A and B, then no matter how brilliantly those subagents execute, topics C, D, and E will never be investigated.

### The Narrow Decomposition Mistake

Narrow decomposition is what happens when the coordinator understands the problem too narrowly, so its breakdown is incomplete from the start. The subagents aren't to blame — they did exactly what they were assigned. The failure happened one level up, in how the problem was framed.

Think of it like a manager assigning a market research project. If the manager tells one analyst to research Europe and another to research Asia, but forgets to assign anyone to North America, the final report will have a huge gap — not because the analysts were bad at their jobs, but because the assignment was incomplete.

The subtle danger is that narrow decomposition failures **don't announce themselves**. The system runs successfully, the subagents return results, the coordinator produces a synthesis — everything looks fine. You only realize something is missing if you already knew to look for it, which defeats the purpose of using agents to explore something you don't fully understand yet.

### The Fix: Broad Goals, Not Narrow Checklists

Give the coordinator a broad goal and let it determine the dimensions. If you tell the coordinator "research everything relevant to topic X across all major dimensions," it has the latitude to figure out what those dimensions are. If you tell it "create subagents for dimensions A, B, and C," you've already done the decomposition yourself — and if your list was incomplete, the system will be incomplete in a silent, hard-to-detect way.

---

## Structured Handoff Summaries

In any multi-agent system, an agent will sometimes reach a point where it can no longer make progress on its own — because it lacks authority to act, needs a different kind of judgment, or the situation has grown beyond its designed scope. At that point, the agent needs to hand the work off — to another agent, a human, or a different system.

### What a Bad Handoff Looks Like

A bad handoff is just a signal that something needs attention — essentially "I got stuck, someone else deal with it." This forces whoever receives the handoff to reconstruct the entire situation from scratch. They don't know what was already tried, what information is available, or where the blockage is. They have to start over, risking repeating the same dead ends.

### What a Good Handoff Contains

A structured handoff summary packages everything the recipient needs to **continue the work rather than restart it**. It's the difference between handing someone a tangled mess and handing them a clearly labelled box with a note explaining exactly what's inside, what was already tried, and what should happen next.

The general structure:

| Component | Purpose |
|---|---|
| **Situation context** | The relevant facts about the current state |
| **Work attempted** | What was already done, so it doesn't get repeated |
| **Partial progress** | Any useful results that came out of the attempt |
| **Recommended next step** | The agent's best assessment of what should happen now |

The recipient can then pick up exactly where the agent left off, fully informed, without losing any completed work.

This matters especially in deep multi-agent chains — coordinator delegates to subagent, which encounters something it can't handle, which needs to escalate back up or sideways. If each level just passes "I failed" upward, no recovery is possible. If each level passes a structured summary, the coordinator has everything it needs to reroute, retry with different parameters, or make a well-informed decision.

---

## Parallel Execution via the Task Tool

To run subagents in parallel, the coordinator must emit **multiple `Task` tool calls in a single response** — not one per turn, not sequential calls. This tells the SDK to spin them up simultaneously rather than waiting for each to finish before starting the next.

For this to work, `"Task"` must be listed in the coordinator's `allowedTools`. This is a safety design: if `Task` isn't in `allowedTools`, the coordinator physically cannot spawn subagents regardless of what the prompt says. Deterministic enforcement beats prompt-level guidance.

The coordinator's prompt should specify research **goals and quality criteria**, not step-by-step instructions. Over-specifying the steps creates the narrow decomposition failure — the coordinator micromanages rather than delegates. Broad goals let subagents figure out the right approach for their slice of the problem.

---

## Session State: Resumption and Forking

When working on complex tasks, Claude Code sessions accumulate valuable state — context about a codebase, research findings, intermediate decisions. Two mechanisms let you manage that state rather than losing it.

### `--resume`: Continuing a Prior Session

`--resume <session-name>` restores a named session exactly where it was left. The context, history, and state are all brought back and you continue as if the session never ended. Use this when:

- A session was interrupted and the prior context is still valid
- You deliberately saved a checkpoint to return to later
- The work is a continuation of something already in progress

The key decision rule: resume when the prior context is **still valid**. If the codebase has changed significantly, or tool results from earlier in the session are now stale, starting fresh with injected summaries is usually better than resuming a session built on outdated information.

### `fork_session`: Divergent Exploration from a Shared Baseline

`fork_session` creates an independent branch from the current session state. Both the original and the fork start from the same point but evolve completely separately — neither affects the other.

The use case: you've done substantial research or analysis and built up rich context. Now you want to explore two different approaches to a problem, but you don't want one exploration to contaminate the other, and you don't want to redo the shared foundation work twice.

Think of it exactly like branching in git — you create a divergent path without losing the shared baseline. Each branch can go in a completely different direction, and you can compare the results.

**When to use each:**

| Situation | Approach |
|---|---|
| Prior context is still valid, continuing the same work | `--resume` |
| Want to try two different approaches from a shared starting point | `fork_session` |
| Prior tool results are stale or codebase has changed significantly | Start fresh with injected summaries |
