# Domain 1: Agentic Architecture & Orchestration (27%)

> Highest-weight domain. If you only study one domain, study this one.

---

## 1.1 The Agentic Loop

The engine behind every Claude agent, regardless of framework:

1. Send request → Claude responds
2. Check `stop_reason`:
   - `"tool_use"` → execute tool(s), append result to conversation history, loop again
   - `"end_turn"` → done, return response to user
3. Tool results go back as `role: "user"` messages with `type: "tool_result"` blocks

**Anti-patterns (these will appear as wrong answers on the exam):**
- Reading Claude's text output for phrases like "I'm done" or "task complete" → unreliable
- Setting an arbitrary max-iteration cap (e.g. stop after 10 loops) → may cut off legitimate work
- Using Claude's response *content* as a completion signal → `stop_reason` is the only reliable signal

---

## 1.2 Hub-and-Spoke: Coordinator + Subagents

One main coordinator agent breaks down complex tasks and delegates to specialized subagents in parallel.

**Key exam fact: Subagents have completely isolated context.** They do NOT inherit the coordinator's conversation history or each other's outputs. Subagent A has no idea what Subagent B did. Everything comes together only when the coordinator aggregates all outputs at the end.

**Narrow decomposition mistake (common exam trap):**
- If you say "research AI in creative industries" and the coordinator only creates subtasks for visual arts (digital art, photography) while ignoring music, writing, film, and game design — the subagents did their job perfectly, but the coordinator scoped it wrong.
- Fix: give the coordinator **broad goals**, not narrow checklists. Let subagents figure out how to break down subtasks.

**Parallel execution:** Coordinator emits multiple `Task` tool calls in a **single response** to run subagents in parallel — not across separate turns.

---

## 1.3 Subagent Context Passing

- `Task` tool is the mechanism to spawn subagents
- Coordinator's `allowedTools` must include `"Task"`
- Context must be **explicitly provided** in each subagent's prompt — nothing is inherited automatically
- Use structured data formats to preserve attribution (source URLs, doc names, page numbers)
- `fork_session` for exploring divergent approaches from a shared baseline

---

## 1.4 Prompts vs Hooks — The Most Important Concept

> "Prompts are suggestions. Hooks are laws."

| | Prompts | Hooks |
|---|---|---|
| Reliability | Probabilistic (non-zero failure rate) | Deterministic (100%) |
| Best for | Style, tone, formatting (90% good enough) | Compliance, financial ops, security, identity verification |
| Failure example | Agent skips `get_customer` 12% of the time → wrong refund issued | Hook physically blocks the action — it cannot proceed |

**Exam scenario:** Production data shows your agent skips `get_customer` and goes straight to `lookup_order` in 12% of cases. What do you do? → Use a **programmatic hook/gate**, not a better prompt.

**When to use hooks over prompts:**
- Anything where a single failure causes real harm (money, security, legal)
- Ordering that must always happen (e.g. verify customer BEFORE processing refund)
- Compliance requirements

**When prompts are fine:**
- Style and tone preferences
- Formatting guidelines
- Non-critical behavioral nudges

---

## 1.5 Agent SDK Hooks

- `PostToolUse` hook: intercepts tool results before the model processes them → data normalization (timestamps, status codes)
- Pre-tool-use / interception hook: intercepts outgoing tool calls → block policy violations, redirect to escalation, exit code 2
- Hooks can literally prevent an action from happening — this is the entire point

---

## 1.6 Task Decomposition Strategies

| Strategy | Use for |
|---|---|
| Prompt chaining (fixed sequential) | Predictable multi-step tasks where you know the steps |
| Dynamic adaptive decomposition | Open-ended investigation where subtasks emerge from findings |

- Large code reviews: split into per-file local passes + separate cross-file integration pass
- Open-ended research: map structure first → identify high-impact areas → adapt

---

## 1.7 Session State, Resumption, and Forking

- `--resume <session-name>`: continue a prior named session
- `fork_session`: branch from a shared analysis baseline
- Resume when prior context is still valid; start fresh with injected summaries when tool results are stale
- `/compact`: reduce context during extended sessions

---

## Key Mnemonics

- **"Hooks are laws, prompts are suggestions"** — if it has to work 100% of the time, use a hook
- **"Bad manager, great team"** — a coordinator that decomposes too narrowly is the bottleneck, not the subagents
- **"Subagents live in boxes"** — each has its own isolated context; no cross-talk

---

*See master-notes.md sections 1.1–1.7 for full detail and API reference.*
