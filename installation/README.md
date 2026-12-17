# Installation Scripts

This directory contains safe deployment helpers for copying tracked
configuration files from initialized submodules into `$HOME`.

## Usage

Preview what would change:

```bash
./installation/deploy-configs.sh --dry-run
```

Apply changes:

```bash
./installation/deploy-configs.sh --apply
```

With no arguments the script behaves like `--dry-run`.

## Safety model

- Existing files are backed up to
  `~/.local/state/arch-linux-master/backups/<timestamp>/<relative-path>`
  before replacement.
- Identical files are skipped.
- Unmatched files in destination directories are never deleted.
- Repository documentation and ignore files (`README.md`, `.gitignore`) are not
  deployed.
- Noctalia portable state files are seeded only if absent at
  `~/.local/state/noctalia/`.

## Mappings

| Submodule | Destination | Notes |
| --- | --- | --- |
| `system/desktop/hypr` | `~/.config/hypr` | Tracked files copied with backup |
| `system/desktop/kitty` | `~/.config/kitty` | Tracked files copied with backup |
| `system/desktop/noctalia` | `~/.config/noctalia` | `theme-apps.toml`, `templates/`, `hooks/`; state seeded separately |
| `system/desktop/btop` | `~/.config/btop` | Tracked files copied with backup |
| `system/desktop/fastfetch` | `~/.config/fastfetch` | Tracked files copied with backup |
| `system/shell/zsh-config` | `~` | `.zshrc`, Bash fallback files, `.local/bin/env*` |
| `development/nvim` | `~/.config/nvim` | Tracked files copied with backup |

The script requires initialized submodules. Run `./scripts/init-submodules.sh`
before deploying.
