---
name: declare-implementation
description: >-
  Declares a 4d/4d-style implementation sub-issue of a feature in the
  Tmp-Feature-Factory org. Use when filing an implementation step, plan step,
  or needs-validation sub-issue under a feature.
---

# Declare implementation step

Parent skill: [declare-issues](../declare-issues/SKILL.md). Structure: [structure.md](../declare-issues/structure.md).

An implementation step is a native sub-issue of a **feature**. Labels: `implementation` + `needs validation`. Type: `Task` when available. Add `--ai` when an agent files it.

A developer validates the step before implementation (`validated` replaces `needs validation`). Do not mark it validated in this skill.

## Body

Fill [templates/implementation.md](../declare-issues/templates/implementation.md): what to implement, why (cite `N.ACk`), where, how to check, requirement issue links, blocked-by.

## Steps

1. Confirm the parent feature issue number.
2. Run `./skills/declare-issues/scripts/ensure-schema.sh` if labels may be missing.
3. Create:

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind implementation \
  --title "Plan step summary" \
  --body-file /tmp/implementation.md \
  --parent FEATURE \
  [--ai]
```

The helper adds the step to the parent feature GitHub Project.
