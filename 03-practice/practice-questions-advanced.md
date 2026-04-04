# Practice Questions — Advanced Set

> Harder scenario-based questions. All four options are plausible — read carefully before answering.

---

## Domain 1: Agentic Architecture

**Q1.** A coordinator agent is given the goal "analyze our Q3 sales performance." It creates four subagents: one for revenue trends, one for regional breakdown, one for product line performance, and one for customer churn. Each subagent completes successfully and returns detailed findings. The final synthesis report is coherent and well-written, but the sales team says it missed the most important issue — a spike in refund rates that started mid-quarter. What is the most likely root cause?

**A.** The subagents didn't have access to the refund data tools.
**B.** The coordinator's task decomposition didn't include a refund or returns dimension, so no subagent was ever assigned to investigate it.
**C.** The synthesis step compressed the subagent outputs too aggressively and lost the refund data.
**D.** The subagents had overlapping tool access which caused them to skip redundant data sources.

> **Answer: B.** This is a narrow decomposition failure. The coordinator defined four reasonable-sounding dimensions but didn't think broadly enough — refund rates are a critical sales health metric that fell outside all four scope definitions. The subagents executed perfectly on their assigned scope. The gap existed before any work began, in the coordinator's decomposition step. The fix is giving the coordinator a broader goal ("analyze all dimensions of Q3 sales health") rather than pre-specifying the dimensions yourself.

---

**Q2.** Your agentic loop is running correctly but you notice that on some runs, Claude returns a response with `stop_reason: "max_tokens"` partway through a tool-use sequence. Your current code only checks for `"end_turn"` to exit the loop and `"tool_use"` to continue. What is the risk of your current implementation?

**A.** The loop will throw an exception because `"max_tokens"` is not a handled case, crashing the agent.
**B.** The loop will continue indefinitely because neither exit nor tool condition is met, consuming tokens until an external timeout.
**C.** The loop will silently treat the truncated response as a completion and return a potentially incomplete result to the user.
**D.** Claude will automatically retry the response at a lower token count before returning to your code.

> **Answer: C.** If your loop only checks for `"end_turn"` to exit and `"tool_use"` to continue, a `"max_tokens"` response falls through both conditions. Depending on implementation, this could cause silent fallthrough to whatever default behavior exists — often returning the partial response as if it were complete. This is a subtle but serious bug because the output looks valid. Option A assumes an exception is thrown, which depends entirely on your code structure. Option B would require an infinite loop as the default, which is unlikely. Option D is incorrect — Claude does not self-retry.

---

**Q3.** You are designing a multi-agent research system. The coordinator prompt currently reads: "Break this research topic into subtasks, assign each to a subagent, and collect results." A senior engineer suggests changing it to: "Research this topic thoroughly, ensuring comprehensive coverage across all relevant dimensions, using subagents where appropriate." What is the benefit of the second prompt?

**A.** It reduces token usage by giving Claude fewer instructions to process.
**B.** It allows the coordinator to adapt its decomposition based on what it discovers, rather than committing to a fixed structure upfront.
**C.** It makes the coordinator's behavior more predictable and easier to test.
**D.** It prevents the coordinator from spawning too many subagents and hitting rate limits.

> **Answer: B.** The second prompt gives the coordinator a goal and quality criteria rather than a procedural instruction. This enables dynamic adaptive decomposition — the coordinator can discover that a topic has unexpected dimensions and create subagents for those, rather than being locked into whatever structure it assumed at the start. Option A is incorrect — the second prompt is actually slightly longer. Option C is wrong — goal-driven prompts are less predictable, not more, which is a deliberate trade-off for better coverage. Option D is not a concern addressed by this change.

---

**Q4.** A `PostToolUse` hook is configured to normalize all timestamps returned by database tools from Unix epoch format to ISO 8601. During testing, you notice the hook is working correctly on read operations but the normalized timestamps are not appearing in the final output. Instead, the raw Unix timestamps show up. What is the most likely cause?

