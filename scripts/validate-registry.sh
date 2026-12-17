#!/usr/bin/env bash
# Validate repositories.json against .gitmodules, gitlinks, and checkouts.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

require_cmd git python3
require_registry

python3 - "${REPO_ROOT}" "${REGISTRY_FILE}" <<'PY'
import json
import os
import subprocess
import sys

root = sys.argv[1]
registry_path = sys.argv[2]
errors = []


def add_error(message):
    errors.append(message)


def run_git(args):
    return subprocess.run(
        ["git", "-C", root, *args],
        capture_output=True,
        text=True,
        check=False,
    )


try:
    with open(registry_path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError) as exc:
    print(f"[error] Invalid registry JSON: {exc}", file=sys.stderr)
    sys.exit(1)

if not isinstance(data, dict):
    print("[error] repositories.json must contain a JSON object", file=sys.stderr)
    sys.exit(1)

if data.get("schemaVersion") != 1:
    add_error("schemaVersion must be 1")

repositories = data.get("repositories")
if not isinstance(repositories, list) or not repositories:
    print("[error] repositories.json must contain a non-empty 'repositories' array", file=sys.stderr)
    sys.exit(1)

required_strings = (
    "name",
    "url",
    "localDirectory",
    "category",
    "description",
    "defaultBranch",
    "integrationMethod",
    "status",
)
allowed_statuses = {"active", "legacy", "needs-update", "related"}

seen_names = set()
seen_paths = set()
seen_urls = set()
registry_by_path = {}

for index, repo in enumerate(repositories, start=1):
    label = f"entry #{index}"
    if not isinstance(repo, dict):
        add_error(f"{label}: must be a JSON object")
        continue

    name = repo.get("name")
    if isinstance(name, str) and name.strip():
        label = f"'{name}'"
    else:
        name = ""

    missing = False
    for field in required_strings:
        value = repo.get(field)
        if not isinstance(value, str) or not value.strip():
            add_error(f"{label}: missing or empty required field '{field}'")
            missing = True

    if missing:
        continue

    if repo["name"] in seen_names:
        add_error(f"{label}: duplicate name '{repo['name']}'")
    seen_names.add(repo["name"])

    if repo["url"] in seen_urls:
        add_error(f"{label}: duplicate url '{repo['url']}'")
    seen_urls.add(repo["url"])

    url = repo["url"]
    if not (url.startswith("git@github.com:") and url.endswith(".git")):
        add_error(f"{label}: url must be an SSH GitHub URL ending in .git: {url}")

    path = repo["localDirectory"]
    parts = path.split("/")
    if path.startswith("/") or "\\" in path or any(part in ("", ".", "..") for part in parts):
        add_error(f"{label}: localDirectory must be a clean relative path: {path}")
    elif path in seen_paths:
        add_error(f"{label}: duplicate localDirectory '{path}'")
    else:
        seen_paths.add(path)
        registry_by_path[path] = repo

    if repo["integrationMethod"] != "git-submodule":
        add_error(f"{label}: integrationMethod must be 'git-submodule'")

    if repo["status"] not in allowed_statuses:
        add_error(
            f"{label}: unexpected status '{repo['status']}' "
            f"(allowed: {', '.join(sorted(allowed_statuses))})"
        )

# Parse .gitmodules using Git itself.
submodules_by_path = {}
gitmodules_file = os.path.join(root, ".gitmodules")
if not os.path.isfile(gitmodules_file):
    add_error(".gitmodules file is missing")
else:
    config_result = run_git(["config", "-f", gitmodules_file, "--list"])
    if config_result.returncode != 0:
        add_error(f"could not parse .gitmodules: {config_result.stderr.strip()}")
    else:
        parsed = {}
        for line in config_result.stdout.splitlines():
            if "=" not in line:
                continue
            key, value = line.split("=", 1)
            if not key.startswith("submodule."):
                continue
            remainder = key[len("submodule."):]
            if "." not in remainder:
                continue
            name, variable = remainder.rsplit(".", 1)
            parsed.setdefault(name, {})[variable] = value

        for name, fields in parsed.items():
            path = fields.get("path")
            if not path:
                add_error(f".gitmodules entry '{name}' has no path")
                continue
            if path in submodules_by_path:
                add_error(f".gitmodules contains duplicate path '{path}'")
                continue
            submodules_by_path[path] = fields
            if not fields.get("url"):
                add_error(f".gitmodules entry '{name}' has no url")
            if not fields.get("branch"):
                add_error(f".gitmodules entry '{name}' has no branch")

for path, repo in registry_by_path.items():
    name = repo["name"]
    submodule = submodules_by_path.get(path)
    if submodule is None:
        add_error(f"{name}: .gitmodules has no entry for path '{path}'")
        continue
    if submodule.get("url") != repo["url"]:
        add_error(
            f"{name}: url mismatch between repositories.json "
            f"({repo['url']}) and .gitmodules ({submodule.get('url')})"
        )
    if submodule.get("branch") != repo["defaultBranch"]:
        add_error(
            f"{name}: branch mismatch between repositories.json "
            f"({repo['defaultBranch']}) and .gitmodules ({submodule.get('branch')})"
        )

for path in sorted(submodules_by_path):
    if path not in registry_by_path:
        add_error(f".gitmodules path '{path}' is not listed in repositories.json")

# Compare gitlink entries recorded in the master index.
gitlinks = set()
ls_result = run_git(["ls-files", "--stage"])
if ls_result.returncode != 0:
    add_error(f"could not read Git index: {ls_result.stderr.strip()}")
else:
    for line in ls_result.stdout.splitlines():
        meta, separator, path = line.partition("\t")
        if not separator:
            continue
        fields = meta.split()
        if len(fields) >= 3 and fields[0] == "160000":
            gitlinks.add(path)

for path in sorted(registry_by_path):
    if path not in gitlinks:
        add_error(f"'{path}': not registered as a gitlink in the master index")
for path in sorted(gitlinks):
    if path not in registry_by_path:
        add_error(f"'{path}': gitlink is not listed in repositories.json")

# Verify submodule directories are real, initialized checkouts.
for path in sorted(registry_by_path):
    full_path = os.path.join(root, path)
    if not os.path.isdir(full_path):
        add_error(
            f"'{path}': submodule directory is missing "
            "(run ./scripts/init-submodules.sh)"
        )
        continue
    top_result = subprocess.run(
        ["git", "-C", full_path, "rev-parse", "--show-toplevel"],
        capture_output=True,
        text=True,
        check=False,
    )
    if top_result.returncode != 0:
        add_error(f"'{path}': directory exists but is not an initialized Git checkout")
        continue
    top = os.path.realpath(top_result.stdout.strip())
    expected = os.path.realpath(full_path)
    if top != expected:
        add_error(f"'{path}': directory exists but is not an independent submodule checkout")

if errors:
    for message in errors:
        print(f"[error] {message}", file=sys.stderr)
    print(f"[error] Registry validation failed with {len(errors)} error(s).", file=sys.stderr)
    sys.exit(1)

print(f"[info] Registry validation passed ({len(registry_by_path)} repositories).")
PY
