---
name: declare-feature
description: >-
  Declares a 4d/4d-style feature or user story issue in the Tmp-Feature-Factory
  org. Use when filing a feature, user story, or Feature Factory feature on
  the catalog issue tracker.
---

# Declare feature / user story

Parent skill: [declare-issues](../declare-issues/SKILL.md). Structure: [structure.md](../declare-issues/structure.md).

Labels: `Feature` + `user story` (add `--ai` when an agent files it). Type: `User story` when the org has it, otherwise `Feature`.

Default body is the Feature Factory lifecycle shape. Use `--classic` and [templates/feature-classic.md](../declare-issues/templates/feature-classic.md) when the user wants the classic `As a / I want / so that` template.

## Steps

1. Run `./skills/declare-issues/scripts/ensure-schema.sh` if labels may be missing.
2. Fill [templates/feature.md](../declare-issues/templates/feature.md) (or the classic template).
3. Create:

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind feature \
  --title "Imperative product change" \
  --body-file /tmp/feature.md \
  [--parent EPIC] \
  [--ai]
```

`--parent` is optional. Prefer listing the feature on the epic body; use `--parent` only when the user wants a native sub-issue.

4. The helper also creates the feature GitHub Project and adds the issue to **Playground features**.
5. Add requirements with [declare-requirement](../declare-requirement/SKILL.md) as sub-issues of this feature.
