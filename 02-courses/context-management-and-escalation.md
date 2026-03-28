# Context Management and Escalation in Long-Running Agents

---

## The Lost-in-the-Middle Effect

A Claude session doesn't treat all parts of its context window equally. In practice:

- **The beginning** is highly attended — the system prompt, initial instructions, and CLAUDE.md all land here and get processed with full focus
- **The end** benefits from recency bias — the most recent messages are processed reliably
- **The middle** is where attention degrades — information buried here is more likely to be missed, misremembered, or glossed over

This becomes a serious problem in long-running agents because **every tool call appends its result to the context**. If a customer mentioned their order number and expected refund amount early in a conversation, and since then twenty tool calls have accumulated, those critical facts are now deep in the fuzzy middle zone. The agent may start referencing "typical" values or making assumptions rather than the specific facts the customer actually stated.

---

## The Persistent Case Facts Block

The fix is a **persistent case facts block** — a structured summary of the key transactional facts that gets prepended to every subsequent API call, keeping it in the high-attention zone at the top of the context.

This is not a summary of the conversation. It's a snapshot of the specific facts that must never be lost:
- Numerical values (amounts, quantities)
- Dates and deadlines
- IDs and reference numbers
- Customer-stated expectations
- Any commitments the agent has made

Every time the agent makes a new API call, this block is reconstructed from the current known facts and placed at the top of the message. Think of it as a sticky note that stays permanently visible regardless of how long the conversation gets. Important facts stated once at the start remain as accessible in message 50 as they were in message 1.

---

## Three Ways to Manage Context Bloat

Beyond the case facts block, there are two other important strategies:

**Trimming verbose tool outputs** — Tool calls often return far more data than the agent actually needs. A customer record might have 40 fields when only 5 are relevant to the current task. Each irrelevant field is a token that pushes important context further into the fuzzy middle. Trim tool outputs to only the fields that matter before they accumulate.

**Delegating to subagents** — For exploratory or research-heavy subtasks, delegate to a subagent. All the messy intermediate work — the file reads, the dead ends, the search results — stays isolated in the subagent's context. The main agent receives only a clean summary, keeping the main context lean and focused.

The general principle: the exam guide explicitly states it is infinitely better to start a fresh session with a summarized version of prior outputs than to push through a bloated conversation — even when context window space technically remains. Clean context produces better reasoning than congested context.

---

## Escalation: When to Hand Off

Escalation in a multi-agent or agentic system is the decision to stop handling something autonomously and pass it to something else — another agent, a human, or a different system. Knowing when to escalate is as important as knowing how to handle things directly.

### The Three Legitimate Escalation Triggers

**1. Explicit request for handoff**
When the recipient of the agent's work explicitly asks to be transferred to something else (a human, a different process), that request must be honored immediately. No investigation first, no "let me try one more thing," no attempting to resolve it first and then asking if they still want to be transferred. The request itself is the trigger. Acting on it immediately is not a failure — it's the correct behavior.

**2. Policy ambiguity or silence**
When the situation the agent is handling isn't covered by its instructions or policies — the policy is ambiguous, or simply doesn't address this specific case — the agent should not improvise an interpretation. It should escalate to someone with the authority to make that judgment. An agent that fills in policy gaps on its own is overstepping its designed role.

**3. No meaningful progress possible**
When the agent has genuinely tried to move forward and cannot, continuing to try wastes time and erodes trust. This requires honest self-assessment: has the agent actually attempted the available approaches, or is it flagging difficulty prematurely? If real attempts have been made and none have worked, escalation is the right call.

### What Should NOT Trigger Escalation

**Negative sentiment** — A frustrated tone, strong language, or expressions of dissatisfaction are not reliable signals for escalation. Sentiment analysis misreads sarcasm, cultural communication styles, and situations where someone is frustrated but not actually requesting a handoff. Escalating because someone seems upset — when they haven't asked to be transferred — interrupts an interaction the agent could have resolved.

**Low self-reported confidence** — An agent's internal confidence score about its own output is poorly calibrated and not a good proxy for whether escalation is needed. An agent might have low confidence but still be producing the right answer. Conversely, an agent might have high confidence while being wrong. Confidence scores are not escalation triggers.

**Case complexity** — A case being complicated is not a reason to escalate. The agent was designed to handle complexity. Difficulty alone, without one of the three legitimate triggers above, is not sufficient justification.

### The Useful Test

Before escalating, ask: is there a **factual, policy-based, or explicit** reason to do so? If yes, escalate. If the reason is a feeling — the agent's feeling about its own capability, or an inference about someone's emotional state — that's not a reliable trigger.

---

## Structuring a Handoff

When escalation is warranted, the quality of the handoff determines whether the recipient can actually continue the work efficiently or has to start from scratch.

A structured handoff contains four components:

| Component | What it includes |
|---|---|
| **Situation context** | The relevant facts about the current state — IDs, amounts, dates, what the situation is |
| **Work attempted** | What was already tried, so it doesn't get repeated |
| **Partial progress** | Any useful results that came out of the attempt, even if incomplete |
| **Recommended next step** | The agent's best assessment of what should happen now |

The goal is that the recipient can pick up exactly where the agent left off, fully informed, without losing any of the work that was done. A handoff that just says "I couldn't handle this" forces the recipient to reconstruct everything. A structured handoff gives them context and a direction.

This is especially important in deep agent chains where the coordinator may be several levels removed from the original problem. Each level in the chain needs to pass enough information upward that the top-level coordinator can make a well-informed decision about how to proceed.
