#!/usr/bin/env bash
# Merge the context7 MCP server into ~/.claude.json (user scope).
#
# Only .mcpServers.context7 is touched. If a sops file is given, its API key
# is decrypted and written as an Authorization header. The decrypt runs only
# when the encrypted file changed, so a YubiKey touch is needed once per
# secret change, not on every activation.
#
# Usage: sync-context7.sh [SOPS_FILE]
# Env:   SOPS_KEY (default context7_api_key), SOPS_AGE_KEY_FILE (identity),
#        CLAUDE_JSON (default ~/.claude.json), CONTEXT7_URL
set -u

sops_file=${1:-}
sops_key=${SOPS_KEY:-context7_api_key}
claude_json=${CLAUDE_JSON:-$HOME/.claude.json}
url=${CONTEXT7_URL:-https://mcp.context7.com/mcp}
state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/claude-mcp
state_file=$state_dir/context7.sha

warn() { echo "sync-context7: $*" >&2; }

command -v jq >/dev/null 2>&1 || { warn "jq not found, skipping"; exit 0; }

[ -s "$claude_json" ] || echo '{}' > "$claude_json"
jq -e . "$claude_json" >/dev/null 2>&1 || {
  warn "$claude_json is not valid JSON, skipping"
  exit 0
}

# write_entry [KEY]: set .mcpServers.context7, with an auth header if KEY given
write_entry() {
  local merged tmp
  merged=$(KEY=${1:-} URL=$url jq '
    .mcpServers.context7 = (
      { type: "http", url: $ENV.URL }
      + (if $ENV.KEY != "" then { headers: { Authorization: ("Bearer " + $ENV.KEY) } } else {} end)
    )' "$claude_json") || return 1
  [ "$merged" != "$(jq . "$claude_json")" ] || return 0
  tmp=$(mktemp "$claude_json.XXXXXX") || return 1
  chmod 600 "$tmp"
  printf '%s\n' "$merged" > "$tmp" && mv "$tmp" "$claude_json"
}

has_key() {
  jq -e '.mcpServers.context7.headers.Authorization // empty' "$claude_json" >/dev/null 2>&1
}

if [ -z "$sops_file" ] || [ ! -f "$sops_file" ]; then
  has_key || write_entry
  exit 0
fi

hash=$(sha256sum "$sops_file" 2>/dev/null | cut -d' ' -f1)
[ -n "$hash" ] || hash=$(shasum -a 256 "$sops_file" | cut -d' ' -f1)

if has_key && [ "$(cat "$state_file" 2>/dev/null)" = "$hash" ]; then
  exit 0
fi

errfile=$(mktemp); trap 'rm -f "$errfile"' EXIT
if ! key=$(sops decrypt --extract "[\"$sops_key\"]" "$sops_file" 2>"$errfile") \
  || [ -z "$key" ]; then
  warn "could not decrypt $sops_key from $sops_file"
  sed 's/^/sync-context7:   /' "$errfile" | head -5 >&2
  [ -t 0 ] || warn "no terminal on stdin, so a YubiKey PIN prompt cannot appear"
  warn "keeping the existing context7 entry. Run this script again to retry."
  has_key || write_entry
  exit 0
fi

rm -f "$errfile"
write_entry "$key" || { warn "could not update $claude_json"; exit 0; }
mkdir -p "$state_dir" && printf '%s\n' "$hash" > "$state_file"
