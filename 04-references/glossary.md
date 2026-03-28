# Glossary

Definitions for every key term used across the exam domains, course notes, and master notes.

---

## A

**Agentic loop**
The core execution pattern of every Claude agent. The loop sends a request to Claude, inspects `stop_reason`, executes any requested tools, appends results to conversation history, and repeats — until `stop_reason` is `"end_turn"`. All agent behavior, regardless of framework, runs on this loop.

**AgentDefinition**
Configuration object that specifies a subagent's description, system prompt, and tool restrictions. Used by the coordinator to define the shape and capabilities of each subagent it spawns.

**Aggregate accuracy trap**
The misleading effect of reporting a single overall accuracy metric that hides poor performance on specific document types or fields. A 97% aggregate can mask 52% accuracy on one segment. Always analyze accuracy stratified by document type and field.

**allowed-tools** (skill frontmatter)
A `SKILL.md` frontmatter field that restricts which tools Claude can use while a skill is active. Useful for read-only workflows and security-sensitive tasks.

**allowedTools** (coordinator)
The list of tools a coordinator agent is permitted to use. Must include `"Task"` for the coordinator to be able to spawn subagents. Acts as a deterministic safety gate — if `"Task"` is absent, subagent spawning is physically blocked regardless of prompt instructions.

**argument-hint** (skill frontmatter)
A `SKILL.md` frontmatter field that prompts the user for required parameters if the skill is invoked without arguments.

**Attention dilution**
The degradation in review quality that occurs when a single session must simultaneously analyze too many files or concerns. The model's attention spreads thin, causing subtle cross-file issues to be missed. Solved by multi-pass review architecture.

---

## B

**Batch API** → see *Message Batches API*

**Broad goals principle**
The design rule that coordinators should be given research goals and quality criteria, not step-by-step instructions. Broad goals enable subagent adaptability and prevent narrow decomposition failures.

**Business error**
An MCP error category for requests that are technically valid but not allowed for business reasons — policy violations, over-limit operations, invalid state transitions. Not retryable. Requires human judgment or escalation.

---

## C

**Case facts block**
A persistent summary of key transactional facts (amounts, dates, IDs, statuses, customer-stated expectations) that gets prepended to every subsequent API call in a long-running conversation. Keeps critical information in the high-attention zone at the top of context, preventing it from being lost in the middle.

**Claim-source mapping**
An explicit link between a synthesized claim and the source document it came from. Enables downstream verification and auditing. Lost when findings are compressed into summaries without attribution tracking.

**CLAUDE.md**
A markdown file that Claude Code automatically injects into every session as context. Organized in a three-layer hierarchy: user-level (personal, not shared), project-level (team standards, version-controlled), and directory-level (applies only within a subdirectory).

**Confidence calibration**
The process of verifying that a model's stated confidence scores accurately predict its actual accuracy on a labeled validation set. An uncalibrated model may express 90% confidence while only being right 70% of the time. Calibration makes confidence scores actionable for routing decisions.

**context: fork** (skill frontmatter)
A `SKILL.md` frontmatter field that runs the skill in an isolated sub-agent context. Prevents exploratory or verbose skill output from polluting the main conversation's context window.

**Context pollution**
A multi-agent failure mode where a subagent's messy intermediate work — dead ends, exploratory tool calls, discarded hypotheses — makes its way into the coordinator's context, degrading synthesis quality. Prevented by returning summaries rather than full transcripts.

**Context window**
The fixed amount of information Claude can hold in working memory during a session. All messages, tool calls, and results accumulate here. Once congested, attention degrades — especially in the middle sections.

**Coordinator**
The central agent in a hub-and-spoke architecture. Responsible for task decomposition, delegating to subagents, aggregating results, and handling all inter-subagent communication. Does not do detailed work itself.

**Coverage annotations**
Explicit notes in a synthesis output indicating which parts are well-supported by successful subagent work and which areas have gaps due to failures. Allows the consumer of the output to calibrate confidence appropriately.

**Crash recovery**
The ability of a multi-agent workflow to resume after an unexpected interruption without starting over. Implemented via structured state exports — each agent writes its state to a known location, and the coordinator loads a manifest on resume.