**A.** The hook is modifying the data after Claude has already processed the raw value, so Claude's reasoning already used the unconverted timestamp.
**B.** The hook's exit code is set to 2, which is blocking the tool result from reaching Claude.
**C.** `PostToolUse` hooks only affect tool results in the first turn of a conversation.
**D.** The normalization script has a bug — it is converting correctly but writing to a log file instead of stdout.

> **Answer: A.** A `PostToolUse` hook intercepts the tool result before the model processes it — but "before" means before the next model call, not before the current reasoning. If Claude's response was already generated using the raw tool output, the hook's normalization affects what gets stored in history for subsequent turns, not the current response. The key timing detail: the hook runs after tool execution, before the result is fed back into the next API call. Option B is wrong — exit code 2 is only for pre-tool-use hooks and blocks execution, not normalization. Option C is false. Option D is possible but would mean the hook isn't running at all, which contradicts "working correctly on read operations."

---

**Q5.** Your compliance team requires that every call to `process_payment` must be preceded by a successful call to `verify_identity`. You implement this as a system prompt instruction: "Always call verify_identity before process_payment." In production, the rule is violated in approximately 3% of cases. Your team proposes four solutions. Which one actually solves the problem?

**A.** Rewrite the system prompt with stronger language: "You MUST ALWAYS call verify_identity first. This is non-negotiable."
**B.** Add a few-shot example showing the correct call sequence in the system prompt.
**C.** Implement a pre-tool-use hook that checks whether `verify_identity` was called successfully in the current session before allowing `process_payment` to execute.
**D.** Reduce the agent's toolset to only `verify_identity` until it has been called, then dynamically add `process_payment` to the allowed tools.

> **Answer: C.** A pre-tool-use hook provides deterministic enforcement — `process_payment` physically cannot execute unless the condition is satisfied, regardless of what the model decided. This drops the failure rate from 3% to 0%. Option A strengthens a prompt instruction, which is still probabilistic — emphatic language does not eliminate the non-zero failure rate. Option B improves consistency but is still probabilistic. Option D is a creative approach but dynamically modifying tool availability mid-session is not a standard supported pattern and introduces complexity without the deterministic guarantee of a hook.

---

## Domain 2: Tool Design & MCP

**Q6.** An agent has two tools: `search_knowledge_base` and `search_documentation`. Both descriptions say "searches for relevant information." The agent consistently calls `search_knowledge_base` for queries that should go to `search_documentation`. You rewrite the descriptions to be more specific and distinct. After deploying the change, misrouting drops from 40% to 8%. Which action would most effectively reduce misrouting further?

**A.** Switch to `tool_choice: "any"` to force the agent to always call a tool.
**B.** Add explicit "do not use this tool when..." boundaries to each description, specifying the cases where the other tool should be used instead.
**C.** Reduce the total number of tools in the agent's toolset.
**D.** Add the correct tool name directly into the user's message before sending it to the agent.

> **Answer: B.** The improvement from 40% to 8% confirms that description quality drives selection. The remaining 8% likely represents ambiguous cases where both descriptions seem applicable. The most targeted fix is adding negative boundaries — explicitly stating when NOT to use each tool — which directly addresses the ambiguous overlap cases. Option A forces tool use but doesn't help Claude pick the right one. Option C would only help if there were irrelevant tools causing noise — here the problem is specifically between two tools whose scopes overlap. Option D is a workaround, not a fix to the underlying routing problem.

---

**Q7.** You are building an MCP server for your team's internal ticket system. A colleague suggests using `isError: false` with an empty content array when the ticket query returns no results, reasoning that "no results is a valid outcome, not an error." Another colleague argues this is wrong. Who is correct and why?

**A.** The first colleague is correct — returning no results is a success state and should not set `isError: true`.
**B.** The second colleague is correct — empty results should always use `isError: true` so the coordinator knows to retry.
**C.** The first colleague is correct, but the response should include a clear signal distinguishing "no matches found" from an empty response caused by a failed query.
**D.** Both are wrong — MCP servers should always return at least one result, even a placeholder.

