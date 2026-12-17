#!/usr/bin/env bash
# Synchronize and initialize all submodules without discarding local changes.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

require_cmd git
require_git_repo

[ -f "${REPO_ROOT}/.gitmodules" ] ||
  die "No .gitmodules file found in ${REPO_ROOT}."

dirty_found=0
while IFS= read -r line; do
  path="${line#* }"
  full_path="${REPO_ROOT}/${path}"
  if is_submodule_checkout "${full_path}"; then
    if [ -n "$(git -C "${full_path}" status --porcelain)" ]; then
      error "Submodule has local modifications: ${path}"
      dirty_found=1
    fi
  fi
done < <(git config -f "${REPO_ROOT}/.gitmodules" --get-regexp '^submodule\..*\.path$' || true)

if [ "${dirty_found}" -ne 0 ]; then
  die "Aborting before initialization to preserve local changes."
fi

info "Synchronizing submodule URLs..."
git -C "${REPO_ROOT}" submodule sync --recursive

info "Initializing and updating submodules..."
git -C "${REPO_ROOT}" submodule update --init --recursive

info "Submodule status:"
git -C "${REPO_ROOT}" submodule status --recursive
