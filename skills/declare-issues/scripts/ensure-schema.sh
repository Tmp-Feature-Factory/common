#!/usr/bin/env bash
# Provision 4d/4d-like labels, issue types, and templates on Tmp-Feature-Factory.
set -euo pipefail

SKILL_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CATALOG_ROOT="$(cd "$SKILL_ROOT/../.." && pwd)"
PLAYGROUND_ROOT="$(cd "$CATALOG_ROOT/.." && pwd)"
ORG="${FF_ISSUE_ORG:-Tmp-Feature-Factory}"
REPOS_CSV="${FF_ISSUE_REPOS:-core,tests,docs}"

die() {
  echo "error: $*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing required tool: $1"
}

need_cmd gh

gh auth status >/dev/null 2>&1 || die "gh is not authenticated"

ensure_label() {
  local repo="$1" name="$2" color="$3" desc="$4"
  gh label create "$name" -R "$ORG/$repo" --color "$color" --description "$desc" --force >/dev/null
}

echo "==> org: $ORG"
echo "==> labels on: $REPOS_CSV"

IFS=',' read -r -a repos <<<"$REPOS_CSV"
for repo in "${repos[@]}"; do
  echo "--> $ORG/$repo"
  ensure_label "$repo" "Feature" "7FA70C" "Roadmap"
  ensure_label "$repo" "user story" "1EFD86" "User story / feature request"
  ensure_label "$repo" "requirement" "bfd4f2" "Requirement / acceptance criteria of a feature"
  ensure_label "$repo" "test case" "F72799" "Test case for a requirement"
  ensure_label "$repo" "bug" "d73a4a" "Something isn't working"
  ensure_label "$repo" "epic" "B60205" "Initiative split into independent features"
  ensure_label "$repo" "implementation" "1d76db" "Implementation step of a feature (sub-issue)"
  ensure_label "$repo" "needs validation" "fbca04" "Waiting for a developer to validate"
  ensure_label "$repo" "validated" "0e8a16" "Validated by a developer, may be implemented"
  ensure_label "$repo" "ai" "f9d0c4" "Filed or updated by an agent"
  ensure_label "$repo" "implemented by AI" "0E8A16" "Feature Factory: requirement implemented by an agent"
  ensure_label "$repo" "plan" "5319E7" "Feature Factory: implementation plan of a feature"
  ensure_label "$repo" "test-cases-written" "FBCA04" "Feature Factory: test cases written in the requirement sub-issue"
  ensure_label "$repo" "dev" "fbca04" "Development work"
  ensure_label "$repo" "validation" "EFB0B3" "Validation work"
done

echo "==> issue types"
existing_types="$(gh api "/orgs/$ORG/issue-types" --jq '.[].name' 2>/dev/null || true)"
scopes="$(gh auth status 2>&1 | tr '\n' ' ')"
can_admin_org=0
printf '%s' "$scopes" | grep -q "admin:org" && can_admin_org=1

ensure_type() {
  local name="$1" color="$2" desc="$3"
  if printf '%s\n' "$existing_types" | grep -Fxq "$name"; then
    echo "    $name: present"
    return 0
  fi
  if [[ "$can_admin_org" -eq 0 ]]; then
    echo "    $name: missing (need gh auth refresh -h github.com -s admin:org)"
    return 0
  fi
  if gh api -X POST "/orgs/$ORG/issue-types" \
    -f name="$name" -F is_enabled=true -f description="$desc" -f color="$color" >/dev/null 2>/tmp/ff-issue-type.err; then
    echo "    $name: created"
    existing_types+=$'\n'"$name"
  else
    echo "    $name: skipped ($(tr '\n' ' ' </tmp/ff-issue-type.err))"
  fi
}

ensure_type "User story" "green" "Collect user needs and associated functional requirements"
ensure_type "Test case" "blue" "Inputs, conditions, procedure, and expected results for one test"
ensure_type "Bug" "red" "An unexpected problem or behavior"
ensure_type "Task" "yellow" "A specific piece of work"
ensure_type "Feature" "blue" "A request, idea, or new functionality"

copy_templates() {
  local dest="$1"
  mkdir -p "$dest"
  cp "$SKILL_ROOT/github-templates/"* "$dest/"
}

echo "==> GitHub issue templates"
if [[ "${FF_WRITE_TEMPLATES:-0}" == "1" ]]; then
  for repo in "${repos[@]}"; do
    local_checkout="$PLAYGROUND_ROOT/$repo"
    if [[ -d "$local_checkout/.git" ]]; then
      copy_templates "$local_checkout/.github/ISSUE_TEMPLATE"
      echo "    copied templates into $local_checkout/.github/ISSUE_TEMPLATE (uncommitted)"
    else
      echo "    no local checkout for $repo; templates stay in the skill"
    fi
  done
else
  echo "    kept in skills/declare-issues/github-templates (set FF_WRITE_TEMPLATES=1 to copy into local checkouts)"
fi

echo "==> done"
