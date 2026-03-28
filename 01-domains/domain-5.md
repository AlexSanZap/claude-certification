# Domain 5: Context Management & Reliability (15%)

---

## 5.1 The Lost-in-the-Middle Effect

> "Claude reads the beginning and the end really well. The stuff in the middle gets fuzzy."

- First ~40% of context: well-primed (system prompt, first messages, CLAUDE.md)
- Last messages: recency bias, Claude pays close attention
- **Middle section:** attention degrades — information gets "compartmentalized"

**The problem compounds:** Every tool call appends its result to the middle. A customer record with 40 fields when you only need 5 keeps pushing important context into the fuzzy zone.

---

## 5.2 Three Ways to Fix Context Bloat

1. **Pin key facts at the top** — extract transactional facts (amounts, dates, order numbers, statuses) into a persistent "case facts" block at the beginning of every prompt
2. **Trim verbose tool outputs** — keep only the fields that matter; strip metadata that doesn't move anything forward
3. **Delegate to subagents** — isolate messy output in their own context; you get a clean summary back

**From the exam guide:** Starting a brand new session with a summarized version of prior outputs is *infinitely better* than pushing through a bloated conversation — even if you still have context window left.

---

## 5.3 Escalation Rules

**Always escalate immediately when:**
- Customer explicitly requests a human agent → do it right away, no investigation first, no "let me try one more thing"
- Policy is ambiguous or silent on the customer's specific situation
- Agent cannot make meaningful progress

**Do NOT escalate based on:**
- Case complexity alone
- Low self-reported confidence score
- Negative customer sentiment

**Why sentiment analysis fails as an escalation trigger:** It misreads sarcasm, cultural tone differences, and frustration that isn't actually a request for escalation.

**Structured escalation package:** customer ID, root cause, what was attempted, partial results, recommended action — not just "I couldn't handle this."

---

## 5.4 Error Propagation Done Right

Bad error: `"Operation failed"` → coordinator has nothing to work with

Good error: What broke + what was attempted + any partial results + what else could be tried

This enables intelligent recovery: try a different search, use data from a prior run, switch to a different source, or note the gap and move on. The goal is **failing gracefully** — meaningful errors → meaningful retries.

---

## 5.5 Confidence Calibration and Accuracy

> "97% aggregate accuracy may be hiding 60% accuracy on a specific document type."

- Aggregate metrics mask segment-level failures
- Use **stratified random sampling** across document types and fields
- Field-level confidence scores calibrated with labeled validation sets
- Always analyze accuracy by document type AND field before reducing human review

---

## 5.6 Information Provenance in Multi-Source Synthesis

- Source attribution gets lost when findings are compressed without claim-source mappings
- When sources conflict: annotate with source attribution — don't arbitrarily pick one value
- Include publication/collection dates in structured outputs → prevents temporal differences from looking like contradictions

---

## 5.7 Crash Recovery and State Persistence

- **Scratchpad files:** persist key findings across context boundaries
- **Structured state exports:** each agent exports state to a known location → coordinator loads manifest on resume
- `/compact`: reduce context during extended sessions without losing learned knowledge

---

## Key Mnemonics

- **"Honda driver alert"** — keep Claude sharp throughout the context window, not just at the start
- **"Fuzzy middle, clear edges"** — important info goes at top or bottom, never buried
- **"Explicit request = immediate escalation"** — no exceptions, no investigation first
- **"Fail gracefully"** — structured errors enable recovery; silent failures don't

---

*See master-notes.md sections 5.1–5.6 for full detail.*
