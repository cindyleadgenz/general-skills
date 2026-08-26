#!/bin/bash
# inject-context.sh
# Injects today's date and recent memory into Claude's context at session start.
# Hook this up in Claude Code settings as a UserPromptSubmit hook.
#
# Setup in ~/.claude/settings.json:
# {
#   "hooks": {
#     "UserPromptSubmit": [
#       { "command": "bash /path/to/inject-context.sh" }
#     ]
#   }
# }

AGENT_DIR="$(dirname "$0")/.."
TODAY=$(TZ="Asia/Kuala_Lumpur" date "+%Y-%m-%d（%A）")  # Change timezone as needed

echo "[Auto Context]"
echo "Today: $TODAY"

# Optionally inject latest journal entry
LATEST_JOURNAL=$(ls "$AGENT_DIR/daily/"*.md 2>/dev/null | sort | tail -1)
if [ -n "$LATEST_JOURNAL" ]; then
  echo "Latest journal: $(basename $LATEST_JOURNAL)"
fi

echo "[End Context]"
