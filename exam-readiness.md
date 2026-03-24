# Exam Readiness Tracker

> **How to use:** After each course, share the course name + syllabus/outline with Claude.
> It will update the coverage and gap columns below.

**Legend:** ✅ Covered · ⚠️ Partially covered · ❌ Not yet covered · 🔲 Not started

---

## Overall Readiness

| Domain | Weight | Status | Confidence |
|---|---|---|---|
| Domain 1: Agentic Architecture & Orchestration | 27% | ⚠️ | Low — tool use architecture touched by Course 1, but SDK-specific patterns (hooks, coordinator-subagent, Task tool) still uncovered |
| Domain 2: Tool Design & MCP Integration | 18% | ⚠️ | Medium — MCP integration and built-in tools covered by Course 1; error response design and tool_choice still uncovered |
| Domain 3: Claude Code Configuration & Workflows | 20% | ✅ | High — fully covered by Course 1 |
| Domain 4: Prompt Engineering & Structured Output | 20% | ❌ | Not covered |
| Domain 5: Context Management & Reliability | 15% | ⚠️ | Low — basic context management covered by Course 1; escalation, error propagation, confidence calibration still uncovered |

**Estimated readiness: 2 / 4 courses completed**

> ⚠️ **Note on Course 2 (Claude 101):** This is a general product familiarity course covering claude.ai usage (projects, artifacts, connectors, research mode). It provides useful background on how Claude works as a product but does not map to any exam domain topics, which test architect-level decisions about the Claude API, Agent SDK, MCP, and Claude Code. No tracker rows were updated as a result of this course.

---

## Domain 1: Agentic Architecture & Orchestration (27%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Agentic loop: stop_reason, tool_use vs end_turn | High | Course 1 (architecture foundations) | ⚠️ |
| Tool results appended to conversation history | High | Course 1 (tool use system) | ⚠️ |
| Anti-patterns (arbitrary caps, NL termination signals) | Medium | — | ❌ |
| Coordinator–subagent hub-and-spoke pattern | High | — | ❌ |
| Subagent isolated context (no automatic inheritance) | High | — | ❌ |
| Parallel subagent execution (multiple Task calls in one response) | Medium | — | ❌ |
| Task tool + allowedTools configuration | High | — | ❌ |
| Explicit context passing between agents | High | — | ❌ |
| fork_session for divergent exploration | Low | Course 1 (planning modes) | ⚠️ |
| Programmatic prerequisites vs prompt-based enforcement | High | — | ❌ |
| PostToolUse hooks for data normalization | Medium | — | ❌ |
| Tool call interception hooks for compliance | Medium | — | ❌ |
| Prompt chaining vs dynamic decomposition | Medium | — | ❌ |
| Session resumption (--resume) and forking | Low | Course 1 (context management) | ⚠️ |
| Structured handoff summaries for escalation | Medium | — | ❌ |

---

## Domain 2: Tool Design & MCP Integration (18%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Tool descriptions as primary LLM selection mechanism | High | — | ❌ |
| Writing descriptions with inputs, examples, edge cases, boundaries | High | — | ❌ |
| Splitting vs consolidating tools | Medium | — | ❌ |
| MCP isError flag and error categories | High | — | ❌ |
| Transient vs validation vs business vs permission errors | High | — | ❌ |
| Retryable vs non-retryable error metadata | Medium | — | ❌ |
| Tool count and selection reliability (4–5 vs 18) | Medium | — | ❌ |
| tool_choice: auto / any / forced | High | — | ❌ |
| MCP server scoping: project (.mcp.json) vs user (~/.claude.json) | Medium | Course 1 (MCP integration) | ✅ |
| Environment variable expansion in .mcp.json | Low | Course 1 (MCP integration) | ✅ |
| MCP resources for content catalogs | Medium | Course 1 (MCP integration) | ✅ |
| Grep vs Glob vs Read/Write/Edit selection | Medium | Course 1 (tool use system) | ✅ |
| Edit fallback to Read + Write on non-unique anchor | Low | Course 1 (tool use system) | ✅ |

