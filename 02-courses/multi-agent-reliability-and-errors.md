# Multi-Agent Reliability and Error Handling

---

## The Core Challenge

In a complex multi-agent pipeline, things can go subtly wrong in ways that are invisible at the output level. A synthesis might look authoritative and complete while actually being based on partial data from a failed subagent, or containing a confidently-stated figure that's the average of two conflicting sources. The system needs built-in mechanisms to surface these issues rather than hide them.

This file covers the two main categories of reliability problems: **error propagation** (what happens when things go wrong mid-execution) and **accuracy and provenance** (how you measure and trust the quality of outputs after the fact).

---

## Error Propagation Across Multi-Agent Systems

When something goes wrong in a subagent, there are two catastrophic failure modes to avoid: silent suppression and total termination.

### Silent Suppression

A subagent encounters an error but returns an empty result or a success signal anyway, effectively hiding the failure from the coordinator. This is the worst possible outcome because the coordinator makes decisions based on the assumption that all subagents completed their work. If a subagent silently failed, the coordinator's synthesis will be based on incomplete data with no indication that anything is missing. The errors compound silently.

### Total Termination

The opposite extreme — a single subagent failure causes the entire workflow to abort. This throws away all the work completed by the other subagents, which is almost always the wrong trade-off. If you have three subagents and one fails, you still have two-thirds of the work done, which is often enough to produce a useful (if partial) result.

### The Correct Pattern: Structured Error Propagation with Local Recovery

Subagents should first try to recover from failures locally:
- For transient errors (timeouts, temporary unavailability) → retry with backoff
- For minor issues → try an alternative approach

Only if the subagent cannot resolve the issue locally should it propagate the error upward to the coordinator. When it does, it must include a structured error context:

| Field | Purpose |
|---|---|
| What failed | The specific operation that broke |
| What was attempted | Recovery approaches already tried |
| Partial results | Any useful data gathered before the failure |
| Suggested alternatives | What the coordinator might try instead |

This gives the coordinator the information it needs to make an intelligent recovery decision — try a different subagent, use the partial data, note the gap and continue, or escalate.

### Coverage Annotations in Synthesis Output

The coordinator's synthesis output should explicitly note which parts are well-supported by successful subagent work and which areas have gaps because of failures. This lets the consumer of the output calibrate their confidence appropriately, rather than treating the entire synthesis as equally reliable.

---

## Access Failures vs. Valid Empty Results

One specific distinction the exam tests directly: when a subagent queries a data source and gets nothing back, that can mean two completely different things.

- **Access failure** — the query failed to execute due to a technical problem (network error, auth failure, timeout). The operation itself didn't complete. This potentially warrants a retry.
- **Valid empty result** — the query executed successfully but found no matching records. This is a successful operation that just happens to have no data.

Treating a valid empty result as an error is a bug — it would cause the coordinator to retry a successful operation unnecessarily, potentially triggering rate limits or wasting significant tokens. The subagent must distinguish between these two cases and communicate them correctly.

---

## Crash Recovery via Structured State Exports

In long-running multi-agent workflows, the coordinator needs a way to survive unexpected interruptions — a network failure, a timeout, a service restart. The solution is **structured state exports**: each agent periodically writes its current state to a known location so that if the workflow crashes, it can be resumed from where it left off rather than starting over.

The coordinator maintains a **manifest** — a structured record of:
- Which subagents have completed and what their results were
- Which are still in progress
- What the overall workflow state is

When the workflow resumes after a crash, the coordinator loads the manifest and picks up from the last known good state. The principle is the same as distributed computing fault tolerance — checkpoint progress frequently enough that a crash never costs more than the work done since the last checkpoint.

---

## Confidence Calibration

When an agent reports confidence alongside a finding, that confidence score is only useful if it's **calibrated** — meaning a stated 90% confidence actually corresponds to being right roughly 90% of the time on similar claims.

Uncalibrated models tend to be either:
- **Overconfident** — stating high confidence on things they get wrong
- **Underconfident** — expressing uncertainty about things they reliably get right

### How to Calibrate

1. Take a labeled validation set where you know the correct answers
2. Run the model on it and record its stated confidence levels alongside its outputs
3. Check whether the stated confidence levels actually predict accuracy — do the "90% confidence" predictions turn out to be right 90% of the time?
4. If not, adjust thresholds accordingly until confidence scores are meaningful

Once calibrated, confidence scores enable **intelligent routing**: high-confidence extractions flow straight through, low-confidence ones get routed to human review. Without calibration, a confidence score is just a number with no actionable meaning.

---

## The Aggregate Accuracy Trap

Imagine a document extraction pipeline that achieves 97% accuracy across a test set of 10,000 documents. That sounds excellent. But suppose those documents fall into five categories, and within one category — say, handwritten invoices — accuracy is only 52%. The other four categories perform at 99%+, which pulls the aggregate up to 97%, completely masking the catastrophic failure on handwritten invoices.

This is the **aggregate accuracy trap**, and it's dangerous because it can lead you to reduce human review precisely when human review is most needed.

### The Fix: Stratified Random Sampling

Instead of sampling uniformly across your entire document population, sample in proportion to document type and field. This ensures that even rare categories get enough representation to surface their actual performance.

Analyze accuracy at the level of **document type and field**, not just in aggregate. Verify performance on every meaningful subgroup before drawing conclusions or reducing human review. A 97% aggregate can hide a 52% failure on a specific segment.

---

## Information Provenance in Multi-Source Synthesis

When an agent synthesizes information from multiple sources, two things can go badly wrong: lost attribution and unresolved conflicts.

### Lost Attribution

When findings get compressed into summaries without tracking which source each claim came from, the synthesis sounds authoritative but you can't verify anything — the connection between claims and sources has been severed.

The fix is **claim-source mappings**: every significant claim in the synthesis output should be explicitly linked to the source it came from. This allows downstream consumers to verify, audit, or weight claims appropriately.

### Unresolved Conflicts

When two sources report different values for the same thing — Source A says revenue was $4.2M, Source B says $3.8M — the wrong approach is to pick one arbitrarily or average them without explanation. The right approach is to **annotate the conflict explicitly**: report both values, cite both sources, and note that they disagree. Let the human or downstream process decide how to resolve it. Silently picking one value doesn't resolve the conflict — it hides it.

### Temporal Confusion

A related subtlety: if Source A is from Q1 and Source B is from Q3 of the same year, a discrepancy might not be a conflict at all — it might just be that the underlying value changed over time. This is why structured outputs should require **publication and collection dates** for every source. Without dates, a legitimate temporal difference looks like a factual contradiction and gets flagged incorrectly.