**cross-file integration pass**
The second pass in a multi-pass review architecture. A separate session that receives summaries from all per-file local passes and looks specifically for issues that span multiple files — inconsistent APIs, duplicated logic, architectural conflicts.

**custom_id**
A field in Message Batches API requests that correlates each request to its response after the batch completes. Set to a meaningful identifier (document ID, record key). Also enables targeted re-submission of only failed requests.

---

## D

**Direct execution**
A Claude Code workflow mode for clear-scope, single-file changes where plan mode overhead is unnecessary. Appropriate for simple bug fixes and well-understood tasks with obvious implementation paths.

**Dynamic adaptive decomposition**
A task decomposition strategy for open-ended investigations where subtasks are not known upfront but emerge from findings during execution. Contrasted with prompt chaining, which follows a fixed sequential structure.

---

## E

**`end_turn`**
A `stop_reason` value indicating Claude has finished its response and the agentic loop should exit. The definitive completion signal — never rely on text content as a substitute.

**Escalation**
The decision to stop handling a task autonomously and hand it off to another agent, a human, or a different system. Required immediately when: a customer explicitly requests a human, policy is ambiguous, or no meaningful progress is possible. Should NOT be triggered by sentiment, case complexity, or low confidence scores.

**`errorCategory`**
A field in structured MCP error responses indicating the type of failure: `"transient"`, `"validation"`, `"business"`, or `"permission"`. Enables the coordinator to make intelligent recovery decisions.

**Explore subagent**
A built-in Claude Code subagent optimized for fast codebase searching and navigation. Isolates verbose discovery output so the main conversation context remains clean.

---

## F

**False positive**
A finding flagged by an analysis tool that is not actually a real problem. High false positive rates erode developer trust in the tool's output, causing genuine findings to be dismissed along with the noise.

**few-shot prompting**
A prompting technique that provides 2–4 concrete input/output examples to teach Claude the desired pattern. More effective than detailed prose instructions for achieving consistent output, because Claude learns the underlying pattern rather than interpreting ambiguous wording.

**`fork_session`**
A Claude Code command that creates an independent branch from the current session state. Both the original and fork start from the same baseline but evolve separately. Used to explore divergent approaches without contamination — the git branch equivalent for agent sessions.

---

## G

**Glob**
A built-in Claude Code tool for finding files by name or path pattern (e.g. `**/*.test.tsx`). Used for file discovery, not for reading file contents.

**Grep**
A built-in Claude Code tool for searching file contents (function names, error messages, import patterns). Used when you know what you're looking for inside files, not when you need to find files by name.

---

## H

**Handoff summary** → see *Structured handoff summary*

**Hook**
A script that runs automatically before or after Claude executes a tool. Pre-tool-use hooks can block tool execution (exit code 2). Post-tool-use hooks run after execution and cannot block. Hooks provide **deterministic** enforcement — the action physically cannot proceed if the hook blocks it.

**Hub-and-spoke** → see *Coordinator-subagent architecture*

---

## I

**Independent review instance**
A fresh Claude session with no knowledge of how the artifact being reviewed was produced. Used for code review and analysis to avoid the self-review limitation — the generating session's reasoning context biases it toward missing its own mistakes.

**`isRetryable`**
A boolean field in structured MCP error responses. `true` for transient errors (retry makes sense); `false` for validation, business, and permission errors (retry will not help without fixing the underlying cause).

---

## L

**Labeled validation set**
A dataset with known correct answers, used to calibrate confidence scores. The model's stated confidence levels are compared against actual accuracy on this set to determine whether scores are meaningful.

**Local analysis pass**
The first pass in a multi-pass review architecture. A focused review of a single file in isolation, examining it for internal correctness, style, and security issues. Multiple local passes run before the cross-file integration pass.

**Lost-in-the-middle effect**
The tendency for models to attend reliably to the beginning and end of their context window while degrading in attention to the middle. Critical information placed in the middle of a long conversation may be missed or misremembered. Mitigated by pinning key facts at the top of every prompt.

---

## M

