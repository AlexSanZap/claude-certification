# Exam Readiness Tracker

**Legend:** ✅ Known (from courses) · ⚠️ Partially known (from courses, needs depth) · 📖 Must study (exam guide only — not in any course) · 🔲 Not started

> **How knowledge sources work:**
> - ✅ / ⚠️ = you learned this in a course
> - 📖 = this topic appears in the exam guide but was NOT covered by any course — requires reading master-notes.md before the exam

---

## Overall Readiness

| Domain | Weight | Course coverage | Exam-guide-only gaps |
|---|---|---|---|
| Domain 1: Agentic Architecture & Orchestration | 27% | ~80% of topics known from courses | Task tool SDK mechanism, structured handoff summaries |
| Domain 2: Tool Design & MCP Integration | 18% | ~77% of topics known from courses | Error categories (transient/validation/business/permission), isRetryable |
| Domain 3: Claude Code Configuration & Workflows | 20% | 100% known from courses | None |
| Domain 4: Prompt Engineering & Structured Output | 20% | ~60% of topics known from courses | Message Batches API, self-review limitations, multi-pass review, nullable fields depth, enum pattern |
| Domain 5: Context Management & Reliability | 15% | ~31% of topics known from courses | Escalation patterns, error propagation, confidence calibration, provenance tracking |

**Courses completed: 5 / 6**

---

## Domain 1: Agentic Architecture & Orchestration (27%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| Agentic loop: stop_reason, tool_use vs end_turn | High | Course 3 (multi-turn tool conversations, implementing multiple turns) | ✅ |
| Tool results appended to conversation history | High | Course 3 (sending tool results) | ✅ |
| Anti-patterns (arbitrary caps, NL termination signals) | Medium | Course 3 (implementing multiple turns) | ✅ |
| Prompt chaining vs dynamic decomposition | Medium | Course 3 (chaining workflows, workflows vs agents) | ✅ |
| PostToolUse hooks for data normalization | Medium | Course 1 (post-tool use hooks, useful hooks) | ✅ |
| Tool call interception hooks for compliance | Medium | Course 1 (pre-tool use hooks, exit code 2) | ✅ |
| Programmatic prerequisites vs prompt-based enforcement | High | Course 1 (hooks — partial; exam tests SDK gate pattern) | ⚠️ |
| Parallel subagent execution (multiple Task calls in one response) | Medium | Course 5 (built-in subagents running together, General purpose subagent) | ✅ |
| Session resumption (--resume) and forking | Low | Course 1 (context management — partial) | ⚠️ |
| fork_session for divergent exploration | Low | Course 1 (planning modes — partial) | ⚠️ |
| Coordinator–subagent hub-and-spoke pattern | High | Course 5 (what are subagents, built-in subagents, delegation model) | ✅ |
| Subagent isolated context (no automatic inheritance) | High | Course 5 (subagent context window is discarded after task, only summary returns) | ✅ |
| Task tool + allowedTools configuration | High | Course 5 (tools config per subagent — partial; exam tests SDK-level Task tool call) | ⚠️ |
| Explicit context passing between agents | High | Course 5 (description shapes input prompt; "tell the agent precisely which files") | ✅ |
| Structured handoff summaries for escalation | Medium | Exam guide only | 📖 |

---

