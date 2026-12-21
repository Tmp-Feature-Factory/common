#!/usr/bin/env bash
# Find independent playground checkouts by git remote and install requirements.
set -euo pipefail

CATALOG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
RESOLVE="$CATALOG_ROOT/skills/playground-setup/scripts/resolve_checkouts.py"

die() {
  echo "error: $*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing required tool: $1"
}

need_cmd git
need_cmd python3
need_cmd cmake
need_cmd node
need_cmd npm

cmake_major="$(cmake --version | head -n1 | awk '{print $3}')"
cmake_ok="$(awk -v v="$cmake_major" 'BEGIN {
  split(v, a, ".");
  print (a[1] > 3 || (a[1] == 3 && a[2] >= 16)) ? "yes" : "no"
}')"
[[ "$cmake_ok" == "yes" ]] || die "CMake 3.16+ required (found $cmake_major)"

node_major="$(node -p 'process.versions.node.split(".")[0]')"
[[ "$node_major" -ge 20 ]] || die "Node.js 20+ required (found $(node -v))"

if command -v c++ >/dev/null 2>&1; then
  :
elif command -v clang++ >/dev/null 2>&1; then
  :
elif command -v g++ >/dev/null 2>&1; then
  :
else
  die "missing C++ compiler (c++, clang++, or g++)"
fi

echo "==> catalog: $CATALOG_ROOT"

clone_url() {
  local ssh="$1"
  local https="$2"
  if GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=8" git ls-remote "$ssh" HEAD >/dev/null 2>&1; then
    echo "$ssh"
  else
    echo "$https"
  fi
}

clone_missing() {
  local id="$1" repo="$2" ssh="$3" https="$4"
  local clone_dir="${FF_CLONE_DIR:-}"
  [[ -n "$clone_dir" ]] || die "$id: no checkout of $repo found. Set FF_CHECKOUT_$(echo "$id" | tr '[:lower:]-' '[:upper:]_')=/path/to/checkout or FF_CLONE_DIR=/path/to/clone/into"
  mkdir -p "$clone_dir"
  local dest="$clone_dir/${repo##*/}"
  if [[ -e "$dest" ]]; then
    die "$dest exists and is not a checkout of $repo — pick another FF_CLONE_DIR or FF_CHECKOUT_* path"
  fi
  local url
  url="$(clone_url "$ssh" "$https")"
  echo "==> $id: cloning $url -> $dest"
  git clone "$url" "$dest"
}

resolved_json="$(python3 "$RESOLVE" --allow-missing)"

python3 - "$CATALOG_ROOT/catalog.json" "$resolved_json" <<'PY' > /tmp/ff-playground-projects.tsv
import json, sys
catalog = json.load(open(sys.argv[1]))
resolved = json.loads(sys.argv[2])
for project in catalog["playground"]["projects"]:
    path = resolved.get(project["id"]) or ""
    print("\t".join([
        project["id"],
        project["repo"],
        project["ssh"],
        project["https"],
        project["requirements"]["install"],
        path,
    ]))
PY

while IFS=$'\t' read -r id repo ssh https install path; do
  if [[ -z "$path" ]]; then
    clone_missing "$id" "$repo" "$ssh" "$https"
  else
    echo "==> $id: found $repo at $path"
  fi
done < /tmp/ff-playground-projects.tsv

resolved_json="$(python3 "$RESOLVE")"

python3 - "$CATALOG_ROOT/catalog.json" "$resolved_json" <<'PY' > /tmp/ff-playground-projects.tsv
import json, sys
catalog = json.load(open(sys.argv[1]))
resolved = json.loads(sys.argv[2])
for project in catalog["playground"]["projects"]:
    print("\t".join([
        project["id"],
        project["requirements"]["install"],
        resolved[project["id"]],
    ]))
PY

while IFS=$'\t' read -r id install path; do
  case "$install" in
    cmake-configure)
      echo "==> $id: cmake configure (FetchContent deps)"
      cmake -S "$path" -B "$path/build" \
        -DHELIX_BUILD_GUI=ON \
        -DHELIX_BUILD_TESTS=ON \
        -DCMAKE_BUILD_TYPE=Release
      echo "    build: cmake --build $path/build -j"
      ;;
    npm)
      echo "==> $id: npm install"
      npm install --prefix "$path"
      ;;
    *)
      die "$id: unknown install kind $install"
      ;;
  esac
done < /tmp/ff-playground-projects.tsv

echo "==> playground setup complete"
