# Flashcards

> One concept per card. Format: **Q:** ... **A:** ...

---

## Domain 1: Agentic Architecture

**Q:** What is the only reliable signal to determine if an agentic loop is complete?
**A:** `stop_reason`. Check for `"end_turn"` to exit the loop. Never parse Claude's text output for phrases like "I'm done" or "task complete."

---

**Q:** What are the three agentic loop anti-patterns?
**A:** (1) Parsing Claude's text for completion signals, (2) using an arbitrary max-iteration counter as the primary stop mechanism, (3) checking response content instead of `stop_reason`.

---

**Q:** In a hub-and-spoke architecture, does Subagent A know what Subagent B did?
**A:** No. Subagents have completely isolated context. They have no knowledge of other subagents' work. Everything comes together only when the coordinator aggregates outputs at the end.

---

**Q:** How does a coordinator spawn subagents in parallel?
**A:** By emitting multiple `Task` tool calls in a **single response** — not across separate turns. The coordinator's `allowedTools` must include `"Task"`.

---

**Q:** What is the "narrow decomposition mistake"?
**A:** When the coordinator breaks a task too narrowly, causing subagents to miss entire categories. Example: "research AI in creative industries" → coordinator only creates visual arts subtasks, missing music, writing, film. Fix: give the coordinator broad goals, not narrow checklists.

---

