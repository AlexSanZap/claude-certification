# Domain 2: Tool Design & MCP Integration (18%)

---

## 2.1 Tool Descriptions Are Everything

> "The description of the tool is really the interface of tooling."

Tool descriptions are the **primary mechanism Claude uses to select tools.** Vague or overlapping descriptions are the #1 reason agents call the wrong tool.

**Common failure:** Two tools with similar descriptions like `get_customer` ("retrieves customer information") and `lookup_order` ("retrieves order information") → Claude guesses, misroutes, and may silently fix it by trying multiple tools — wasting tokens without you noticing.

**Fix:** Be explicit about when NOT to use a tool, not just when to use it:
- `get_customer`: use when you need customer ID and profile data. **Do NOT use when you have an order number.**
- `lookup_order`: use when you have an order number and need shipping status. **Do NOT use for customer profile data.**

**Hidden cost of misrouting:** You may see the correct final result but Claude tried the wrong tool 3–4 times first. Token efficiency matters at scale.

---

## 2.2 Tool Overload Problem

> "Giving an agent 18 tools is like hiring a new employee and giving them access to every single system from day one."

- More than 4–5 tools per agent significantly degrades tool selection reliability
- Each agent should only have tools relevant to its specific role
- Constraint = precision. Less choice → better decisions.

---

## 2.3 tool_choice: auto / any / forced

| Setting | Behavior | Use when |
|---|---|---|
| `"auto"` | Claude decides whether to use a tool or return text | General-purpose, flexible |
| `"any"` | Claude MUST call a tool, chooses which | Must guarantee tool use (not just text response) |
| `{"type": "tool", "name": "X"}` | Claude MUST call tool X specifically | Enforce step ordering, guaranteed structure |

**Pattern:** Force the first tool call to guarantee a consistent starting point, then let Claude run autonomously from there. Put guardrails on the first move, then release the leash.

---

## 2.4 MCP Server Scoping

| Scope | File | Use for |
|---|---|---|
| Project (shared) | `.mcp.json` in repo root | Team tooling, version-controlled |
| User (personal) | `~/.claude.json` | Personal/experimental tools |

- Environment variables in `.mcp.json` use `${VAR_NAME}` syntax — never commit secrets directly
- Prefer official community/vendor MCP servers (Salesforce, GitHub, etc.) over custom-built
- Build custom MCP only when you absolutely need team-specific workflows
- An MCP server is just a function — if you only need different ordering, you might not need a custom one

---

## 2.5 Structured MCP Error Responses

| Error Category | Examples | Retryable? |
|---|---|---|
| Transient | Timeout, service unavailable | Yes |
| Validation | Invalid input format | No |
| Business | Policy violation, over limit | No |
| Permission | Auth failure | No |

- Return `errorCategory` + `isRetryable` boolean + human-readable description
- Generic errors ("Operation failed") prevent intelligent recovery
- Distinguish: **access failure** (needs retry decision) vs **valid empty result** (successful query, no matches — very different!)

---

## 2.6 Built-in Tool Selection Guide

| Tool | Use for |
|---|---|
| `Grep` | Search file *contents* (function names, imports, error strings) |
| `Glob` | Find files by *name/path pattern* (e.g. `**/*.test.tsx`) |
| `Read` | Load full file contents |
| `Write` | Write full file |
| `Edit` | Targeted modifications with unique anchor text |

- When `Edit` fails due to non-unique anchor → fall back to `Read` + `Write`

---

## Key Mnemonics

- **"Fix the description, fix the routing"** — tool descriptions are the highest-leverage improvement you can make
- **"4–5 tools max"** — constraint creates precision
- **"Any = must call a tool; forced = must call THIS tool"**
- **"Access failure ≠ empty result"** — one needs a retry decision; the other is a success

---

*See master-notes.md sections 2.1–2.5 for full detail.*
