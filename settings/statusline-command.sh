#!/bin/sh
input=$(cat)

MODEL=$(echo "$input" | jq -r '.model.display_name')
EFFORT=$(echo "$input" | jq -r '.effort.level // empty')
DIR=$(echo "$input" | jq -r '.workspace.current_dir')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
TOTAL=$(echo "$input" | jq -r '.context_window.context_window_size // 0')
INPUT_TOKENS=$(echo "$input" | jq -r '.context_window.current_usage.input_tokens // 0')
FIVE_H=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty | 100 - . | floor')
WEEK=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty | 100 - . | floor')

TOTAL_K=$(echo "$TOTAL" | awk '{printf "%.0fk", $1/1000}')
INPUT_K=$(echo "$INPUT_TOKENS" | awk '{printf "%.1fk", $1/1000}')
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)

line1="📁 ${DIR##*/}"
if [ -n "$BRANCH" ]; then
  line1="$line1 | 🌿 $BRANCH"
fi
echo "$line1"

echo "model: ${MODEL}${EFFORT:+ ($EFFORT)} | context: ${PCT}% | 5h left: ${FIVE_H:-–}% | week left: ${WEEK:-–}%"