> **Answer: C.** The first colleague's instinct is right — a successful query that finds nothing is not an error, and setting `isError: true` would be misleading. However, returning a bare empty array creates a different problem: the coordinator cannot distinguish between "I queried successfully and found nothing" and "my query failed silently." The correct pattern is `isError: false` with a response that explicitly states no results were found — for example, including a message field like `"No tickets matched the query"`. This preserves the semantic distinction the exam specifically tests: access failure vs. valid empty result.

---

**Q8.** Your agent currently uses `tool_choice: "auto"` and works correctly most of the time. However, in some sessions it returns a conversational text response instead of calling the extraction tool, causing downstream processing to fail. You want to fix this with minimal changes. What is the correct solution?

**A.** Change to `tool_choice: {"type": "tool", "name": "extract"}` to force the specific tool every time.
**B.** Change to `tool_choice: "any"` to guarantee a tool is always called.
**C.** Add an instruction to the system prompt: "Always use the extraction tool, never respond with plain text."
**D.** Add input validation that detects when no tool was called and re-sends the request.

> **Answer: B.** `tool_choice: "any"` guarantees a tool is called while still letting Claude choose which one — appropriate when you have multiple tools and don't need to force a specific one. Option A is too restrictive if there are other valid tools the agent might legitimately need. Option C is a prompt instruction, which is probabilistic and is exactly what's already failing. Option D is a retry workaround that adds complexity and latency without addressing the root cause.

---

**Q9.** A validation error from your MCP tool returns `isRetryable: false`. The coordinator receives this error while processing a user request. What is the correct coordinator behavior?

**A.** Retry the request once to confirm it's not a transient issue before giving up.
**B.** Immediately escalate to a human without attempting any recovery.
**C.** Log the error, skip this step, and continue the workflow with whatever data is available.
**D.** Stop retrying this specific request, use whatever partial results exist, and either correct the input if possible or surface the error to the appropriate handler.

> **Answer: D.** `isRetryable: false` means retrying with the same input will produce the same result — the problem is in the request itself, not the infrastructure. The correct response is to stop retrying and make a decision: if the coordinator can correct the input (fix a malformed field, supply a missing parameter), it should do so and retry with the corrected input. If it can't, it should surface the error with context. Option A wastes a call that will definitely fail. Option B is too aggressive — escalation is for cases where no progress is possible, and here a different response (fixing the input) might be possible. Option C silently drops the error, which prevents recovery.

---

## Domain 3: Claude Code Configuration

**Q10.** A developer on your team creates a highly detailed CLAUDE.md in the project root covering coding standards, testing conventions, deployment procedures, database migration rules, security guidelines, and API design patterns — 800 lines total. Team members report that Claude's responses are slower and sometimes ignore specific instructions. What is the most likely cause and best fix?

**A.** CLAUDE.md files have a hard 500-line limit. Fix: split into two separate CLAUDE.md files.
**B.** Claude loads the entire CLAUDE.md into every session, consuming significant context. Many rules are irrelevant to most tasks. Fix: move context-specific rules to `.claude/rules/` path-specific files and directory-level CLAUDE.md files, keeping the root CLAUDE.md lean.
**C.** The instructions conflict with each other. Fix: run a consistency audit and remove duplicate rules.
**D.** Large CLAUDE.md files cause Claude to enter a degraded performance mode. Fix: split the file across multiple projects.

> **Answer: B.** CLAUDE.md is injected into every session regardless of what you're working on. An 800-line file means database migration rules load when you're writing tests, and API design patterns load when you're fixing a UI bug. This wastes context window space and pushes active working context into the fuzzy middle zone. The fix is path-specific rules (`.claude/rules/`) for file-type concerns and directory-level CLAUDE.md files for folder-specific concerns, leaving only truly universal standards in the root CLAUDE.md. There is no hard line limit (Option A). Option C addresses a different problem. Option D doesn't make sense.

