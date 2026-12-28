# claude-skills

Jacob's personal Claude Code skill portfolio. All skills live flat under `skills/` — `~/.claude/skills` is symlinked here, so edits are live instantly. Each skill has a `SKILL.md` defining its trigger, purpose, and workflow.

---

## Meta

Skills that manage, evaluate, or build other skills.

| Skill | Trigger | Purpose |
|---|---|---|
| commander | "run Commander"; full chain on "wrap up", "wrap it up", "end session", "close out" | Session auditor — captures misfires, session-scoped skill audit, reads and clears open-items.md, updates global memory plus the session's project memory dir (MEMORY.md stays an index), logs to CHANGELOG.md, backs up settings.json to config/ before each sync. "Wrap up" runs the full chain: roundtable → fuel-gauge → Commander → GitHub sync → jarvis. |
| fuel-gauge | "fuel gauge", "token audit", "check context usage", "check the fuel gauge" | Token usage auditor — reads real counts from the session transcript (`scripts/usage.py`), ranks skills by cost, surfaces efficiency recommendations and chain opportunities. Auto-runs inside Commander. |
| optimus-prime | "optimus-prime", "optimus", "autobots roll out", "cross-skill review", "skill system audit" | Holistic cross-skill analysis — finds trigger overlaps, underused skills, and systemic gaps across the full portfolio. |
| myth-busters | "myth-busters", "test the skill", "benchmark [skill name]", "run myth-busters on [skill]" | Runs an A/B evaluation of a specific skill — transcript-aware scoping, binary assertion grading, and a pass rate comparison. |
| skill-builder | "build a new skill", "create a skill", "I want a skill that", "tune the [skill] skill", "tune the descriptions for", "fix this skill", "this skill isn't triggering" | Builds new skills or tunes existing ones — interviews on intent, drafts SKILL.md, archives before every write, runs test cases, tunes the trigger, and iterates until the skill works correctly. |
| skill-namer | "let's name this", "name this skill", "what should I call this", "help me name this", "skill name ideas" | Generates 3–5 whimsical name candidates plus 1–2 serious alternatives for new skills, each with trigger phrases styled after the existing portfolio. |
| jarvis | "jarvis", "I'm stuck", "what's next", "what should I work on", "next move" | Surfaces 3 specific short-term ideas and 1 directional long-term idea based on session and memory context. |
| handoff (chat) | "generate handoff" *(chat sessions only)* | Generates two handoff markdown files — a context file and a dev instructions file — presented as downloadable outputs at session end. |
| handoff (claude-code) | "generate handoff" *(Claude Code sessions only)* | Reads project state from the filesystem and git history, then writes both handoff files directly to `~/Desktop/AI/scratch/markdown-handoffs/`. |

---

## Code

Skills for reviewing and debugging code.

| Skill | Trigger | Purpose |
|---|---|---|
| code-review | "review the code", "code review", "review this code", "do a code review", "run a code review"; offered when code is pasted or "ready to merge" | Default code review — severity tiers, copy-paste-ready fixes, required adversarial pass, ship/hold verdict, handoff to code-debug. |
| code-debug | "debug this", "run debug", "code debug", "debug this error", "why is this broken", "fix this bug" | Five-step debug workflow — reproduce, isolate, hypothesize, fix, verify — with strict step ordering. |

---

## Writing

Skills for producing or improving written content.

| Skill | Trigger | Purpose |
|---|---|---|
| avoid-ai-writing | "remove AI-isms", "clean up AI writing", "edit writing for AI patterns", "audit writing for AI tells", "make this sound less like AI" | Audits content for AI writing patterns. Rewrite mode proposes structure and waits for approval before rewriting; detect mode flags only. Preserves casual voice on personal/reflective pieces. |

---

## Session

Skills that manage session flow, orientation, and decisions.

