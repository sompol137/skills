---
name: codex-imagegen
description: Generate or edit any raster image (PNG) through the Codex CLI on the user's ChatGPT subscription. Use whenever an image needs to be created or changed, for any purpose. Not for SVG or code-drawn graphics.
allowed-tools: Bash(sh ~/.claude/skills/codex-imagegen/scripts/gen.sh:*)
---

# codex-imagegen

Write the image prompt yourself (English), save it to a file, then run:

```sh
sh ~/.claude/skills/codex-imagegen/scripts/gen.sh <prompt-file> <out-dir> [--ref image ...]
```

It prints the paths of the generated PNGs. Read each image to check it before reporting back.

## Things to know

- `--ref` attaches images, in order, for edits or style matching. Refer to them as "Image 1", "Image 2" in the prompt.
- For a transparent background, describe only the subject and say "transparent background".
- Output is ~1.5 MP with an approximate aspect ratio. Resize or crop with any image tool; never stretch.
- Run several images as parallel background jobs.
- On a login or usage-limit error, tell the user. Never switch to an API key.
