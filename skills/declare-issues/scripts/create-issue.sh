#!/usr/bin/env bash
# Create a 4d/4d-structured issue on Tmp-Feature-Factory.
set -euo pipefail

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CATALOG_ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"
ORG="${FF_ISSUE_ORG:-Tmp-Feature-Factory}"
DEFAULT_REPO="${FF_ISSUE_REPO:-$(python3 "$CATALOG_ROOT/skills/playground-setup/scripts/resolve_checkouts.py" --issue-repo)}"

die() {
  echo "error: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage:
  create-issue.sh --kind KIND --title TITLE (--body TEXT | --body-file FILE)
                  [--repo OWNER/REPO] [--parent N] [--ai] [--classic] [--dry-run]

Kinds: epic | feature | requirement | test-case | bug | implementation
Default repo: the catalog issue tracker (currently Tmp-Feature-Factory/core)
EOF
}

kind=""
title=""
body=""
body_file=""
repo="$DEFAULT_REPO"
parent=""
ai=0
classic=0
dry=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --kind) kind="${2:-}"; shift 2 ;;
    --title) title="${2:-}"; shift 2 ;;
    --body) body="${2:-}"; shift 2 ;;
    --body-file) body_file="${2:-}"; shift 2 ;;
    --repo) repo="${2:-}"; shift 2 ;;
    --parent) parent="${2:-}"; shift 2 ;;
    --ai) ai=1; shift ;;
    --classic) classic=1; shift ;;
    --dry-run) dry=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[[ -n "$kind" ]] || { usage; die "--kind is required"; }
[[ -n "$title" ]] || die "--title is required"
if [[ -n "$body_file" ]]; then
  [[ -f "$body_file" ]] || die "body file not found: $body_file"
  body="$(cat "$body_file")"
fi
[[ -n "$body" ]] || die "--body or --body-file is required"

case "$repo" in
  "$ORG"/*) ;;
  *) die "repo must be in $ORG (got $repo)" ;;
esac

command -v gh >/dev/null 2>&1 || die "missing required tool: gh"
gh auth status >/dev/null 2>&1 || die "gh is not authenticated"

org_types="$(gh api "/orgs/$ORG/issue-types" --jq '.[].name' 2>/dev/null || true)"
has_type() {
  printf '%s\n' "$org_types" | grep -Fxq "$1"
}

labels=()
type=""
need_parent=0
parent_labels=()

case "$kind" in
  epic)
    labels=("epic")
    ;;
  feature)
    labels=("Feature" "user story")
    if has_type "User story"; then
      type="User story"
    elif has_type "Feature"; then
      type="Feature"
    fi
    ;;
  requirement)
    labels=("requirement")
    need_parent=1
    parent_labels=("Feature" "user story")
    ;;
  test-case)
    labels=("test case")
    need_parent=1
    parent_labels=("requirement")
    if has_type "Test case"; then
      type="Test case"
    fi
    ;;
  bug)
    labels=("bug")
    if has_type "Bug"; then
      type="Bug"
    fi
    [[ "$title" == \[Bug\]:* ]] || title="[Bug]: $title"
    ;;
  implementation)
    labels=("implementation" "needs validation")
    need_parent=1
    parent_labels=("Feature" "user story")
    if has_type "Task"; then
      type="Task"
    fi
    ;;
  *)
    die "unknown kind: $kind"
    ;;
esac

if [[ "$ai" -eq 1 ]]; then
  labels+=("ai")
fi

if [[ "$need_parent" -eq 1 && -z "$parent" ]]; then
  die "$kind requires --parent"
fi

if [[ -n "$parent" ]]; then
  parent_json="$(gh issue view "$parent" -R "$repo" --json number,labels,title)"
  parent_ok=0
  if [[ "${#parent_labels[@]}" -eq 0 ]]; then
    parent_ok=1
  else
    for want in "${parent_labels[@]}"; do
      if printf '%s' "$parent_json" | python3 -c 'import json,sys; want=sys.argv[1]; labels=[x["name"] for x in json.load(sys.stdin)["labels"]]; sys.exit(0 if want in labels else 1)' "$want"; then
        parent_ok=1
        break
      fi
    done
  fi
  [[ "$parent_ok" -eq 1 ]] || die "parent #$parent on $repo does not have the expected labels: ${parent_labels[*]}"
fi

if [[ "$kind" == "requirement" ]]; then
  if ! printf '%s' "$body" | grep -q "Acceptance Criteria"; then
    die "requirement body must include an Acceptance Criteria table"
  fi
fi

if [[ "$kind" == "test-case" ]]; then
  printf '%s' "$title" | grep -Eiq '^Verify ' || echo "warning: test case titles on 4d/4d start with Verify" >&2
fi

args=(issue create -R "$repo" --title "$title" --body "$body")
for label in "${labels[@]}"; do
  args+=(--label "$label")
done
if [[ -n "$type" ]]; then
  args+=(--type "$type")
fi
if [[ -n "$parent" ]]; then
  args+=(--parent "$parent")
fi

echo "repo:   $repo"
echo "kind:   $kind"
echo "title:  $title"
echo "labels: ${labels[*]}"
echo "type:   ${type:-none}"
echo "parent: ${parent:-none}"
if [[ "$classic" -eq 1 && "$kind" == "feature" ]]; then
  echo "shape:  classic user story"
fi

if [[ "$dry" -eq 1 ]]; then
  echo "dry-run: gh issue create -R $repo --title $(printf '%q' "$title") --label …"
  exit 0
fi

created_url="$(gh "${args[@]}")"
echo "$created_url"
created_number="${created_url##*/}"
if [[ "$kind" == "feature" || -n "$parent" ]]; then
  "$SKILL_ROOT/scripts/sync-project.sh" --issue "$created_number" --repo "$repo" \
    || echo "warning: GitHub project sync failed" >&2
fi
