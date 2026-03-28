# Domain 4: Prompt Engineering & Structured Output (20%)

---

## 4.1 Few-Shot Examples Beat Instructions

> "Two or three real examples will beat a full page of written instructions every single time."

When Claude gives inconsistent output despite detailed instructions, the fix is **few-shot examples**, not more instructions.

- Claude doesn't just copy-paste your examples — it learns the underlying *pattern*
- 2–3 targeted examples enable generalization to novel cases
- Show input + desired output, explicitly formatted

**Example:**
```
Input: "Acme Corp reported 4.2 million in revenue for 2024"
Output: {"company": "Acme Corp", "revenue": 4200000, "year": 2024}
```

**Why instructions alone fail:** You're telling a language model how to behave. Language models interpret phrasing differently each run. Examples remove the ambiguity by showing, not telling.

---

## 4.2 Explicit Criteria Over Vague Instructions

- Vague: `"check that comments are accurate"` → inconsistent
- Precise: `"flag comments ONLY when claimed behavior contradicts actual code behavior"` → reliable

- `"be conservative"` and `"only report high-confidence findings"` do NOT work as precision controls — use specific categorical criteria
- High false positive rates destroy trust in ALL findings, even accurate ones

---

## 4.3 Guaranteed JSON via tool_use

Three-step pattern:
1. **Define a tool** with exact JSON schema (every field, every type, required vs optional)
2. **Force tool use** with `tool_choice: {"type": "tool", "name": "your_tool"}` — no plain text allowed
3. **Extract from tool use block** — not from text output

**What this eliminates:** JSON syntax errors, markdown wrapping, malformed output  
**What this does NOT eliminate:** Semantic errors (wrong values, revenue showing 0 when doc says 4.2M)

**Schema design rules:**
- Make fields **optional/nullable** when source docs may not contain them → prevents Claude hallucinating values to fill required fields
- Use `enum` + `"other"` + detail string for extensible categories
- Add `"unclear"` enum value for ambiguous cases

---

## 4.4 The Validation Loop

When extraction is wrong, don't just say "retry." Send a structured error:

```
Original document + failed extraction + specific error description
"Revenue field shows 0, but document clearly states 4.2 million on page 2"
```

**When retries work:** Format mismatches, structural output errors  
**When retries don't work:** Information simply isn't in the source document — no amount of retrying will create data that isn't there

Know when to stop the loop.

---

## 4.5 Message Batches API

| Property | Value |
|---|---|
| Cost | 50% cheaper than standard API |
| Processing window | Up to 24 hours |
| Latency SLA | None — not guaranteed |
| Multi-turn tool calling | NOT supported in a single batch request |

**Use batch for:** overnight reports, weekly audits, nightly test generation  
**Do NOT use batch for:** blocking pre-merge checks, anything real-time or user-facing

- `custom_id`: correlate request/response pairs; re-submit only failed documents
- Always refine prompts on a small sample before batch-processing large volumes

---

## 4.6 Multi-Pass and Independent Review

- **Self-review limitation:** Model retains reasoning context from generation → biased toward thinking its output is correct
- **Independent review instance** (fresh session, no prior context) catches what self-review misses
- **Multi-pass review pattern:** per-file local analysis passes → separate cross-file integration pass → avoids attention dilution

---

## Key Mnemonics

- **"Show, don't tell"** — few-shot examples over long instructions
- **"tool_use kills syntax errors, not semantic errors"** — schema enforces structure, not meaning
- **"Batch = async, not real-time"** — never for blocking workflows
- **"Retry for format, not for missing data"** — know when to stop the loop

---

*See master-notes.md sections 4.1–4.6 for full detail.*