---

## Domain 3: Claude Code Configuration & Workflows (20%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| CLAUDE.md hierarchy: user / project / directory | High | Course 1 (context management) | ✅ |
| User-level config not shared via version control | High | Course 1 (context management) | ✅ |
| @import syntax for modular CLAUDE.md | Medium | Course 1 (context management) | ✅ |
| .claude/rules/ with YAML frontmatter glob patterns | High | Course 1 (custom automation) | ✅ |
| Path-scoped rules vs directory CLAUDE.md | Medium | Course 1 (custom automation) | ✅ |
| Project commands (.claude/commands/) vs personal (~/.claude/commands/) | High | Course 1 (custom automation) | ✅ |
| Skills: context:fork, allowed-tools, argument-hint | High | Course 1 (custom automation) | ✅ |
| Plan mode: when to use (architectural, multi-file, multi-approach) | High | Course 1 (thinking and planning modes) | ✅ |
| Direct execution: when to use (clear-scope, single-file) | High | Course 1 (thinking and planning modes) | ✅ |
| Explore subagent for verbose discovery phases | Medium | Course 1 (thinking and planning modes) | ✅ |
| -p / --print flag for CI/CD non-interactive mode | High | Course 1 (GitHub integration) | ✅ |
| --output-format json + --json-schema for structured CI output | Medium | Course 1 (GitHub integration) | ✅ |
| Session context isolation for independent review | Medium | Course 1 (GitHub integration) | ✅ |
| Iterative refinement: input/output examples, test-driven, interview pattern | Medium | Course 1 (tool use system) | ✅ |
| /memory command for diagnosing loaded config | Low | Course 1 (context management) | ✅ |
| /compact for context reduction | Low | Course 1 (context management) | ✅ |

---

## Domain 4: Prompt Engineering & Structured Output (20%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Explicit criteria vs vague instructions | High | — | ❌ |
| False positive impact on developer trust | Medium | — | ❌ |
| Few-shot examples as primary consistency technique | High | — | ❌ |
| Few-shot for ambiguous-case handling and format demonstration | High | — | ❌ |
| tool_use + JSON schema for guaranteed structured output | High | — | ❌ |
| Syntax errors eliminated by schema; semantic errors are not | High | — | ❌ |
| Nullable fields to prevent hallucination on missing data | High | — | ❌ |
| enum + "other" + detail string pattern | Medium | — | ❌ |
| Retry-with-error-feedback pattern | Medium | — | ❌ |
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
| Persistent "case facts" block outside summarized history | High | — | ❌ |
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
| 3 | — | — | 🔲 |
| 4 | — | — | 🔲 |

---

## Gaps to Address Before Exam

> Updated after Course 2: Claude 101

### 🔴 High priority — not yet covered (High-weight exam topics)

**Domain 1 (27% of exam) — largely uncovered:**
- Coordinator–subagent hub-and-spoke architecture
- Subagent isolated context and explicit context passing
- Task tool + allowedTools configuration
- Parallel subagent execution (multiple Task calls in one response)
- Programmatic prerequisites vs prompt-based enforcement
- PostToolUse hooks and tool call interception hooks

**Domain 4 (20% of exam) — entirely uncovered:**
- Few-shot prompting for consistency and format
- tool_use + JSON schema for structured output
- Nullable fields to prevent hallucination
- Message Batches API (cost, latency, appropriate use cases)
- Self-review limitations vs independent review instance

**Domain 5 — partial gaps:**
- Persistent "case facts" block pattern
- Escalation triggers and anti-patterns
- Structured error context for coordinator recovery

### 🟡 Medium priority — partially covered, needs deepening

**Domain 2:**
- Tool descriptions as the primary LLM selection mechanism
- MCP isError flag and structured error categories
- tool_choice: auto / any / forced selection

**Domain 1:**
- Agentic loop stop_reason mechanics (touched but not SDK-specific)
- Prompt chaining vs dynamic decomposition
