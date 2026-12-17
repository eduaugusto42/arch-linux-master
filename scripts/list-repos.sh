#!/usr/bin/env bash
# List projects registered in repositories.json.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

require_cmd python3
require_registry

python3 - "${REGISTRY_FILE}" <<'PY'
import json
import sys

registry_path = sys.argv[1]
try:
    with open(registry_path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError) as exc:
    print(f"[error] Could not read registry: {exc}", file=sys.stderr)
    sys.exit(1)

repositories = data.get("repositories")
if not isinstance(repositories, list):
    print("[error] repositories.json must contain a 'repositories' array", file=sys.stderr)
    sys.exit(1)

headers = ["Name", "Category", "Status", "Branch", "Local directory", "URL"]
rows = []
for repo in repositories:
    if not isinstance(repo, dict):
        continue
    rows.append([
        str(repo.get("name", "")),
        str(repo.get("category", "")),
        str(repo.get("status", "")),
        str(repo.get("defaultBranch", "")),
        str(repo.get("localDirectory", "")),
        str(repo.get("url", "")),
    ])

widths = [len(header) for header in headers]
for row in rows:
    for index, value in enumerate(row):
        widths[index] = max(widths[index], len(value))

def fmt(row):
    cells = []
    for index, value in enumerate(row):
        if index == len(row) - 1:
            cells.append(value)
        else:
            cells.append(value.ljust(widths[index]))
    return "  ".join(cells)

print(fmt(headers))
print("  ".join("-" * width for width in widths))
for row in rows:
    print(fmt(row))
print(f"\nTotal: {len(rows)} repositories")
PY
