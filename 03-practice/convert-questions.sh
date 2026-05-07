#!/bin/bash

# Utility to convert JSON question files to JavaScript modules
#
# Usage:
#   ./convert-questions.sh                           # Convert all files in questions/
#   ./convert-questions.sh questions-advanced.json   # Convert specific file
#   ./convert-questions.sh input.json output.js      # Custom input/output
#
# Input files are read from questions/ folder
# Output files are generated in questions-js/ folder

set -e

# Create output directory if it doesn't exist
mkdir -p questions-js

# Parse arguments
if [ $# -eq 0 ]; then
    # No arguments - convert all JSON files in questions/ folder
    INPUT_FILES=(questions/*.json)
    CONVERT_ALL=true
elif [ $# -eq 1 ]; then
    # Single argument - input file
    INPUT_FILE="questions/$1"
    OUTPUT_FILE="questions-js/${1%.json}.js"
    CONVERT_ALL=false
else
    # Two arguments - custom input/output
    INPUT_FILE="$1"
    OUTPUT_FILE="$2"
    CONVERT_ALL=false
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to convert a single file
convert_file() {
    local INPUT_FILE="$1"
    local OUTPUT_FILE="$2"

    # Check if input file exists
    if [ ! -f "$INPUT_FILE" ]; then
        echo -e "${RED}❌ Error: Input file \"$INPUT_FILE\" not found${NC}"
        return 1
    fi

    # Check if jq is available
    if ! command -v jq &> /dev/null; then
        USE_JQ=false
    else
        USE_JQ=true
    fi

    echo -e "${BLUE}📖 Reading $(basename "$INPUT_FILE")...${NC}"

    # Validate JSON if jq is available
    if [ "$USE_JQ" = true ]; then
        if ! jq empty "$INPUT_FILE" 2>/dev/null; then
            echo -e "${RED}❌ Error: Invalid JSON in $INPUT_FILE${NC}"
            return 1
        fi

        # Count questions
        QUESTION_COUNT=$(jq 'length' "$INPUT_FILE")
        echo -e "${GREEN}✅ Loaded $QUESTION_COUNT questions${NC}"
    fi

    # Extract set name from filename
    # e.g., "questions-advanced.json" -> "Advanced Set"
    SET_NAME=$(basename "$INPUT_FILE" .json | sed 's/questions-//' | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) tolower(substr($i,2));}1')
    SET_NAME="$SET_NAME Set"

    # Generate JavaScript module
    cat > "$OUTPUT_FILE" << 'EOF_HEADER'
// Questions data for Claude Architect Practice Quiz -
EOF_HEADER

    # Add the set name on the same line
    sed -i'' -e "s/Quiz - $/Quiz - $SET_NAME/" "$OUTPUT_FILE"

    # Add source file comment
    echo "// Generated from $(basename "$INPUT_FILE")" >> "$OUTPUT_FILE"

    # Add the data variable (use var to allow redeclaration when switching sets)
    echo "var questionsData = " >> "$OUTPUT_FILE"

    # Pretty print JSON with proper indentation
    if [ "$USE_JQ" = true ]; then
        jq '.' "$INPUT_FILE" >> "$OUTPUT_FILE"
    else
        cat "$INPUT_FILE" >> "$OUTPUT_FILE"
    fi

    # Add semicolon at the end
    echo ";" >> "$OUTPUT_FILE"

    echo -e "${GREEN}✅ Converted to $(basename "$OUTPUT_FILE")${NC}"
    return 0
}

# Main execution
if [ "$CONVERT_ALL" = true ]; then
    # Convert all JSON files
    if [ ${#INPUT_FILES[@]} -eq 0 ] || [ ! -e "${INPUT_FILES[0]}" ]; then
        echo -e "${RED}❌ Error: No JSON files found in questions/ folder${NC}"
        exit 1
    fi

    echo -e "${YELLOW}Converting all question files...${NC}"
    echo ""

    TOTAL=0
    JS_FILES=()
    for json_file in "${INPUT_FILES[@]}"; do
        if [ -f "$json_file" ]; then
            filename=$(basename "$json_file")
            output_file="questions-js/${filename%.json}.js"
            convert_file "$json_file" "$output_file"
            JS_FILES+=("$(basename "$output_file")")
            echo ""
            TOTAL=$((TOTAL + 1))
        fi
    done

    # Generate index.js (JavaScript module for question sets)
    echo -e "${BLUE}📝 Generating index.js...${NC}"
    echo "// Auto-generated index of available question sets" > "questions-js/index.js"
    echo "const questionSetIndex = [" >> "questions-js/index.js"
    for i in "${!JS_FILES[@]}"; do
        if [ $i -eq $((${#JS_FILES[@]} - 1)) ]; then
            echo "    \"${JS_FILES[$i]}\"" >> "questions-js/index.js"
        else
            echo "    \"${JS_FILES[$i]}\"," >> "questions-js/index.js"
        fi
    done
    echo "];" >> "questions-js/index.js"

    echo -e "${GREEN}✅ Converted $TOTAL file(s)${NC}"
    echo -e "${YELLOW}📝 Question sets available in questions-js/ folder${NC}"
else
    # Convert single file
    convert_file "$INPUT_FILE" "$OUTPUT_FILE"
    echo ""
    echo -e "${YELLOW}📝 To use this question set, select it in the quiz UI${NC}"
fi
