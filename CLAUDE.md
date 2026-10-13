# skills

Personal agent skills, installed with `npx skills add sompol137/skills --skill <name> -g`.

## Layout

- `skills/<name>/SKILL.md`: frontmatter (`name`, `description`, `allowed-tools`) plus the instructions. `name` must equal the folder name.
- `skills/<name>/scripts/`: helper scripts, POSIX `sh`, run as `sh ~/.claude/skills/<name>/scripts/<script>`.
- `README.md`: skill table, install and usage. Add a row when adding a skill.

## Rules

- Write skills, scripts, comments and docs in English.
- Keep `description` short and front-load trigger phrases; it is what the agent matches on.
- Any path inside `SKILL.md` must use `~/.claude/skills/<name>/`, which is where `npx skills` symlinks the installed copy.
- Scripts: `set -eu`, validate inputs before touching git, print what was done, exit non-zero on error.
- Renaming a skill means renaming the folder, `name`, every path in `SKILL.md`, and the README row together.

## Verify

Test a script against a scratch repo (bare remote + clone) before committing. After pushing, refresh the installed copy with `npx skills update` and confirm `~/.agents/skills/<name>` matches `skills/<name>`.

## Commits

Conventional Commits; messages in English; scope is the skill name.
