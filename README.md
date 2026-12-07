# Agent Skills

Personal [agent skills](https://skills.sh) for Claude Code and other coding agents.

| Skill | What it does |
| ----- | ------------ |
| [codex-imagegen](skills/codex-imagegen) | Generates or edits any PNG image through the Codex CLI on your ChatGPT subscription (needs `codex login`) |
| [new-worktree](skills/new-worktree) | `/new-worktree <task>`: proposes a GitHub Flow branch name, creates the worktree in `.worktrees/`, copies `.worktreeinclude` files (default `.env*`), installs dependencies |

## Install

```sh
npx skills add sompol137/skills --skill <name> -g
```

Works with Claude Code (`/new-worktree`) and Codex CLI (`$new-worktree`). Update installed skills later with `npx skills update`.

## Develop

Clone this repo and symlink a skill into `~/.claude/skills/` to test changes before pushing:

```sh
ln -s "$PWD/skills/<name>" ~/.claude/skills/<name>
```
