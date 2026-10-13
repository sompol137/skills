---
name: new-worktree
description: /new-worktree <task>. Create a git worktree on a new GitHub Flow branch (feature/, fix/, ...), copy env files, install dependencies. Use when the user asks for a new worktree or to start a branch in a worktree.
allowed-tools: Bash(git:*), Bash(grep:*), Bash(cp:*), Bash(mkdir:*)
---

# new-worktree

Turn the task described after `/new-worktree` into a ready-to-run worktree. Run everything from the repo root; `<base>` is `main` unless the repo's default branch differs.

The task text is only for naming the branch. Do not plan, explore or implement it. The branch-name pick is the only question: after it, run steps 2-5 without asking for confirmation, and pick sensible defaults for anything else.

1. **Name.** Propose 2-3 branch names `<type>/<slug>`: type is `feature`, `fix`, `chore`, `docs` or `refactor`; slug is 2-4 kebab-case words. Let the user pick or type their own (use the ask-user tool if there is one). Stop if the branch exists.

2. **Create.**

   ```sh
   grep -qxF '.worktrees/' .gitignore || printf '\n# new-worktree\n.worktrees/\n' >> .gitignore
   git fetch origin <base>
   git worktree add -b <branch> .worktrees/<slug> origin/<base>
   ```

3. **Env files.** Create `.worktreeinclude` with the line `.env*` if it is missing, and tell the user to commit it. Copy matching files as-is; never change ports or other values.

   ```sh
   git ls-files --others --ignored --exclude-from=.worktreeinclude ':!node_modules' |
     while IFS= read -r f; do mkdir -p ".worktrees/<slug>/$(dirname "$f")" && cp "$f" ".worktrees/<slug>/$f"; done
   ```

4. **Install** in the worktree inside a subshell, `(cd .worktrees/<slug> && <install>)`, so the session's working directory stays at the repo root. Pick the command by lockfile: `bun.lock`/`bun.lockb` → `bun install`, `pnpm-lock.yaml` → `pnpm install --store-dir "$(pnpm store path)"`, `yarn.lock` → `yarn install`, `package-lock.json` → `npm ci`, `uv.lock` → `uv sync`. The package manager must write to its global cache, which a sandbox usually blocks, so run the install outside the sandbox and let the user approve it: in Claude Code set `dangerouslyDisableSandbox: true`, in Codex CLI request escalated permissions. Never let it fall back to a cache inside the repo (e.g. `.pnpm-store/`); `--store-dir` makes pnpm fail instead.

5. **Enter.** In Claude Code call `EnterWorktree` once with the absolute path `<repo>/.worktrees/<slug>`; if the working directory is already that path, skip the call. Other agents (e.g. Codex CLI) cannot move the session into the worktree, so do not claim the session switched; tell the user to exit and start a new session there, printing the absolute path: `codex -C <repo>/.worktrees/<slug>` for Codex CLI, otherwise `cd <repo>/.worktrees/<slug>`.

Report the branch, path and copied files, then stop and wait for the user's next message. Do not start working on the task.