## Domain 2: Tool Design & MCP Integration (18%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| Tool descriptions as primary LLM selection mechanism | High | Course 3 (tool schemas — name, description, input_schema) | ✅ |
| Writing descriptions with inputs, examples, edge cases, boundaries | High | Course 3 (tool schemas — 3-4 sentence descriptions) | ✅ |
| Splitting vs consolidating tools | Medium | Course 3 (agents and tools — abstract vs hyper-specialized) | ✅ |
| Tool count and selection reliability (4–5 vs 18) | Medium | Course 3 (agents and tools — small flexible toolset principle) | ✅ |
| tool_choice: auto / any / forced | High | Course 3 (tools for structured data — forced tool_choice) | ✅ |
| MCP server scoping: project (.mcp.json) vs user (~/.claude.json) | Medium | Course 1 (MCP integration, extending Claude Code with MCP servers) | ✅ |
| Environment variable expansion in .mcp.json | Low | Course 1 (MCP integration) | ✅ |
| MCP resources for content catalogs | Medium | Course 1 + Course 3 (defining resources, accessing resources) | ✅ |
| Grep vs Glob vs Read/Write/Edit selection | Medium | Course 1 (tool use system) | ✅ |
| Edit fallback to Read + Write on non-unique anchor | Low | Course 1 (tool use system) | ✅ |
| MCP isError flag | High | Course 3 (sending tool results — is_error boolean) | ⚠️ |
| Transient vs validation vs business vs permission errors | High | Exam guide only | 📖 |
| Retryable vs non-retryable error metadata | Medium | Exam guide only | 📖 |

---

## Domain 3: Claude Code Configuration & Workflows (20%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| CLAUDE.md hierarchy: user / project / directory | High | Course 1 (adding context) | ✅ |
| User-level config not shared via version control | High | Course 1 (adding context) | ✅ |
| @import syntax for modular CLAUDE.md | Medium | Course 1 | ✅ |
| .claude/rules/ with YAML frontmatter glob patterns | High | Course 1 | ✅ |
| Path-scoped rules vs directory CLAUDE.md | Medium | Course 1 | ✅ |
| Project commands (.claude/commands/) vs personal (~/.claude/commands/) | High | Course 1 (custom commands) + Course 6 (project vs personal skills scope, priority hierarchy) | ✅ |
| Skills: context:fork, allowed-tools, argument-hint | High | Course 1 + Course 6 (allowed-tools in depth, skills vs subagents isolation, project vs personal scope) | ✅ |
| Plan mode: when to use (architectural, multi-file, multi-approach) | High | Course 1 (making changes — plan mode) | ✅ |
| Direct execution: when to use (clear-scope, single-file) | High | Course 1 | ✅ |
| Explore subagent for verbose discovery phases | Medium | Course 1 + Course 5 (Explore built-in subagent, research use case) | ✅ |
| -p / --print flag for CI/CD non-interactive mode | High | Course 1 (GitHub integration) | ✅ |
| --output-format json + --json-schema for structured CI output | Medium | Course 1 | ✅ |
| Session context isolation for independent review | Medium | Course 1 + Course 5 + Course 6 (skills vs subagents: subagents run in separate context; code review use case) | ✅ |
| Iterative refinement: input/output examples, test-driven, interview pattern | Medium | Course 1 + Course 3 | ✅ |
| /memory command for diagnosing loaded config | Low | Course 1 | ✅ |
| /compact for context reduction | Low | Course 1 (controlling context — compact command) | ✅ |

---

## Domain 4: Prompt Engineering & Structured Output (20%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| Explicit criteria vs vague instructions | High | Course 3 (being clear and direct, being specific) | ✅ |
| Few-shot examples as primary consistency technique | High | Course 3 (providing examples — one-shot/multi-shot) | ✅ |
| Few-shot for ambiguous-case handling and format demonstration | High | Course 3 (providing examples — corner cases, output format) | ✅ |
| tool_use + JSON schema for guaranteed structured output | High | Course 3 (tools for structured data, tool schemas) | ✅ |
| Syntax errors eliminated by schema; semantic errors are not | High | Course 3 (tools for structured data) | ✅ |
| False positive impact on developer trust | Medium | Course 3 (prompt evaluation — partial) | ⚠️ |
| Nullable fields to prevent hallucination on missing data | High | Course 3 (tool schemas — partial; exam tests the specific design rationale) | ⚠️ |
| Retry-with-error-feedback pattern | Medium | Course 3 (tool error handling — partial; exam tests full pattern) | ⚠️ |
| enum + "other" + detail string pattern | Medium | Exam guide only | 📖 |
| When retries are ineffective (absent data vs format errors) | Medium | Exam guide only | 📖 |
| Message Batches API: 50% cost, 24h window, no latency SLA | High | Exam guide only | 📖 |
| Batch appropriate for: overnight/weekly/nightly (not blocking) | High | Exam guide only | 📖 |
| custom_id for batch request/response correlation | Medium | Exam guide only | 📖 |
| Self-review limitations vs independent review instance | High | Exam guide only | 📖 |
| Multi-pass review: per-file + cross-file integration pass | Medium | Exam guide only | 📖 |

