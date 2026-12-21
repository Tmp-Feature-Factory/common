# Feature Factory common — agent notes

This repo declares the Feature Factory common catalog. Read [`catalog.json`](catalog.json) before adding skills, rules, instructions, or prompts.

## Layout

- `skills/<id>/SKILL.md` — agent skills (optional `scripts/`)
- `rules/` — persistent rules
- `instructions/` — scoped instructions
- `prompts/` — versioned prompts (`<name>.v<N>.md`, highest N wins)

Keep `catalog.json` in sync when you add or remove a declared item.

## Skills

Clone playground projects and install requirements: [`skills/playground-setup/SKILL.md`](skills/playground-setup/SKILL.md).

Declare GitHub issues with the 4d/4d structure: [`skills/declare-issues/SKILL.md`](skills/declare-issues/SKILL.md).

Cursor discovers the same skill via `.cursor/skills` → `skills`.

## Playground

Playground projects are independent git checkouts. Local folder names and locations are not fixed. Resolve them with `skills/playground-setup/scripts/resolve_checkouts.py` using the remotes in `catalog.json`.
