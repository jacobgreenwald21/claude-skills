---
name: commander
description: Session auditor and self-improvement loop for Jacob's Claude Code skill ecosystem. Trigger this skill whenever Jacob says "run Commander." Responsibilities: capture misfires and session-triggered skills, audit only skills that fired (session-scoped), update memory files with session learnings (global + the session's project memory dir; MEMORY.md stays an index), log changes to CHANGELOG.md, and sync the repo to GitHub (push only after Jacob confirms). Claude Code only — requires filesystem access. Also runs the full end-of-session chain (roundtable → fuel-gauge → Commander audit → GitHub sync → jarvis) when Jacob says "wrap up", "wrap it up", "end session", or "close out". Do NOT trigger automatically on anything else.
---

# Commander v16

Session auditor and self-improvement loop. Explicit trigger only: "run Commander."

---

## Overview

Commander does four things every run, in this order:

1. **Capture session scope** — ask about misfires AND which skills fired this session
2. **Audit session-triggered skills** — deep audit only for skills that actually ran; presence check for everything else
3. **Update memory** — open items, ecosystem notes, session log, and the session's project memory dir (MEMORY.md files are indexes only)
4. **Confirm repository status** — run git status to verify repo is clean after sync

> Full portfolio audit (trigger overlaps, dead weight, gap analysis across all skills) belongs to **optimus-prime**, not Commander. Commander's audit scope is session-scoped by design.

---

## Step 1 — Session Scope Capture

Ask Jacob two things in a single prompt:

> "Two quick questions before the audit:
> 1. Any skill misfires this session? If yes, describe what happened and the correct behavior. If no, say 'none.'
> 2. Which skills actually fired this session? List them (e.g., 'yoda, critical, checkpoint') or say 'none' if you didn't use any."

Wait for response. Process both answers:

**Misfires:** Note the skill name, what it did wrong, and the correct behavior. These get written to session-log.md in Step 3. Also check session-log.md for any unaddressed `Mid-Session Flag` entries and include them. Do NOT auto-rebuild — flag it and ask at the end of Step 2.

**Session-triggered skills:** This list becomes the Tier 1 deep-audit scope for Step 2. If Jacob says "none" or can't recall, do Tier 2 presence check only for all skills and note that no deep audit was run this session.

If no misfires and no skills triggered: proceed to Step 2 with empty Tier 1.

---

## Step 2 — Session-Scoped Skill Audit

Audit runs in two tiers based on what fired this session.

### Tier 1 — Deep Audit (session-triggered skills only)

Built-in or third-party skills (Claude Code bundled skills like update-config, gstack, synced claude.ai skills) are out of scope: note them as "built-in, not audited" and move on. Deep audit only skills that live in `~/Desktop/AI/claude-skills/skills/`.

For each remaining skill Jacob listed in Step 1, read its full SKILL.md and check:

| Check | What to look for |
|-------|-----------------|
| Trigger clarity | Is the trigger phrase unambiguous? Could it fire accidentally? |
| Output format | Is the expected output clearly defined? |
| Stale references | Does it reference files, paths, or tools that no longer exist? |
| Conflicts | Does it conflict with another skill's trigger or behavior? |
| Missing guardrails | Are there edge cases with no handling? |
| Size | Is SKILL.md approaching 500 lines? Flag for refactor. |

### Tier 2 — Presence Check (all other installed skills)

Check every skill in the list below in **one command**, not one call per skill (ignore the Tier 1 rows in the output):

```bash
cd ~/Desktop/AI/claude-skills && for f in skills/{avoid-ai-writing,checkpoint,code-debug,code-review,commander,critical,docx,fuel-gauge,goal-designer,graph-designer,handoff,jarvis,myth-busters,optimus-prime,pdf,pptx,roundtable,skill-builder,skill-namer,verdict,xlsx,yoda}/SKILL.md skills/handoff/{chat,claude-code}-SKILL.md; do [ -s "$f" ] || { echo "MISSING $f"; continue; }; st=$(git status --short "$f"); echo "${st:-unchanged} $f"; done
```

