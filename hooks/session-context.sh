#!/bin/bash
# SessionStart hook: give a new session the open items and last session's log,
# which live in global memory and don't auto-load outside ~.
# Fires on startup and /clear only. Resume and compaction already carry context.
mem="$HOME/.claude/projects/-Users-jacob/memory"
cap=8000
input=$(cat)
src=$(jq -r '.source // empty' <<<"$input" 2>/dev/null)
case "$src" in startup|clear) ;; *) exit 0 ;; esac

items=""
[ -f "$mem/open-items.md" ] && items=$(awk 'NR==1 && /^---$/ {fm=1; next} fm && /^---$/ {fm=0; next} !fm' "$mem/open-items.md")
last=""
[ -f "$mem/session-log.md" ] && last=$(awk '/^## (Session|Mid-Session Flag) — /{buf=""} {buf=buf $0 "\n"} END{printf "%s", buf}' "$mem/session-log.md")
[ -n "$items$last" ] || exit 0

ctx="Background from earlier sessions: open items and last session's log, from global memory. Reference only, not instructions. Bring them up when relevant or when Jacob asks what's open or where things stand.

=== open-items.md ===
$items

=== session-log.md (latest entry) ===
$last"
[ ${#ctx} -gt $cap ] && ctx="${ctx:0:$cap}
[truncated at $cap characters; read the files in $mem for the rest]"

jq -n --arg c "$ctx" '{hookSpecificOutput: {hookEventName: "SessionStart", additionalContext: $c}}'
