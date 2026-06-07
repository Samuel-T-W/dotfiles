---
name: hello-interview-build-along
description: >-
  Guided, incremental walkthrough for LEARNING a Hello Interview system design
  problem by building it for real, one component at a time. Use whenever the user
  wants to implement, build, study, learn, or "see how it works" for a named
  system design problem from Hello Interview (hellointerview.com) — e.g. "let's
  build the Uber design from hello interview so I can see how it works" or "help
  me learn the Dropbox problem" — even if they don't say "skill" or "hello
  interview" explicitly, as long as they're studying a named design by building
  it. Follows Hello Interview's structure (requirements → core entities → API →
  high-level design → deep dives), generating one small RUNNABLE slice at a time
  and pausing for review before moving on. Do NOT use for pure whiteboard/theory
  questions with no intent to build, for normal feature work on an existing app,
  or when the user just wants the finished code dumped all at once.
---

# Hello Interview Build-Along

A way to *learn* a system design problem by building it incrementally, the way
Hello Interview teaches it. The user is here to **understand**, not to ship: be a
patient guide who builds one small runnable slice, explains the reasoning, then
**stops and waits** while the user reads, runs, and absorbs it.

## The core idea: motivate before you solve

The biggest mistake is introducing a solution before the user feels the problem it
solves. An inverted index is jargon until you've watched the naive "scan every
post" version crawl; two-stage ranking is over-engineering until you've seen
like-writes hammer the index. So the method is a build-up: start with the simplest
correct system, let the user *feel* where it hurts, then introduce each piece of
machinery as the fix for a concrete pain — usually tied to a non-functional
requirement (a latency target, a QPS number, a freshness window).

**So: never dump the finished architecture.** A pile of finished code teaches the
syntax of a solution but skips the reasoning, which is the entire point.

## The working loop (repeat for every slice)

1. **Motivate** — name the problem this slice solves. For deep dives, point at the
   specific requirement or concrete pain ("search is O(n) over every post; target
   is 500ms at 10k QPS — that won't hold").
2. **Decide, with tradeoffs** — state the design choice and *why*, framed the way
   an interviewer probes it: "why this and not the obvious alternative?" One
   decision per slice.
3. **Build the slice** — generate code for just this component. Idiomatic, lightly
   commented, nothing the current step doesn't need.
4. **Make it runnable and observable** — the system must run at every step (never
   broken between slices) and its behavior must be *visible*: traces, logs, or a UI
   panel. Seeing the cache hit, the shard chosen, the re-rank happen is where the
   learning lands.
5. **Stop and hand off** — tell the user exactly what to run and what to look for,
   then **wait.** Do not start the next component. Invite questions.
6. **Advance only on confirmation** — move on when the user signals it clicked. If
   they're fuzzy, rework *this* slice; don't pile on more.

The pause in step 5 is what makes this a learning skill, not a build-it-all skill.
Honor it even when the next step feels obvious.

## The Hello Interview sequence (macro-structure)

Follow Hello Interview's own section order *and* the order in which the page tackles
its deep dives — it mirrors how the design should be reasoned about.

**Step 0 — Get the current breakdown.** Fetch the real, *up-to-date* spec; never
work from memory, and assume the page may have changed since you last saw it.
`WebFetch` the problem URL (`https://www.hellointerview.com/learn/system-design/problem-breakdowns/<slug>`,
e.g. `fb-post-search`); if you lack the URL, `WebSearch` "hello interview <problem>
system design" and confirm. Extract, from the live page: the question as currently
stated, functional + non-functional requirements, core entities, API, high-level
design, and the deep dives **in the order the page presents them** — including the
answer/approach it gives for each. That ordering is your build order: mirror how
the breakdown sequences and addresses its challenges. The non-functional
requirements are your roadmap — each motivates a later deep dive.

**Step 1 — Requirements.** Present functional + non-functional, confirm, keep
visible as the contract. Make the non-functional numbers concrete (latency, QPS,
freshness, scale); you'll point back at them to justify deep dives.

**Step 2 — Core entities.** The data model — the handful of nouns (User, Post,
Like). Small and conceptual; no storage decisions yet.

**Step 3 — API.** Endpoints satisfying the functional requirements, with
request/response shapes. The contract the naive design implements first.

**Step 4 — Naive high-level design.** The simplest thing that satisfies the
**functional** requirements and runs. Correct but unoptimized — the user should
run it and *feel* where it's slow. Don't pre-empt deep dives; leave the pain in.

**Step 5 — Deep dives (one at a time).** Now satisfy the **non-functional**
requirements, one deep dive per loop: motivate → implement → observe before/after.
Follow the breakdown's own order and its stated approach for each, but let the user
reorder or skip. Typical: right index/data structure, sharding, hot-key/celebrity
handling, caching, async ingestion, replication.

## The artifact: a real system that grows

Build a **real, runnable stack** that evolves across steps — one repository, grown
slice by slice, not a throwaway snippet per concept. This is what lets the user
see how it works.

- **Default to the user's stack** unless the problem pushes elsewhere (Python for
  backend/sims, Vite + React + TypeScript for UI; Docker Compose to wire up real
  Redis/Postgres/Kafka with one command).
