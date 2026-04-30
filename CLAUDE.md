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

The practice quiz app (`03-practice/quiz-app.html`) is an interactive quiz system with multiple question sets.

### How to use

**ALWAYS use the automated launcher script:**

```bash
./quiz.sh  # Run from repo root - automatically converts questions and opens browser
```

The `quiz.sh` script handles both question conversion and opening the quiz app. **DO NOT manually run `convert-questions.sh` or open `quiz-app.html` directly** — the script does both steps for you.

**For playwright testing only:**

When improving the quiz app and you need to use the playwright mcp server, start an HTTP server:

```bash
cd 03-practice && python -m http.server 8000
```

Then access at `http://localhost:8000/quiz-app.html`

### Available question sets

The quiz app dynamically loads question sets from `03-practice/questions-js/`:

- **Practice Questions Set** — 25 foundational questions covering all domains
- **Advanced Set** — 23 advanced scenario-based questions
- **Test Questions Set** — 5 questions for quick testing (1 per domain)

Switch between sets using the dropdown in the quiz header. The app automatically updates the question count and resets progress.

### Adding new question sets

1. Create a JSON file in `03-practice/questions/` (e.g., `my-questions.json`)
2. Use this format:

```json
[
  {
    "id": "unique-id",
    "domain": "Domain 1: Agentic Architecture",
    "domainClass": "domain-1",
    "question": "Your question text here?",
    "options": {
      "A": "First option",
      "B": "Second option",
      "C": "Third option",
      "D": "Fourth option"
    },
    "correctAnswer": "B",
    "explanation": "Detailed explanation of why B is correct and why other options are wrong."
  }
]
```

3. Run the quiz launcher (from repo root):

```bash
./quiz.sh
```

This automatically converts all questions to JavaScript, generates the index, and opens the quiz app. The new set will appear in the dropdown automatically.

### Generating questions with the skill

This repo includes an `exam-question-generator` skill (`.claude/skills/exam-question-generator/`) that can automatically generate targeted practice questions based on exam topics.

**Usage examples:**
- "Generate 10 questions on Claude Code configuration"
- "I'm weak on Agent SDK hooks, create some advanced questions"
- "Make 5 foundational questions about Domain 2"

The skill will:
1. Ask for topic, difficulty level, and quantity
2. Research the topic from master-notes.md and domain files
3. Generate exam-realistic questions with proper formatting
4. Save to `03-practice/questions/` with a descriptive filename
5. Provide instructions for converting and using the questions

### Domain classes

Use these `domainClass` values for proper styling:
- `domain-1` — Domain 1: Agentic Architecture (blue)
- `domain-2` — Domain 2: Tool Design & MCP (purple)
- `domain-3` — Domain 3: Claude Code Configuration (green)
- `domain-4` — Domain 4: Prompt Engineering (orange)
- `domain-5` — Domain 5: Context Management (pink)

### Technical notes

- Question files use `var questionsData` (not `const`) to allow switching between sets without reload errors
- The app tracks score, displays instant feedback, and provides domain-level performance breakdown
- Keyboard shortcuts: 1-4 to select answers, Enter to submit, Space for next question

## How to assist

- **Treat questions as exam scenarios** — help reason through trade-offs, design decisions, and best practices
- **Always reference domain sections** from master-notes.md when answering (e.g., "This relates to Domain 1.3 on subagent invocation")
- **Focus on exam-relevant patterns** — highlight common traps, anti-patterns, and correct approaches
- **Use exam-style reasoning** — compare options, explain why one approach is better than alternatives
- **Point to specific line numbers** in master-notes.md using `master-notes.md:line` format for easy navigation