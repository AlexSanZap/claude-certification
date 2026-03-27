# Exam Readiness Tracker

> **How to use:** After each course, share the course name + syllabus/outline with Claude.
> It will update the coverage and gap columns below.

**Legend:** ✅ Covered · ⚠️ Partially covered · ❌ Not yet covered · 🔲 Not started

---

## Overall Readiness

| Domain | Weight | Status | Confidence |
|---|---|---|---|
| Domain 1: Agentic Architecture & Orchestration | 27% | ⚠️ | Medium — agentic loop, tool use, workflows/agents, chaining, parallelization, and hooks (pre/post-tool use) now covered; coordinator-subagent, Task tool, allowedTools, programmatic prerequisites, and explicit context passing still uncovered |
| Domain 2: Tool Design & MCP Integration | 18% | ⚠️ | Medium-High — tool schemas, tool_choice, MCP architecture, is_error flag, MCP server integration all covered; structured error categories (transient/validation/business/permission) and isRetryable metadata still uncovered |
| Domain 3: Claude Code Configuration & Workflows | 20% | ✅ | High — fully covered and reinforced across Courses 1 and 4 |
| Domain 4: Prompt Engineering & Structured Output | 20% | ⚠️ | Medium-High — few-shot, tool_use + JSON schema, tool_choice, pre-filling, stop sequences, prompt evals, retry patterns covered; Message Batches API specifics, self-review limitations, multi-pass review still uncovered |
| Domain 5: Context Management & Reliability | 15% | ⚠️ | Low-Medium — context management, multi-turn history, prompt caching covered; escalation patterns, error propagation across multi-agent systems, confidence calibration, stratified sampling still uncovered |

**Estimated readiness: 4 / 4 courses completed**

> ⚠️ **Note on Course 2 (Claude 101):** General product familiarity course — no exam topics covered.

---

## Domain 1: Agentic Architecture & Orchestration (27%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Agentic loop: stop_reason, tool_use vs end_turn | High | Course 1 (architecture), Course 3 (multi-turn tool conversations, stop_reason) | ✅ |
| Tool results appended to conversation history | High | Course 1 (tool use system), Course 3 (sending tool results, message history) | ✅ |
| Anti-patterns (arbitrary caps, NL termination signals) | Medium | Course 3 (implementing multiple turns — loop breaks only on stop_reason) | ✅ |
| Coordinator–subagent hub-and-spoke pattern | High | — | ❌ |
| Subagent isolated context (no automatic inheritance) | High | — | ❌ |
| Parallel subagent execution (multiple Task calls in one response) | Medium | Course 3 (parallelization workflows, batch tool) | ⚠️ |
| Task tool + allowedTools configuration | High | — | ❌ |
| Explicit context passing between agents | High | — | ❌ |
| fork_session for divergent exploration | Low | Course 1 (planning modes) | ⚠️ |
| Programmatic prerequisites vs prompt-based enforcement | High | Course 4 (hooks — pre-tool use blocks execution deterministically vs prompt guidance) | ⚠️ |
| PostToolUse hooks for data normalization | Medium | Course 4 (post-tool use hooks — runs after tool, provides feedback to Claude) | ✅ |
| Tool call interception hooks for compliance | Medium | Course 4 (pre-tool use hooks — exit code 2 blocks tool call, stderr sends feedback) | ✅ |
| Prompt chaining vs dynamic decomposition | Medium | Course 3 (chaining workflows, workflows vs agents) | ✅ |
| Session resumption (--resume) and forking | Low | Course 1 (context management) | ⚠️ |
| Structured handoff summaries for escalation | Medium | — | ❌ |

---

## Domain 2: Tool Design & MCP Integration (18%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Tool descriptions as primary LLM selection mechanism | High | Course 3 (tool schemas — name, description, input_schema best practices) | ✅ |
| Writing descriptions with inputs, examples, edge cases, boundaries | High | Course 3 (tool schemas — 3-4 sentence descriptions, when to use, what it returns) | ✅ |
| Splitting vs consolidating tools | Medium | Course 3 (agents and tools — abstract/generic tools vs hyper-specialized) | ✅ |
| MCP isError flag and error categories | High | Course 3 (sending tool results — is_error boolean flag) | ⚠️ |
| Transient vs validation vs business vs permission errors | High | — | ❌ |
| Retryable vs non-retryable error metadata | Medium | — | ❌ |
| Tool count and selection reliability (4–5 vs 18) | Medium | Course 3 (agents and tools — small set of flexible tools principle) | ✅ |
| tool_choice: auto / any / forced | High | Course 3 (tools for structured data — tool_choice forced selection) | ✅ |
| MCP server scoping: project (.mcp.json) vs user (~/.claude.json) | Medium | Course 1 + Course 4 (MCP integration, adding MCP servers to Claude Code) | ✅ |
| Environment variable expansion in .mcp.json | Low | Course 1 (MCP integration) | ✅ |
| MCP resources for content catalogs | Medium | Course 1 + Course 3 (defining resources, direct vs templated resources) | ✅ |
| Grep vs Glob vs Read/Write/Edit selection | Medium | Course 1 (tool use system) | ✅ |
| Edit fallback to Read + Write on non-unique anchor | Low | Course 1 (tool use system) | ✅ |