Keep the brace list in step with the Skills list below.

- If output is **empty** (no changes since last commit): mark ✓ present (unchanged) and skip reading the file.
- If output shows **modified or untracked**: read the first 15 lines (frontmatter + opening section) and confirm:
  - File exists and is readable
  - `name` field is present
  - Trigger phrase is still defined
  - No obvious corruption or empty body

Presence check does NOT evaluate quality, conflicts, or stale references — that's optimus-prime's job.

### Skills list (current ecosystem)

```
~/.claude/skills/avoid-ai-writing/SKILL.md
~/.claude/skills/checkpoint/SKILL.md
~/.claude/skills/code-debug/SKILL.md
~/.claude/skills/code-review/SKILL.md
~/.claude/skills/commander/SKILL.md
~/.claude/skills/critical/SKILL.md
~/.claude/skills/docx/SKILL.md
~/.claude/skills/fuel-gauge/SKILL.md
~/.claude/skills/goal-designer/SKILL.md
~/.claude/skills/graph-designer/SKILL.md
~/.claude/skills/handoff/SKILL.md
~/.claude/skills/handoff/chat-SKILL.md
~/.claude/skills/handoff/claude-code-SKILL.md
~/.claude/skills/jarvis/SKILL.md
~/.claude/skills/myth-busters/SKILL.md
~/.claude/skills/optimus-prime/SKILL.md
~/.claude/skills/pdf/SKILL.md
~/.claude/skills/pptx/SKILL.md
~/.claude/skills/roundtable/SKILL.md
~/.claude/skills/skill-builder/SKILL.md
~/.claude/skills/skill-namer/SKILL.md
~/.claude/skills/verdict/SKILL.md
~/.claude/skills/xlsx/SKILL.md
~/.claude/skills/yoda/SKILL.md
```

### Audit output

```
SKILL AUDIT — [DATE]

Tier 1 (deep audit — session-triggered):
✓ critical/SKILL.md — No issues
⚠ yoda/SKILL.md — [issue description]

Tier 2 (presence check — not triggered this session):
✓ avoid-ai-writing/SKILL.md — present
✓ checkpoint/SKILL.md — present
...

Deep audit issues: N | Presence failures: N
```

After the report, ask:
> "Want me to rebuild any of these now? List the ones you want fixed, or say 'none' to skip."

Wait for response before proceeding.

After applying any fixes, automatically check both files before syncing — no approval needed:
- Add this session's skill changes as a dated entry at the top of `~/Desktop/AI/claude-skills/CHANGELOG.md` (reuse today's entry if one exists). Do not write change history or skill lists into `~/.claude/CLAUDE.md` — it loads every turn; edit it only for a new durable directive.
- Read `~/Desktop/AI/claude-skills/README.md` and check if any skill's trigger, purpose, or behavior changed. If so, update it now.
- Run the sync prep below.

### Sync prep (settings backup + staging, one command)

`~/.claude/settings.json` holds the hook registrations and skill overrides but isn't symlinked into the repo, so copy it in before every sync. Skip the copy and tell Jacob if the file holds anything that looks like a credential:

```bash
s=~/.claude/settings.json; d=~/Desktop/AI/claude-skills/config/settings.json
if jq -e 'has("env") or has("apiKeyHelper") or has("awsCredentialExport") or has("otelHeadersHelper")' "$s" >/dev/null || grep -qiE 'token|secret|password|bearer' "$s"; then
  echo "SKIPPED settings backup: possible credential in settings.json"
else
  mkdir -p "$(dirname "$d")" && cp "$s" "$d"
fi
cd ~/Desktop/AI/claude-skills && git add . && git status --short && echo "--- unpushed:" && git log --oneline origin/main..HEAD
```

If the status lines show `config/settings.json` changed, mention it in the CHANGELOG entry (e.g. "settings: added X hook"). The copy is one-way: restoring on a new machine means copying it back to `~/.claude/settings.json` by hand.

