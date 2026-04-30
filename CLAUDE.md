# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository purpose

This is a study notes repository for the **Claude Certified Architect – Foundations** exam preparation. It is NOT a software project — there is no code to build, test, or run.

## Structure

```
master-notes.md           ← Primary comprehensive study reference (START HERE)
exam-readiness.md        ← Exam readiness tracker with domain coverage
00-exam-guide/           ← Exam guide PDF and assets
01-domains/              ← Individual domain notes (5 domains)
02-courses/              ← Course-specific notes (4 courses)
03-practice/             ← Practice questions and flashcards
04-references/           ← API cheatsheet and glossary
```

## Exam domains (from master-notes.md)

1. **Agentic Architecture & Orchestration (27%)** — agentic loops, multi-agent coordination, task decomposition, Agent SDK hooks
2. **Tool Design & MCP Integration (18%)** — tool descriptions, MCP error handling, tool_choice, server configuration
3. **Claude Code Configuration & Workflows (20%)** — CLAUDE.md hierarchy, slash commands, plan mode, CI/CD integration
4. **Prompt Engineering & Structured Output (20%)** — explicit criteria, few-shot prompting, structured output via tool_use, validation
5. **Context Management & Reliability (15%)** — preserving critical info, escalation patterns, error propagation, human review workflows

## Practice quiz app

The practice quiz app (`03-practice/quiz-app.html`) requires an HTTP server to work properly due to JavaScript module loading:

```bash
cd 03-practice && python -m http.server 8000
```

Then access at `http://localhost:8000/quiz-app.html`

## How to assist

- **Treat questions as exam scenarios** — help reason through trade-offs, design decisions, and best practices
- **Always reference domain sections** from master-notes.md when answering (e.g., "This relates to Domain 1.3 on subagent invocation")
- **Focus on exam-relevant patterns** — highlight common traps, anti-patterns, and correct approaches
- **Use exam-style reasoning** — compare options, explain why one approach is better than alternatives
- **Point to specific line numbers** in master-notes.md using `master-notes.md:line` format for easy navigation