---

## Domain 3: Claude Code Configuration & Workflows (20%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| CLAUDE.md hierarchy: user / project / directory | High | Course 1 + Course 4 (project/local/machine level CLAUDE.md types) | ✅ |
| User-level config not shared via version control | High | Course 1 + Course 4 (local level not committed to source control) | ✅ |
| @import syntax for modular CLAUDE.md | Medium | Course 1 (context management) | ✅ |
| .claude/rules/ with YAML frontmatter glob patterns | High | Course 1 (custom automation) | ✅ |
| Path-scoped rules vs directory CLAUDE.md | Medium | Course 1 (custom automation) | ✅ |
| Project commands (.claude/commands/) vs personal (~/.claude/commands/) | High | Course 1 + Course 4 (custom commands — .Claude/commands/ folder, filename = command name) | ✅ |
| Skills: context:fork, allowed-tools, argument-hint | High | Course 1 (custom automation) | ✅ |
| Plan mode: when to use (architectural, multi-file, multi-approach) | High | Course 1 + Course 4 (plan mode = Shift+Tab twice, research + planning before execution) | ✅ |
| Direct execution: when to use (clear-scope, single-file) | High | Course 1 + Course 4 (thinking and planning modes) | ✅ |
| Explore subagent for verbose discovery phases | Medium | Course 1 (thinking and planning modes) | ✅ |
| -p / --print flag for CI/CD non-interactive mode | High | Course 1 (GitHub integration) | ✅ |
| --output-format json + --json-schema for structured CI output | Medium | Course 1 (GitHub integration) | ✅ |
| Session context isolation for independent review | Medium | Course 1 (GitHub integration) | ✅ |
| Iterative refinement: input/output examples, test-driven, interview pattern | Medium | Course 1 + Course 3 (prompt engineering, eval workflows) | ✅ |
| /memory command for diagnosing loaded config | Low | Course 1 (context management) | ✅ |
| /compact for context reduction | Low | Course 1 + Course 4 (compact command summarizes history, clear deletes it) | ✅ |

---

## Domain 4: Prompt Engineering & Structured Output (20%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Explicit criteria vs vague instructions | High | Course 3 (being clear and direct, being specific — action verbs, guidelines) | ✅ |
| False positive impact on developer trust | Medium | Course 3 (prompt evaluation, model-based grading) | ⚠️ |
| Few-shot examples as primary consistency technique | High | Course 3 (providing examples — one-shot/multi-shot prompting) | ✅ |
| Few-shot for ambiguous-case handling and format demonstration | High | Course 3 (providing examples — corner cases, output format guidance) | ✅ |
| tool_use + JSON schema for guaranteed structured output | High | Course 3 (tools for structured data, tool schemas) | ✅ |
| Syntax errors eliminated by schema; semantic errors are not | High | Course 3 (tools for structured data — schema ensures structure, not semantic correctness) | ✅ |
| Nullable fields to prevent hallucination on missing data | High | Course 3 (tool schemas — optional fields, Field() with descriptions) | ⚠️ |
| enum + "other" + detail string pattern | Medium | — | ❌ |
| Retry-with-error-feedback pattern | Medium | Course 3 (tool error handling — is_error, meaningful error messages for retry) | ⚠️ |
| When retries are ineffective (absent data vs format errors) | Medium | — | ❌ |
| Message Batches API: 50% cost, 24h window, no latency SLA | High | — | ❌ |
| Batch appropriate for: overnight, weekly, nightly (not blocking) | High | — | ❌ |
| custom_id for batch request/response correlation | Medium | — | ❌ |
| Self-review limitations vs independent review instance | High | — | ❌ |
| Multi-pass review: per-file + cross-file integration pass | Medium | — | ❌ |

---