**Manifest**
A structured record of workflow state used for crash recovery. Tracks which subagents have completed, what their results were, which are still in progress, and the overall workflow status. Loaded by the coordinator when resuming after an interruption.

**`max_tokens`**
A `stop_reason` value indicating the response was cut off because it reached the configured token limit. The response may be incomplete.

**MCP (Model Context Protocol)**
A standardized communication protocol that allows Claude to connect to external tools, services, and data sources. MCP servers expose tools and resources that Claude can use. Configured at project scope (`.mcp.json`) or user scope (`~/.claude.json`).

**MCP resources**
A mechanism for MCP servers to expose content catalogs — issue summaries, document hierarchies, database schemas — that Claude can read directly. Reduces the need for exploratory tool calls to discover available data.

**Message Batches API**
An asynchronous API for processing large volumes of requests at 50% the cost of the standard API. Accepts batches of requests, processes them within a 24-hour window, and returns results. Not suitable for blocking workflows or multi-turn tool calling.

**Multi-pass review**
A code review architecture that splits the review into per-file local analysis passes followed by a separate cross-file integration pass. Prevents attention dilution and surfaces issues that span multiple files.

**Multi-turn tool calling**
A conversation pattern where the model makes a tool call, receives the result, makes another tool call based on that result, and so on across multiple rounds. Not supported in the Message Batches API, which requires single, self-contained requests.

---

## N

**Narrow decomposition**
A coordinator failure mode where the task is broken down too narrowly, causing entire categories of work to be missed. The subagents execute perfectly but on an incomplete scope. The system looks like it succeeded but the output has silent gaps. Fixed by giving coordinators broad goals rather than narrow checklists.

**Nullable field**
A JSON schema field marked as optional or nullable when the source document may not always contain the corresponding information. Prevents Claude from hallucinating values to satisfy required fields.

---

## P

**Permission error**
An MCP error category for authentication and authorization failures — expired tokens, insufficient privileges, missing access. Not retryable without fixing the credentials or permissions first.

**Plan mode**
A Claude Code workflow mode where Claude explores a codebase and proposes changes without modifying anything. Used for large-scale changes, architectural decisions, and tasks with multiple valid approaches. Review and approve the plan before execution begins.

**PostToolUse hook**
A hook that intercepts tool results after execution, before the model processes them. Used for data normalization — converting Unix timestamps to ISO 8601, transforming status codes to readable strings, and similar transformations.

**Pre-tool-use hook**
A hook that intercepts outgoing tool calls before they execute. Can block execution (exit code 2) with feedback sent to Claude via stderr. Used for compliance enforcement, policy gates, and blocking access to sensitive resources.

**Programmatic gate**
A deterministic enforcement mechanism (hook, SDK prerequisite) that physically prevents an action unless a condition is met. Contrasted with prompt instructions, which are probabilistic and can fail. Required for financial operations, identity verification, and compliance requirements.

**Progressive summarization**
The process of compressing conversation history into summaries to manage context. Risk: numerical values, dates, percentages, and customer-stated expectations are commonly lost during summarization.

**Provenance**
The tracked origin of information — which source a claim came from. Maintained through claim-source mappings. Lost when findings are compressed without attribution.

**Prompt chaining**
A fixed sequential task decomposition strategy where the output of one step becomes the input of the next. Appropriate when the sequence of steps is known and predictable. Contrasted with dynamic adaptive decomposition.

---

## R

**`--resume`**
A Claude Code CLI flag that restores a named prior session exactly where it was left, including full context and history. Use when prior context is still valid. If tool results are stale, start fresh with injected summaries instead.

**Retry-with-error-feedback**
A structured retry pattern that includes the original document, the failed extraction output, and a specific description of the validation error in the retry prompt. More effective than a generic "try again" instruction. Only effective for format/structure errors — not for absent information.

**Routing workflow**
An agentic pattern where an initial step categorizes user input, and based on that category, routes to a specialized processing pipeline with customized prompts and tools.

---

## S

**Scratchpad file**
A file used to persist key findings across context boundaries in extended agent sessions. Allows information discovered early in a session to remain accessible even after the context window shifts.

