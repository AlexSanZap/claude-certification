# Claude Certified Architect – Foundations: Master Notes

> **Exam format**: 4 scenarios (picked from 6), multiple-choice, passing score 720/1000.  
> **Scoring cutoff**: no penalty for guessing — always answer.

---

## Domain 1: Agentic Architecture & Orchestration (27%)

### 1.1 Agentic loop lifecycle

The loop pattern:
1. Send request to Claude API
2. Inspect `stop_reason`
   - `"tool_use"` → execute the requested tool(s), append result to conversation history, loop back
   - `"end_turn"` → return final response to user, exit loop
3. Tool results are appended as `role: "user"` messages with `type: "tool_result"` content blocks

**Anti-patterns to avoid:**
- Parsing natural language in the response to decide whether to stop
- Using an arbitrary max-iteration counter as the *primary* stop mechanism
- Checking for assistant text content as a completion signal

```
while True:
    response = call_claude(messages)
    if response.stop_reason == "end_turn":
        break
    if response.stop_reason == "tool_use":
        tool_results = execute_tools(response)
        messages.append(tool_results)
```

### 1.2 Multi-agent coordinator–subagent (hub-and-spoke)

- Coordinator manages ALL inter-subagent communication, error handling, and routing
- **Subagents have isolated context** — they do NOT inherit the coordinator's conversation history
- Coordinator responsibilities: task decomposition, delegation, result aggregation, dynamic subagent selection
- Risk: overly narrow task decomposition → incomplete coverage (e.g. decomposing "creative industries" into only visual arts topics)

**Key design principles:**
- Coordinator emits multiple `Task` tool calls in a **single response** to run subagents in parallel (not across separate turns)
- Route ALL subagent communication through coordinator for observability and consistent error handling
- Partition research scope across subagents to minimize duplication

### 1.3 Subagent invocation and context passing

- `Task` tool is the mechanism to spawn subagents; coordinator's `allowedTools` must include `"Task"`
- Subagent context must be **explicitly provided** in the prompt — no automatic inheritance
- Use structured data formats to preserve attribution (source URLs, doc names, page numbers) when passing between agents
- `AgentDefinition` config: descriptions, system prompts, tool restrictions per subagent type
- `fork_session` for exploring divergent approaches from a shared baseline

**Coordinator prompt design:** Specify research *goals and quality criteria*, not step-by-step procedural instructions → enables subagent adaptability.

### 1.4 Multi-step workflows with enforcement

| Approach | Reliability | Use when |
|---|---|---|
| Prompt instructions | Probabilistic (non-zero failure) | Low-stakes guidance |
| Programmatic prerequisites / hooks | Deterministic | Financial ops, identity verification, compliance |

- When ordering matters for compliance (e.g. must call `get_customer` before `process_refund`), use **programmatic gates**, not prompt instructions alone
- Structured handoff summaries when escalating: customer ID, root cause, refund amount, recommended action

### 1.5 Agent SDK hooks

- `PostToolUse` hook: intercepts tool results before the model processes them → use for data normalization (Unix timestamps → ISO 8601, status codes → readable strings)
- Tool call interception hook: intercepts *outgoing* tool calls → use to block policy violations (e.g. refunds > $500) and redirect to escalation
- **Hooks = deterministic guarantees; prompt instructions = probabilistic compliance**

### 1.6 Task decomposition strategies

| Strategy | Use for |
|---|---|
| Prompt chaining (fixed sequential) | Predictable multi-aspect reviews (analyze per-file, then cross-file pass) |
| Dynamic adaptive decomposition | Open-ended investigation tasks where subtasks emerge from findings |

- Large code reviews: split into per-file local passes + separate cross-file integration pass → avoids attention dilution
- Open-ended tasks: map structure first → identify high-impact areas → create prioritized plan that adapts

### 1.7 Session state, resumption, and forking

