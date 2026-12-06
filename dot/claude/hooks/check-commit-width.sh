#!/usr/bin/env bash
# PreToolUse hook for Bash: block git commit and gh pr commands whose message
# body has a line wider than WRAP_WIDTH, so Claude rewraps it.
set -u

WRAP_WIDTH=${WRAP_WIDTH:-80}

command -v jq >/dev/null 2>&1 || exit 0

cmd=$(jq -r '.tool_input.command // empty')
printf '%s\n' "$cmd" | grep -Eq 'git +commit|gh +pr +(create|edit)' || exit 0

long=$(printf '%s\n' "$cmd" \
  | grep -Ev 'git +commit|gh +pr +(create|edit)|https?://' \
  | awk -v w="$WRAP_WIDTH" 'length($0) > w' | head -3)
[ -z "$long" ] && exit 0

echo "Message lines must be at most $WRAP_WIDTH columns. Rewrap these and retry:" >&2
printf '%s\n' "$long" >&2
exit 2