**Self-review limitation**
The systematic bias that causes a model to miss its own mistakes when asked to review output it generated. The model retains the reasoning context from generation and evaluates its output through the same flawed lens that created it. Solved by using an independent review instance.

**Silent suppression**
A multi-agent error propagation failure mode where a subagent returns an empty result or a false success signal instead of reporting an error. The coordinator proceeds on incomplete information with no indication anything went wrong. The worst failure mode in multi-agent systems.

**Skill**
A reusable markdown file (`SKILL.md`) that teaches Claude Code how to handle a specific task. Activated automatically via semantic matching against the description field. Unlike slash commands (explicit invocation) and CLAUDE.md (always loaded), skills load on demand only when relevant.

**`stop_reason`**
A field in the Claude API response indicating why the model stopped generating. The only reliable signal for agentic loop control. Values: `"tool_use"`, `"end_turn"`, `"max_tokens"`, `"stop_sequence"`.

**`stop_sequence`**
A `stop_reason` value indicating the model stopped because it generated a configured stop sequence delimiter.

**Stratified random sampling**
A sampling strategy that ensures representative coverage across all meaningful subgroups (document types, fields) rather than uniform sampling across the full population. Used to detect segment-level accuracy failures that aggregate metrics would hide.

**Structured error propagation**
The practice of including failure type, attempted query, partial results, and suggested alternatives when propagating an error from a subagent to the coordinator. Enables intelligent recovery decisions rather than forcing the coordinator to give up or guess.

**Structured handoff summary**
A structured package of information passed when an agent can no longer make progress. Contains: situation context (relevant facts), work attempted (so it's not repeated), partial progress (useful results so far), and recommended next step. Enables the recipient to continue rather than restart.

**Structured state export**
The practice of each agent writing its current state to a known location at regular intervals, enabling crash recovery. The coordinator loads the manifest on resume and picks up from the last known good state.

**Subagent**
A specialized agent spawned by a coordinator to handle a specific piece of a larger task. Runs in an isolated context — does not inherit the coordinator's conversation history or know what other subagents are doing. Returns only a summary to the coordinator when complete.

---

## T

**Task tool**
The built-in mechanism coordinators use to spawn subagents. The coordinator emits `Task` tool calls in its response; the SDK intercepts these and creates isolated subagent contexts. Must be listed in the coordinator's `allowedTools`.

**Temporal confusion**
The misinterpretation of a factual difference between two sources as a contradiction, when in reality the difference reflects different points in time. Prevented by requiring publication and collection dates in structured outputs.

**Token efficiency**
The degree to which an agent accomplishes its goal without wasting tokens on misrouted tool calls, redundant tool reads, or irrelevant context. Tool description quality directly impacts token efficiency.

**`tool_choice`**
An API parameter controlling how Claude selects tools. `"auto"`: Claude decides (may return text). `"any"`: Claude must call a tool. `{"type": "tool", "name": "X"}`: Claude must call this specific tool.

**`tool_use`**
Both a `stop_reason` value (Claude wants to call a tool — continue the loop) and a content block type (the tool call specification within an assistant message, containing the tool name, input arguments, and a unique ID).

**Total termination**
A multi-agent error propagation failure mode where a single subagent failure causes the entire workflow to abort, discarding all work completed by other subagents. Avoided by structured error propagation with local recovery.

**Transient error**
An MCP error category for temporary infrastructure failures — timeouts, service unavailable. The request itself is valid; the infrastructure failed temporarily. Retryable with backoff.

---

## V

**Valid empty result**
A successful query response that happens to contain no matching records. Fundamentally different from an access failure — the query executed correctly, it just found nothing. Must not be treated as an error or trigger a retry.

**Validation error**
An MCP error category for requests where the input itself is malformed or invalid — wrong data type, missing required field, incorrectly formatted ID. Not retryable in its current form; the input must be fixed before retrying.

---

## W

**Workflow (agentic)**
A series of predetermined calls to Claude for a specific multi-step problem where the sequence of steps is known in advance. Preferred over agents when the task is well-understood, because workflows have higher task completion rates and are easier to test. Use agents when the task details are unclear and flexibility is required.
