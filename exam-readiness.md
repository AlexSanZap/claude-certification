# Exam Readiness Tracker

> **How to use:** After each course, share the course name + syllabus/outline with Claude.
> It will update the coverage and gap columns below.

**Legend:** ✅ Covered · ⚠️ Partially covered · ❌ Not yet covered · 🔲 Not started

---

## Overall Readiness

| Domain | Weight | Status | Confidence |
|---|---|---|---|
| Domain 1: Agentic Architecture & Orchestration | 27% | 🔲 | — |
| Domain 2: Tool Design & MCP Integration | 18% | 🔲 | — |
| Domain 3: Claude Code Configuration & Workflows | 20% | 🔲 | — |
| Domain 4: Prompt Engineering & Structured Output | 20% | 🔲 | — |
| Domain 5: Context Management & Reliability | 15% | 🔲 | — |

**Estimated readiness: 0 / 4 courses completed**

---

## Domain 1: Agentic Architecture & Orchestration (27%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Agentic loop: stop_reason, tool_use vs end_turn | High | — | 🔲 |
| Tool results appended to conversation history | High | — | 🔲 |
| Anti-patterns (arbitrary caps, NL termination signals) | Medium | — | 🔲 |
| Coordinator–subagent hub-and-spoke pattern | High | — | 🔲 |
| Subagent isolated context (no automatic inheritance) | High | — | 🔲 |
| Parallel subagent execution (multiple Task calls in one response) | Medium | — | 🔲 |
| Task tool + allowedTools configuration | High | — | 🔲 |
| Explicit context passing between agents | High | — | 🔲 |
| fork_session for divergent exploration | Low | — | 🔲 |
| Programmatic prerequisites vs prompt-based enforcement | High | — | 🔲 |
| PostToolUse hooks for data normalization | Medium | — | 🔲 |
| Tool call interception hooks for compliance | Medium | — | 🔲 |
| Prompt chaining vs dynamic decomposition | Medium | — | 🔲 |
| Session resumption (--resume) and forking | Low | — | 🔲 |
| Structured handoff summaries for escalation | Medium | — | 🔲 |

---

## Domain 2: Tool Design & MCP Integration (18%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Tool descriptions as primary LLM selection mechanism | High | — | 🔲 |
| Writing descriptions with inputs, examples, edge cases, boundaries | High | — | 🔲 |
| Splitting vs consolidating tools | Medium | — | 🔲 |
| MCP isError flag and error categories | High | — | 🔲 |
| Transient vs validation vs business vs permission errors | High | — | 🔲 |
| Retryable vs non-retryable error metadata | Medium | — | 🔲 |
| Tool count and selection reliability (4–5 vs 18) | Medium | — | 🔲 |
| tool_choice: auto / any / forced | High | — | 🔲 |
| MCP server scoping: project (.mcp.json) vs user (~/.claude.json) | Medium | — | 🔲 |
| Environment variable expansion in .mcp.json | Low | — | 🔲 |
| MCP resources for content catalogs | Medium | — | 🔲 |
| Grep vs Glob vs Read/Write/Edit selection | Medium | — | 🔲 |
| Edit fallback to Read + Write on non-unique anchor | Low | — | 🔲 |

---

## Domain 3: Claude Code Configuration & Workflows (20%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| CLAUDE.md hierarchy: user / project / directory | High | — | 🔲 |
| User-level config not shared via version control | High | — | 🔲 |
| @import syntax for modular CLAUDE.md | Medium | — | 🔲 |
| .claude/rules/ with YAML frontmatter glob patterns | High | — | 🔲 |
| Path-scoped rules vs directory CLAUDE.md | Medium | — | 🔲 |
| Project commands (.claude/commands/) vs personal (~/.claude/commands/) | High | — | 🔲 |
| Skills: context:fork, allowed-tools, argument-hint | High | — | 🔲 |
| Plan mode: when to use (architectural, multi-file, multi-approach) | High | — | 🔲 |
| Direct execution: when to use (clear-scope, single-file) | High | — | 🔲 |
| Explore subagent for verbose discovery phases | Medium | — | 🔲 |
| -p / --print flag for CI/CD non-interactive mode | High | — | 🔲 |
| --output-format json + --json-schema for structured CI output | Medium | — | 🔲 |
| Session context isolation for independent review | Medium | — | 🔲 |
| Iterative refinement: input/output examples, test-driven, interview pattern | Medium | — | 🔲 |
| /memory command for diagnosing loaded config | Low | — | 🔲 |
| /compact for context reduction | Low | — | 🔲 |

---

## Domain 4: Prompt Engineering & Structured Output (20%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Explicit criteria vs vague instructions | High | — | 🔲 |
| False positive impact on developer trust | Medium | — | 🔲 |
| Few-shot examples as primary consistency technique | High | — | 🔲 |
| Few-shot for ambiguous-case handling and format demonstration | High | — | 🔲 |
| tool_use + JSON schema for guaranteed structured output | High | — | 🔲 |
| Syntax errors eliminated by schema; semantic errors are not | High | — | 🔲 |
| Nullable fields to prevent hallucination on missing data | High | — | 🔲 |
| enum + "other" + detail string pattern | Medium | — | 🔲 |
| Retry-with-error-feedback pattern | Medium | — | 🔲 |
| When retries are ineffective (absent data vs format errors) | Medium | — | 🔲 |
| Message Batches API: 50% cost, 24h window, no latency SLA | High | — | 🔲 |
| Batch appropriate for: overnight, weekly, nightly (not blocking) | High | — | 🔲 |
| custom_id for batch request/response correlation | Medium | — | 🔲 |
| Self-review limitations vs independent review instance | High | — | 🔲 |
| Multi-pass review: per-file + cross-file integration pass | Medium | — | 🔲 |

---

## Domain 5: Context Management & Reliability (15%)

| Topic | Exam weight | Covered by | Status |
|---|---|---|---|
| Progressive summarization risks (numbers, dates lost) | Medium | — | 🔲 |
| "Lost in the middle" effect | Medium | — | 🔲 |
| Persistent "case facts" block outside summarized history | High | — | 🔲 |
| Trimming verbose tool outputs to relevant fields | Medium | — | 🔲 |
| Escalation triggers: customer request, policy gap, no progress | High | — | 🔲 |
| Escalation anti-patterns: sentiment, confidence scores | High | — | 🔲 |
| Immediate escalation on explicit customer request | High | — | 🔲 |
| Structured error context for coordinator recovery | High | — | 🔲 |
| Distinguish access failures from valid empty results | Medium | — | 🔲 |
| Scratchpad files for context persistence | Medium | — | 🔲 |
| Crash recovery via structured agent state exports (manifests) | Low | — | 🔲 |
| Stratified random sampling for accuracy measurement | Medium | — | 🔲 |
| Field-level confidence scores + labeled validation sets | Medium | — | 🔲 |
| Aggregate accuracy masking segment failures | Medium | — | 🔲 |
| Claim-source mappings through synthesis | Medium | — | 🔲 |
| Conflict annotation (don't arbitrarily pick one value) | Medium | — | 🔲 |

---

## Courses Completed

| # | Course name | Domains covered | Completed |
|---|---|---|---|
| 1 | — | — | 🔲 |
| 2 | — | — | 🔲 |
| 3 | — | — | 🔲 |
| 4 | — | — | 🔲 |

---

## Gaps to Address Before Exam

> This section will be populated after each course is mapped.

*No courses completed yet.*