- `--resume <session-name>`: continue a specific named prior session
- `fork_session`: create independent branch from shared analysis baseline
- When to resume vs start fresh:
  - Resume: prior context is mostly still valid
  - Start fresh with injected summaries: prior tool results are stale
- After code changes: inform the agent about *specific* modified files rather than requiring full re-exploration
- `/compact`: reduces context usage during extended exploration sessions

---

## Domain 2: Tool Design & MCP Integration (18%)

### 2.1 Effective tool descriptions

**Tool descriptions are the primary mechanism LLMs use for tool selection.** Minimal descriptions = unreliable selection.

Each tool description must include:
- Purpose and what it returns
- Input formats it accepts
- Example queries
- Edge cases and boundary conditions
- When to use it *vs. similar alternatives*

**Common failure:** Two tools with near-identical descriptions (e.g. `analyze_content` vs `analyze_document`) → misrouting.  
**Fix:** Rename + rewrite descriptions to eliminate functional overlap. Split generic tools into purpose-specific ones.

Also check: system prompt wording can create unintended keyword-based tool associations.

### 2.2 Structured MCP error responses

Error types to distinguish:
| Category | Examples | Retryable? |
|---|---|---|
| Transient | Timeouts, service unavailable | Yes |
| Validation | Invalid input format | No |
| Business | Policy violation, over limit | No |
| Permission | Auth failure | No |

- Use `isError` flag to communicate failures back to the agent
- Return `errorCategory`, `isRetryable` boolean, human-readable description
- **Generic errors ("Operation failed") prevent intelligent recovery decisions**
- Distinguish access failures (need retry decision) from valid empty results (successful query, no matches)
- Local recovery in subagents for transient failures; propagate to coordinator only unresolvable errors + partial results

### 2.3 Tool distribution and `tool_choice`

- Too many tools (e.g. 18 instead of 4–5) **degrades tool selection reliability**
- Give each agent only tools relevant to its role; limited cross-role tools for high-frequency needs
- `tool_choice` options:
  - `"auto"` — model may return text instead of calling a tool
  - `"any"` — model must call *a* tool (guarantees tool use, model chooses which)
  - `{"type": "tool", "name": "..."}` — forced: model must call this specific tool

**Use `tool_choice: "any"` when you must guarantee a tool is called (not conversational text).**  
**Use forced selection to enforce ordering** (e.g. always call `extract_metadata` before enrichment tools).

### 2.4 MCP server configuration

| Scope | File | Use for |
|---|---|---|
| Project (shared) | `.mcp.json` in repo | Team tooling, version-controlled |
| User (personal) | `~/.claude.json` | Personal/experimental servers |

- Environment variable expansion in `.mcp.json`: `${GITHUB_TOKEN}` — never commit secrets
- Tools from all configured MCP servers are discovered at connection time and available simultaneously
- **MCP resources** expose content catalogs (issue summaries, doc hierarchies, DB schemas) → reduce exploratory tool calls
- Prefer existing community MCP servers over custom for standard integrations (e.g. Jira); custom only for team-specific workflows

### 2.5 Built-in tools selection guide

| Tool | Use for |
|---|---|
| `Grep` | Searching file *contents* (function names, error messages, import patterns) |
| `Glob` | Finding files by *name/path patterns* (e.g. `**/*.test.tsx`) |
| `Read` | Loading full file contents |
| `Write` | Writing full file |
| `Edit` | Targeted modifications using unique anchor text |
| `Bash` | Running shell commands |

- When `Edit` fails (non-unique anchor text) → fall back to `Read` + `Write`
- Build codebase understanding incrementally: Grep entry points → Read to follow imports → trace flows
- Do NOT read all files upfront

---

## Domain 3: Claude Code Configuration & Workflows (20%)

### 3.1 CLAUDE.md hierarchy

```
~/.claude/CLAUDE.md          ← user-level (NOT shared via version control)
<project>/.claude/CLAUDE.md  ← project-level (shared, version-controlled) ← preferred for teams
<project>/CLAUDE.md          ← also project-level
<subdir>/CLAUDE.md           ← directory-level (applies only in that dir)
```

