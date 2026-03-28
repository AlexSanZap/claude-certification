# Exam Readiness Tracker

**Legend:** ✅ Known (from courses) · ⚠️ Partially known (from courses, needs depth) · 📖 Must study (exam guide only — not in any course) · 🔲 Not started

> **How knowledge sources work:**
> - ✅ / ⚠️ = you learned this in a course
> - 📖 = this topic appears in the exam guide but was NOT covered by any course — requires reading master-notes.md before the exam

---

## Overall Readiness

| Domain | Weight | Course coverage | Exam-guide-only gaps |
|---|---|---|---|
| Domain 1: Agentic Architecture & Orchestration | 27% | 100% known from courses | None |
| Domain 2: Tool Design & MCP Integration | 18% | 100% known from courses | None |
| Domain 3: Claude Code Configuration & Workflows | 20% | 100% known from courses | None |
| Domain 4: Prompt Engineering & Structured Output | 20% | 100% known from courses | None |
| Domain 5: Context Management & Reliability | 15% | 100% known from courses | None |

**Courses completed: 9 / 10**

---

## Domain 1: Agentic Architecture & Orchestration (27%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| Agentic loop: stop_reason, tool_use vs end_turn | High | Course 3 (multi-turn tool conversations, implementing multiple turns) | ✅ |
| Tool results appended to conversation history | High | Course 3 (sending tool results) | ✅ |
| Anti-patterns (arbitrary caps, NL termination signals) | Medium | Course 3 (implementing multiple turns) | ✅ |
| Prompt chaining vs dynamic decomposition | Medium | Course 3 (chaining workflows) + Course 7 (narrow decomposition, broad goals) | ✅ |
| PostToolUse hooks for data normalization | Medium | Course 1 (post-tool use hooks, useful hooks) | ✅ |
| Tool call interception hooks for compliance | Medium | Course 1 (pre-tool use hooks, exit code 2) | ✅ |
| Programmatic prerequisites vs prompt-based enforcement | High | Course 1 (hooks) + Course 7 (Task tool allowedTools as deterministic gate) | ✅ |
| Parallel subagent execution (multiple Task calls in one response) | Medium | Course 5 + Course 7 (coordinator emits multiple Task calls in single response) | ✅ |
| Session resumption (--resume) and forking | Low | Course 1 (context management — partial) | ⚠️ |
| fork_session for divergent exploration | Low | Course 1 (planning modes — partial) | ⚠️ |
| Coordinator–subagent hub-and-spoke pattern | High | Course 5 + Course 7 (architecture, failure modes, coordinator responsibilities) | ✅ |
| Subagent isolated context (no automatic inheritance) | High | Course 5 + Course 7 (isolation is intentional, context pollution failure mode) | ✅ |
| Task tool + allowedTools configuration | High | Course 5 + Course 7 (Task tool SDK mechanism, allowedTools as safety gate) | ✅ |
| Explicit context passing between agents | High | Course 5 + Course 7 (broad goals vs narrow checklists, structured handoff) | ✅ |
| Structured handoff summaries for escalation | Medium | Course 7 + Course 10 (situation context, work attempted, partial progress, next step) | ✅ |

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
| MCP isError flag | High | Course 3 (sending tool results — is_error boolean) + Course 8 (structured error responses) | ✅ |
| Transient vs validation vs business vs permission errors | High | Course 8 (four error categories, who is responsible for each) | ✅ |
| Retryable vs non-retryable error metadata | Medium | Course 8 (isRetryable boolean, errorCategory field) | ✅ |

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
| Session context isolation for independent review | Medium | Course 1 + Course 5 + Course 6 + Course 9 (self-review limitations, independent review instance) | ✅ |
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
| Nullable fields to prevent hallucination on missing data | High | Course 3 + Course 9 (retry pattern: absent info can't be extracted, optional fields prevent hallucination) | ✅ |
| Retry-with-error-feedback pattern | Medium | Course 3 + Course 9 (original doc + failed extraction + specific error) | ✅ |
| enum + "other" + detail string pattern | Medium | Course 9 (two-field pattern, "unclear" value, prevents hallucination on edge cases) | ✅ |
| When retries are ineffective (absent data vs format errors) | Medium | Course 9 (format errors → retryable; absent information → stop the loop) | ✅ |
| Message Batches API: 50% cost, 24h window, no latency SLA | High | Course 9 (async mental model, properties table) | ✅ |
| Batch appropriate for: overnight/weekly/nightly (not blocking) | High | Course 9 (latency-tolerant use cases, wrong fit for blocking workflows) | ✅ |
| custom_id for batch request/response correlation | Medium | Course 9 (match responses to requests, re-submit only failures) | ✅ |
| Self-review limitations vs independent review instance | High | Course 9 (reasoning context from generation, independent session sees only artifact) | ✅ |
| Multi-pass review: per-file + cross-file integration pass | Medium | Course 9 (attention dilution, local passes + separate integration pass) | ✅ |

---

## Domain 5: Context Management & Reliability (15%)

| Topic | Exam weight | Source | Status |
|---|---|---|---|
| Progressive summarization risks (numbers, dates lost) | Medium | Course 1 | ✅ |
| "Lost in the middle" effect | Medium | Course 1 + Course 10 (beginning/end attended, middle degrades, tool calls accumulate) | ✅ |
| Trimming verbose tool outputs to relevant fields | Medium | Course 1 + Course 10 (context bloat strategies) | ✅ |
| Scratchpad files for context persistence | Medium | Course 1 | ✅ |
| Persistent "case facts" block outside summarized history | High | Course 10 (sticky note pattern, prepended to every API call, not a conversation summary) | ✅ |
| Escalation triggers: customer request, policy gap, no progress | High | Course 8 + Course 10 (three legitimate triggers) | ✅ |
| Escalation anti-patterns: sentiment, confidence scores | High | Course 10 (unreliable signals, sarcasm/cultural misreads, confidence not calibrated) | ✅ |
| Immediate escalation on explicit customer request | High | Course 10 (no investigation first, no "one more thing") | ✅ |
| Structured error context for coordinator recovery | High | Course 8 (failure type, attempted query, partial results, alternatives) | ✅ |
| Distinguish access failures from valid empty results | Medium | Course 8 (access failure vs successful query with no matches) | ✅ |
| Crash recovery via structured agent state exports (manifests) | Low | Course 8 (manifest pattern, checkpoint progress, resume from last known good state) | ✅ |
| Stratified random sampling for accuracy measurement | Medium | Course 8 (sample by document type and field, not uniform) | ✅ |
| Field-level confidence scores + labeled validation sets | Medium | Course 8 (calibration against labeled set, confidence as routing mechanism) | ✅ |
| Aggregate accuracy masking segment failures | Medium | Course 8 (97% aggregate hiding 52% on one category, analyze by subgroup) | ✅ |
| Claim-source mappings through synthesis | Medium | Course 8 (every claim linked to source, enables audit and verification) | ✅ |
| Conflict annotation (don't arbitrarily pick one value) | Medium | Course 8 (annotate with both sources, include dates to distinguish temporal from factual) | ✅ |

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
| 7 | Multi-Agent Systems: Foundations | Domain 1 (Task tool SDK mechanism, narrow decomposition, structured handoffs, parallel execution, broad goals principle) | ✅ |
| 8 | Multi-Agent Reliability and Errors | Domain 2 (error categories, isRetryable) + Domain 5 (error propagation, access failures, crash recovery, confidence calibration, aggregate accuracy, provenance) | ✅ |
| 9 | Advanced Prompt Engineering and Structured Output | Domain 4 (enum pattern, retry limits, Batches API, self-review, multi-pass review, nullable fields) | ✅ |
| 10 | Context Management and Escalation | Domain 5 (lost-in-middle, case facts block, context bloat, escalation triggers, anti-patterns, handoff structure) | ✅ |

---

## What to Study Before the Exam

All exam guide topics are now covered by courses. Before the exam:

1. **Review master-notes.md** as a quick reference pass — especially the High-Frequency Exam Traps section
2. **Run through all flashcards** in `03-practice/flashcards.md`
3. **Work through practice questions** in `03-practice/practice-questions.md`
4. **Watch the video** (held until concepts were covered first, as planned)

### Remaining ⚠️ Topics (need depth, not from scratch)

| Topic | Domain | What to review |
|---|---|---|
| Session resumption (--resume) and forking | D1 | master-notes.md section 1.7 |
| fork_session for divergent exploration | D1 | master-notes.md section 1.7 |
| False positive impact on developer trust | D4 | master-notes.md section 4.1 |