---

**Q11.** You want to create a skill that researches competitor pricing by browsing multiple websites, comparing data across sources, and producing a structured report. The skill involves 15–20 tool calls and returns verbose intermediate output before synthesizing a final answer. Which configuration is most appropriate?

**A.** No special configuration — skills load their instructions into the main context, which is fine for any task length.
**B.** Add `context: fork` to the skill frontmatter so the research work runs in an isolated context and only the final report returns to the main conversation.
**C.** Add `allowed-tools: WebFetch, WebSearch` and set `model: opus` for better reasoning.
**D.** Break this into a slash command instead — skills are only appropriate for short tasks.

> **Answer: B.** A task with 15–20 tool calls and verbose intermediate output is exactly what `context: fork` is designed for. Without it, every intermediate step — every web fetch result, every partial comparison, every discarded hypothesis — accumulates in the main context window. With `context: fork`, all that work runs in isolation and only the final structured report comes back. Option C addresses tool access and model choice, which are valid considerations, but doesn't solve the context pollution problem. Option A is wrong for this use case — the volume of intermediate work makes isolation important. Option D is incorrect — skills are appropriate for complex tasks; that's part of their purpose.

---

**Q12.** Your team uses Claude Code in a GitHub Actions CI/CD pipeline. The pipeline occasionally hangs indefinitely on certain PRs. No errors are logged. What is the most likely cause?

**A.** The Claude API is rate-limiting the requests.
**B.** The `-p` / `--print` flag is missing — Claude is waiting for interactive input that never comes.
**C.** The `--output-format json` flag is producing malformed output that stalls the parser.
**D.** Claude Code requires a GUI environment and doesn't work in headless CI contexts.

> **Answer: B.** Without the `-p` flag, Claude Code runs in interactive mode and may pause to ask for confirmation, clarification, or approval before proceeding. In a CI environment there is no human to respond, so the process hangs indefinitely waiting for input that never arrives. This is the most common CI/CD integration mistake. Option A would produce errors, not silent hangs. Option C would cause parsing failures, not hangs. Option D is false — Claude Code is specifically designed for CI/CD use with the `-p` flag.

---

**Q13.** A developer wants Claude to always run `npm run type-check` after editing any TypeScript file. They add this instruction to CLAUDE.md: "After editing TypeScript files, always run npm run type-check." During testing, Claude runs the check about 70% of the time. What is the correct solution?

**A.** Move the instruction to a path-specific rule file targeting `**/*.ts` files for better context loading.
**B.** Add a post-tool-use hook that automatically runs `npm run type-check` whenever a TypeScript file is edited.
**C.** Rephrase the instruction with stronger language in CLAUDE.md.
**D.** Create a slash command `/type-check` to run manually after edits.

> **Answer: B.** A 70% compliance rate reveals this is a probabilistic prompt instruction. The requirement — run type-check after every TypeScript edit — is an automated side effect that needs to happen deterministically, not based on Claude's judgment. A post-tool-use hook fires automatically every time a matching edit tool is called, with no dependence on Claude deciding to follow an instruction. Option A improves context relevance but is still a prompt instruction and still probabilistic. Option C is the same problem with louder wording. Option D requires manual invocation and defeats the automation goal.

---

## Domain 4: Prompt Engineering & Structured Output

**Q14.** You are extracting invoice data using a forced tool call with a strict JSON schema. The schema has a required field `payment_method` defined as an enum: `["credit_card", "bank_transfer", "check", "cash"]`. On some invoices, payment was made via cryptocurrency. What happens, and what is the correct schema fix?

