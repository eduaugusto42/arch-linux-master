#!/usr/bin/env bash
# Safely update all submodules from their configured remote branches.
# Refuses to run when any initialized submodule has local changes.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

require_cmd git
require_git_repo

[ -f "${REPO_ROOT}/.gitmodules" ] ||
  die "No .gitmodules file found in ${REPO_ROOT}."

blocked=0
while IFS= read -r line; do
  path="${line#* }"
  full_path="${REPO_ROOT}/${path}"
  if ! is_submodule_checkout "${full_path}"; then
    error "Submodule is not initialized: ${path} (run ./scripts/init-submodules.sh first)"
    blocked=1
    continue
  fi
  if [ -n "$(git -C "${full_path}" status --porcelain)" ]; then
    error "Submodule has local modifications: ${path}"
    blocked=1
  fi
done < <(git config -f "${REPO_ROOT}/.gitmodules" --get-regexp '^submodule\..*\.path$' || true)

if [ "${blocked}" -ne 0 ]; then
  die "Aborting update; resolve the issues above. No submodule was modified."
fi

info "Updating submodules from their configured branches (merge, no force)..."
git -C "${REPO_ROOT}" submodule update --remote --merge --recursive

info "Submodule status after update:"
git -C "${REPO_ROOT}" submodule status --recursive

info "Review pointer changes with: git diff --submodule=log"
info "Commit updated pointers in the master repository when ready."
