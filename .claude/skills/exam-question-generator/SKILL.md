---
name: exam-question-generator
description: Generate targeted practice questions for the Claude Certified Architect exam. Use when the user wants to create exam questions, practice a specific domain or topic, test weak areas, or generate a new question set. Trigger phrases include "create questions for [topic]", "I'm weak on [concept]", "generate exam questions", "practice [domain]", or "make a quiz about [topic]".
---

# Exam Question Generator

Generate high-quality, exam-realistic practice questions for the Claude Certified Architect – Foundations exam. Questions are saved as JSON files in the `03-practice/questions/` directory and follow the exact format used by the quiz app.

## When to use this skill

- User wants practice questions for specific domains or topics
- User identifies weak areas and wants targeted practice
- User requests "questions about [topic]" or "quiz on [concept]"
- User wants to create a new exam set

## Workflow

### Step 1: Gather requirements

Ask the user these questions (adapt phrasing conversationally):

1. **Topic specification** — What topic(s) should the questions cover?
   - Broad: "Domain 3" (all Claude Code topics)
   - Specific: "CLAUDE.md hierarchy" or "Agent SDK hooks"
   - Precise: "PostToolUse hook behavior" or "tool_choice parameter"
   
2. **Difficulty level** — What difficulty?
   - **Foundational**: Basic concepts, definitions, straightforward scenarios
   - **Applied**: Realistic scenarios requiring trade-off analysis
   - **Advanced**: Complex multi-step scenarios, edge cases, anti-pattern detection

3. **Quantity** — How many questions? (Suggest 5-10 for focused practice, 20-25 for full exam simulation)

### Step 2: Research the topic

Read the relevant sections from the study materials to ground your questions in exam-accurate content:

**Always read:**
- `master-notes.md` — Primary reference for all domains

**Domain-specific files** (read if relevant to the topic):
- Domain 1 → `01-domains/01-agentic-architecture.md`
- Domain 2 → `01-domains/02-tool-design-mcp.md`
- Domain 3 → `01-domains/03-claude-code-configuration.md`
- Domain 4 → `01-domains/04-prompt-engineering.md`
- Domain 5 → `01-domains/05-context-management.md`

**Additional references** (if needed):
- `04-references/api-cheatsheet.md` — For API-specific questions
- `04-references/glossary.md` — For terminology

### Step 3: Generate questions

Create questions following these principles:

#### Question design principles

**Scenario-based questions** (preferred for applied/advanced difficulty):
- Present a realistic problem the user might face as an architect
- Require choosing between trade-offs, not just recalling facts
- Include context: production data, specific failure rates, real constraints
- Example: "Your agent skips `get_customer` in 12% of cases. What's the fix?"

**Conceptual questions** (appropriate for foundational difficulty):
- Test understanding of core concepts, mechanisms, and relationships
- Example: "What `stop_reason` indicates Claude wants to use a tool?"

**Anti-pattern detection** (excellent for all levels):
- Present a flawed approach and ask what's wrong
- Example: "Your coordinator creates subagents across 3 separate responses. What's the issue?"

#### Answer options guidelines

- **Make all options plausible** — Avoid obviously wrong answers
- **Test common misconceptions** — Wrong options should be tempting if the user doesn't fully understand the concept
- **Vary option length** — Don't make the correct answer always the longest/shortest
- **Use realistic phrasing** — Options should sound like things a real architect might consider

#### Explanation quality

