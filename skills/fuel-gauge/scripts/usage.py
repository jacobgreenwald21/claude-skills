#!/usr/bin/env python3
"""Real token usage for one Claude Code session, read from its transcript.

Usage: python3 -I usage.py [TRANSCRIPT.jsonl] [--window N]
With no path, reads the most recently modified transcript under
~/.claude/projects/ (the session you're in, almost always).

Counts come from each assistant message's `message.usage`. The transcript
repeats the same usage on every content block of a message, so totals are
counted once per message id.
"""
import glob
import json
import os
import re
import sys

DEFAULT_WINDOW = 1_000_000

# A reply to a skill's question stays in that skill's segment. The skill "asked" if the
# last paragraph of its final text has a "?" or one of these request phrases.
ASK_WORDS = re.compile(
    r'\b(confirm|approve|pick|choose|tell me|let me know|list anything)\b|say "?none', re.I)
# Skills whose closing question offers new work: the reply starts a new task, so it always closes.
CLOSE_ON_REPLY = {"jarvis"}


def asked_question(text):
    last = text.strip().rsplit("\n\n", 1)[-1]
    return "?" in last or bool(ASK_WORDS.search(last))


def newest_transcript():
    paths = glob.glob(os.path.expanduser("~/.claude/projects/*/*.jsonl"))
    if not paths:
        sys.exit("No transcripts found under ~/.claude/projects/")
    return max(paths, key=os.path.getmtime)


def context_of(u):
    return (u.get("input_tokens") or 0) + (u.get("cache_creation_input_tokens") or 0) + (u.get("cache_read_input_tokens") or 0)


def is_human_turn(entry):
    """A user turn typed by the person, not a tool result."""
    # isMeta marks injected text, such as a skill's SKILL.md loading after a Skill call.
    # isCompactSummary marks the summary written at compaction, which can quote "<command-name>/".
    if (entry.get("type") != "user" or entry.get("isSidechain") or entry.get("isMeta")
            or entry.get("isCompactSummary")):
        return False
    content = (entry.get("message") or {}).get("content")
    if isinstance(content, str):
        return True
    return isinstance(content, list) and any(b.get("type") == "text" for b in content if isinstance(b, dict))


def slash_skill(entry):
    content = (entry.get("message") or {}).get("content")
    text = content if isinstance(content, str) else " ".join(
        b.get("text", "") for b in (content or []) if isinstance(b, dict) and b.get("type") == "text")
    if "<command-name>/" in text:
        return text.split("<command-name>/", 1)[1].split("<", 1)[0].strip() or None
    return None


def main():
    args = sys.argv[1:]
    window = DEFAULT_WINDOW
    if "--window" in args:
        i = args.index("--window")
        window = int(args[i + 1])
        del args[i:i + 2]
    path = args[0] if args else newest_transcript()

    seen = set()
    totals = {"input": 0, "cache_write": 0, "cache_read": 0, "output": 0}
    sub_output = 0
    sub_msgs = 0
    contexts = []          # main-thread context size per message, in order
    segments = []          # [skill, start_context, end_context, output]
    current = None
    last_context = 0
    last_text = ""         # latest main-thread assistant text, to tell if a skill asked something

    with open(path) as f:
        for line in f:
            try:
                e = json.loads(line)
            except ValueError:
                continue

            if is_human_turn(e):
                name = slash_skill(e)
                if current and (name or current[0] in CLOSE_ON_REPLY or not asked_question(last_text)):
                    segments.append(current)
                    current = None
                if name:
                    current = [name, last_context, last_context, 0]
                continue

            if e.get("type") != "assistant":
                continue
            msg = e.get("message") or {}
            u = msg.get("usage")
            mid = msg.get("id")
            if not u or not mid:
                continue
            new = mid not in seen
            seen.add(mid)

            if e.get("isSidechain"):
                if new:
                    sub_output += u.get("output_tokens") or 0
                    sub_msgs += 1
                continue

            if new:
                totals["input"] += u.get("input_tokens") or 0
                totals["cache_write"] += u.get("cache_creation_input_tokens") or 0
                totals["cache_read"] += u.get("cache_read_input_tokens") or 0
                totals["output"] += u.get("output_tokens") or 0
                last_context = context_of(u)
                contexts.append(last_context)
                if current:
                    current[2] = last_context
                    current[3] += u.get("output_tokens") or 0

            for b in msg.get("content") or []:
                if isinstance(b, dict) and b.get("type") == "text" and b.get("text", "").strip():
                    last_text = b["text"]
                if isinstance(b, dict) and b.get("type") == "tool_use" and b.get("name") == "Skill":
                    if current:
                        segments.append(current)
                    skill = (b.get("input") or {}).get("skill", "?")
                    current = [skill, last_context, last_context, 0]
    if current:
        segments.append(current)

    if not contexts:
        sys.exit(f"No assistant usage found in {path}")

    k = lambda n: f"{n / 1000:,.1f}K"
    print(f"Transcript: {path}")
    print(f"Main-thread API calls: {len(contexts)}")
    print(f"Context now: {k(contexts[-1])} ({contexts[-1] * 100 // window}% of {k(window)} window)")
    print(f"Context peak: {k(max(contexts))} ({max(contexts) * 100 // window}%)")
    print(f"Totals: input {k(totals['input'])} | cache write {k(totals['cache_write'])} | "
          f"cache read {k(totals['cache_read'])} | output {k(totals['output'])}")
    if sub_msgs:
        print(f"Subagents: {sub_msgs} API calls, output {k(sub_output)}")
    print()
    if not segments:
        print("Skills fired: none")
        return
    by_skill = {}
    for name, start, end, out in segments:
        s = by_skill.setdefault(name, [0, 0, 0])
        s[0] += 1
        s[1] += max(end - start, 0)
        s[2] += out
    print("skill | fired | context added | output")
    for name, (n, added, out) in sorted(by_skill.items(), key=lambda x: -(x[1][1] + x[1][2])):
        print(f"{name} | {n}x | {k(added)} | {k(out)}")


if __name__ == "__main__":
    main()
