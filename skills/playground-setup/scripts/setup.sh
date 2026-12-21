#!/usr/bin/env bash
# Clone playground fixture projects next to this catalog and install requirements.
set -euo pipefail

CATALOG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
PLAYGROUND_ROOT="$(cd "$CATALOG_ROOT/.." && pwd)"

die() {
  echo "error: $*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "missing required tool: $1"
}

echo "==> catalog:    $CATALOG_ROOT"
echo "==> playground: $PLAYGROUND_ROOT"

need_cmd git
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

clone_url() {
  local ssh="$1"
  local https="$2"
  if GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=8" git ls-remote "$ssh" HEAD >/dev/null 2>&1; then
    echo "$ssh"
  else
    echo "$https"
  fi
}

clone_project() {
  local id="$1"
  local path="$2"
  local ssh="$3"
  local https="$4"
  local dest="$PLAYGROUND_ROOT/$path"

  if [[ -d "$dest/.git" ]]; then
    echo "==> $id: already cloned at $path/"
    return
  fi
  if [[ -e "$dest" ]]; then
    die "$path exists and is not a git checkout — move it aside, then re-run"
  fi

  local url
  url="$(clone_url "$ssh" "$https")"
  echo "==> $id: cloning $url -> $PLAYGROUND_ROOT/$path"
  git clone "$url" "$dest"
}

# Keep this list in lockstep with catalog.json playground.projects.
clone_project core core git@github.com:Tmp-Feature-Factory/core.git https://github.com/Tmp-Feature-Factory/core.git
clone_project tests tests git@github.com:Tmp-Feature-Factory/tests.git https://github.com/Tmp-Feature-Factory/tests.git
clone_project docs docs git@github.com:Tmp-Feature-Factory/docs.git https://github.com/Tmp-Feature-Factory/docs.git

echo "==> core: cmake configure (FetchContent deps)"
cmake -S "$PLAYGROUND_ROOT/core" -B "$PLAYGROUND_ROOT/core/build" \
  -DHELIX_BUILD_GUI=ON \
  -DHELIX_BUILD_TESTS=ON \
  -DCMAKE_BUILD_TYPE=Release

echo "==> tests: npm install"
npm install --prefix "$PLAYGROUND_ROOT/tests"

echo "==> docs: npm install"
npm install --prefix "$PLAYGROUND_ROOT/docs"

echo "==> playground setup complete"
echo "    core build:  cmake --build $PLAYGROUND_ROOT/core/build -j"
echo "    tests:       npm test --prefix $PLAYGROUND_ROOT/tests"
echo "    docs:        npm run dev --prefix $PLAYGROUND_ROOT/docs"