**Q:** What is the difference between prompts and hooks?
**A:** Prompts are probabilistic (best-effort, non-zero failure rate). Hooks are deterministic (100% — they physically block an action if conditions aren't met). "Prompts are suggestions. Hooks are laws."

---

**Q:** When should you use a hook instead of a prompt?
**A:** Whenever failure causes real harm — financial operations, security checks, identity verification, compliance requirements. If it has to work 100% of the time, use a hook.

---

**Q:** What does a `PostToolUse` hook do?
**A:** Intercepts tool results before the model processes them. Used for data normalization (e.g. Unix timestamps → ISO 8601, status codes → readable strings).

---

**Q:** What does a tool call interception (pre-tool-use) hook do?
**A:** Intercepts outgoing tool calls before they execute. Used to block policy violations or redirect to escalation. Exit code 2 = block the action.

---

## Domain 2: Tool Design & MCP

**Q:** What is the #1 reason agents call the wrong tool?
**A:** Ambiguous or overlapping tool descriptions. The description is the primary mechanism Claude uses for tool selection.

---

**Q:** How should tool descriptions specify when NOT to use a tool?
**A:** Explicitly state the negative boundary. Example: "Use `get_customer` when you need customer profile data. Do NOT use when you have an order number — use `lookup_order` instead."

---

**Q:** What is the tool overload problem?
**A:** Giving an agent too many tools (e.g. 18) degrades selection reliability. Each agent should have a maximum of 4–5 tools relevant to its specific role.

---

**Q:** What is the difference between `tool_choice: "auto"`, `"any"`, and forced?
**A:** `"auto"` — Claude may return text instead of calling a tool. `"any"` — Claude must call a tool, picks which one. `{"type": "tool", "name": "X"}` — Claude must call tool X specifically.

---

**Q:** When should you use `tool_choice: "any"`?
**A:** When you must guarantee a tool is called and cannot accept a plain text response.

---

**Q:** What are the four MCP error categories?
**A:** Transient (retryable), Validation (not retryable), Business (not retryable), Permission (not retryable).

---

**Q:** What is the difference between an access failure and a valid empty result in MCP?
**A:** Access failure = the query couldn't execute (needs retry decision). Valid empty result = the query succeeded but found no matches. These require completely different responses.

---

**Q:** What is the difference between project-level and user-level MCP?
**A:** Project-level (`.mcp.json`) is version-controlled and shared with the team. User-level (`~/.claude.json`) is personal/experimental and not shared.

---

## Domain 3: Claude Code Configuration

**Q:** What are the three layers of the CLAUDE.md hierarchy?
**A:** User level (`~/.claude/CLAUDE.md`) — personal, not shared. Project level (`<project>/CLAUDE.md`) — team rules, version-controlled. Directory/path level (subdirectory CLAUDE.md or `.claude/rules/`) — applies only in specific contexts.

---

**Q:** Why shouldn't team instructions go in user-level CLAUDE.md?
**A:** User-level CLAUDE.md is not shared via version control. Team members won't have access to it.

---

**Q:** What is the advantage of `.claude/rules/` path-specific rules over directory-level CLAUDE.md?
**A:** Path-specific rules work for files scattered across the entire codebase (e.g. test files everywhere), not just files in a specific directory.

---

**Q:** What is the difference between a command and a skill?
**A:** A command is a reusable prompt triggered by a slash command. A skill runs in its own separate context (`context: fork`), has restricted tools, and keeps messy exploratory output isolated from the main conversation.

---

**Q:** When should you use plan mode vs direct execution?
**A:** Plan mode: large-scale changes, multiple valid approaches, architectural decisions, library migrations. Direct execution: single-file fixes, clear-scope changes, simple validation additions.

---

**Q:** Why should you review code in a separate Claude Code session?
**A:** The session that wrote the code is biased toward thinking it's correct. A fresh session with no history catches what the first one won't.

---

**Q:** What do `-p` and `--output-format json` flags do together?
**A:** They turn Claude Code into a CI/CD automation component. `-p` (non-interactive) prevents hanging; `--output-format json` produces machine-parseable output.

---

**Q:** What does `/memory` do in Claude Code?
**A:** Shows exactly what's currently loaded in memory — which CLAUDE.md files, rules, and auto-memory are active. Use it to diagnose inconsistent behavior across sessions.

---

**Q:** What does `/compact` do?
**A:** Summarizes the conversation history to reduce context usage while preserving Claude's learned knowledge about the current task.

---

## Domain 4: Prompt Engineering & Structured Output

**Q:** When detailed instructions produce inconsistent output, what is the most effective fix?
**A:** Few-shot examples (2–3 targeted input/output pairs). Examples teach Claude the underlying pattern, not just the format. They outperform long instruction paragraphs every time.

---

**Q:** What do few-shot examples enable that instructions cannot?
**A:** Generalization to novel patterns. Claude learns the underlying pattern, not just the specific format shown.

---

**Q:** What does `tool_use` + forced `tool_choice` guarantee about structured output?
**A:** It eliminates JSON syntax errors and malformed output. It does NOT eliminate semantic errors (e.g. wrong values in fields).

---

**Q:** Why should schema fields be nullable/optional when source documents may not contain them?
**A:** If fields are required, Claude will hallucinate values to satisfy the schema. Making them optional allows Claude to legitimately return null/absent.

---

**Q:** What should a retry prompt include (beyond just "try again")?
**A:** The original document + the failed extraction + the specific validation error with detail (e.g. "Revenue shows 0, but document says 4.2 million on page 2").

---

**Q:** When are retries ineffective?
**A:** When the information simply isn't in the source document. Retrying won't create data that doesn't exist.

---

**Q:** What are the Message Batches API trade-offs?
**A:** 50% cost savings, up to 24-hour processing window, no latency SLA, no multi-turn tool calling support. Good for overnight/weekly/nightly batch jobs. Bad for real-time or blocking workflows.

---

**Q:** Why is self-review less effective than an independent review instance?
**A:** The model retains reasoning context from generation and is biased toward thinking its output is correct. A fresh session with no prior context catches what self-review misses.

---

## Domain 5: Context Management & Reliability

**Q:** What is the "lost in the middle" effect?
**A:** Models attend reliably to the start and end of long inputs but may miss or fuzzy information buried in the middle. Tool results accumulate in this middle zone, compounding the problem.

---

**Q:** What are three ways to prevent context bloat?
**A:** (1) Pin key facts (amounts, dates, IDs) in a persistent block at the top of every prompt. (2) Trim verbose tool outputs to only relevant fields. (3) Delegate to subagents so messy output stays in their isolated context.

---

**Q:** When should an agent immediately escalate to a human?
**A:** When the customer explicitly requests a human agent — immediately, no investigation first. Also when policy is ambiguous, or when the agent cannot make meaningful progress.

---

**Q:** What are unreliable escalation signals that should NOT trigger escalation?
**A:** Negative sentiment, low self-reported confidence score, case complexity alone.

---

**Q:** Why does sentiment analysis fail as an escalation trigger?
**A:** It misreads sarcasm, cultural tone differences, and frustration that isn't actually a request for handoff.

---

**Q:** What should a structured error propagation message include?
**A:** What broke, what was attempted, any partial results, and what else could be tried — enabling the coordinator to make intelligent recovery decisions.

---

**Q:** What is the aggregate accuracy trap?
**A:** 97% overall accuracy may hide 60% accuracy on a specific document type or field. Always segment accuracy by document type AND field before drawing conclusions or reducing human review.

---

**Q:** What is stratified random sampling used for in the context of this exam?
**A:** Ongoing measurement of extraction accuracy and novel pattern detection — sampling high-confidence outputs across document types to catch hidden failures.
