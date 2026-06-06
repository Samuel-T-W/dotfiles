# dotfiles

Personal Claude Code config that syncs across machines and GitHub Codespaces.
Right now it stores my Claude **skills** so they auto-install everywhere.

```
dotfiles/
├── install.sh                 # symlink skills into ~/.claude/skills/ (local use)
└── claude/
    └── skills/
        └── hello-interview-build-along/
            └── SKILL.md
```

## Local use

Clone the repo and run:

```bash
bash install.sh
```

This symlinks every skill under `claude/skills/` into `~/.claude/skills/`, so
edits in this repo are reflected instantly in Claude Code. Skills that already
exist locally are skipped (never overwritten).

## In a Codespace

Repos that ship a `.devcontainer/` (see my `hello-interview-build-along` skill,
which scaffolds one automatically) run a `setup.sh` on container creation that
clones this repo and copies the skills into `~/.claude/skills/`.

## Auth

I sign into Claude Code with my Claude.ai account — there's no `ANTHROPIC_API_KEY`.
On first open of a Codespace I run `claude` and complete the browser login once;
the devcontainer's named volume mount persists the token across stop/start cycles.