- `@import` syntax: reference external files to keep CLAUDE.md modular
- `.claude/rules/` directory: organize topic-specific rule files (e.g. `testing.md`, `api-conventions.md`, `deployment.md`)
- `/memory` command: verify which memory files are loaded → diagnose inconsistent behavior across sessions

**Common bug:** New team members not getting instructions because they're in user-level (`~/.claude/CLAUDE.md`) instead of project-level.

### 3.2 Custom slash commands and skills

| Type | Location | Scope |
|---|---|---|
| Project commands | `.claude/commands/` | Shared via version control |
| Personal commands | `~/.claude/commands/` | Personal only |
| Project skills | `.claude/skills/` | Shared |
| Personal skills | `~/.claude/skills/` | Personal |

SKILL.md frontmatter options:
- `context: fork` — runs skill in isolated sub-agent; prevents output from polluting main conversation
- `allowed-tools` — restricts which tools are available during skill execution
- `argument-hint` — prompts user for required parameters if invoked without args

**When to use what:**
- Skills: on-demand invocation for task-specific workflows
- CLAUDE.md: always-loaded universal standards

### 3.3 Path-specific rules

`.claude/rules/` files with YAML frontmatter:
```yaml
---
paths:
  - "terraform/**/*"
  - "**/*.test.tsx"
---
# Rules only apply when editing matching files
```

- Path-scoped rules reduce irrelevant context and token usage
- Advantage over directory-level CLAUDE.md: works for files spread across the whole codebase (e.g. test files scattered everywhere)

### 3.4 Plan mode vs direct execution

| Use plan mode | Use direct execution |
|---|---|
| Large-scale changes (45+ files) | Single-file bug fix with clear stack trace |
| Multiple valid approaches exist | Adding a simple validation check |
| Architectural decisions | Well-understood, clear-scope changes |
| Library migrations | |
| Microservice restructuring | |

- Plan mode: safe exploration and design *before* committing → prevents costly rework
- `Explore` subagent: isolates verbose discovery output, returns summaries → preserves main conversation context
- Combine: plan mode for investigation → direct execution for implementation

### 3.5 Iterative refinement techniques

- **Concrete input/output examples** are more effective than prose descriptions when output is inconsistent
- **Test-driven iteration**: write tests first → share failures → iterate
- **Interview pattern**: have Claude ask questions to surface unconsidered design factors before implementing
- When to provide all issues at once vs sequentially:
  - All at once: when fixes interact with each other
  - Sequentially: when issues are independent

### 3.6 CI/CD integration

- `-p` / `--print` flag: non-interactive mode (essential in pipelines — prevents hanging on input)
- `--output-format json` + `--json-schema`: structured output for machine parsing → auto-post as inline PR comments
- CLAUDE.md provides project context (testing standards, review criteria, fixture conventions) to CI-invoked Claude
- Session context isolation: don't use the same session that generated code to review it — use an **independent review instance**
- Include prior review findings in context when re-running → instruct Claude to report only new/unaddressed issues

---

## Domain 4: Prompt Engineering & Structured Output (20%)

### 4.1 Explicit criteria over vague instructions

- Vague: `"check that comments are accurate"` → inconsistent results
- Precise: `"flag comments only when claimed behavior contradicts actual code behavior"` → reliable
- `"be conservative"` or `"only report high-confidence findings"` **do not improve precision** — use specific categorical criteria
- High false positive rates undermine trust in *all* findings (even the accurate ones)
- Fix: temporarily disable high-FP categories while improving prompts for those categories

### 4.2 Few-shot prompting

Few-shot examples are the **most effective technique** for consistently formatted, actionable output when detailed instructions alone produce inconsistent results.

