# Feature Factory common

Shared agent catalog for Feature Factory: **skills**, **rules**, **instructions**, and **prompts**.

This repo is meant to sit inside a local `ff-playground/` folder next to the Helix fixture checkouts (`core/`, `tests/`, `docs/`). The playground folder itself is not a git repo.

| Kind | Path | Purpose |
|------|------|---------|
| Skills | [`skills/`](skills/) | Task workflows (`SKILL.md`) |
| Rules | [`rules/`](rules/) | Persistent coding / product constraints |
| Instructions | [`instructions/`](instructions/) | Path- or role-scoped agent instructions |
| Prompts | [`prompts/`](prompts/) | Versioned prompt bodies |

Machine-readable index: [`catalog.json`](catalog.json).

## Playground setup

From `ff-playground/common`:

```bash
./skills/playground-setup/scripts/setup.sh
```

The skill clones missing sibling projects and installs their requirements.

## Issues

Product issues live on [`Tmp-Feature-Factory/core`](https://github.com/Tmp-Feature-Factory/core) and follow the [`4d/4d`](https://github.com/4d/4d) tree: epic → feature / user story → requirement → test case, plus bugs and implementation steps.

```bash
./skills/declare-issues/scripts/ensure-schema.sh
```

See [`skills/declare-issues/SKILL.md`](skills/declare-issues/SKILL.md).
