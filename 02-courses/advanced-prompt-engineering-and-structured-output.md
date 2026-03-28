# Advanced Prompt Engineering and Structured Output

---

## The `enum` + `"other"` + Detail String Pattern

When designing a JSON schema for structured extraction, you'll often have a field that represents a category — document type, issue severity, transaction status. The naive approach is to define an enum with all the values you know about. The problem: enums are closed. If the model encounters a value that doesn't fit any predefined option, it's forced to either hallucinate the closest match or fail.

### The Pattern

Use **two fields together**:

1. An enum field that includes all known values **plus `"other"`** as a valid option, and **`"unclear"`** for genuinely ambiguous cases
2. A free-text detail string field that captures what was found when `"other"` is selected

**How it works in practice:**
- Clean match → use the enum value, leave the detail field empty
- Doesn't fit neatly → set enum to `"other"`, use detail field to describe exactly what was found
- Genuinely ambiguous → set enum to `"unclear"`

This gives you the best of both worlds: structured, machine-readable categories for the common cases, and a graceful escape hatch for the long tail. It prevents hallucination (the model doesn't have to force-fit something into a category that doesn't apply) while still giving you useful information about the outliers.

---

## When to Stop Retrying

This is one of the most practically important concepts in structured output, and easy to get wrong under exam pressure. The key insight: **retrying only makes sense when the reason for failure is fixable by trying again**.

### When Retries Work

Retries are effective when the failure is about **format or structure**:
- The model returned invalid JSON
- Output was wrapped in markdown code fences when you asked for raw JSON
- A field was placed in the wrong location in the schema

These are mechanical errors that a more explicit retry prompt — showing the specific error and asking for correction — can fix.

### When Retries Don't Work

Retries are completely ineffective when the failure is about **absent information**. If you're extracting a revenue figure from a document and the document simply doesn't mention revenue, retrying with a better prompt will never produce that number. The model might hallucinate a value — which is arguably worse than returning nothing — but it cannot extract information that isn't there.

**Practical heuristic:** Before retrying, ask yourself whether the missing information actually exists in the source document. If the answer is no, stop the loop. Knowing when to stop is as important as knowing how to construct a good retry prompt.

### What a Good Retry Prompt Contains

When a retry is warranted, don't just say "try again." Include:
- The original source document
- The failed extraction output
- The specific validation error with detail (e.g. "Revenue field shows 0, but document clearly states 4.2 million on page 2")

This gives the model multiple anchors to zero in on what went wrong, rather than repeating the same extraction with no new information.

---

## The Message Batches API

### The Core Mental Model

Think about the difference between a synchronous and an asynchronous job. A synchronous job is one where the caller waits for the result before doing anything else — a user clicking a button, a CI pipeline that blocks until a check passes. An asynchronous job is one where you submit work, go do other things, and come back later to collect the results.

**The Batches API is for asynchronous work, full stop.**

### Key Properties

| Property | Value |
|---|---|
| Cost | 50% cheaper than standard API |
| Processing window | Up to 24 hours |
| Latency SLA | None — no guarantee of when within that window |
| Multi-turn tool calling | NOT supported in a single batch request |

### When to Use It

**Good fit — latency-tolerant, high-volume workloads:**
- Overnight report generation
- Weekly compliance audits
- Nightly test generation
- Processing thousands of documents in bulk

**Wrong fit — anything blocking or real-time:**
- Pre-merge CI/CD checks (someone is waiting for this)
- Real-time user-facing responses
- Any workflow where a downstream step depends on the result immediately

### The `custom_id` Field

Because you submit many requests at once and collect results later, you need a way to match each response back to its original request. The `custom_id` field is how you do this — you set it to something meaningful (a document ID, a record identifier) on each request, and the response preserves that field.

This also means that if some requests in a batch fail, you can identify exactly which ones and re-submit only those, rather than re-running the entire batch.

### What "Multi-Turn" Means and Why It Matters Here

"Multi-turn" refers to a conversation that involves more than one back-and-forth exchange with tool use — specifically, a sequence where the model makes a tool call, receives the result, makes another tool call based on that result, receives another result, and so on across multiple rounds.

Example: find a file → read its contents → extract some data → use that data to query a database. Each step depends on the output of the previous one. Claude can't do this in a single response — it has to call the first tool, get the result, call the second tool with information from that result, and so on.