**A.** Claude returns `null` for the field — required fields can be skipped if no enum value fits. Fix: no change needed.
**B.** Claude is forced to hallucinate the closest enum match, likely returning `"bank_transfer"` or similar. Fix: add `"other"` to the enum and a separate nullable `payment_method_detail` string field.
**C.** The tool call fails with a schema validation error. Fix: add cryptocurrency as an explicit enum value.
**D.** Claude returns the literal string `"cryptocurrency"` even though it's not in the enum. Fix: update your validation logic to handle unexpected values.

> **Answer: B.** A required enum field with no matching value creates pressure to hallucinate the closest acceptable option. Claude cannot return a value outside the enum for a forced tool call, so it picks the least-wrong option — silently introducing incorrect data. The correct fix is the `enum` + `"other"` + detail string pattern: add `"other"` as a valid enum value and a separate nullable `payment_method_detail` field where Claude can describe what it actually found. This captures the real data without forcing a false match or failing the extraction entirely.

---

**Q15.** A document extraction pipeline processes loan applications. For a batch of 500 documents, you receive 500 successful responses with `employment_status` populated. However, spot-checking reveals that 30 of those documents were hand-written notes with no employment information at all — yet Claude returned values like `"employed"` for them. What caused this and how do you fix it?

**A.** Claude misread the handwriting. Fix: use a higher-quality OCR preprocessing step before extraction.
**B.** The `employment_status` field is marked as required in the schema, so Claude hallucinated values to satisfy it. Fix: make the field optional/nullable.
**C.** The batch API processed those 30 documents incorrectly. Fix: resubmit them individually using the synchronous API.
**D.** The few-shot examples didn't include handwritten document examples. Fix: add handwritten examples to the prompt.

> **Answer: B.** When a field is required in the schema and the source document doesn't contain the information, Claude is pressured to invent a value rather than fail the extraction. Making `employment_status` optional/nullable allows Claude to return `null` or omit the field when the information isn't present — which is the correct behavior. This is precisely the nullable fields design principle. Option A assumes an OCR issue, but the problem is Claude returning confident values, not misreading. Option C is incorrect — the batch API processes documents the same way as the synchronous API. Option D might help with format consistency but doesn't address hallucination of absent data.

---

**Q16.** Your team runs nightly document processing using the Message Batches API. A new requirement arrives: before each document is processed, the agent must call a `fetch_metadata` tool, use the result to determine the correct processing template, then call a `process_document` tool with that template. Can this workflow use the Message Batches API?

**A.** Yes — the Batches API supports any number of tool calls within a single request.
**B.** No — the Batches API does not support multi-turn tool calling. Each request must be self-contained. This workflow requires two sequential tool calls where the second depends on the first.
**C.** Yes — but only if both tool calls are included in the initial request as parallel calls.
**D.** No — the Batches API only supports text generation, not tool use of any kind.

> **Answer: B.** The workflow requires multi-turn tool calling: call `fetch_metadata`, receive its result, use that result to determine the template, then call `process_document` with the template. This is inherently sequential and depends on intermediate results. The Batches API processes each request as a single, self-contained exchange with no mechanism to pause, receive a tool result, and continue. Option A is false — multi-turn is specifically unsupported. Option C describes parallel tool calls in a single response, which is different from this sequential dependency pattern and also doesn't describe how the Batches API works. Option D is false — tool use in a single turn is supported.

---

**Q17.** An automated code review agent is generating findings on every PR. Developers are dismissing 60% of findings as false positives and have started ignoring the tool's output entirely. You add the instruction "only flag high-confidence issues" to the system prompt. After two weeks, the false positive rate drops to 55%. What should you do instead?

**A.** Accept the improvement — a 5% reduction is meaningful progress toward the goal.
**B.** Increase the specificity of the false positive categories: identify which finding categories have the highest false positive rates, temporarily disable those categories, and rewrite their detection criteria with precise categorical definitions.
**C.** Reduce the model temperature to make outputs more deterministic and conservative.
**D.** Switch to a larger model which will have better judgment about what constitutes a genuine issue.

