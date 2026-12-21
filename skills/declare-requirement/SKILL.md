---
name: declare-requirement
description: >-
  Declares a 4d/4d-style requirement sub-issue with numbered acceptance criteria
  in the Tmp-Feature-Factory org. Use when filing requirements, acceptance
  criteria, or Given/When/Then sub-issues under a feature.
---

# Declare requirement

Parent skill: [declare-issues](../declare-issues/SKILL.md). Structure: [structure.md](../declare-issues/structure.md).

A requirement is a native sub-issue of a feature. Label: `requirement`.

## Title

- Feature Factory: `N — Name`
- Classic 4D: `N.M - Given … when … then …`

## Body

Fill [templates/requirement.md](../declare-issues/templates/requirement.md). The body must include **Description** and an **Acceptance Criteria** table numbered from `AC1`. Criteria are specific, testable, and generic.

## Steps

1. Confirm the parent feature issue number.
2. Run `./skills/declare-issues/scripts/ensure-schema.sh` if labels may be missing.
3. Create:

```bash
./skills/declare-issues/scripts/create-issue.sh \
  --kind requirement \
  --title "1 — Name" \
  --body-file /tmp/requirement.md \
  --parent FEATURE
```

4. Add one test case per acceptance criterion with [declare-test-case](../declare-test-case/SKILL.md).