Explanations must:
- **Explain why the correct answer is right**
- **Explain why each incorrect option is wrong** (or at least why it's suboptimal)
- **Reference specific concepts** from the study materials when relevant
- **Use exam terminology** consistently

Example of a good explanation:
> "Hooks provide deterministic guarantees — the tool call physically cannot proceed without the prerequisite. Option A (stronger prompt) is probabilistic and won't eliminate the 12% failure rate. Option C (max-iteration cap) addresses infinite loops, not ordering. Option D (few-shot examples) improves consistency but doesn't guarantee the required sequence."

### Step 4: Format and save

#### JSON structure

Each question must have exactly this structure:

```json
{
  "id": 1,
  "domain": "Domain N: Domain Name",
  "domainClass": "domain-N",
  "question": "Question text ending with ?",
  "options": {
    "A": "First option",
    "B": "Second option",
    "C": "Third option",
    "D": "Fourth option"
  },
  "correctAnswer": "B",
  "explanation": "Detailed explanation..."
}
```

#### Domain mapping

Use these exact values:

| Domain | domain field | domainClass |
|--------|-------------|-------------|
| Domain 1: Agentic Architecture | `"Domain 1: Agentic Architecture"` | `"domain-1"` |
| Domain 2: Tool Design & MCP | `"Domain 2: Tool Design & MCP"` | `"domain-2"` |
| Domain 3: Claude Code Configuration | `"Domain 3: Claude Code Configuration"` | `"domain-3"` |
| Domain 4: Prompt Engineering | `"Domain 4: Prompt Engineering"` | `"domain-4"` |
| Domain 5: Context Management | `"Domain 5: Context Management"` | `"domain-5"` |

#### Filename generation

Generate a descriptive filename following this pattern:
```
{topic-slug}-{difficulty}-{quantity}q-{date}.json
```

Examples:
- `claude-code-basics-foundational-10q-2026-04-30.json`
- `agent-hooks-advanced-5q-2026-04-30.json`
- `domain-1-applied-20q-2026-04-30.json`

Save to: `03-practice/questions/{generated-filename}`

### Step 5: Confirm and guide next steps

After saving, tell the user:

1. **File location**: Where the questions were saved
2. **How to use them**: 
   ```bash
   ./quiz.sh  # Run from repo root - automatically converts and opens quiz app
   ```
3. **What was generated**: Brief summary (e.g., "Generated 10 applied-level questions on CLAUDE.md hierarchy and path-specific rules")

## Quality checklist

Before saving, verify:

- [ ] All questions are realistic exam scenarios (not trivia or overly abstract)
- [ ] Correct answers are definitively correct based on the study materials
- [ ] Incorrect options are plausible but clearly wrong upon analysis
- [ ] Explanations reference specific concepts and explain all options
- [ ] JSON structure exactly matches the schema (especially `domainClass` format)
- [ ] Questions are at the requested difficulty level
- [ ] ID numbers start at 1 and increment sequentially

## Example question breakdown

**User request**: "Create 3 advanced questions on Agent SDK hooks"

**Research**: Read master-notes.md sections 1.5 and any references to `PostToolUse` hook, tool call interception

**Generated question** (showing one of three):

```json
{
  "id": 1,
  "domain": "Domain 1: Agentic Architecture",
  "domainClass": "domain-1",
  "question": "Your financial app must block refund requests over $500 and escalate to a manager. The agent is occasionally processing $600 refunds that should have been blocked. You've tried strengthening the system prompt, but the failures persist. What's the correct solution?",
  "options": {
    "A": "Add few-shot examples showing refunds being blocked at $500.",
    "B": "Use a PostToolUse hook to normalize refund amounts before the model sees them.",
    "C": "Use a tool call interception hook to block policy-violating calls and redirect to escalation.",
    "D": "Add a validation field to the refund tool schema with an enum of allowed amounts."
  },
  "correctAnswer": "C",
  "explanation": "Tool call interception hooks provide deterministic enforcement by blocking the outgoing tool call before it executes. This is a compliance scenario where probabilistic approaches (A, stronger prompts) are insufficient — you need a guarantee. Option B (PostToolUse) normalizes tool *results*, not *calls*, so it can't prevent the refund from being attempted. Option D (schema validation) can't enforce business logic like '$500 threshold' — schemas validate format, not policy."
}
```

**Why this is a good advanced question**:
- Realistic scenario with specific constraints ($500 threshold, compliance requirement)
- Tests understanding of hook types and when to use each
- Incorrect options are plausible (especially B, which mentions the right concept but wrong hook type)
- Explanation clarifies the distinction between PostToolUse and tool call interception

## Notes

- **Don't duplicate questions within the same file** — Each question in a generated set should be unique
- **Questions CAN overlap between different JSON files** — Each file is a separate exam, so reusing questions across files is fine
- **Balance domain coverage** — If generating 20+ questions, try to cover multiple subtopics within the domain
- **Prioritize quality over quantity** — Better to generate 5 excellent questions than 10 mediocre ones
