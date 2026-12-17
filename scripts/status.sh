#!/usr/bin/env bash
# Show superproject and submodule status without modifying anything.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

require_cmd git
require_git_repo

info "Repository: ${REPO_ROOT}"
git -C "${REPO_ROOT}" status --short --branch

printf '\nSubmodules:\n'
while IFS= read -r line; do
  path="${line#* }"
  full_path="${REPO_ROOT}/${path}"
  branch_expected="$(git config -f "${REPO_ROOT}/.gitmodules" --get "submodule.${path}.branch" || true)"

  if ! is_submodule_checkout "${full_path}"; then
    printf '  %-38s  %s\n' "${path}" "not initialized"
    continue
  fi

  commit="$(git -C "${full_path}" rev-parse --short HEAD 2>/dev/null || printf 'unknown')"
  current_branch="$(git -C "${full_path}" branch --show-current 2>/dev/null || true)"
  if [ -z "${current_branch}" ]; then
    current_branch="detached"
  fi

  if [ -n "$(git -C "${full_path}" status --porcelain)" ]; then
    state="dirty"
  else
    state="clean"
  fi

  tracking=""
  if git -C "${full_path}" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' >/dev/null 2>&1; then
    read -r ahead behind < <(
      git -C "${full_path}" rev-list --left-right --count 'HEAD...@{upstream}'
    )
    tracking=" ahead=${ahead} behind=${behind}"
  fi

  printf '  %-38s  %s  %s  %s  %s%s\n' \
    "${path}" "${commit}" "${current_branch}" "${state}" "expected=${branch_expected:-unset}" "${tracking}"
done < <(git config -f "${REPO_ROOT}/.gitmodules" --get-regexp '^submodule\..*\.path$' || true)

printf '\nGit submodule summary:\n'
git -C "${REPO_ROOT}" submodule status --recursive
