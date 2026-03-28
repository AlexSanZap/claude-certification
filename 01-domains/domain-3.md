# Domain 3: Claude Code Configuration & Workflows (20%)

> Your strongest domain — 100% covered from courses. Use this as a review and quick reference.

---

## 3.1 The 3-Layer CLAUDE.md Hierarchy

> Most people dump everything into one file and waste tokens every session.

```
~/.claude/CLAUDE.md              ← User level: personal preferences, editor settings
                                    NOT shared via version control
<project>/CLAUDE.md              ← Project level: team rules, coding conventions,
or <project>/.claude/CLAUDE.md     architecture decisions — commit to git
<subdir>/CLAUDE.md               ← Directory level: applies only in that subdirectory
```

**Why this matters:** Every time you open a new session, Claude auto-injects CLAUDE.md into memory. Dumping everything in one file wastes tokens on irrelevant rules every single session.

**Common bug:** New team members not getting instructions because they were put in user-level (`~/.claude/CLAUDE.md`) instead of project-level.

---

## 3.2 Path-Specific Rules (.claude/rules/)

> "The golden nugget of the three levels."

Create rule files in `.claude/rules/` with YAML frontmatter specifying when to load them:

```yaml
---
paths:
  - "**/*.test.tsx"
  - "terraform/**/*"
---
# These rules only load when editing matching files
```

- Testing rules only appear when writing tests
- API rules only appear when in the API folder
- Keeps CLAUDE.md lean; rules carry the nuance for specific contexts
- Advantage over directory CLAUDE.md: works for files scattered across the codebase (e.g. test files everywhere)

---

## 3.3 Commands vs Skills vs Plan Mode

**Commands** — reusable prompts triggered by `/slash`:
- Team commands → `.claude/commands/` (shared via git)
- Personal commands → `~/.claude/commands/` (yours only)
- Examples: `/review-pr`, `/generate-tests`, `/morning` (calendar + email walkthrough)

**Skills** — a step above commands:
- Has its own file defining what it can do, what tools it's allowed to use
- Runs in its own **separate context** (`context: fork`) — messy exploratory work stays isolated
- Only the summary comes back to the main conversation
- Like sending someone to do research in another room and bringing back just the notes

**Plan Mode vs Direct Execution:**

| Use Plan Mode | Use Direct Execution |
|---|---|
| 45+ files touched | Single-file bug fix with clear stack trace |
| Multiple valid approaches | Adding a simple validation |
| Architecture decisions | Well-understood, clear-scope changes |
| Library migrations | |

- Plan mode: Claude explores and proposes changes *without modifying anything* → review → approve or redirect
- Don't over-plan simple tasks the same way you don't over-engineer them

---

## 3.4 CI/CD Integration

- `-p` / `--print`: non-interactive mode — no prompts, no confirmations, just runs and returns output
- `--output-format json` + `--json-schema`: structured output for machine parsing (auto-post as PR comments)
- Together, these two flags turn Claude Code from a chat tool into an automation component

**Critical: Use a separate review session.** The session that wrote the code is biased toward thinking it's correct — it literally wrote it. A fresh session with no history catches what the first one won't. "Fresh eyes, even AI eyes, catch more."

---

## 3.5 Context Control Commands

| Command | Purpose |
|---|---|
| `/memory` | See exactly what's loaded in memory right now — diagnose weird behavior |
| `/compact` | Summarize conversation history, preserve learned knowledge, reduce clutter |
| `Clear` | Full reset — wipe conversation history, start fresh |
| `Escape` | Stop Claude mid-response to redirect |
| `Double Escape` | Rewind to earlier point in conversation |

---

## Key Mnemonics

- **"Three layers, three purposes"** — user (personal), project (team), path (contextual)
- **"Lean CLAUDE.md, rich rules/"** — global file stays minimal; specifics load only when needed
- **"-p turns Claude into automation"** — combined with `--output-format json`, it's a CI/CD component
- **"Fresh eyes catch more"** — always review code in a separate session

---

*See master-notes.md sections 3.1–3.6 for full detail.*
