---
name: declare-test-case
description: >-
  Declares a 4d/4d-style test case sub-issue in the Tmp-Feature-Factory org.
  Use when filing a test case, Verify-titled check, or preconditions/steps/
  expected result issue under a requirement.
---

# Declare test case

Parent skill: [declare-issues](../declare-issues/SKILL.md). Structure: [structure.md](../declare-issues/structure.md).

A test case is a native sub-issue of a **requirement**. Label: `test case`. Type: `Test case` when the org has it.

Title starts with `Verify`. One test case covers one acceptance criterion.

## Body

Fill [templates/test-case.md](../declare-issues/templates/test-case.md):

- `## Preconditions`
- `## Steps`
- `## Expected Result`

## Steps

1. Confirm the parent requirement issue number.
2. Run `./skills/declare-issues/scripts/ensure-schema.sh` if labels may be missing.
3. Create:

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind test-case \
  --title "Verify …" \
  --body-file /tmp/test-case.md \
  --parent REQUIREMENT
```

4. If the case fails, file the defect with [declare-bug](../declare-bug/SKILL.md) as a sub-issue of this test case.
