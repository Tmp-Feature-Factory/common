# 4D issue structure (playground mapping)

Source of truth: private repo [`4d/4d`](https://github.com/4d/4d). Playground issues are declared on the catalog issue tracker, currently **`Tmp-Feature-Factory/core`** (same role as `4d/4d`). Code lands in the independent `core` / `tests` / `docs` GitHub repos; local checkout paths and folder names are not fixed.

## Hierarchy

```text
epic                         label: epic
 └── feature / user story    labels: Feature + user story   type: User story (fallback: Feature)
      ├── requirement        label: requirement            parent: feature
      │    └── test case     label: test case              type: Test case    parent: requirement
      │         └── bug      label: bug                    type: Bug          parent: test case (typical)
      └── implementation     label: implementation         parent: feature
```

Native GitHub **sub-issues** (`gh issue create --parent N`) carry the parent link. Epics in `4d/4d` list child features in the body table; they are not always native sub-issues.

The [`4d` org](https://github.com/4d) also organises work as GitHub Projects: a shared **Features Roadmap** board, plus **one project per feature** titled like `F-1192 License the MCP server…`. The feature issue and related bugs sit on that feature project. Playground declare-issues does the same with a per-feature project and the shared **Playground features** board.

## Kinds

| Kind | Labels | Issue type | Parent | Title |
|------|--------|------------|--------|--------|
| Epic | `epic` | — | none | Short initiative name |
| Feature | `Feature`, `user story` (+ `ai` if an agent filed it) | `User story` | epic optional | Imperative product change |
| Requirement | `requirement` | — | feature | Feature Factory: `N — Name`. Classic 4D: `N.M - Given … when … then …` |
| Test case | `test case` | `Test case` | requirement | `Verify …` |
| Bug | `bug` | `Bug` | test case, requirement, or feature | `[Bug]: …` |
| Implementation | `implementation` (+ `needs validation` until a developer validates) | `Task` | feature | Plan step summary |

## Bodies

### Epic

Lifecycle table (Preparation / Specification / Implementation), description, numbered parts with feature issue links, user stories (`As a` / `I want` / `so that`), DEV / PO / QA, Links.

### Feature

Two accepted shapes:

1. **Classic 4D user story** — `## User Story` with `As a … I want … so that …`, functional requirements, **DEV** / **PO** / **QA**, `## Links`. Footer: use sub-issues for requirements.
2. **Feature Factory** — lifecycle gates G1–G5, `## Summary`, sources, deliverables table.

New playground features use the Feature Factory shape unless the user asks for the classic template.

### Requirement

```markdown
**Description**: …

**Acceptance Criteria**:

| # | Criterion |
|---|---|
| AC1 | … |
```

Acceptance criteria are specific, testable, and generic (no example identifiers). Number ACs from AC1 in each requirement.

### Test case

```markdown
## Preconditions
- …

## Steps
1. …

## Expected Result
- …
```

One test case covers one acceptance criterion. Title starts with `Verify`.

### Bug

```markdown
### Description
…

#### Steps to reproduce
1.

#### Actual result

#### Expected result

### Version

### Platforms
macOS / Windows / Linux
```

### Implementation

Plan-step body: what to implement, why (cite `N.ACk`), where, how to check, blocked-by, requirement issue links.

## Org types today

`Tmp-Feature-Factory` currently has issue types `Task`, `Bug`, `Feature`. `4d/4d` uses `Task`, `Bug`, `User story`, `Test case`. Creating org types needs `admin:org`. Until those types exist, declare scripts set `Feature` on features and omit type on test cases; labels still match 4D.
