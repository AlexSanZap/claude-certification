# API Cheatsheet

Quick-reference for every API pattern, flag, field, and configuration option covered in the exam.

---

## Agentic Loop

```python
while True:
    response = call_claude(messages)
    if response.stop_reason == "end_turn":
        break
    if response.stop_reason == "tool_use":
        tool_results = execute_tools(response)
        messages.append(tool_results)
```

### `stop_reason` Values

| Value | Meaning | Action |
|---|---|---|
| `"tool_use"` | Claude wants to call a tool | Execute tool(s), append result, loop back |
| `"end_turn"` | Claude is finished | Return response to user, exit loop |
| `"max_tokens"` | Hit the token limit | Handle gracefully — response may be incomplete |
| `"stop_sequence"` | Hit a configured stop sequence | Response ended at the delimiter |

> **Never** parse Claude's text for completion signals — `stop_reason` is the only reliable mechanism.

### Tool Result Message Structure

```python
{
    "role": "user",
    "content": [{
        "type": "tool_result",
        "tool_use_id": "<id from tool_use block>",
        "content": "<string output of tool>"
    }]
}
```

---

## `tool_choice`

Controls whether and how Claude selects tools.

```json
{ "type": "auto" }
```
Claude decides. May return plain text instead of calling a tool. Default behavior.

```json
{ "type": "any" }
```
Claude **must** call a tool. Chooses which one. Use when you cannot accept a plain text response.

```json
{ "type": "tool", "name": "extract_data" }
```
Claude **must** call this specific tool. No alternatives. Use to enforce step ordering or guarantee structured output.

### When to Use Each

| Situation | Setting |
|---|---|
| General-purpose, flexible | `"auto"` |
| Must guarantee a tool is called | `"any"` |
| Must call a specific tool (e.g. first step, structured extraction) | forced `{"type": "tool", "name": "X"}` |
| Enforcing ordering (always call A before B) | forced on A, then `"auto"` |

---

## MCP Error Response

Structured error responses enable intelligent coordinator recovery. Always include these fields:

```json
{
    "isError": true,
    "content": [{
        "type": "text",
        "text": "Human-readable description of what went wrong",
        "errorCategory": "transient",
        "isRetryable": true
    }]
}
```

### Error Categories

| Category | Examples | `isRetryable` |
|---|---|---|
| `"transient"` | Timeout, service unavailable | `true` |
| `"validation"` | Invalid input format, missing required field | `false` |
| `"business"` | Policy violation, over limit, wrong state | `false` |
| `"permission"` | Auth failure, insufficient privileges | `false` |

> **Access failure** (`isError: true`) vs **valid empty result** (`isError: false`, empty array) — these are fundamentally different and must not be conflated.

---

## Hooks

Hooks intercept tool calls before or after execution.

### Pre-tool-use Hook (can block)

```json
{
    "type": "pre_tool_use",
    "matcher": "read|grep",
    "command": "node ./hooks/read_hook.js"
}
```

- Receives tool call data as JSON via stdin: `{ "tool_name": "read", "input": { "path": "..." } }`
- Exit code `0` → allow the tool call to proceed
- Exit code `2` → **block** the tool call; stderr output is sent to Claude as feedback

### Post-tool-use Hook (cannot block)

```json
{
    "type": "post_tool_use",
    "matcher": "write|edit",
    "command": "node ./hooks/format_hook.js"
}
```

- Runs after tool execution
- Cannot block — used for normalization, side effects, automated checks

### Hook Configuration Location

`.claude/settings.local.json` (project-level, not committed) or `~/.claude/settings.json` (user-level).

> Always restart Claude Code after changing hook configuration.

---

## Claude Code CLI Flags

| Flag | Purpose | Use case |
|---|---|---|
| `-p` / `--print` | Non-interactive mode, no prompts or confirmations | CI/CD pipelines, automation |
| `--output-format json` | Structured JSON output | Machine parsing, PR comments |
| `--json-schema` | Enforce output against a schema | Validated structured output |
| `--resume <name>` | Resume a named prior session | Continue interrupted work |

### CI/CD Pattern

```bash
claude -p "Review this PR for security issues" \
  --output-format json \
  --json-schema ./schemas/review-output.json
```

> Use `-p` in all automated contexts — without it, Claude may wait for interactive input and hang the pipeline.

---

## Task Tool (Subagent Spawning)

To spawn subagents, the coordinator must have `"Task"` in its `allowedTools`.

### Parallel Execution

Emit **multiple `Task` calls in a single response** — not one per turn:

