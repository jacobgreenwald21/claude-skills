---
name: fuel-gauge
description: Use this skill when Jacob says "fuel gauge", "token audit", "check context usage", "how much have we used", or "check the fuel gauge". Also invoked explicitly by Commander as a named audit step. Do NOT auto-trigger on general questions about tokens, context limits, or API costs — only on explicit audit requests.
version: 2.2
---

# Fuel Gauge — Token Usage Auditor

## Purpose
Report real token usage for the current session from its transcript, show which skills cost the most, and surface efficiency recommendations. Session totals and context size are measured. Per-skill figures are measured but attributed by a rule (see Phase 2), so treat them as close, not exact.

## Phase 1 — Measure
Run the script:

```bash
python3 -I ~/.claude/skills/fuel-gauge/scripts/usage.py
```

With no argument it reads the most recently modified transcript under `~/.claude/projects/`, which is the current session. If the transcript path it prints isn't this session (another session was active more recently), rerun with the path: `~/.claude/projects/<cwd with / replaced by ->/<session-id>.jsonl`.

It prints:
- **Context now / peak:** tokens in context on the latest and largest API call, and their share of the window. The window defaults to 1M. Pass `--window N` if the session uses another size.
- **Totals:** input, cache write, cache read and output tokens across the session's main thread, counted once per API call. Subagent output is listed separately.
- **Per-skill table:** for each skill, how often it fired, how much context grew while it ran, and how many output tokens it produced.

If the script errors, say so with its message and stop. Never fall back to guessing numbers.

## Phase 2 — Read the per-skill table correctly
A skill's segment runs from its Skill call (or `/skill` command) to the next skill call, or to Jacob's next message unless that message answers a question the skill asked. A message counts as an answer when the last paragraph before it had a "?" or a request (confirm, approve, pick, choose, tell me, let me know, say "none", list anything). So:
- Work done after the skill in the same turn counts toward it.
- A skill that stops to ask (Commander, verdict) keeps the work done after Jacob answers. A message after a non-question (e.g. "what's next" after a summary) closes the segment.
- jarvis is the exception (`CLOSE_ON_REPLY` in the script): its closing question offers new work, so Jacob's next message always closes it.
- The answer check is a keyword heuristic. A question asked at the end of unrelated work right after a skill can pull that work into the skill.
- When one skill invokes another (Commander calling roundtable), the inner skill gets those tokens. The outer one looks cheap.
- Skills that run in a subagent show near 0 here. Their cost is in the Subagents line.

Mention whichever of these applies to the table you're showing.

## Phase 3 — Efficiency Recommendations
Generate 2–3 ranked recommendations from the numbers. Prioritize by impact. Look for:
- A skill whose context added is large relative to what it produced
- A large SKILL.md (check its size: `wc -c`), which every invocation pays for
- Cache write much higher than expected, which suggests the cache prefix keeps breaking
- Chains that could be consolidated (one skill doing two things instead of two skills doing one thing each)
- Skills that are capability uplift (base model might handle without the skill) vs. encoded preference (irreplaceable)

## Phase 4 — Chain Opportunities
If 2+ skills fired that share context or outputs, note whether a skill chain could reduce total cost by passing output from one directly into the next instead of re-reading context.

## Output Format

**Token Audit — [Date]**

Context: XK now, YK peak (Z% of window). Output: XK. Cache read: XK.

| Skill | Fired | Context added | Output | Notes |
|-------|-------|---------------|--------|-------|
| skill-name | 1x | 15.2K | 2.1K | — |

**Efficiency Recommendations:**
1. [Highest impact — specific and actionable]
2. [Second recommendation]
3. [Third if applicable]

**Chain Opportunity:** [Only include if one exists — skip otherwise]

Keep the full output under 300 words. This lives inside Commander's report — don't pad it.

## Guardrails
- Report only numbers the script printed. Don't estimate or round them up into round figures.
- If no skills fired this session, say so in one line and skip the table
- Do not invent recommendations — only flag real patterns in the numbers
- Never recommend retiring a skill based on one session's data alone; flag for monitoring instead
- Keep output compact — this is a section inside Commander, not a standalone report
- If context peak is 80% of the window or more, halt recommendations and output only: "⚠ HIGH BURN: context at Z% — run checkpoint or wrap up." (Same threshold as the context-warning hook.)
