---
name: playground-setup
description: >-
  Finds independent Feature Factory playground checkouts by git remote, wherever
  they live and whatever the local folder is named, then installs their
  requirements. Use when setting up the playground, locating Helix core/tests/docs
  checkouts, installing CMake/npm dependencies, or repairing a playground
  checkout.
---

# Playground setup

Playground projects are **independent git repos**. A checkout can live anywhere and use any local folder name. Identify it by `origin`, not by path.

Projects are declared in [`catalog.json`](../../catalog.json).

| Id | GitHub repo |
|----|-------------|
| `core` | [Tmp-Feature-Factory/core](https://github.com/Tmp-Feature-Factory/core) |
| `tests` | [Tmp-Feature-Factory/tests](https://github.com/Tmp-Feature-Factory/tests) |
| `docs` | [Tmp-Feature-Factory/docs](https://github.com/Tmp-Feature-Factory/docs) |

This catalog is [Tmp-Feature-Factory/common](https://github.com/Tmp-Feature-Factory/common). It does not have to sit beside the project checkouts.

## When to use

- First playground setup
- Locating existing core / tests / docs checkouts
- Fresh machine: CMake deps, `node_modules`
- User asks to clone playground projects or install playground requirements

## Resolve checkouts

```bash
python3 ./skills/playground-setup/scripts/resolve_checkouts.py
```

Search order:

1. `FF_CHECKOUT_CORE` / `FF_CORE_PATH` (same pattern for `TESTS` and `DOCS`)
2. Current directory, this catalog checkout, and one-level children of those dirs and of the catalog parent
3. `FF_SEARCH_ROOTS` and `FF_CLONE_DIR`

A match is a git repo whose `origin` is the catalog remote.

## Run

From this catalog checkout:

```bash
./skills/playground-setup/scripts/setup.sh
```

The script:

1. Checks tools: `git`, CMake 3.16+, C++17 compiler, Node.js 20+, npm, Python 3
2. Resolves each project checkout by remote
3. If a checkout is missing, clones it only when `FF_CLONE_DIR` is set
4. Leaves existing git checkouts in place (no pull, no reset)
5. Configures the core checkout with CMake so FetchContent can download GLFW, ImGui, and Catch2
6. Runs `npm install` in the tests and docs checkouts

## After setup

Use the resolved paths from `resolve_checkouts.py`:

- Core build: `cmake --build <core-checkout>/build -j`
- Tests: `npm test --prefix <tests-checkout>`
- Docs: `npm run dev --prefix <docs-checkout>`

## Failures

- Missing tool → install it, then re-run
- Clone auth failure → `gh auth login` or SSH keys for GitHub
- Missing checkout and no `FF_CLONE_DIR` → set the checkout path or clone dir; do not assume folder names
- Existing folder that is not the expected remote → stop and ask; do not delete it