```python
# Coordinator response content (parallel subagents):
[
    {"type": "tool_use", "name": "Task", "input": {"prompt": "Research topic A..."}},
    {"type": "tool_use", "name": "Task", "input": {"prompt": "Research topic B..."}},
    {"type": "tool_use", "name": "Task", "input": {"prompt": "Research topic C..."}}
]
```

> Sequential `Task` calls (one per turn) = subagents run one after another, not in parallel.

---

## Message Batches API

| Property | Value |
|---|---|
| Cost | 50% cheaper than standard API |
| Processing window | Up to 24 hours |
| Latency SLA | None — no guarantee of when |
| Multi-turn tool calling | **Not supported** |

### Request Structure

```json
{
    "requests": [
        {
            "custom_id": "doc-001",
            "params": {
                "model": "claude-sonnet-4-20250514",
                "max_tokens": 1000,
                "messages": [{"role": "user", "content": "..."}]
            }
        }
    ]
}
```

- `custom_id`: your identifier to match responses back to requests
- On partial failure: re-submit only the failed `custom_id`s, not the entire batch

### Use / Don't Use

| ✅ Use for | ❌ Don't use for |
|---|---|
| Overnight report generation | Pre-merge CI/CD checks |
| Weekly compliance audits | Real-time user responses |
| Nightly test generation | Any blocking workflow |
| Bulk document processing | Multi-turn tool calling |

---

## CLAUDE.md Hierarchy

```
~/.claude/CLAUDE.md                  ← User-level: personal only, NOT version-controlled
<project>/CLAUDE.md                  ← Project-level: shared, commit to git
<project>/.claude/CLAUDE.md          ← Also project-level
<subdir>/CLAUDE.md                   ← Directory-level: applies only in that subdirectory
```

### `@import` Syntax

```markdown
@import ./references/architecture.md
@import ./references/coding-standards.md
```

Keeps CLAUDE.md modular — reference external files rather than embedding everything.

---

## Path-Specific Rules

`.claude/rules/<name>.md` with YAML frontmatter:

```yaml
---
paths:
  - "**/*.test.tsx"
  - "terraform/**/*"
  - "src/api/**/*"
---
# Rules here only load when editing files matching the above patterns
```

---

## Skill Frontmatter

```yaml
---
name: pr-description
description: Writes pull request descriptions. Use when creating a PR or summarizing changes.
allowed-tools: Read, Grep, Glob, Bash
model: sonnet
color: blue
---
```

| Field | Required | Notes |
|---|---|---|
| `name` | ✅ | Lowercase, hyphens only, max 64 chars |
| `description` | ✅ | Max 1,024 chars — used for semantic matching |
| `allowed-tools` | Optional | Restricts tools during skill execution |
| `model` | Optional | `sonnet`, `opus`, `haiku`, or `inherit` |
| `color` | Optional | UI identification only |

### Skill Priority (highest → lowest)

1. Enterprise (managed settings)
2. Personal (`~/.claude/skills/`)
3. Project (`.claude/skills/`)
4. Plugins

---

## Subagent Config Frontmatter

```yaml
---
name: frontend-reviewer
description: "Use this agent when reviewing frontend code for accessibility and security."
tools: Bash, Glob, Grep, Read
model: sonnet
color: purple
skills: accessibility-audit, security-check
---
```

> Subagents do **not** inherit skills automatically — must be listed explicitly in `skills` field.

---

## MCP Server Configuration

### Project-level (`.mcp.json`)

```json
{
    "servers": {
        "github": {
            "command": "npx",
            "args": ["@modelcontextprotocol/server-github"],
            "env": {
                "GITHUB_TOKEN": "${GITHUB_TOKEN}"
            }
        }
    }
}
```

- Version-controlled, shared with team
- Use `${VAR_NAME}` for secrets — never hardcode

### User-level (`~/.claude.json`)

- Personal/experimental servers
- Not shared via version control

---

## Built-in Tool Selection

| Tool | Use for | Not for |
|---|---|---|
| `Grep` | Searching file **contents** (function names, imports, patterns) | Finding files by name |
| `Glob` | Finding files by **name/path pattern** (`**/*.test.tsx`) | Reading file contents |
| `Read` | Loading full file contents | Targeted edits |
| `Write` | Writing entire file | Small targeted changes |
| `Edit` | Targeted modifications with unique anchor text | Non-unique anchors (fall back to Read+Write) |
| `Bash` | Running shell commands | File reading (use Read instead) |

---

## Context Management Commands

| Command | Effect |
|---|---|
| `/memory` | Shows all currently loaded memory files — diagnose config issues |
| `/compact` | Summarizes conversation history, preserves learned knowledge |
| `/clear` | Full reset — wipes entire conversation history |
| `Escape` | Interrupts Claude mid-response |
| `Double Escape` | Rewinds to an earlier point in the conversation |