Best practices:
- 2–4 targeted examples for ambiguous scenarios
- Show *why* one action was chosen over alternatives
- Include examples demonstrating desired output format (location, issue, severity, fix)
- Show correct handling of varied document structures
- Show acceptable patterns vs genuine issues → reduces false positives while enabling generalization

Few-shot examples enable generalization to novel patterns (not just matching pre-specified cases).

### 4.3 Structured output via `tool_use`

- `tool_use` + JSON schema = **most reliable approach** for schema-compliant output — eliminates JSON syntax errors
- **Strict JSON schemas eliminate syntax errors but NOT semantic errors** (e.g. line items that don't sum to total)

`tool_choice` options:
| Value | Behavior |
|---|---|
| `"auto"` | Model may return text instead of calling a tool |
| `"any"` | Model MUST call a tool; chooses which one |
| `{"type": "tool", "name": "X"}` | Model MUST call tool X specifically |

Schema design:
- Make fields **optional (nullable)** when source documents may not contain the info → prevents hallucination to satisfy required fields
- Use `enum` + `"other"` + detail string pattern for extensible categories
- `"unclear"` enum value for ambiguous cases

### 4.4 Validation, retry, and feedback loops

- **Retry-with-error-feedback**: include original document + failed extraction + specific validation error in retry prompt
- Retries are effective for: format mismatches, structural output errors
- Retries are **ineffective** for: information simply absent from the source document
- Track `detected_pattern` field to analyze false positive patterns when developers dismiss findings
- Self-correction flow: extract `calculated_total` alongside `stated_total` → flag discrepancies; `conflict_detected` boolean for inconsistent source data

### 4.5 Batch processing (Message Batches API)

| Property | Value |
|---|---|
| Cost savings | 50% vs standard API |
| Processing window | Up to 24 hours |
| Latency SLA | None guaranteed |
| Multi-turn tool calling | NOT supported in a single request |

**Use batch when:** overnight reports, weekly audits, nightly test generation — latency-tolerant workloads.  
**Do NOT use batch when:** blocking pre-merge checks, real-time workflows.

- `custom_id` field: correlate request/response pairs; re-submit only failed documents
- Refine prompts on a sample set before batch-processing large volumes

### 4.6 Multi-instance and multi-pass review

- **Self-review limitation**: model retains reasoning context from generation → less likely to catch its own mistakes
- Independent review instance (fresh session, no prior reasoning context) > self-review instruction or extended thinking
- Multi-pass: per-file local analysis passes + separate cross-file integration pass → avoids attention dilution and contradictory findings
- Verification pass: model self-reports confidence alongside each finding → enables calibrated review routing

---

## Domain 5: Context Management & Reliability (15%)

### 5.1 Preserving critical information across long interactions

**Risks:**
- Progressive summarization loses numerical values, percentages, dates, customer-stated expectations
- "Lost in the middle" effect: models process start and end of long inputs reliably, may miss middle sections
- Verbose tool outputs accumulate tokens disproportionate to relevance (e.g. 40+ fields when only 5 matter)

**Solutions:**
- Extract transactional facts (amounts, dates, order numbers, statuses) into a persistent "case facts" block in every prompt
- Trim tool outputs to relevant fields before they accumulate
- Place key findings summaries at the **beginning** of aggregated inputs
- Use explicit section headers to mitigate position effects
- Always pass complete conversation history in subsequent API requests

### 5.2 Escalation and ambiguity resolution

**Always escalate when:**
- Customer explicitly requests a human agent (immediately, no investigation first)
- Policy is ambiguous or silent on the customer's specific request
- Unable to make meaningful progress

**Don't escalate for:**
- Case complexity alone
- Low self-reported confidence score
- Negative customer sentiment

**Unreliable escalation signals:** sentiment-based triggers, self-reported confidence scores.  
**Multiple customer matches:** ask for additional identifiers — never select heuristically.

### 5.3 Error propagation across multi-agent systems

Structured error context should include: failure type, attempted query, partial results, alternative approaches.

Anti-patterns:
- Silently suppressing errors (returning empty results as success) → prevents recovery
- Terminating entire workflow on single subagent failure → wastes completed work

Best practice:
- Subagents implement local recovery for transient failures
- Propagate to coordinator only errors that cannot be resolved locally, with partial results and what was attempted
- Synthesis output: include coverage annotations (well-supported findings vs. gaps due to unavailable sources)

### 5.4 Large codebase exploration

- Context degradation in extended sessions: model starts referencing "typical patterns" instead of specific discovered classes
- **Scratchpad files**: persist key findings across context boundaries
- Subagent delegation: isolate verbose exploration output; main agent coordinates high-level understanding
- Crash recovery: each agent exports state to known location → coordinator loads manifest on resume
- `/compact`: reduce context during extended exploration sessions

### 5.5 Human review workflows and confidence calibration

- 97% aggregate accuracy may mask poor performance on specific document types or fields
- **Stratified random sampling** of high-confidence extractions → ongoing error rate measurement + novel pattern detection
- Field-level confidence scores calibrated using labeled validation sets
- Analyze accuracy by document type AND field — verify before reducing human review

### 5.6 Information provenance in multi-source synthesis

- Source attribution is lost during summarization when findings are compressed without claim-source mappings
- Handle conflicting stats: annotate conflicts with source attribution, don't arbitrarily pick one value
- Require publication/collection dates in structured outputs → prevents temporal differences from being misread as contradictions
- Render content types appropriately: financial data → tables, news → prose, technical findings → structured lists

---

## Key API Reference

### stop_reason values
- `"tool_use"` — continue loop, execute tools
- `"end_turn"` — loop complete, return response
- `"max_tokens"` — hit token limit
- `"stop_sequence"` — hit a stop sequence

### tool_choice
```json
{"type": "auto"}              // default: may return text
{"type": "any"}               // must call a tool, chooses which
{"type": "tool", "name": "X"} // must call tool X
```

### MCP isError pattern
```json
{
  "isError": true,
  "content": [{
    "type": "text",
    "text": "...",
    "errorCategory": "transient",
    "isRetryable": true
  }]
}
```

### CLI flags (Claude Code)
| Flag | Purpose |
|---|---|
| `-p` / `--print` | Non-interactive mode for CI/CD |
| `--output-format json` | JSON output |
| `--json-schema` | Enforce output schema |
| `--resume <name>` | Resume named session |

---

## Scenario Quick Reference

| Scenario | Primary Domains |
|---|---|
| 1. Customer Support Agent | Domain 1, 2, 5 |
| 2. Code Gen with Claude Code | Domain 3, 5 |
| 3. Multi-Agent Research | Domain 1, 2, 5 |
| 4. Developer Productivity | Domain 2, 3, 1 |
| 5. Claude Code for CI/CD | Domain 3, 4 |
| 6. Structured Data Extraction | Domain 4, 5 |

---

## High-Frequency Exam Traps

1. **Prompt vs programmatic enforcement**: when financial/identity operations require guaranteed ordering → always programmatic (hooks/gates), not prompt instructions
2. **Self-review is inferior**: for code review, always use a fresh independent instance
3. **Batch API is not for blocking workflows**: pre-merge checks need synchronous API
4. **User-level CLAUDE.md is not shared**: team instructions go in project-level
5. **`tool_choice: "auto"` can return text**: use `"any"` to guarantee a tool is called
6. **Subagents don't inherit context automatically**: always explicitly pass what they need
7. **Escalating on sentiment/confidence is wrong**: escalate on policy gaps and explicit customer requests
8. **Retry won't help if info is absent**: only retry for format/structure errors, not missing data
9. **Aggregate accuracy hides segment failures**: always segment by document type + field
10. **`context: fork` in skills prevents context pollution**: use for verbose or exploratory skills

---

*Last updated: based on exam guide v0.1 (Feb 2025). Add course notes to `02-courses/` as you complete them.*
