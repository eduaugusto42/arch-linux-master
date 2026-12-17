#!/usr/bin/env bash
# Shared helpers for arch-linux-master scripts.
# This file is intended to be sourced by other scripts.

set -Eeuo pipefail

_common_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${_common_dir}/../.." && pwd)"
REGISTRY_FILE="${REGISTRY_FILE:-${REPO_ROOT}/repositories.json}"
unset _common_dir

info() {
  printf '[info] %s\n' "$*"
}

warn() {
  printf '[warn] %s\n' "$*" >&2
}

error() {
  printf '[error] %s\n' "$*" >&2
}

die() {
  error "$*"
  exit 1
}

require_cmd() {
  local cmd
  for cmd in "$@"; do
    command -v "$cmd" >/dev/null 2>&1 || die "Required command not found: ${cmd}"
  done
}

require_git_repo() {
  git -C "${REPO_ROOT}" rev-parse --is-inside-work-tree >/dev/null 2>&1 ||
    die "Not inside a Git repository: ${REPO_ROOT}"
}

require_registry() {
  [ -f "${REGISTRY_FILE}" ] || die "Registry file not found: ${REGISTRY_FILE}"
}

# Returns success only when a directory is the top level of its own Git
# checkout (not merely a directory inside the superproject work tree).
is_submodule_checkout() {
  local dir="$1"
  local toplevel expected actual
  [ -d "${dir}" ] || return 1
  toplevel="$(git -C "${dir}" rev-parse --show-toplevel 2>/dev/null)" || return 1
  expected="$(cd -- "${dir}" && pwd -P)" || return 1
  actual="$(cd -- "${toplevel}" && pwd -P)" || return 1
  [ "${actual}" = "${expected}" ]
}
