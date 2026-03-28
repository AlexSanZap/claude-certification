# Practice Questions

> Scenario-based questions modeled on the exam format. Try to answer before reading the explanation.

---

## Domain 1: Agentic Architecture

**Q1.** Your agent is processing a customer refund workflow. Production data shows that in 12% of cases the agent skips calling `get_customer` and goes directly to `lookup_order`, occasionally issuing refunds to misidentified accounts. What is the correct fix?

**A.** Rewrite the system prompt to more strongly emphasize the required ordering.
**B.** Add a programmatic prerequisite gate (hook) that blocks `lookup_order` from executing unless `get_customer` has already been called successfully.
**C.** Add a max-iteration cap so the agent can't loop indefinitely.
**D.** Use few-shot examples showing the correct ordering.

> **Answer: B.** This is a compliance/financial scenario where a 12% failure rate is unacceptable. Prompt instructions are probabilistic and will never achieve 100% reliability. A hook physically blocks the action — it cannot proceed without the prerequisite being met. Option A (better prompt) won't eliminate the failure. Option C addresses a different problem. Option D improves consistency but doesn't guarantee deterministic ordering.

---

**Q2.** You ask your multi-agent system to "research the impact of AI on content creation." The coordinator creates three subagents: one for digital art, one for graphic design, one for photography. Music, writing, and film are not covered. What went wrong and how do you fix it?

**A.** The subagents failed to use the right tools.
**B.** The coordinator decomposed the task too narrowly. Fix: give the coordinator broad goals, not narrow checklists.
**C.** The subagents didn't have enough tools available.
**D.** The task required too many parallel subagents.

> **Answer: B.** The subagents did exactly what they were told — the coordinator scoped it wrong. This is the "narrow decomposition mistake." The fix is to give the coordinator the broad goal ("research AI's impact on content creation across all major domains") and let subagents determine how to break down their own subtasks.

---

**Q3.** A coordinator needs to run three research subagents simultaneously. What is the correct mechanism?

**A.** Call the `Task` tool three times in three separate responses.
**B.** Emit three `Task` tool calls in a single response.
**C.** Chain the subagents sequentially, passing results forward.
**D.** Use three separate API calls with different session IDs.

> **Answer: B.** Parallel execution requires multiple `Task` tool calls in a **single response**. Calling across separate turns makes them sequential, not parallel.

---

**Q4.** Which `stop_reason` value should your agentic loop check to determine when to execute a tool?

**A.** `"end_turn"`
**B.** `"max_tokens"`
**C.** `"tool_use"`
**D.** `"complete"`

> **Answer: C.** `stop_reason: "tool_use"` means Claude wants to call a tool. `"end_turn"` means Claude is finished. `"max_tokens"` means you hit the token limit. `"complete"` is not a valid stop_reason.

---

**Q5.** Subagent A has finished analyzing a codebase and found three critical issues. Subagent B is now starting to search for related documentation. What does Subagent B know about Subagent A's findings?

**A.** Everything — subagents share a common memory pool.
**B.** Nothing — subagents have isolated context unless the coordinator explicitly passes the information.
**C.** Only the tool calls, not the reasoning.
**D.** Only what's in the coordinator's system prompt.

> **Answer: B.** Subagents have completely isolated context. Subagent B has no awareness of Subagent A's findings unless the coordinator explicitly includes them in Subagent B's prompt.

---

## Domain 2: Tool Design & MCP

**Q6.** You have two tools: `analyze_content` (described as "analyzes content") and `analyze_document` (described as "analyzes documents"). Your agent keeps calling the wrong one. What is the most effective fix?

**A.** Reduce the number of tools available to the agent.
**B.** Rewrite both tool descriptions to clearly specify purpose, input formats, examples, edge cases, and explicitly when NOT to use each one.
**C.** Switch to `tool_choice: "any"` to force tool use.
**D.** Add the correct tool name to the system prompt.

> **Answer: B.** Ambiguous, overlapping descriptions are the primary cause of misrouting. The fix is rewriting descriptions to eliminate functional overlap — including explicit "do not use when..." boundaries.

---

**Q7.** An agent has access to 18 tools. It's making poor decisions and frequently calling tools outside its intended scope. What is the recommended fix?

**A.** Add more detailed descriptions to all 18 tools.
**B.** Switch to `tool_choice: "auto"`.
**C.** Reduce the agent's toolset to 4–5 tools directly relevant to its role.
**D.** Add a system prompt instruction to stay within scope.

> **Answer: C.** Tool overload degrades selection reliability. The fix is constraint — 4–5 focused tools leads to dramatically better decisions than 18 options.

---

**Q8.** You need to guarantee that Claude always calls `extract_metadata` as its first action before any enrichment tools. Which `tool_choice` setting achieves this?

**A.** `tool_choice: "auto"`
**B.** `tool_choice: "any"`
**C.** `tool_choice: {"type": "tool", "name": "extract_metadata"}`
**D.** Include the instruction in the system prompt.

