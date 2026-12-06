#!/usr/bin/env bash
# PostToolUse hook: hard-wrap markdown and text files that Claude wrote,
# using the same logic as the nvim save hook (dot/nvim/lua/wrap).
set -u

WRAP_WIDTH=${WRAP_WIDTH:-80}

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
export NVIM_CONFIG_DIR="$here/../../nvim"

command -v nvim >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty')
[ -n "$file" ] && [ -f "$file" ] || exit 0

case "$file" in
  *.md | *.markdown | *.txt) ;;
  *) exit 0 ;;
esac

nvim --headless -u NONE -i NONE -n -l "$here/wrap-file.lua" "$file" "$WRAP_WIDTH" \
  >/dev/null 2>&1 || true
exit 0
