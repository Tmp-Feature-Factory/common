---
name: declare-issues
description: >-
  Declares GitHub issues in the Tmp-Feature-Factory org using the same structure
  as 4d/4d: epic, feature/user story, requirement, acceptance criteria, test
  case, bug, and implementation sub-issues. Use when filing, creating, or
  structuring playground issues, features, requirements, test cases, or bugs.
---

# Declare issues

Playground issues follow [`4d/4d`](https://github.com/4d/4d). Read [structure.md](structure.md) before creating anything.

Default GitHub repo: the catalog project marked `issueTracker` (currently `Tmp-Feature-Factory/core`). Override with `--repo OWNER/REPO`. Local checkout folder names do not matter.

## Sub-skills

| Kind | Skill |
|------|--------|
| Schema (labels, templates, types) | this skill → `scripts/ensure-schema.sh` |
| Epic | [declare-epic](../declare-epic/SKILL.md) |
| Feature / user story | [declare-feature](../declare-feature/SKILL.md) |
| Requirement + acceptance criteria | [declare-requirement](../declare-requirement/SKILL.md) |
| Test case | [declare-test-case](../declare-test-case/SKILL.md) |
| Bug | [declare-bug](../declare-bug/SKILL.md) |
| Implementation step | [declare-implementation](../declare-implementation/SKILL.md) |

Pick the sub-skill for the kind the user asked for. A full feature tree is: feature → requirements → test cases. Bugs hang off the failing test case when there is one.

## Before the first issue

```bash
./skills/declare-issues/scripts/ensure-schema.sh
```

Needs `gh` auth with `repo`. Org issue types `User story` and `Test case` need `admin:org`; the script warns and continues with labels if that scope is missing.

## Create helper

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind feature|epic|requirement|test-case|bug|implementation \
  --title "…" \
  --body-file /tmp/issue.md \
  [--repo OWNER/REPO] \
  [--parent 12] \
  [--ai]
```

The helper sets labels, type, and native parent. Do not invent a second label scheme.

## Rules

- Parent links use GitHub sub-issues (`--parent`), not only a markdown mention
- Requirement without acceptance criteria is incomplete
- Test case parent must be a `requirement` issue
- Do not file product-tree issues on `common`
- Do not close or rewrite existing 4d/4d issues
