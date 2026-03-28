# Intro to Subagents

---

## What Are Subagents?

Subagents are specialized assistants that Claude Code can delegate tasks to. Think of them as focused helpers: each one runs in its own conversation context window, does its work, and returns a summary to the main thread. The intermediate steps — all the file reads, searches, and tool calls — stay isolated and never clutter your main conversation.

### Why Subagents Matter

Every time you chat with Claude Code, you're adding to the main context window. Every tool call, every file read, every search result gets stored there. That space is finite, and once it fills up, Claude starts losing track of earlier parts of the conversation.

Subagents solve this by spinning up a separate context window. The subagent receives two things:

1. A custom **system prompt** from your configuration file that defines the subagent's role and behavior
2. A **task description** written by the parent agent based on what you asked for

The subagent then works on its own — reads files, runs searches, edits code, whatever it needs to do. When it's done, only a summary comes back to your main conversation. The entire subagent conversation is then discarded.

This means your main context stays clean. You get the answer without all the noise of the journey it took to find it. The tradeoff is that you lose visibility into how the subagent reached its conclusions.

### A Practical Example

Say you're exploring an unfamiliar codebase and you want to know which service handles refunds. Without a subagent, Claude might read 15 files, run several searches, and trace through multiple function calls — all of which fills your context window even though you only needed one fact.

With a subagent, the Explore subagent spins up, does all that digging in its own context, and hands back a focused answer. Your main context window only records the question and the summary, not the 15 files read along the way.

---

## Built-in Subagents

Claude Code ships with several built-in subagents you can use right away:

| Subagent | Purpose |
|---|---|
| **General purpose** | Multi-step tasks that require both exploration and action |
| **Explore** | Fast searching and navigation of codebases |
| **Plan** | Research and analysis of a codebase before presenting a plan (used in plan mode) |

---

## Creating a Custom Subagent

The easiest way to create a subagent is with the `/agents` slash command. This opens the main interface for managing subagents. Select **Create new agent**.

**Step 1 — Choose scope:**
- **Project-level** — available only in the current project
- **User-level** — shared across all projects on your machine

**Step 2 — Generate or write the config:**
The recommended approach is to let Claude generate it. Describe what you want the subagent to do and Claude will produce a name, description, and system prompt.

**Step 3 — Customize tools:**

| Tool category | Examples |
|---|---|
| Read-only tools | Glob, Grep, Read |
| Edit tools | Edit, Write |
| Execution tools | Bash |
| MCP tools | Connected MCP servers |
| Other tools | WebFetch, WebSearch |

> Think about what your subagent actually needs. A code reviewer probably doesn't need edit tools — it should read and analyze code, not change it.

**Step 4 — Choose a model:**
- `haiku` — fast, lightweight tasks
- `sonnet` — good middle ground
- `opus` — complex analysis
- `inherit` — uses whatever model the main conversation is running

**Step 5 — Pick a color** (shown in the UI so you can tell which subagent is active).

---

## The Config File

Subagent configs are saved at `.claude/agents/your-agent-name.md`. Structure:

```markdown
---
name: code-quality-reviewer
description: Use this agent when you need to review recently written or modified code for quality, security, and best practice compliance.
tools: Bash, Glob, Grep, Read, WebFetch, WebSearch
model: sonnet
color: purple
---

You are an expert code reviewer specializing in quality assurance, security best practices, and
adherence to project standards. Your role is to thoroughly examine recently written or modified code
and identify issues that could impact reliability, security, maintainability, or performance.
```

### Field Reference

| Field | Purpose |
|---|---|
| `name` | Unique identifier; reference with `@agent code-quality-reviewer` |
| `description` | Controls when Claude delegates to this agent (must be a single line) |
| `tools` | Comma-separated list of allowed tools |
| `model` | `sonnet`, `opus`, `haiku`, or `inherit` |
| `color` | UI color for identification |

The body below the frontmatter is the **system prompt** — the subagent's instructions, behavior, and output format.

### Making Claude Delegate Automatically

Include the word `"proactively"` in the description field:

```
description: Proactively suggest running this agent after major code changes...
```

You can also add example conversations to the description to help Claude understand specific trigger scenarios. The more concrete the examples, the better Claude gets at knowing when to delegate.

---

## Designing Effective Subagents

