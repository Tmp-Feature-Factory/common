---
name: declare-bug
description: >-
  Declares a 4d/4d-style bug issue in the Tmp-Feature-Factory org. Use when
  filing a bug, defect, [Bug] report, or a failing test case follow-up.
---

# Declare bug

Parent skill: [declare-issues](../declare-issues/SKILL.md). Structure: [structure.md](../declare-issues/structure.md).

Label: `bug`. Type: `Bug`. Title is prefixed with `[Bug]:` when missing.

When a test case failed, pass that test case as `--parent`. Otherwise parent may be a requirement or feature, or omitted.

## Body

Fill [templates/bug.md](../declare-issues/templates/bug.md): Description, Steps to reproduce, Actual result, Expected result, Version, Platforms (`macOS` / `Windows` / `Linux`).

## Steps

1. Run `./skills/declare-issues/scripts/ensure-schema.sh` if labels may be missing.
2. Create:

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind bug \
  --title "short summary" \
  --body-file /tmp/bug.md \
  [--parent TEST_CASE]
```

The helper adds the bug to the parent feature GitHub Project when a parent is set.
