#!/bin/bash

# Quiz launcher script
# Converts questions and opens the quiz app in your default browser

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRACTICE_DIR="$SCRIPT_DIR/03-practice"
QUIZ_HTML="$PRACTICE_DIR/quiz-app.html"

echo -e "${BLUE}🎯 Claude Architect Practice Quiz${NC}"
echo ""

# Step 1: Convert questions
echo -e "${YELLOW}Converting questions...${NC}"
cd "$PRACTICE_DIR"
./convert-questions.sh
echo ""

# Step 2: Open in browser
echo -e "${GREEN}✅ Questions converted!${NC}"
echo -e "${BLUE}🌐 Opening quiz in browser...${NC}"

# Detect OS and open browser accordingly
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    open "$QUIZ_HTML"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    if command -v xdg-open &> /dev/null; then
        xdg-open "$QUIZ_HTML"
    elif command -v gnome-open &> /dev/null; then
        gnome-open "$QUIZ_HTML"
    else
        echo -e "${YELLOW}⚠️  Could not detect browser opener${NC}"
        echo -e "Please open manually: ${BLUE}$QUIZ_HTML${NC}"
    fi
elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
    # Windows (Git Bash, Cygwin, or native)
    start "$QUIZ_HTML"
else
    echo -e "${YELLOW}⚠️  Unknown OS: $OSTYPE${NC}"
    echo -e "Please open manually: ${BLUE}$QUIZ_HTML${NC}"
fi

echo ""
echo -e "${GREEN}✨ Ready! Good luck with your practice!${NC}"
