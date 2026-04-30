# Claude Architect Practice Quiz

Interactive quiz application for Claude Certified Architect exam preparation.

## Structure

```
03-practice/
├── quiz-app.html              # Main quiz application
├── questions/                 # Source JSON files (version controlled)
│   └── questions-advanced.json
├── questions-js/              # Generated JS modules (gitignored)
│   ├── index.js               # Auto-generated index
│   └── questions-advanced.js  # Generated module
├── convert-questions.sh       # Bash conversion utility
└── README.md                  # This file
```

## Quick Start

**Option 1: From repository root (easiest)**
```bash
cd ..
./quiz.sh          # Linux/Mac/Git Bash
quiz.bat           # Windows Command Prompt
```

**Option 2: From this directory**
1. **Convert questions to JS modules**:
   ```bash
   ./convert-questions.sh
   ```

2. **Open the quiz**:
   Open `quiz-app.html` in any web browser

3. **Select a question set** from the dropdown in the header

## Creating New Question Sets

### Step 1: Create JSON File

Create a new JSON file in the `questions/` folder:

```bash
# Example: questions/questions-basics.json
```

JSON format:
```json
[
    {
        "id": 1,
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
        "explanation": "Detailed explanation..."
    }
]
```

### Step 2: Convert to JavaScript

```bash
# Convert all JSON files
./convert-questions.sh

# Or convert a specific file
./convert-questions.sh questions-basics.json

# Using Node.js (alternative)
node convert-questions.js
```

This generates JavaScript modules in `questions-js/` folder.

### Step 3: Reload Quiz

That's it! The quiz app automatically discovers available question sets from `questions-js/index.js`.

Refresh `quiz-app.html` in your browser - your new question set will appear in the dropdown.

## Domain Classes

Use these `domainClass` values for proper color coding:

| Class | Domain | Color |
|-------|--------|-------|
| `domain-1` | Domain 1: Agentic Architecture | Blue |
| `domain-2` | Domain 2: Tool Design & MCP | Purple |
| `domain-3` | Domain 3: Claude Code Configuration | Green |
| `domain-4` | Domain 4: Prompt Engineering & Structured Output | Orange |
| `domain-5` | Domain 5: Context Management & Reliability | Pink |

## Conversion Utilities

### Bash Script (Recommended)

```bash
# Convert all JSON files in questions/ folder
./convert-questions.sh

# Convert a specific file
./convert-questions.sh questions-advanced.json

# Custom input/output (for advanced use)
./convert-questions.sh path/to/input.json path/to/output.js
```

**Features:**
- Zero dependencies (jq optional for validation)
- Cross-platform (Linux, Mac, Windows via Git Bash)
- Colored terminal output
- Automatic output directory creation

### Node.js Script (Alternative)

```bash
# Convert all JSON files
node convert-questions.js

# Convert a specific file
node convert-questions.js questions-advanced.json

# Custom input/output
node convert-questions.js input.json output.js
```

**Requirements:** Node.js installed

## Features

- ✅ **Multiple question sets** - Switch between different quizzes via dropdown
- ✅ **Auto-discovery** - Question sets are automatically detected from index.js
- ✅ **Dynamic loading** - No page reload needed to change question sets
- ✅ **Instant feedback** - See correct answers and explanations immediately
- ✅ **Progress tracking** - Track score and progress through questions
- ✅ **Domain breakdown** - Results organized by exam domain
- ✅ **Keyboard shortcuts** - 1-4 to select, Enter to submit, Space for next
- ✅ **Responsive design** - Works on mobile and desktop
- ✅ **Offline ready** - No server or internet required
- ✅ **Version control friendly** - Only JSON files are committed to git

## Workflow

### Editing Questions

1. Edit JSON files in `questions/` folder
2. Run `./convert-questions.sh` to regenerate JS modules
3. Refresh browser to see changes

### Adding Question Sets

1. Create new JSON file in `questions/`
2. Run `./convert-questions.sh` (automatically updates index.json)
3. Refresh browser

### Sharing

Commit:
- `questions/*.json` - Source question files
- Utility scripts and HTML

Do NOT commit:
- `questions-js/*` - All generated files (in `.gitignore`)

Recipients run `./convert-questions.sh` to generate JS modules and index from JSON sources.

## Tips

- Keep questions in JSON format - it's your source of truth
- Always run the converter after editing JSON files
- The `questions-js/` folder is gitignored - generate it locally
- Use descriptive names for question set IDs (e.g., `questions-domain1`, `questions-mock-exam`)
- The index.js is automatically generated - no manual updates needed

## Troubleshooting

**"No question sets available"**
- Run `./convert-questions.sh` to generate JS modules
- Check that JSON files exist in `questions/` folder

**Question set won't load**
- Verify the file path in `question-sets.js` is correct
- Check browser console for error messages
- Ensure JSON is valid (use a JSON validator)

**Converter fails**
- Check JSON syntax in your questions file
- Ensure `questions/` and `questions-js/` folders exist
- For bash script: Install `jq` for better validation (optional)
