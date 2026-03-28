# Intro to Agent Skills

---

## What Are Skills?

Skills are reusable markdown files that teach Claude Code how to handle specific tasks automatically. Instead of repeating instructions every time you ask Claude to review a PR or write a commit message, you write a skill once and Claude applies it whenever the task comes up.

Each skill lives in a `SKILL.md` file with a `name` and `description` in its YAML frontmatter. Claude uses the description to match skills to requests — when you ask it to do something, it compares your request against available skill descriptions and activates the ones that match.

> **Rule of thumb:** If you find yourself explaining the same thing to Claude repeatedly, that's a skill waiting to be written.

### Skills vs. CLAUDE.md vs. Slash Commands

| Feature | When it loads | How it activates |
|---|---|---|
| **CLAUDE.md** | Every conversation, always | Automatic — always in context |
| **Skills** | On demand, only when matched | Automatic — when Claude recognizes the situation |
| **Slash commands** | On demand | Manual — you must explicitly type them |

Skills are unique because they're **automatic and task-specific**. Claude only loads the name and description initially, so they don't fill up your context window. Your PR review checklist doesn't need to be in context when you're debugging — it loads when you actually ask for a review.

---

## Where Skills Live

| Scope | Location | Shared? |
|---|---|---|
| Personal | `~/.claude/skills/` (Windows: `C:/Users/<user>/.claude/skills/`) | No — follows you across all projects |
| Project | `.claude/skills/` inside the repo root | Yes — committed to version control, available to anyone who clones |

---

## Creating a Skill

### Step 1 — Create the directory

The directory name should match your skill name:

```bash
mkdir -p ~/.claude/skills/pr-description
```

### Step 2 — Create SKILL.md

```markdown
---
name: pr-description
description: Writes pull request descriptions. Use when creating a PR, writing a PR, or when the user asks to summarize changes for a pull request.
---

When writing a PR description:

1. Run `git diff main...HEAD` to see all changes on this branch
2. Write a description following this format:

## What
One sentence explaining what this PR does.

## Why
Brief context on why this change is needed.

## Changes
- Bullet points of specific changes made
- Group related changes together
- Mention any files deleted or renamed
```

The `name` identifies the skill. The `description` tells Claude when to use it. Everything after the second `---` is the instructions Claude follows when the skill is activated.

### Step 3 — Restart Claude Code

Skills load at startup. Always restart after creating or editing a skill. You can verify it's available by asking Claude "what skills are available?"

---

## How Skill Matching Works

1. At startup, Claude scans all skill locations and loads **only the name and description** — not the full content
2. When you send a request, Claude compares it against all available descriptions using **semantic matching** (intent, not just keywords)
3. When a match is found, Claude asks you to confirm loading the skill
4. After confirmation, Claude reads the full `SKILL.md` and follows its instructions

---

## Skill Priority (when names conflict)

From highest to lowest:

1. **Enterprise** — managed settings, always wins
2. **Personal** — `~/.claude/skills/`
3. **Project** — `.claude/skills/` in the repo
4. **Plugins** — installed plugins, lowest priority

> To avoid conflicts, use descriptive names. Instead of `"review"`, use `"frontend-review"` or `"backend-security-review"`.

---

## Metadata Fields

| Field | Required | Notes |
|---|---|---|
| `name` | ✅ | Lowercase, numbers, hyphens only. Max 64 characters. Must match directory name. |
| `description` | ✅ | Max 1,024 characters. Most important field — used for matching. |
| `allowed-tools` | Optional | Restricts which tools Claude can use when skill is active. |
| `model` | Optional | Specifies which Claude model to use (`sonnet`, `opus`, `haiku`). |

### Writing Effective Descriptions

A good description answers two questions:
- **What does the skill do?**
- **When should Claude use it?**

Be explicit. Include keywords that match how you actually phrase your requests. If a skill isn't triggering when expected, the description is almost always the cause — add more trigger phrases.

---

## Advanced Configuration

### Restricting Tool Access with `allowed-tools`

Useful for read-only, security-sensitive, or guardrailed workflows:

```markdown
---
name: codebase-onboarding
description: Helps new developers understand how the system works.
allowed-tools: Read, Grep, Glob, Bash
model: sonnet
---
```

When `allowed-tools` is set, Claude can only use those tools without asking permission while the skill is active. If omitted, the skill doesn't restrict anything — Claude uses its normal permission model.

### Progressive Disclosure (Multi-File Skills)

Skills share Claude's context window. Cramming everything into one large file wastes tokens and is hard to maintain. Keep `SKILL.md` focused and link to supporting files that Claude reads only when needed.

**Recommended directory structure:**