> **Answer: C.** Forced tool choice (`{"type": "tool", "name": "X"}`) guarantees the specific tool is called. `"auto"` may return text. `"any"` forces a tool call but lets Claude pick which one. System prompt instructions are probabilistic.

---

**Q9.** An MCP tool returns `{"error": "Operation failed"}` when a database is temporarily unavailable. What is wrong with this response?

**A.** It should return an empty result instead of an error.
**B.** It lacks `errorCategory`, `isRetryable`, and a human-readable description — the coordinator cannot make an intelligent recovery decision.
**C.** It should use `isError: false` so the agent continues.
**D.** Generic errors are fine because the agent will retry automatically.

> **Answer: B.** Generic errors prevent intelligent recovery. A proper error response includes: error category (transient), `isRetryable: true`, and enough context for the coordinator to decide whether to retry, try a different approach, or escalate.

---

**Q10.** A query to your database tool succeeds but returns zero results. An access failure also returns no results. How should these be handled differently?

**A.** Both should return `isError: true`.
**B.** Both should return empty arrays — the agent can figure it out.
**C.** They should return different responses: a valid empty result indicates success (no matches); an access failure indicates a query execution problem that may need retry.
**D.** Both should trigger immediate escalation.

> **Answer: C.** These are fundamentally different situations. Valid empty result = successful query, no data found. Access failure = query couldn't execute, needs retry decision. Conflating them prevents proper recovery.

---

## Domain 3: Claude Code Configuration

**Q11.** A new team member isn't getting the team's coding conventions because they're not in their CLAUDE.md. What's the most likely cause?

**A.** The rules file has a syntax error.
**B.** The conventions were put in user-level CLAUDE.md (`~/.claude/CLAUDE.md`) instead of project-level — user-level is not shared via version control.
**C.** The team member hasn't run `/memory` yet.
**D.** The project-level CLAUDE.md file is too large.

> **Answer: B.** User-level CLAUDE.md lives in `~/.claude/` and is personal — it's never shared via git. Team conventions must go in project-level CLAUDE.md so they're version-controlled and accessible to all team members.

---

**Q12.** You have testing rules that should only apply when editing `*.test.tsx` files, and API rules that should only apply when editing files in the `/api` folder. What is the best approach?

**A.** Put all rules in a single CLAUDE.md and instruct Claude to apply only relevant ones.
**B.** Create separate CLAUDE.md files in the `test/` and `api/` directories.
**C.** Use `.claude/rules/` files with YAML frontmatter specifying path patterns for each rule set.
**D.** Create separate skills for each rule set.

> **Answer: C.** Path-specific rules in `.claude/rules/` with YAML frontmatter load only when files matching the pattern are being edited. This keeps the main CLAUDE.md lean and loads context only when relevant.

---

**Q13.** You're about to refactor a library that touches 50+ files with multiple valid architectural approaches. What mode should you use?

**A.** Direct execution — Claude is capable of handling this autonomously.
**B.** Plan mode — Claude explores and proposes changes without modifying files; you review and approve before any changes are made.
**C.** A skill with `context: fork`.
**D.** Run with `-p` flag in CI/CD.

> **Answer: B.** Plan mode is designed for large-scale, multi-file changes with multiple valid approaches. It lets Claude explore and propose before committing, preventing costly rework.

---

**Q14.** After generating code in a Claude Code session, you want to review it for bugs. What is the correct approach?

**A.** Ask the same session to review the code it just generated.
**B.** Use `/compact` and then ask for review.
**C.** Open a fresh, independent Claude Code session with no prior history to review the code.
**D.** Use extended thinking mode in the current session.

> **Answer: C.** The session that wrote the code is biased toward thinking it's correct. An independent review session with no prior context catches what the generating session won't.

---

## Domain 4: Prompt Engineering

**Q15.** Despite a detailed 500-word system prompt, Claude's output format is inconsistent across different inputs. What is the most effective fix?

**A.** Make the system prompt longer with more detailed edge case handling.
**B.** Add 2–3 few-shot examples showing the exact input/output pattern you want.
**C.** Use `tool_choice: "any"` to force structured output.
**D.** Switch to a more capable model.

> **Answer: B.** Few-shot examples are the most effective technique for consistent output. Claude learns the underlying pattern from examples, not just the format. 2–3 examples consistently outperform long instruction paragraphs.

---

**Q16.** You force Claude to use a JSON extraction tool with a strict schema. The output is valid JSON, but the `revenue` field shows `0` when the document clearly states "4.2 million." What type of error is this?

**A.** Syntax error — the JSON schema is not strict enough.
**B.** Semantic error — the schema enforces structure but not meaning.
**C.** Tool misrouting — Claude called the wrong tool.
**D.** Format error — the output needs to be retried.

> **Answer: B.** `tool_use` + JSON schema eliminates syntax errors (malformed JSON, markdown wrapping) but does NOT eliminate semantic errors (wrong values). The schema enforces structure, not correctness of extracted values.

---

**Q17.** A revenue field in a financial document is sometimes absent. You want Claude to skip it when it's missing rather than hallucinate a value. What schema design achieves this?