> **Answer: B.** "Only flag high-confidence issues" is a vague instruction that doesn't give Claude a principled way to distinguish real issues from false positives — it just shifts the threshold unpredictably, producing a marginal improvement. The correct approach is categorical: identify which specific types of findings are generating false positives, disable those categories temporarily to stop eroding trust, then rewrite their detection criteria with precise definitions (e.g., "flag only when X directly contradicts Y" rather than "flag when X seems inconsistent"). Option A accepts a failed fix. Option C addresses randomness, not false positive categorization. Option D assumes the problem is reasoning capability, not prompt specificity.

---

## Domain 5: Context Management & Reliability

**Q18.** A multi-agent research pipeline runs successfully for simple queries. On complex queries requiring synthesis across 8 subagents, the coordinator's final synthesis frequently omits findings from subagents 3 and 4, even though those subagents return complete results. What is the most likely cause?

**A.** Subagents 3 and 4 are returning results in a different format than the other subagents.
**B.** The coordinator's context window is becoming congested, and the results from subagents 3 and 4 — arriving mid-sequence — are falling into the "lost in the middle" zone during synthesis.
**C.** Subagents 3 and 4 are hitting rate limits and returning partial results.
**D.** The coordinator is timing out before subagents 3 and 4 complete.

> **Answer: B.** When 8 subagents return results sequentially, the coordinator accumulates them all in its context before synthesizing. Results arriving in the middle of that accumulation — subagents 3 and 4 in an 8-subagent sequence — land in the zone where attention is weakest. The fix is to place key finding summaries at the beginning of the synthesis prompt, not in the order they arrived. Option A would cause format errors, not silent omission. Option C would produce incomplete or error results that the coordinator would flag. Option D would cause visible timeout failures, not selective omission.

---

**Q19.** A customer contacts a support agent and says: "I already know my account is fine — I just want to be transferred to billing." The agent responds by verifying the account, explaining there are no issues, and asking if the customer still wants to be transferred. The customer repeats the request. What went wrong?

**A.** The agent correctly verified the account before escalating — this is the right procedure.
**B.** The agent violated the escalation rule: an explicit request for transfer must be honored immediately, without investigation first.
**C.** The agent should have asked for a reason before transferring to billing.
**D.** The agent escalated too slowly — it should have transferred on the first message without any response.

> **Answer: B.** An explicit request to be transferred to another agent or human must be honored immediately. "I want to be transferred to billing" is unambiguous. Performing account verification before honoring the request treats the customer's explicit preference as something to be investigated and potentially overridden. The agent's instinct to "confirm everything is okay first" is exactly the anti-pattern the exam guide flags. Option A is wrong — the procedure described violates the escalation rule. Option C would be appropriate before a routine transfer but not when the customer has already stated a clear intent. Option D misreads the rule — the agent should respond but immediately confirm and execute the transfer.

---

**Q20.** Your document synthesis pipeline achieves 94% accuracy overall, 96% on digital documents, and 71% on scanned paper documents. A stakeholder reviews the 94% figure and approves reducing human review from 30% of documents to 10% of documents. What is the risk and what should you recommend?

**A.** The risk is minimal — 94% is well above the industry standard. Approve the reduction.
**B.** The aggregate metric hides the 71% accuracy on scanned paper documents. Reducing overall review to 10% will likely mean many scanned paper documents get through without review at the accuracy level they require. Recommend segmented review rates: lower review for digital documents, maintain or increase review for scanned paper documents.
**C.** The risk is that accuracy will decrease as human review decreases — models perform worse when they know they're less monitored. Maintain current review rates.
**D.** The 71% figure is an outlier and should be excluded from the analysis before making the decision.

> **Answer: B.** This is the aggregate accuracy trap in a practical form. The 94% aggregate obscures that scanned paper documents — which may constitute a significant portion of the volume — are only processed correctly 71% of the time. A blanket reduction to 10% review applies uniformly, meaning scanned paper documents would receive far less oversight despite their much higher error rate. The correct recommendation is segmented review rates calibrated to actual performance by document type. Option A ignores the segment-level failure. Option C describes a behavioral property that isn't how models work. Option D is data manipulation.