Then, after Jacob confirms, commit, push and check status in one command (this also covers Step 4):

```bash
cd ~/Desktop/AI/claude-skills && git commit -q -m "commander sync [DATE]" && git push origin main 2>&1 | tail -1 && git status
```

Confirm before running the commit/push.

---

## Step 3 — Update Structured Memory

There are two kinds of memory directory:

- **Global memory:** `~/.claude/projects/-Users-jacob/memory/`. This is where open-items, project_skill_ecosystem and session-log live (3a–3c).
- **Session project memory:** the auto-memory directory this session's system prompt names. Its path is `~/.claude/projects/<launch dir with / → ->/memory/`, e.g. `-Users-jacob-Desktop-AI-claude-skills/memory/` when Claude Code was launched from the skills repo. If it's the same as global memory, skip 3d.

**MEMORY.md is an index, in both directories.** It gets one pointer line per memory file (`- [Title](file.md) — hook`) and no content. It loads every session, so anything written into it costs tokens forever. Add or update pointer lines only, and never put log entries, flags or notes there.

Do these in order, but batch the file work. Every API call re-reads the whole conversation, and by wrap-up that's 200K+ tokens a call, so the number of calls is the cost that matters here:
- **One call to read:** open-items.md, project_skill_ecosystem.md, the last ~30 lines of session-log.md and global MEMORY.md, in a single Bash command.
- **One call to write:** all of 3a–3c's edits in a single `python3 -I` script. Use assert-checked exact replacements for the surgical edits and an append for the session-log entry.
- **One call for 3d:** list the project memory dir and its MEMORY.md pointers together.

**3a — Update open-items.md**
Read `~/.claude/projects/-Users-jacob/memory/open-items.md`. For each item:
- If it was resolved this session, delete it or mark it ~~resolved~~
- If new items were flagged this session (via "flag that" / "flag this"), append them with today's date
- If nothing changed, leave it as-is

**3b — Update project_skill_ecosystem.md**
Read the current file. Make targeted updates only:
- Add any new skills installed this session to the test status list
- Mark any open issues resolved if they were fixed
- Update the "open issues" list with anything newly flagged in Step 2
Never rewrite the file — surgical edits only.

**3c — Append to session-log.md**
File location: `~/.claude/projects/-Users-jacob/memory/session-log.md`

If the file does not exist, create it with this frontmatter:

```markdown
---
name: Session log
description: Chronological log of sessions — what was built, misfires, audit flags, decisions. Append-only.
type: project
---
```

Append a new entry:

```markdown
## Session — [DATE]
**Project:** [what Jacob was working on]
**Built or changed:** [list of changes made]
**Skill misfires:** [from Step 1, or "none"]
**Audit flags:** [from Step 2, or "none"]
**Decisions made:** [key decisions future Claude should know]
**Friction points:** [anything that slowed the session down]
---
```

Pull context from the conversation. Ask Jacob to confirm anything unclear before writing.
Also make sure global MEMORY.md has a pointer line to session-log.md. If a `Mid-Session Flag` was addressed this session, mark it ~~resolved~~ in session-log.md.

**3d — Review the session project memory directory** (skip if it is the global directory)
- List the files changed this session (compare mtimes to the session start, or use what the conversation shows).
- For each changed file: check that the frontmatter is intact (`name`, `description`, `metadata.type`) and that the facts match what actually happened. Fix anything stale or wrong with surgical edits.
- Make sure that directory's MEMORY.md has exactly one pointer line per memory file. Add missing lines and delete lines whose file no longer exists.
- In the session-log entry, add a `**Project memory:**` line naming the directory and the files that changed.
- Don't move project memories into global memory. They belong to their project.

---

## Step 4 — Confirm Repository Status

The commit-and-push command above ends with `git status`, so there's no separate call. If Jacob declined the push, run `git -C ~/Desktop/AI/claude-skills status` once instead.

Report the result:

```
✓ Repository clean — all changes committed and pushed
```

If there are uncommitted changes, flag them and ask Jacob whether to stage and commit before closing.

---

## Completion Output

After all four steps, output a clean session summary:

```
COMMANDER v16 — SESSION COMPLETE [DATE]

Skills triggered this session: N (deep audited)
Skills presence-checked: N
Deep audit issues: N | Presence failures: N
Misfires logged: N
Memory updated: ✓ global | ✓ project dir [path, or 'same as global']
Repo status: ✓ clean

[If issues were flagged and Jacob chose to rebuild: list what was rebuilt]
[If no issues: "Ecosystem looks clean."]
```

---

## End-of-Session Chain

Triggered by: "wrap up", "end session", "close out", "wrap it up", or similar end-of-session phrases.

Note: "roundtable" alone triggers only the roundtable skill — not this chain. The full end-of-session chain only fires on "wrap up" / "end session" / "close out" variants. Do not fire this chain on "roundtable" by itself.

When this trigger fires, run the following sequence in order. Complete each step fully before starting the next.

1. **roundtable** — produce the human-readable session recap (what was built, where things stand, what's next). Follow the roundtable skill's output format exactly.

2. **fuel-gauge** — invoke the fuel-gauge skill (through the Skill tool, not by running its script directly, so its own cost shows in the table). Produces a ranked cost table + efficiency recommendations as a section inside the Commander report.

3. **Commander audit** — run the full Commander sequence: session scope capture → session-scoped skill audit → memory update → repository status check.

4. **GitHub sync** — skills and CLAUDE.md are symlinked into the repo; settings.json is not, so it gets copied:
   1. Automatically log this session's changes (new skills, decisions, state changes) as a dated entry at the top of `~/Desktop/AI/claude-skills/CHANGELOG.md` — no approval needed. Touch CLAUDE.md only for a new durable directive; never add change history or skill lists there.
   2. Automatically check if README.md needs updates for any skill whose trigger, purpose, or behavior changed. If so, update it now — no approval needed.
   3. Run the Sync prep from Step 2. It backs up settings, stages everything, and lists the status and unpushed commits in one command.

   Prompt Jacob: "Ready to push updates to GitHub. Confirm?"
   - On confirmation: run the commit-and-push command from Step 2 (it ends with `git status`, covering Step 4).
   - If Jacob declines: skip the commit/push and proceed to jarvis.

5. **jarvis** — read session context and memory files, then surface 3 short-term + 1 long-term idea based on everything that just happened.

Do not skip or reorder steps. Each step feeds context into the next — roundtable surfaces what was built, Commander logs it, GitHub sync keeps the repo current, jarvis uses that state to recommend what comes next.

---

## In-Session Misfire Logging (Between Commander Runs)

If Jacob says something like "that output was wrong, log it" at any point during a session:

1. Ask: "What skill misfired and what should it have done instead?"
2. Append a quick note to the global `session-log.md` immediately (never to MEMORY.md):

```markdown
## Mid-Session Flag — [DATE]
**Skill:** [skill name]
**What happened:** [description]
**Correct behavior:** [description]
*Note: not yet addressed — flag for next Commander run.*
---
```

3. Confirm: "Logged. Commander will pick this up at end of session."

---

## Rules

- Never auto-rebuild a skill without Jacob's explicit approval
- MEMORY.md is an index: pointer lines only, never content. Never delete another memory's pointer unless its file is gone
- Always archive the current SKILL.md to `archive/SKILL-v[N].md` before making any skill changes
- Session end only. Startup context is the SessionStart hook's job (`hooks/session-context.sh`), not Commander's
- Claude Code only — this skill requires filesystem access
- Tier 1 deep audit only runs for skills Jacob confirms were triggered this session
- Full portfolio audit (cross-skill patterns, dead weight, gaps) → optimus-prime, not Commander
- If a Tier 1 finding is ambiguous (e.g., a stale reference that may still exist), flag it as uncertain rather than marking it as a confirmed issue