The Batches API cannot support this because it's designed around single, self-contained requests — one submission, one result. There is no mechanism for a batch request to pause mid-way, return a tool result, and continue. If your task requires chained tool use where each step depends on the previous, you must use the standard synchronous API.

---

## Self-Review Limitations and Independent Review Instances

### Why the Same Session Can't Review Its Own Output

When a model generates a piece of code or text, it doesn't just produce output — it builds up an internal representation of the reasoning and decisions that led to that output. Those intermediate thoughts are effectively present in the model's attention for that session. When you then ask the same session to review what it just wrote, it's not starting fresh — it's reviewing through the lens of the reasoning that produced the output in the first place.

The result is that the model is **systematically less likely to catch its own mistakes**. If it made a logical error in step 3 of its reasoning, its review is likely to repeat that same flawed reasoning, because the error came from a premise it still holds. It's the same reason it's hard to proofread your own writing — you read what you meant to say, not what you actually wrote.

Importantly, asking the original session to use extended thinking mode doesn't solve this. The problem isn't insufficient reasoning time — it's that the reasoning starts from flawed premises that extended thinking will just elaborate on further.

### The Solution: Independent Review Instance

A completely fresh session with no knowledge of how the original output was produced. This session sees only the artifact being reviewed, not the reasoning that created it. It can approach the review with genuinely fresh eyes, catching errors that the generating session would systematically miss.

---

## Multi-Pass Review Architecture

### The Problem with Single-Pass Review

Reviewing a large codebase in a single pass causes **attention dilution** — with many files and many concerns to track simultaneously, the model's attention gets spread thin, and subtle cross-file issues tend to get missed. It's not a failure of effort; it's a structural limitation of trying to hold too much in focus at once.

### The Two-Pass Structure

**Pass 1 — Local analysis passes (one per file):**
Each pass is focused on a single file in isolation, examining it for internal correctness, style, security issues, and local logic errors. Because each pass is narrow in scope, the model can give each file its full attention.

**Pass 2 — Cross-file integration pass (separate session):**
A separate session receives the summaries from all local passes and looks specifically for issues that span multiple files:
- Inconsistent API contracts between modules
- Data flows that look correct in isolation but create problems when combined
- Duplicated logic that should be shared
- Architectural patterns that conflict across different parts of the codebase

### Why the Integration Pass Must Be a Separate Session

The integration pass should also be an independent session — it doesn't have the local passes' reasoning in context, just their findings. This keeps it from inheriting any blind spots from the local analysis and ensures it's genuinely looking at the cross-file picture rather than being anchored to the individual-file perspective.

This two-level structure mirrors how good human code reviewers work: read each file carefully on its own, then step back and think about how the pieces fit together.

---

## False Positive Impact on Developer Trust

### The Problem

A false positive is when an analysis tool flags something as a problem that isn't actually a problem. In isolation, a single false positive is a minor annoyance. But when the false positive rate is high enough, it causes a systemic failure: **developers stop trusting the tool's output entirely**.

The mechanism is straightforward. After encountering enough false positives, developers learn from experience that most findings aren't real. They start skimming or dismissing results rather than reading them carefully. The dangerous consequence is that when a genuine critical finding appears in the list, it gets dismissed along with all the noise. A tool that cries wolf often enough becomes worse than no tool at all — it creates false confidence that issues are being caught while actually causing real issues to be ignored.

This is why false positive rate isn't just a quality metric — it directly undermines the value of accurate findings. A tool that is right 60% of the time and produces many false positives may be less useful in practice than a tool that is right 95% of the time and produces fewer findings overall, even if the high-volume tool would theoretically catch more issues.

### Why "Be Conservative" Doesn't Fix It

The instinct when false positives are high is to add vague instructions like "be conservative" or "only report high-confidence findings." These don't work. Vague instructions don't give the model a principled way to distinguish real issues from false positives — they just shift the overall threshold unpredictably, often suppressing genuine findings along with the noise.

### The Correct Fix

Use **specific categorical criteria** that precisely define what counts as a real finding for each category. Instead of "check that comments are accurate," use "flag comments only when the claimed behavior directly contradicts what the code actually does." The more precisely you define the boundary between a real finding and a non-finding, the more reliably the model can apply it.

When a specific category is generating high false positives, **temporarily disable that category** while you improve its detection criteria. This prevents that category from continuing to erode trust in the valid findings from other categories while you work on it.