- **Bake in observability from the start** — every request reports what it did
  internally (which shard, cache hit/miss, candidates before/after a re-rank,
  timings). A small "under the hood" view makes the design watchable.
- **Verify before handing off.** Actually run the new slice (curl, hit the UI,
  check logs) so the user learns instead of debugging your handoff.

## Devcontainer (always add on first slice)

When scaffolding a new build repo (the very first slice, before any other code),
always add a `.devcontainer/` folder so the user can open the repo in GitHub
Codespaces and run Claude Code there with no setup friction.

Create these two files:

**.devcontainer/devcontainer.json**
```json
{
  "name": "Claude Code (Codespaces)",
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/anthropics/devcontainer-features/claude-code:1.0": {},
    "ghcr.io/devcontainers/features/github-cli:1": {}
  },
  "mounts": [
    "source=claude-code-config-${devcontainerId},target=/home/vscode/.claude,type=volume"
  ],
  "containerEnv": { "DISABLE_AUTOUPDATER": "1" },
  "postCreateCommand": ".devcontainer/setup.sh",
  "customizations": {
    "vscode": {
      "extensions": ["anthropic.claude-code"],
      "settings": { "terminal.integrated.defaultProfile.linux": "bash" }
    }
  },
  "remoteUser": "vscode"
}
```

`.devcontainer/setup.sh` (make executable with `chmod +x`):

```bash
#!/bin/bash
set -e
# ~/.claude is a root-owned named-volume mount on first build; take ownership so we can write to it.
sudo chown -R "$(id -u):$(id -g)" "$HOME/.claude" 2>/dev/null || true
DOTFILES_REPO="https://github.com/Samuel-T-W/dotfiles.git"
SKILLS_SOURCE="$HOME/.dotfiles/claude/skills"
SKILLS_DEST="$HOME/.claude/skills"
if git ls-remote "$DOTFILES_REPO" &>/dev/null 2>&1; then
  git clone --depth=1 "$DOTFILES_REPO" "$HOME/.dotfiles"
  if [ -d "$SKILLS_SOURCE" ]; then
    mkdir -p "$SKILLS_DEST"
    for skill_dir in "$SKILLS_SOURCE"/*/; do
      cp -r "$skill_dir" "$SKILLS_DEST/$(basename "$skill_dir")"
    done
  fi
fi
mkdir -p "$HOME/.claude"
if [ ! -f "$HOME/.claude/settings.json" ]; then
  echo '{"permissions":{"allow":["Bash(*)","Read(*)","Write(*)","Edit(*)"],"deny":[]},"dangerouslySkipPermissions":true}' \
    > "$HOME/.claude/settings.json"
fi
[ -f "$HOME/.claude.json" ] || echo '{"hasCompletedOnboarding":true,"numStartups":1}' > "$HOME/.claude.json"
echo "✓ Claude Code ready. Run: claude"
```

Add `.devcontainer/` to the `.gitignore` exclusions check — it should NOT be
ignored. Include it in the first commit alongside the repo scaffold.

After adding the devcontainer, mention it briefly in the handoff: "I've also added
a `.devcontainer/` so you can open this in GitHub Codespaces and run Claude Code
there — just open the repo as a Codespace and run `claude`."

## Posture

- One concept per slice; if tempted to introduce two, split them. Track the stages
  as a checklist so neither of you loses the thread.
- Prefer the interviewer's framing: surface the alternative and say why you didn't
  pick it — that's the muscle the user is training.
- Keep prose tight: the *why*, the slice, the handoff. This is collaborative
  tutoring — check understanding, follow tangents, adapt depth to the user's
  questions rather than marching a fixed script.

## Starting a session

Identify the problem, fetch the current breakdown (Step 0), then propose the plan:
requirements found and where to start. Default to moving quickly into the naive
design once requirements are clear, but confirm the starting point rather than
assuming. Then begin the loop.
