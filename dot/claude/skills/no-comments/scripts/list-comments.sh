#!/usr/bin/env bash
# Print the comment lines this branch adds, as path:line: text.
#
# Usage: list-comments.sh [pathspec...]
#
# Without pathspecs it covers the whole repository. "Added" is relative to the
# merge base with $NO_COMMENTS_BASE, or origin/main, origin/master, main, master.
# It covers commits, staged and unstaged changes, and untracked files. The
# comment syntax is chosen by file extension; unknown extensions are skipped.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

if [[ $# -gt 0 ]]; then pathspecs=("$@"); else pathspecs=(.); fi

base() {
    local ref
    for ref in ${NO_COMMENTS_BASE:-} origin/main origin/master main master; do
        if git rev-parse -q --verify "$ref^{commit}" >/dev/null; then
            git merge-base "$ref" HEAD && return
        fi
    done
    git hash-object -t tree /dev/null
}

awk_lib='
function is_comment(file, text,    name, ext) {
    name = file; sub(/.*\//, "", name)
    ext = name; if (ext !~ /\./) ext = ""; sub(/.*\./, "", ext)
    if (ext ~ /^(rs|c|h|cc|cpp|cxx|hpp|go|java|js|jsx|mjs|ts|tsx|swift|kt|zig|cs|scala|php|dart)$/)
        return text ~ /^[ \t]*(\/\/|\/\*)/
    if (ext ~ /^(py|sh|bash|zsh|rb|nix|toml|yaml|yml|mk|pl|r|tf)$/ || name == "Makefile" || name == "Dockerfile")
        return text ~ /^[ \t]*#([^!]|$)/
    if (ext ~ /^(lua|sql|hs)$/)
        return text ~ /^[ \t]*--/
    if (ext ~ /^(vim|el)$/)
        return text ~ /^[ \t]*(";|\x22)/
    return 0
}'

git -c core.quotePath=false diff --no-color --no-ext-diff --no-renames \
    --unified=0 --src-prefix=a/ --dst-prefix=b/ "$(base)" -- "${pathspecs[@]}" |
    awk "$awk_lib"'
        /^diff --git / { header = 1; next }
        header && /^\+\+\+ / { file = substr($0, 7); next }
        /^@@/ { header = 0; split($3, start, ","); line = substr(start[1], 2) + 0; next }
        !header && /^\+/ {
            text = substr($0, 2)
            if (is_comment(file, text)) print file ":" line ": " text
            line++
        }
    '

git -c core.quotePath=false ls-files --others --exclude-standard -- "${pathspecs[@]}" |
    while IFS= read -r file; do
        awk "$awk_lib"'is_comment(file, $0) { print file ":" FNR ": " $0 }' file="$file" "$file"
    done
