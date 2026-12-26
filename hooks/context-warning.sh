#!/bin/bash
# Stop hook: warn once when context use crosses 80% of the window.
# Re-arms if usage drops back under 80% (e.g. after compaction).
threshold=80
input=$(cat)
sid=$(jq -r '.session_id // "unknown"' <<<"$input")
tp=$(jq -r '.transcript_path // empty' <<<"$input")
win=$(jq -r '.context_window.context_window_size // empty' <<<"$input")
[ -n "$tp" ] && [ -f "$tp" ] && [ -n "$win" ] && [ "$win" -gt 0 ] 2>/dev/null || exit 0
marker="${TMPDIR:-/tmp}/claude-context-warn-$sid"
used=$(tail -n 400 "$tp" | jq -R 'fromjson? | select(.type=="assistant" and (.isSidechain|not) and .message.usage != null) | .message.usage | (.input_tokens//0)+(.cache_creation_input_tokens//0)+(.cache_read_input_tokens//0)' | tail -n 1)
[ -n "$used" ] || exit 0
pct=$(( used * 100 / win ))
if [ "$pct" -lt "$threshold" ]; then rm -f "$marker"; exit 0; fi
[ -e "$marker" ] && exit 0
touch "$marker"
printf '{"systemMessage":"Context at %s%%: run checkpoint or wrap up."}\n' "$pct"
