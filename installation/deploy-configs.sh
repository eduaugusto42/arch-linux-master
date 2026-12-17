#!/usr/bin/env bash
# Deploy tracked configuration files from initialized submodules into $HOME.
# Defaults to dry-run; pass --apply to make changes. Existing differing files
# are backed up, and no target files are ever deleted.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../scripts/lib/common.sh
source "${SCRIPT_DIR}/../scripts/lib/common.sh"

usage() {
  cat <<'EOF'
Usage: ./installation/deploy-configs.sh [--dry-run | --apply]

Options:
  --dry-run   Show planned changes without writing anything (default)
  --apply     Back up differing files and deploy configurations
  -h, --help  Show this help message

Behavior:
  - Backs up differing existing files under
    ~/.local/state/arch-linux-master/backups/<timestamp>/
  - Never deletes unmatched files.
  - Seeds Noctalia state files only when they do not already exist.
EOF
}

APPLY=false
if [ "$#" -gt 1 ]; then
  die "Expected at most one option; use --help for usage."
fi

case "${1:-}" in
  "" | --dry-run)
    APPLY=false
    ;;
  --apply)
    APPLY=true
    ;;
  -h | --help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    die "Unknown option: $1"
    ;;
esac

require_cmd git cmp cp date dirname install mkdir stat

BACKUP_ROOT="${HOME}/.local/state/arch-linux-master/backups/$(date +%Y%m%d-%H%M%S)-$$"
BACKUP_CREATED=false
FILES_UPDATED=0
FILES_SKIPPED=0
FILES_BACKED_UP=0

display_path() {
  local path="$1"
  if [[ "${path}" == "${HOME}/"* ]]; then
    # Display a literal tilde in user-facing messages.
    # shellcheck disable=SC2088
    printf '~/%s' "${path#"${HOME}/"}"
  else
    printf '%s' "${path}"
  fi
}

backup_file() {
  local dst="$1"
  local rel="${dst#"${HOME}/"}"
  local backup_path="${BACKUP_ROOT}/${rel}"

  if [ "${BACKUP_CREATED}" = false ]; then
    mkdir -p -- "${BACKUP_ROOT}"
    BACKUP_CREATED=true
  fi
  mkdir -p -- "$(dirname -- "${backup_path}")"
  cp -a -- "${dst}" "${backup_path}"
  FILES_BACKED_UP=$((FILES_BACKED_UP + 1))
  info "backup: $(display_path "${dst}") -> $(display_path "${backup_path}")"
}

deploy_file() {
  local src="$1"
  local dst="$2"
  local mode="$3"
  local perm

  [ -f "${src}" ] || die "Source file missing: ${src}"
  if [ -d "${dst}" ] && [ ! -L "${dst}" ]; then
    die "Target is a directory, refusing to replace: $(display_path "${dst}")"
  fi

  if [ "${mode}" = "seed" ] && { [ -e "${dst}" ] || [ -L "${dst}" ]; }; then
    info "keep existing (seed only): $(display_path "${dst}")"
    FILES_SKIPPED=$((FILES_SKIPPED + 1))
    return
  fi

  if [ -e "${dst}" ] && [ ! -L "${dst}" ] && cmp -s -- "${src}" "${dst}"; then
    FILES_SKIPPED=$((FILES_SKIPPED + 1))
    return
  fi

  if [ "${APPLY}" = true ]; then
    if [ -e "${dst}" ] || [ -L "${dst}" ]; then
      backup_file "${dst}"
    fi
    perm="$(stat -c '%a' -- "${src}")"
    install -D -m "${perm}" -- "${src}" "${dst}"
    info "deployed: $(display_path "${dst}")"
    FILES_UPDATED=$((FILES_UPDATED + 1))
  else
    if [ -e "${dst}" ] || [ -L "${dst}" ]; then
      info "[dry-run] would back up and update: $(display_path "${dst}")"
    else
      info "[dry-run] would create: $(display_path "${dst}")"
    fi
    FILES_UPDATED=$((FILES_UPDATED + 1))
  fi
}

require_submodule() {
  local repo_path="$1"
  local full_path="${REPO_ROOT}/${repo_path}"
  if ! is_submodule_checkout "${full_path}"; then
    die "Submodule is not initialized: ${repo_path} (run ./scripts/init-submodules.sh first)"
  fi
}

deploy_repo() {
  local repo_path="$1"
  local target_dir="$2"
  local src="${REPO_ROOT}/${repo_path}"
  local file

  require_submodule "${repo_path}"
  while IFS= read -r -d '' file; do
    case "${file}" in
      README.md | .gitignore)
        continue
        ;;
    esac
    deploy_file "${src}/${file}" "${target_dir}/${file}" sync
  done < <(git -C "${src}" ls-files -z)
}

deploy_noctalia() {
  local repo_path="system/desktop/noctalia"
  local src="${REPO_ROOT}/${repo_path}"
  local file

  require_submodule "${repo_path}"
  deploy_file "${src}/theme-apps.toml" "${HOME}/.config/noctalia/theme-apps.toml" sync

  while IFS= read -r -d '' file; do
    case "${file}" in
      templates/* | hooks/*)
        deploy_file "${src}/${file}" "${HOME}/.config/noctalia/${file}" sync
        ;;
    esac
  done < <(git -C "${src}" ls-files -z)

  deploy_file "${src}/state/settings.toml" "${HOME}/.local/state/noctalia/settings.toml" seed
  deploy_file "${src}/state/state.toml" "${HOME}/.local/state/noctalia/state.toml" seed
}

if [ "${APPLY}" = true ]; then
  info "Applying configuration deployment to ${HOME}"
else
  info "Dry-run mode (no files will be written)"
fi

deploy_repo "system/desktop/hypr" "${HOME}/.config/hypr"
deploy_repo "system/desktop/kitty" "${HOME}/.config/kitty"
deploy_noctalia
deploy_repo "system/desktop/btop" "${HOME}/.config/btop"
deploy_repo "system/desktop/fastfetch" "${HOME}/.config/fastfetch"
deploy_repo "system/shell/zsh-config" "${HOME}"
deploy_repo "development/nvim" "${HOME}/.config/nvim"

if [ "${APPLY}" = true ]; then
  info "Deployment complete: ${FILES_UPDATED} file(s) written, ${FILES_SKIPPED} unchanged/kept, ${FILES_BACKED_UP} backup(s)."
  if [ "${BACKUP_CREATED}" = true ]; then
    info "Backups stored under: $(display_path "${BACKUP_ROOT}")"
  fi
else
  info "Dry-run complete: ${FILES_UPDATED} file(s) would be deployed, ${FILES_SKIPPED} unchanged/kept."
fi