**A.** Add a detailed description to the field explaining it may be absent.
**B.** Make the field optional/nullable in the schema.
**C.** Add a few-shot example with the field absent.
**D.** Use `tool_choice: "auto"` so Claude can decide.

> **Answer: B.** Required fields pressure Claude to hallucinate values to satisfy the schema. Making the field optional/nullable allows Claude to legitimately return null or omit the field when data isn't present.

---

**Q18.** Your extraction agent keeps returning wrong values for a particular field. You've retried 5 times with increasingly detailed prompts. The source document genuinely does not contain the information. What should you do?

**A.** Keep retrying with a better prompt — eventually it will get it right.
**B.** Switch to a more powerful model.
**C.** Stop retrying — retries are ineffective when the information is absent from the source document.
**D.** Use extended thinking to help Claude find the hidden data.

> **Answer: C.** Retries are only effective for format/structure errors. If the data isn't in the document, no amount of retrying will produce it. Knowing when to stop is as important as knowing how to retry.

---

**Q19.** You need to process 10,000 documents for a weekly compliance audit. There's no time constraint — results are needed by morning. Which API approach is best?

**A.** Standard synchronous API with parallel requests.
**B.** Message Batches API — 50% cost savings, latency-tolerant workload fits the 24-hour window perfectly.
**C.** Streaming API for faster response.
**D.** Extended thinking for more accurate results.

> **Answer: B.** Weekly compliance audits are exactly what the Batches API is designed for — overnight, latency-tolerant, high-volume workloads with significant cost savings.

---

**Q20.** A pre-merge CI/CD check needs Claude to validate code before a PR can be merged. Should you use the Message Batches API?

**A.** Yes — it saves 50% on costs.
**B.** No — the Batches API has no latency SLA and can take up to 24 hours. Pre-merge checks must be synchronous and blocking.
**C.** Yes — use `custom_id` to track the PR.
**D.** Only if the codebase has more than 1,000 files.

> **Answer: B.** The Batches API is not for blocking workflows. Pre-merge checks require synchronous API calls so the pipeline can wait for a result and block or allow the merge accordingly.

---

## Domain 5: Context Management

**Q21.** A customer support agent has been running for a long session. A customer mentioned their order number, shipping address, and expected delivery date early in the conversation. The agent now seems to have forgotten these details. What is the most likely cause and fix?

**A.** The agent hit the token limit. Fix: use a longer context model.
**B.** The "lost in the middle" effect. Fix: extract key facts (order number, address, dates) into a persistent block at the top of every subsequent prompt.
**C.** The system prompt is too short. Fix: add more detail.
**D.** Too many tool calls were made. Fix: reduce tool usage.

> **Answer: B.** Key transactional facts mentioned early get buried in the middle of long conversations as tool results accumulate. The fix is pinning them in a persistent "case facts" block at the top of every prompt.

---

**Q22.** A customer says, "I've been waiting 3 weeks for this refund and I'm furious. Just get me to a human." What should the agent do?

**A.** Try to resolve the issue first since it seems straightforward, then ask if they want a human.
**B.** Analyze sentiment to determine if escalation is warranted.
**C.** Escalate immediately to a human agent — an explicit request for a human must be honored right away.
**D.** Offer one more resolution attempt before escalating.

> **Answer: C.** An explicit request for a human agent must be honored immediately — no investigation first, no "let me try one more thing." This is a hard rule in the exam guide.

---

**Q23.** Your extraction system reports 97% accuracy overall. A stakeholder wants to reduce human review based on this metric. What should you check first?

**A.** The model version being used.
**B.** Whether 97% accuracy is segmented by document type and field — aggregate accuracy can mask poor performance on specific segments.
**C.** The number of training examples used.
**D.** The latency of the extraction pipeline.

> **Answer: B.** Aggregate accuracy is misleading. 97% overall might hide 60% accuracy on a specific document type or field. Always segment by document type AND field before reducing human review.

---

**Q24.** A subagent encounters a database timeout mid-task. The coordinator is waiting for results. What is the correct behavior?

**A.** The subagent should silently return an empty result so the coordinator isn't blocked.
**B.** The subagent should immediately terminate the entire workflow.
**C.** The subagent should attempt local recovery for the transient failure. If unsuccessful, propagate a structured error to the coordinator with: what failed, what was attempted, any partial results, and whether it's retryable.
**D.** The subagent should ask the user for help.

> **Answer: C.** Transient failures should be handled locally first. If unresolvable, propagate a structured error — not a silent empty result, and not a full workflow termination. Partial results + context enable the coordinator to make smart recovery decisions.

---

**Q25.** Two sources in a research synthesis report different revenue figures for the same company in the same year: $4.2M (Source A) and $3.8M (Source B). How should the synthesizing agent handle this?

**A.** Use the higher figure since it's more conservative.
**B.** Average the two figures.
**C.** Use whichever source appears more authoritative.
**D.** Annotate the conflict with source attribution for both figures — do not arbitrarily pick one value.

> **Answer: D.** Conflicting data must be annotated with source attribution, not resolved by picking one. Arbitrarily selecting a value without noting the conflict loses important information and may introduce errors downstream.
