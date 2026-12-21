# Feature Factory common

Shared agent catalog for Feature Factory: **skills**, **rules**, **instructions**, and **prompts**.

This repo is an independent git checkout. Playground project repos (`core`, `tests`, `docs`) are also independent: they can live anywhere and use any local folder name. Resolve them by git remote, not by sibling path.

| Kind | Path | Purpose |
|------|------|---------|
| Skills | [`skills/`](skills/) | Task workflows (`SKILL.md`) |
| Rules | [`rules/`](rules/) | Persistent coding / product constraints |
| Instructions | [`instructions/`](instructions/) | Path- or role-scoped agent instructions |
| Prompts | [`prompts/`](prompts/) | Versioned prompt bodies |

Machine-readable index: [`catalog.json`](catalog.json).

## Playground setup

From this catalog checkout:

```bash
python3 ./skills/playground-setup/scripts/resolve_checkouts.py
./skills/playground-setup/scripts/setup.sh
```

The skill finds existing checkouts by `origin` and installs their requirements. Clone a missing checkout only when `FF_CLONE_DIR` is set.

## Issues

Product issues live on the catalog issue tracker ([`Tmp-Feature-Factory/core`](https://github.com/Tmp-Feature-Factory/core)) and follow the [`4d/4d`](https://github.com/4d/4d) tree: epic → feature / user story → requirement → test case, plus bugs and implementation steps.

```bash
./skills/declare-issues/scripts/ensure-schema.sh
```

See [`skills/declare-issues/SKILL.md`](skills/declare-issues/SKILL.md).
