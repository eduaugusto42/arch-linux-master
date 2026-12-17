#!/usr/bin/env bash
# Verify that every repository in repositories.json is reachable via Git.
# Uses non-interactive settings so it never hangs waiting for credentials.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

require_cmd git python3 timeout
require_registry

failed=0
checked=0

entries="$(
  python3 - "${REGISTRY_FILE}" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
for repo in data.get("repositories", []):
    print(f"{repo.get('name', '')}\t{repo.get('url', '')}")
PY
)" || die "Failed to read registry: ${REGISTRY_FILE}"

while IFS=$'\t' read -r name url; do
  [ -n "${name}" ] || continue
  checked=$((checked + 1))
  if timeout 20 env \
    GIT_TERMINAL_PROMPT=0 \
    GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=10' \
    git ls-remote --heads "${url}" >/dev/null 2>&1; then
    info "reachable: ${name} (${url})"
  else
    error "unreachable or missing: ${name} (${url})"
    failed=$((failed + 1))
  fi
done <<< "${entries}"

if [ "${failed}" -ne 0 ]; then
  die "${failed} of ${checked} remote(s) could not be reached."
fi

info "All ${checked} remote(s) are reachable."
