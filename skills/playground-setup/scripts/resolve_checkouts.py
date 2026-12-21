#!/usr/bin/env python3
"""Resolve independent playground checkouts by git remote, not folder name."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

CATALOG_ROOT = Path(__file__).resolve().parents[3]


def die(message: str) -> None:
    print(f"error: {message}", file=sys.stderr)
    raise SystemExit(1)


def load_catalog() -> dict:
    return json.loads((CATALOG_ROOT / "catalog.json").read_text())


def normalize_remote(url: str) -> str:
    value = url.strip()
    if value.endswith(".git"):
        value = value[:-4]
    value = value.replace("git@github.com:", "github.com/")
    value = value.replace("ssh://git@github.com/", "github.com/")
    value = value.replace("https://github.com/", "github.com/")
    value = value.replace("http://github.com/", "github.com/")
    return value.lower().rstrip("/")


def origin_of(path: Path) -> str | None:
    if not (path / ".git").exists():
        return None
    try:
        url = subprocess.check_output(
            ["git", "-C", str(path), "remote", "get-url", "origin"],
            text=True,
            stderr=subprocess.DEVNULL,
        ).strip()
    except (subprocess.CalledProcessError, FileNotFoundError):
        return None
    return normalize_remote(url) if url else None


def wanted_remote(project: dict) -> str:
    return normalize_remote(project.get("https") or project["repo"])


def env_path(project_id: str) -> Path | None:
    keys = [
        f"FF_CHECKOUT_{project_id.upper().replace('-', '_')}",
        f"FF_{project_id.upper().replace('-', '_')}_PATH",
    ]
    for key in keys:
        value = os.environ.get(key)
        if value:
            return Path(value).expanduser().resolve()
    return None


def iter_search_dirs() -> list[Path]:
    roots: list[Path] = []
    cwd = Path.cwd().resolve()
    roots.append(cwd)
    roots.append(CATALOG_ROOT)
    roots.append(CATALOG_ROOT.parent)
    extra = os.environ.get("FF_SEARCH_ROOTS", "")
    for item in extra.split(os.pathsep):
        if item.strip():
            roots.append(Path(item).expanduser().resolve())
    clone_dir = os.environ.get("FF_CLONE_DIR")
    if clone_dir:
        roots.append(Path(clone_dir).expanduser().resolve())

    seen: set[Path] = set()
    dirs: list[Path] = []
    for root in roots:
        candidates = [root]
        if root.is_dir():
            try:
                candidates.extend(sorted(p for p in root.iterdir() if p.is_dir()))
            except OSError:
                pass
        for candidate in candidates:
            resolved = candidate.resolve()
            if resolved in seen:
                continue
            seen.add(resolved)
            dirs.append(resolved)
    return dirs


def resolve_project(project: dict, search_dirs: list[Path]) -> Path | None:
    wanted = wanted_remote(project)
    override = env_path(project["id"])
    if override is not None:
        origin = origin_of(override)
        if origin != wanted:
            die(
                f"{project['id']}: {override} is not a checkout of {project['repo']}"
                + (f" (origin {origin})" if origin else "")
            )
        return override

    matches: list[Path] = []
    for directory in search_dirs:
        if origin_of(directory) == wanted:
            matches.append(directory)
    unique = list(dict.fromkeys(matches))
    if len(unique) > 1:
        listed = ", ".join(str(path) for path in unique)
        die(f"{project['id']}: multiple checkouts of {project['repo']}: {listed}")
    return unique[0] if unique else None


def resolve_all() -> dict[str, str | None]:
    catalog = load_catalog()
    search_dirs = iter_search_dirs()
    resolved: dict[str, str | None] = {}
    for project in catalog["playground"]["projects"]:
        path = resolve_project(project, search_dirs)
        resolved[project["id"]] = str(path) if path else None
    return resolved


def issue_repo() -> str:
    catalog = load_catalog()
    for project in catalog["playground"]["projects"]:
        if project.get("issueTracker"):
            return project["repo"]
    die("catalog.json has no playground project with issueTracker: true")


def main() -> None:
    if len(sys.argv) > 1 and sys.argv[1] == "--issue-repo":
        print(issue_repo())
        return
    if len(sys.argv) > 1 and sys.argv[1] == "--repos":
        catalog = load_catalog()
        print(",".join(project["repo"].split("/", 1)[1] for project in catalog["playground"]["projects"]))
        return
    resolved = resolve_all()
    json.dump(resolved, sys.stdout, indent=2)
    sys.stdout.write("\n")
    if any(path is None for path in resolved.values()) and "--allow-missing" not in sys.argv:
        raise SystemExit(2)


if __name__ == "__main__":
    main()