| Skill | Trigger | Purpose |
|---|---|---|
| checkpoint | "status check", "checkpoint", "where are we", "what's left", "quick status", "catch me up" | Produces a structured mid-session snapshot — what's done, what's in progress, and what comes next. |
| roundtable | "roundtable", "session recap", "gather the table", "end of session summary" (not "wrap up" — that runs Commander's full chain) | End-of-session readable summary of what was built, where the project stands, and what comes next. |
| verdict | "what's the verdict on [X]", "help me decide between [X] and [Y]", "make the call on [X]", "help me choose between" | Evaluates options, weighs tradeoffs, and delivers a clear recommendation with reasoning — no hedging. |
| yoda | "yoda explain [concept]", "yoda [concept]", "explain [concept] yoda-style", "yoda mode", "yoda: [concept]" | Explains any concept with a plain-English analogy first, then builds to accurate detail — no jargon. |

---

## Document

Skills for working with file formats.

| Skill | Trigger | Purpose |
|---|---|---|
| pdf | Any mention of a .pdf file or request to produce one | Handles all PDF operations — reading, merging, splitting, creating, filling forms, OCR, and image extraction. |
| docx | "Word doc", "word document", ".docx", or requests for a report/memo/letter as a Word file | Creates, reads, edits, and manipulates Word documents with full formatting support. |
| pptx | "deck", "slides", "presentation", or any .pptx filename | Handles all .pptx operations — creating, editing, reading, and combining presentations. |
| xlsx | Any .xlsx, .xlsm, .csv, or .tsv file reference, or any spreadsheet task | Creates, reads, edits, and cleans spreadsheet files with formula integrity and formatting standards. |

---

## Tools

Utility skills and frameworks.

| Skill | Trigger | Purpose |
|---|---|---|
| critical | "help me build a prompt", "design a prompt for", "let's use CRITICAL", "build me a prompt", "prompt for" | Runs the full CRITICAL framework elicitation process to build a structured, high-quality prompt for any task. |

---

## Agentic loops

Design and stress-test autonomous multi-turn work. From the "Loops for Knowledge Workers" webinar (AIDB × Superintelligent × Nufar Gaspar, Aug 2026) — third-party, tracked here. Reference material and the token-efficiency playbook live at `~/Desktop/AI/reference/agentic-loops/`.

| Skill | Trigger | Purpose |
|---|---|---|
| goal-designer | "design a goal", "set up a loop", "design a loop for..." | Interviews on a recurring task, builds a Goal Card with machine-checkable finish-line criteria and cost caps, then fires the loop or hands back the `/goal` command. Refuses vague finish lines and non-convergent tasks. |
| graph-designer | "do I need a graph", "split this across agents", "stress-test my loop", "org graph" | Stress-tests whether a loop should become a multi-agent work graph or standing org graph. Defaults to "stay a loop"; when a split is justified, delivers a build-ready spec (diagram, node cards, edge contracts, human gate). |

---

## Hooks

Scripts in `hooks/`, registered in `~/.claude/settings.json` (backed up to `config/settings.json`). They run on their own, no trigger needed.

| Hook | Event | Purpose |
|---|---|---|
| session-context.sh | SessionStart (startup, /clear) | Loads open-items.md and the latest session-log entry from global memory into a new session, since global memory doesn't auto-load outside `~`. Capped at 8K chars. Replaces the end-of-session handoff for Claude Code. |
| skill-sync-reminder.sh | Stop | Reminds once per batch of uncommitted changes in this repo to run Commander and sync. |
| context-warning.sh | Stop | Warns once when context crosses 80% of the window: run checkpoint or wrap up. |

---

## gstack

Browser automation and shipping skills from [gstack](https://github.com/garrytan/gstack). Installed at `~/.claude/skills/gstack/` and maintained via gstack's own git — not tracked in this repo. The skills below are worth invoking explicitly. `careful`, `freeze`, and `guard` are also installed but run as automatic hook-based safety rails.

| Skill | Trigger | Purpose |
|---|---|---|
| qa | `/qa` | Headless browser QA — navigates the live deployed URL, tests user flows end-to-end, and files bug reports with screenshots and repro steps. Run after any significant change. |
| health | `/health` | Runs type checker, linter, and test runner against the project and returns a weighted 0–10 code quality score with trend tracking across sessions. |
| retro | `/retro` | Weekly engineering retro — analyzes commit history, surfaces what shipped and what stalled, and tracks trends across multiple retros. |
| ship | `/ship` | Full PR workflow in one command — VERSION bump, CHANGELOG update, commit, push, and PR creation. Cookbook repo only. |
| document-release | `/document-release` | Post-ship doc sync — reads all project docs, cross-references the diff, and updates README, CHANGELOG, and CLAUDE.md. Cookbook repo only. |
| review | `/review` (manual only — user-invocable-only) | Pre-landing PR diff review. Complement to the local `code-review` skill, which is the auto-triggering default — type `/review` for a second opinion before merging. |
| browse | `/browse` | Direct headless browser control — navigate URLs, interact with elements, diff before/after, and take annotated screenshots on demand. |