A poorly configured subagent will wander, run too long, or produce output the main agent can't use. Four patterns fix this.

### 1. Write Descriptions That Shape Input Prompts

When the main agent launches a subagent, it uses the description as guidance for writing the subagent's input prompt. A vague description produces a vague prompt; a specific description steers the input.

**Generic description result:**
> "use get diff to find the current changes"

**Specific description result** (after adding "You must tell the agent precisely which files you want it to review"):
> Lists the actual files to review with specific diff context

This works across any subagent type — for example, adding "return sources that can be cited" to a web search subagent's description causes the main agent to include that in the delegated task.

### 2. Define an Output Format

The single most important improvement you can make. A structured output format does two things:

- Creates natural stopping points — the subagent knows it's done when every section is filled
- Prevents the subagent from running too long — without a defined output, subagents struggle to know when enough is enough

**Example output format for a code review subagent:**

```
Provide your review in a structured format:

1. Summary: Brief overview of what you reviewed and overall assessment
2. Critical Issues: Security vulnerabilities, data integrity risks, or logic errors that must be fixed immediately
3. Major Issues: Quality problems, architecture misalignment, or significant performance concerns
4. Minor Issues: Style inconsistencies, documentation gaps, or minor optimizations
5. Recommendations: Suggestions for improvement, refactoring opportunities, or best practices to apply
6. Approval Status: Clear statement of whether the code is ready to merge/deploy or requires changes
7. Obstacles Encountered: Setup issues, workarounds discovered, commands that needed special flags, dependencies that caused problems
```

### 3. Report Obstacles

When a subagent discovers a workaround — like solving a dependency issue or finding that a command needs special flags — those details must appear in the summary. If they don't, the main thread has to rediscover the same solutions, wasting time and tokens.

Always include an **"Obstacles Encountered"** section in your output format to surface:
- Setup issues or environment quirks
- Workarounds discovered during the task
- Commands that needed special flags or configuration
- Dependencies or imports that caused problems

### 4. Limit Tool Access

Only give a subagent the tools it actually needs. This prevents unintended side effects and makes each subagent's role clearer.

| Subagent type | Recommended tools |
|---|---|
| Research / read-only | Glob, Grep, Read |
| Code reviewer | Bash (for `git diff`) + Glob, Grep, Read — no Edit/Write |
| Styling / code modification | Edit, Write (plus whatever else it needs) |

---

## When to Use Subagents (and When Not To)

The decision rule is simple: **does the intermediate work matter?**

- **No** — you just need the final result → delegate to a subagent
- **Yes** — you need to see and react to what's happening along the way → keep it in your main thread

### ✅ Good Use Cases

**Research and exploration**
Investigating how authentication works in an unfamiliar codebase. Your main thread needs to know where the JWT is validated, not every file that was searched. The subagent explores, your main thread gets:
> `JWT validation happens in middleware/auth.js line 42, called from the Express router in routes/api.js`

**Code reviews**
Claude reviews code more effectively when the code is presented as authored by someone else. If you built a feature in your main thread, asking that same thread to review it produces weak feedback — Claude was involved in creating it. A reviewer subagent sees changes in a separate context via `git diff`, with no history of how the code was written.

**Custom system prompts**
Claude Code's default system prompt emphasizes concise, code-focused responses. A subagent can have completely different instructions:
- **Copywriting subagent** — tone, audience, voice, and structure instructions suited for landing pages or email campaigns
- **Styling subagent** — pointed at your design system files so it knows color variables, spacing conventions, and component patterns before it starts writing CSS

### ❌ Anti-Patterns to Avoid

**"Expert" persona subagents**
Subagents claiming `"you are a Python expert"` or `"you are a Kubernetes specialist"` add no value. Claude already has that knowledge. There's nothing an "expert" subagent can do that your main thread can't do directly.

**Sequential pipelines where steps depend on each other**
A three-agent flow (reproduce bug → debug → fix) fails when each step depends on discoveries from the previous step, because information gets lost in the handoffs. Sequential pipelines only work when tasks are truly independent.

**Test runner subagents**
When tests fail, you need the full output to diagnose issues. A subagent that returns "tests failed" forces you to create additional debug scripts to get details that would have been visible in direct output. Test runner subagents consistently perform worse than running tests directly.
