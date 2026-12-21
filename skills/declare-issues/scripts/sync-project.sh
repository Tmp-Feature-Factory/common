#!/usr/bin/env bash
# Create or reuse a 4d-style GitHub Project for a feature issue and add related issues.
set -euo pipefail

ORG="${FF_ISSUE_ORG:-Tmp-Feature-Factory}"
ROADMAP="${FF_ISSUE_PROJECT:-}"
if [[ -z "$ROADMAP" && "$ORG" == "Tmp-Feature-Factory" ]]; then
  ROADMAP="1"
fi

die() {
  echo "error: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Usage:
  sync-project.sh --issue N [--repo OWNER/REPO] [--add M] [--title TITLE] [--dry-run]

Creates a GitHub Project titled "{issue} {title}" for a feature (4d uses "{F-id} {title}"),
adds the feature issue, optional extra issues, and files the feature on the shared
roadmap board (Playground features / 4d Features Roadmap).
EOF
}

issue=""
repo="${FF_ISSUE_REPO:-$ORG/core}"
title=""
dry=0
adds=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --issue) issue="${2:-}"; shift 2 ;;
    --repo) repo="${2:-}"; shift 2 ;;
    --title) title="${2:-}"; shift 2 ;;
    --add) adds+=("${2:-}"); shift 2 ;;
    --dry-run) dry=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[[ -n "$issue" ]] || { usage; die "--issue is required"; }
command -v gh >/dev/null 2>&1 || die "missing required tool: gh"
gh auth status >/dev/null 2>&1 || die "gh is not authenticated"

owner="${repo%/*}"
name="${repo#*/}"

walk_feature_issue() {
  python3 - "$owner" "$name" "$1" <<'PY'
import json, subprocess, sys
owner, name, number = sys.argv[1], sys.argv[2], int(sys.argv[3])
query = """
query($o:String!, $n:String!, $i:Int!) {
  repository(owner:$o, name:$n) {
    issue(number:$i) {
      number
      title
      url
      labels(first: 20) { nodes { name } }
      parent {
        number title url
        labels(first: 20) { nodes { name } }
        parent {
          number title url
          labels(first: 20) { nodes { name } }
          parent {
            number title url
            labels(first: 20) { nodes { name } }
          }
        }
      }
    }
  }
}
"""
raw = subprocess.check_output(
    ["gh", "api", "graphql", "-f", f"query={query}", "-F", f"o={owner}", "-F", f"n={name}", "-F", f"i={number}"],
    text=True,
)
node = json.loads(raw)["data"]["repository"]["issue"]
chain = [node]
while node and node.get("parent"):
    node = node["parent"]
    chain.append(node)

def is_feature(item):
    labels = [x["name"] for x in (item.get("labels") or {}).get("nodes") or []]
    return "Feature" in labels or "user story" in labels

feature = next((item for item in chain if is_feature(item)), chain[-1])
print(json.dumps({
    "featureNumber": feature["number"],
    "featureTitle": feature["title"],
    "featureUrl": feature["url"],
    "issueUrl": chain[0]["url"],
    "isFeature": is_feature(chain[0]),
}))
PY
}

resolved="$(walk_feature_issue "$issue")"
issue_url="$(printf '%s' "$resolved" | python3 -c 'import json,sys; print(json.load(sys.stdin)["issueUrl"])')"
feature_number="$(printf '%s' "$resolved" | python3 -c 'import json,sys; print(json.load(sys.stdin)["featureNumber"])')"
feature_title="$(printf '%s' "$resolved" | python3 -c 'import json,sys; print(json.load(sys.stdin)["featureTitle"])')"
feature_url="$(printf '%s' "$resolved" | python3 -c 'import json,sys; print(json.load(sys.stdin)["featureUrl"])')"
is_feature="$(printf '%s' "$resolved" | python3 -c 'import json,sys; print("1" if json.load(sys.stdin)["isFeature"] else "0")')"

project_title="${title:-$feature_number $feature_title}"
project_title="${project_title:0:120}"

existing_feature_project() {
  python3 - "$owner" "$name" "$feature_number" "$ROADMAP" "$project_title" <<'PY'
import json, subprocess, sys
owner, name, number, roadmap, title = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], sys.argv[5]
query = """
query($o:String!, $n:String!, $i:Int!) {
  repository(owner:$o, name:$n) {
    issue(number:$i) {
      projectItems(first: 20) {
        nodes { project { number title closed } }
      }
    }
  }
}
"""
raw = subprocess.check_output(
    ["gh", "api", "graphql", "-f", f"query={query}", "-F", f"o={owner}", "-F", f"n={name}", "-F", f"i={number}"],
    text=True,
)
nodes = json.loads(raw)["data"]["repository"]["issue"]["projectItems"]["nodes"]
projects = [n["project"] for n in nodes if n and n.get("project") and not n["project"].get("closed")]
roadmap_n = int(roadmap) if roadmap.isdigit() else None
dedicated = [p for p in projects if p.get("number") != roadmap_n]
for group in (dedicated, projects):
    for p in group:
        if p.get("title") == title:
            print(p["number"])
            raise SystemExit
if dedicated:
    print(dedicated[0]["number"])
PY
}

find_project_number() {
  local want="$1"
  gh project list --owner "$ORG" --limit 200 --format json | python3 -c '
import json,sys
want=sys.argv[1]
data=json.load(sys.stdin)
projects=data.get("projects", data)
for p in projects:
    if p.get("title")==want and not p.get("closed"):
        print(p.get("number"))
        break
' "$want"
}

add_to_project() {
  local number="$1" url="$2"
  gh project item-add "$number" --owner "$ORG" --url "$url" >/dev/null
}

echo "repo:    $repo"
echo "issue:   $issue"
echo "title:   $project_title"
echo "roadmap: ${ROADMAP:-none}"

if [[ "$dry" -eq 1 ]]; then
  echo "dry-run: create/reuse project and add issues"
  exit 0
fi

project_number="$(existing_feature_project || true)"
if [[ -z "$project_number" ]]; then
  project_number="$(find_project_number "$project_title" || true)"
fi
if [[ -z "$project_number" ]]; then
  created="$(gh project create --owner "$ORG" --title "$project_title" --format json)"
  project_number="$(printf '%s' "$created" | python3 -c 'import json,sys; print(json.load(sys.stdin)["number"])')"
  gh project link "$project_number" --owner "$ORG" --repo "$name" >/dev/null || true
fi

if [[ -z "$project_number" ]]; then
  die "could not resolve a GitHub Project for issue #$issue"
fi

add_to_project "$project_number" "$feature_url"
if [[ "$issue_url" != "$feature_url" ]]; then
  add_to_project "$project_number" "$issue_url"
fi
while IFS= read -r sub_url; do
  [[ -n "$sub_url" ]] || continue
  add_to_project "$project_number" "$sub_url"
done < <(gh api "repos/$repo/issues/$feature_number/sub_issues" --jq '.[].html_url' 2>/dev/null || true)
for extra in "${adds[@]+"${adds[@]}"}"; do
  extra_url="$(gh issue view "$extra" -R "$repo" --json url --jq .url)"
  add_to_project "$project_number" "$extra_url"
done

if [[ -n "$ROADMAP" ]]; then
  add_to_project "$ROADMAP" "$feature_url" || true
fi

project_url="https://github.com/orgs/$ORG/projects/$project_number"
echo "project: $project_url"
