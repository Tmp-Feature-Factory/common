---
name: declare-epic
description: >-
  Declares a 4d/4d-style epic issue in the Tmp-Feature-Factory org. Use when
  filing an epic, initiative, or multi-feature parent on the catalog issue tracker.
---

# Declare epic

Parent skill: [declare-issues](../declare-issues/SKILL.md). Structure: [structure.md](../declare-issues/structure.md).

An epic is labeled `epic`. Child features stay independent issues. List them in the epic body table. Do not make the epic a GitHub parent of the features unless the user asks.

## Steps

1. Run `./skills/declare-issues/scripts/ensure-schema.sh` if labels may be missing.
2. Fill [templates/epic.md](../declare-issues/templates/epic.md).
3. Create:

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind epic \
  --title "Initiative name" \
  --body-file /tmp/epic.md
```

4. File each part with [declare-feature](../declare-feature/SKILL.md), then edit the epic body so the parts table links those issue numbers.