```
.claude/skills/my-skill/
├── SKILL.md          ← essential instructions only (keep under 500 lines)
├── references/       ← detailed docs Claude reads on demand
├── scripts/          ← executable scripts
└── assets/           ← images, templates, data files
```

In `SKILL.md`, reference supporting files with explicit load conditions:

```markdown
For system design questions, read references/architecture-guide.md.
For component placement questions, skip that file entirely.
```

Claude loads `architecture-guide.md` only when someone asks about system design — not for every request.

### Scripts

Scripts in your skill directory can run without loading their contents into context. Only the output consumes tokens. In `SKILL.md`, instruct Claude to **run** the script, not read it. Useful for environment validation, data transformations, and operations that are more reliable as tested code than generated code.

---

## Skills vs. Other Claude Code Features

| Feature | Activation | Best for |
|---|---|---|
| **CLAUDE.md** | Always loaded | Project-wide standards, always-on constraints, framework preferences |
| **Skills** | Request-driven (semantic match) | Task-specific expertise, knowledge relevant only sometimes |
| **Subagents** | Explicit delegation | Isolated execution contexts, different tool access, delegated work |
| **Hooks** | Event-driven (file save, tool call) | Automated side effects, validation before tool calls, linting on save |
| **MCP servers** | Always available | External tools and integrations |

**Skills vs. Subagents — key distinction:**
- Skills **add knowledge to your current conversation** — the instructions join the existing context
- Subagents **run in a separate context** — they receive a task, work independently, and return results

A typical setup uses all of these together rather than forcing everything into one approach.

---

## Sharing Skills

### Method 1 — Repository commit (simplest)

Commit skills to `.claude/skills/` in your repo. Anyone who clones gets them automatically. Push updates → team gets them on next pull. Best for team coding standards, project-specific workflows, and skills that reference your codebase structure.

### Method 2 — Plugins

Create a plugin project with a `skills/` directory following the `.claude/` structure. Distribute to a marketplace so others can install it. Best for skills that aren't project-specific and are useful to a broader community.

### Method 3 — Enterprise managed settings (highest priority)

Administrators deploy skills organization-wide via managed settings. Enterprise skills override all other skill levels with the same name. Supports `strictKnownMarketplaces` to control approved plugin sources:

```json
"strictKnownMarketplaces": [
  { "source": "github", "repo": "acme-corp/approved-plugins" },
  { "source": "npm", "package": "@acme-corp/compliance-plugins" }
]
```

Best for mandatory standards, security requirements, and compliance workflows that must be consistent across the entire organization.

---

## Skills + Subagents

> **Important gotcha:** Subagents don't automatically see your skills. When you delegate a task to a subagent, it starts with a fresh, clean context.

Additional rules:
- **Built-in agents** (Explorer, Plan, Verify) **cannot access skills at all**
- **Custom subagents** can use skills, but only when explicitly listed in their frontmatter `skills` field
- Skills load when the subagent starts, not on demand like in the main conversation

**Custom subagent frontmatter with skills:**

```markdown
---
name: frontend-security-accessibility-reviewer
description: "Use this agent when you need to review frontend code for accessibility..."
tools: Bash, Glob, Grep, Read, WebFetch, WebSearch
model: sonnet
color: blue
skills: accessibility-audit, performance-check
---
```

The referenced skills must exist in `.claude/skills/`. Use the `/agents` command in Claude Code to create subagents interactively.

**Best use cases for this pattern:**
- Isolated task delegation with specific expertise
- Different subagents needing different skill sets (frontend reviewer vs. backend reviewer)
- Enforcing standards in delegated work without relying on prompts

---

## Troubleshooting

**Always start here:** Run the agent skills validator tool — it catches structural problems before you spend time debugging anything else.

### Quick Checklist

| Symptom | Cause | Fix |
|---|---|---|
| Skill doesn't trigger | Description too vague | Add trigger phrases that match how you actually phrase requests; test variations |
| Skill doesn't load | Wrong path or filename | `SKILL.md` must be inside a named directory (not at the skills root); filename must be exactly `SKILL.md` (all caps) |
| Wrong skill gets used | Descriptions too similar | Make descriptions more distinct and specific |
| Personal skill ignored | Higher-priority skill has same name | Rename your skill to something more specific |
| Plugin skills missing | Cache or structure issue | Clear cache, restart Claude Code, reinstall; run validator |
| Runtime errors | Dependencies, permissions, paths | Install missing packages; run `chmod +x` on scripts; use forward slashes everywhere (including Windows) |

**Useful debug command:** `claude --debug` — shows loading errors with your skill name if something went wrong at startup.