---

**Q21.** A long-running customer support agent is handling a complex billing dispute. Midway through the conversation, the agent summarizes the history using `/compact` and continues. After `/compact`, the agent's behavior changes — it starts making incorrect assumptions about the disputed amount and the customer's account tier. What most likely caused this?

**A.** `/compact` has a bug that corrupts tool call history.
**B.** `/compact` summarized the conversation but lost precise numerical values — the disputed amount and account tier — which were buried in the middle of the conversation history before compaction.
**C.** The customer's account data changed during the session.
**D.** `/compact` reset the agent's tool permissions, causing it to use fallback assumptions.

> **Answer: B.** `/compact` reduces context by summarizing conversation history, but summarization is lossy for precise values — numbers, specific dollar amounts, account identifiers, and tier designations are exactly the kind of detail that gets generalized or dropped. This is the progressive summarization risk applied to the `/compact` command specifically. The fix is to extract critical transactional facts into a persistent case facts block before compacting, so they survive the summarization. Option A attributes a deterministic behavior to a bug. Option C is a coincidence, not a structural cause. Option D is false — `/compact` doesn't affect tool permissions.

---

**Q22.** A multi-source research agent synthesizes a report on a company's market position. Source A (published January) states the company holds 23% market share. Source B (published September of the same year) states the company holds 18% market share. The agent reports "conflicting data: market share is either 23% or 18%." Is this the correct handling?

**A.** No — the agent should have picked the more recent figure (18%) as it supersedes the earlier one.
**B.** No — the agent should have averaged the two figures and reported approximately 20.5%.
**C.** It depends — if the agent included the publication dates for both sources, annotating the discrepancy is correct and the reader can assess whether the difference reflects temporal change or a genuine conflict. If publication dates were omitted, the annotation is incomplete.
**D.** Yes — annotating the conflict with both values is always the correct approach regardless of whether dates are included.

> **Answer: C.** The core issue is whether the discrepancy is a genuine conflict (two sources disagree about the same point in time) or a temporal difference (market share legitimately changed between January and September). Without publication dates, the reader cannot make this determination. With dates, the annotation is complete — the reader can see that nine months separate the two reports and assess accordingly. Option A arbitrarily resolves the ambiguity by recency without surfacing the conflict. Option B introduces fabricated data. Option D is close but misses the critical nuance that dates must accompany the annotation to make it meaningful.

---

**Q23.** A subagent tasked with searching a document repository returns the following to its coordinator: `{"status": "complete", "results": []}`. The coordinator proceeds to synthesize a report that states "no relevant documents were found on this topic." Later, investigation reveals the subagent's authentication token had expired mid-task, causing it to silently receive empty responses from the API. What went wrong and what should the subagent have done?

**A.** The subagent behaved correctly — it returned a complete status with empty results, which is accurate.
**B.** The subagent committed a silent suppression error. An authentication failure is a permission error, not a valid empty result. It should have returned `isError: true` with `errorCategory: "permission"`, `isRetryable: false`, and a description of the auth failure so the coordinator could take appropriate action.
**C.** The subagent should have retried the authentication automatically before returning any result.
**D.** The coordinator should have validated the results before trusting them — this is a coordinator design flaw, not a subagent flaw.

> **Answer: B.** An expired authentication token is a permission error — the query didn't execute, it silently failed. Returning `{"status": "complete", "results": []}` is the definition of silent suppression: disguising a failure as a success. The coordinator had no way to distinguish this from a legitimate empty search result and made a factually wrong conclusion as a result. The correct behavior is structured error propagation with `isError: true` and the appropriate error category. Option A validates incorrect behavior. Option C — automatic auth retry — might be appropriate for transient failures but an expired token is a permission error requiring credential refresh, not a retry. Option D shifts blame to the coordinator, but the subagent is responsible for honest error reporting.
