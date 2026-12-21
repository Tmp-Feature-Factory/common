---
name: playground-setup
description: >-
  Clone Feature Factory playground fixture projects (Helix core, tests, docs)
  into the local ff-playground folder and install their requirements. Use when
  setting up the playground, cloning core/tests/docs, installing Helix/CMake/npm
  dependencies, or when the user asks to bootstrap or repair a playground
  checkout.
---

# Playground setup

`ff-playground/` is a **folder**, not a git repo. It holds sibling checkouts:

| Folder | Repo |
|--------|------|
| `core/` | [Tmp-Feature-Factory/core](https://github.com/Tmp-Feature-Factory/core) |
| `tests/` | [Tmp-Feature-Factory/tests](https://github.com/Tmp-Feature-Factory/tests) |
| `docs/` | [Tmp-Feature-Factory/docs](https://github.com/Tmp-Feature-Factory/docs) |
| `common/` | this catalog ([Tmp-Feature-Factory/common](https://github.com/Tmp-Feature-Factory/common)) |

Projects are declared in [`catalog.json`](../../catalog.json).

## When to use

- First playground setup
- Missing `core/`, `tests/`, or `docs/`
- Fresh machine: CMake deps, `node_modules`
- User asks to clone playground projects or install playground requirements

## Clone this catalog (if needed)

```bash
mkdir -p ff-playground
git clone git@github.com:Tmp-Feature-Factory/common.git ff-playground/common
# HTTPS fallback:
# git clone https://github.com/Tmp-Feature-Factory/common.git ff-playground/common
```

## Run

From `ff-playground/common` (or any checkout of this repo whose parent is the playground folder):

```bash
./skills/playground-setup/scripts/setup.sh
```

The script:

1. Checks tools: `git`, CMake 3.16+, C++17 compiler, Node.js 20+, npm
2. Treats the parent of this repo as the playground folder
3. Clones any missing sibling (`core`, `tests`, `docs`) over SSH, falling back to HTTPS
4. Leaves existing git checkouts in place (no pull, no reset)
5. Configures `core` with CMake so FetchContent can download GLFW, ImGui, and Catch2
6. Runs `npm install` in `tests` and `docs`

## After setup

- Core build: `cmake --build ../core/build -j` from `common/`
- Tests: `npm test` in `../tests`
- Docs: `npm run dev` in `../docs`

## Failures

- Missing tool → install it, then re-run
- Clone auth failure → `gh auth login` or SSH keys for GitHub
- Existing sibling folder that is not a git repo → stop and ask; do not delete it
- Do not turn `ff-playground/` into a git repo