## Domain 5: Context Management & Reliability (15%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Progressive summarization risks (numbers, dates lost) | Medium | Course 1 (context management) | ✅ |
| "Lost in the middle" effect | Medium | Course 1 (context management) | ✅ |
| Persistent "case facts" block outside summarized history | High | Course 3 (multi-turn conversations — full history in every request) | ⚠️ |
| Trimming verbose tool outputs to relevant fields | Medium | Course 1 (context management) | ✅ |
| Escalation triggers: customer request, policy gap, no progress | High | — | ❌ |
| Escalation anti-patterns: sentiment, confidence scores | High | — | ❌ |
| Immediate escalation on explicit customer request | High | — | ❌ |
| Structured error context for coordinator recovery | High | — | ❌ |
| Distinguish access failures from valid empty results | Medium | — | ❌ |
| Scratchpad files for context persistence | Medium | Course 1 (context management) | ✅ |
| Crash recovery via structured agent state exports (manifests) | Low | — | ❌ |
| Stratified random sampling for accuracy measurement | Medium | — | ❌ |
| Field-level confidence scores + labeled validation sets | Medium | — | ❌ |
| Aggregate accuracy masking segment failures | Medium | — | ❌ |
| Claim-source mappings through synthesis | Medium | — | ❌ |
| Conflict annotation (don't arbitrarily pick one value) | Medium | — | ❌ |

---

## Courses Completed

| # | Course name | Domains covered | Completed |
|---|---|---|---|
| 1 | Claude Code in Action | Domain 3 (full), Domain 2 (partial), Domain 5 (partial), Domain 1 (partial) | ✅ |
| 2 | Claude 101 | None (general product familiarity — below exam scope) | ✅ |
| 3 | Building with the Claude API | Domain 1 (partial), Domain 2 (partial), Domain 3 (reinforced), Domain 4 (partial), Domain 5 (partial) | ✅ |
| 4 | Claude Code (hooks, SDK, GitHub integration) | Domain 1 (hooks covered), Domain 2 (reinforced), Domain 3 (reinforced) | ✅ |

---

## Gaps to Address Before Exam

> Updated after Course 4: Claude Code (hooks, SDK, GitHub integration)
> ⚠️ All 4 courses completed. Review master-notes.md for all remaining gaps before sitting the exam.

### 🔴 High priority — must review before exam

**Domain 1 (27%) — Agent SDK-specific patterns still uncovered by any course:**
- Coordinator–subagent hub-and-spoke architecture (Task tool, allowedTools)
- Subagent isolated context — no automatic inheritance, must pass explicitly
- Explicit context passing between agents (structured data formats, source attribution)
- Programmatic prerequisites blocking downstream tools (e.g. blocking process_refund until get_customer returns) — hooks partially cover this concept but exam tests the SDK-specific gate pattern
- Structured handoff summaries for escalation (customer ID, root cause, recommended action)

→ **Read master-notes.md sections 1.2, 1.3, 1.4 before the exam**

**Domain 4 (20%) — Remaining uncovered topics:**
- Message Batches API: 50% cost savings, up to 24h processing, no latency SLA, no multi-turn tool calling support
- Batch appropriate for overnight/weekly/nightly workloads — NOT for blocking pre-merge checks
- custom_id for correlating batch request/response pairs and resubmitting failures
- Self-review limitations: model retains reasoning context from generation, use independent fresh instance instead
- Multi-pass review: per-file local passes + separate cross-file integration pass

→ **Read master-notes.md sections 4.5 and 4.6 before the exam**

**Domain 5 (15%) — Reliability patterns uncovered by any course:**
- Escalation triggers: explicit customer request (immediate), policy gap, inability to progress
- Escalation anti-patterns: sentiment-based triggers and self-reported confidence scores are unreliable
- Structured error context for coordinator recovery: failure type, attempted query, partial results, alternatives
- Distinguish access failures (need retry) from valid empty results (successful query, no matches)
- Stratified random sampling of high-confidence extractions for ongoing error rate measurement
- Field-level confidence scores calibrated using labeled validation sets
- Aggregate accuracy masking segment failures — always analyze by document type AND field
- Claim-source mappings preserved through synthesis; conflict annotation with source attribution

→ **Read master-notes.md sections 5.2, 5.3, 5.5, 5.6 before the exam**

### 🟡 Medium priority — partially covered, quick review recommended

**Domain 2:**
- Structured error categories (transient/validation/business/permission) and isRetryable metadata
→ Read master-notes.md section 2.2

**Domain 4:**
- Nullable fields to prevent hallucination on absent data
- enum + "other" + detail string pattern for extensible categories
- Retry effective for format/structure errors; ineffective when data is simply absent from source
→ Read master-notes.md section 4.3 and 4.4