---

## Domain 5: Context Management & Reliability (15%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| Progressive summarization risks (numbers, dates lost) | Medium | Course 1 | ✅ |
| "Lost in the middle" effect | Medium | Course 1 | ✅ |
| Trimming verbose tool outputs to relevant fields | Medium | Course 1 | ✅ |
| Scratchpad files for context persistence | Medium | Course 1 | ✅ |
| Persistent "case facts" block outside summarized history | High | Course 3 (multi-turn conversations — partial) | ⚠️ |
| Escalation triggers: customer request, policy gap, no progress | High | Exam guide only | 📖 |
| Escalation anti-patterns: sentiment, confidence scores | High | Exam guide only | 📖 |
| Immediate escalation on explicit customer request | High | Exam guide only | 📖 |
| Structured error context for coordinator recovery | High | Exam guide only | 📖 |
| Distinguish access failures from valid empty results | Medium | Exam guide only | 📖 |
| Crash recovery via structured agent state exports (manifests) | Low | Exam guide only | 📖 |
| Stratified random sampling for accuracy measurement | Medium | Exam guide only | 📖 |
| Field-level confidence scores + labeled validation sets | Medium | Exam guide only | 📖 |
| Aggregate accuracy masking segment failures | Medium | Exam guide only | 📖 |
| Claim-source mappings through synthesis | Medium | Exam guide only | 📖 |
| Conflict annotation (don't arbitrarily pick one value) | Medium | Exam guide only | 📖 |

---

## Courses Completed

| # | Course name | Domains covered | Completed |
|---|---|---|---|
| 1 | Claude Code in Action | Domain 3 (full), Domain 2 (partial), Domain 5 (partial), Domain 1 (hooks + partial) | ✅ |
| 2 | Claude 101 | None (general product familiarity — below exam scope) | ✅ |
| 3 | Building with the Claude API | Domain 1 (partial), Domain 2 (partial), Domain 3 (reinforced), Domain 4 (partial), Domain 5 (partial) | ✅ |
| 4 | Claude Code (hooks, SDK, GitHub integration) | Domain 1 (hooks), Domain 2 (reinforced), Domain 3 (reinforced) | 🔲 Not completed |
| 5 | Intro to Subagents | Domain 1 (coordinator-subagent pattern, isolated context, explicit context passing, parallel execution, allowedTools) | ✅ |
| 6 | Intro to Agent Skills | Domain 3 (skills: allowed-tools depth, project vs personal scope, priority hierarchy, skills vs subagents isolation) | ✅ |

---

## What to Study Before the Exam

> These are exam guide topics not covered by any course. You need to read master-notes.md for these — they won't come from memory.

### 📖 Domain 1 — read sections 1.2, 1.3
- Task tool SDK-level mechanism (you know the Claude Code UI side; the exam tests the API `Task` tool call and `allowedTools` in code)
- Structured handoff summaries for escalation

### 📖 Domain 2 — read section 2.2
- Four error categories: transient, validation, business, permission
- isRetryable boolean in error responses

### 📖 Domain 4 — read sections 4.3, 4.4, 4.5, 4.6
- enum + "other" + detail string pattern
- When retries are ineffective (absent data vs format errors)
- Message Batches API: cost, window, SLA, use cases, custom_id
- Self-review limitations and independent review instances
- Multi-pass review architecture

### 📖 Domain 5 — read sections 5.2, 5.3, 5.5, 5.6
- Escalation triggers and anti-patterns
- Structured error context for coordinator recovery
- Access failures vs valid empty results
- Stratified sampling and field-level confidence calibration
- Aggregate accuracy trap
- Claim-source mappings and conflict annotation
