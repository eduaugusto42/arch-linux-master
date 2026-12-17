# Architecture

## Overview

`arch-linux-master` is the orchestration and catalog layer for the personal
Arch Linux ecosystem. It does not replace the individual configuration
repositories. Instead, it connects them as Git submodules, records their
metadata in a registry, and provides deployment and validation tooling.

```mermaid
flowchart TD
    M[arch-linux-master] --> D[system/desktop]
    M --> S[system/shell]
    M --> V[development]
    D --> H[hypr]
    D --> K[kitty]
    D --> N[noctalia]
    D --> B[btop]
    D --> F[fastfetch]
    S --> Z[zsh-config]
    V --> E[nvim]
    N -. templates and palette .-> H
    N -. templates and palette .-> K
    N -. templates and palette .-> B
    N -. templates and palette .-> F
    N -. templates and palette .-> E
```

## Principles

1. **Independent histories** — every project stays in its own repository and
   keeps its existing URL, branches, and commit history.
2. **Pinned integration** — the master repository records a known-good commit
   for each submodule. Updating submodule pointers is an explicit reviewed
   change.
3. **Non-destructive tooling** — scripts refuse to overwrite local
   modifications, never force-push, and create timestamped backups when
   deploying files.
4. **No secrets in Git** — credentials, private keys, shell history, browser
   profiles, and service tokens are out of scope for tracked files.
5. **Wallpaper-driven theming** — Noctalia is the source of truth for generated
   colors. No wallpaper or fixed palette is stored in the master repository or
   in the Noctalia template source repository.

## Components

### Submodules

| Registry category | Path | Repository | Purpose |
| --- | --- | --- | --- |
| `desktop` | `system/desktop/hypr` | `hypr` | Hyprland compositor configuration |
| `desktop` | `system/desktop/kitty` | `kitty` | Kitty terminal configuration |
| `theming` | `system/desktop/noctalia` | `noctalia` | Noctalia templates, hooks, portable state |
| `desktop` | `system/desktop/btop` | `btop` | btop configuration and theme |
| `desktop` | `system/desktop/fastfetch` | `fastfetch` | Fastfetch configuration |
| `shell` | `system/shell/zsh-config` | `zsh-config` | Zsh, Bash fallback, local bin helpers |
| `development` | `development/nvim` | `nvim` | Neovim configuration |

All submodule URLs use SSH (`git@github.com:eduaugusto42/<repo>.git`). The
GitHub Actions workflow rewrites SSH URLs to HTTPS only inside the CI runner so
it can check out public repositories without deploy keys.

### Noctalia workflow

1. Noctalia reads the wallpaper selected on the local machine.
2. It generates a palette using the `m3-content` scheme.
3. It applies built-in templates (`kitty`, `hyprland`, `gtk3`, `gtk4`, `btop`,
   `qt`) and community templates (`neovim`, `opencode`, `starship`).
4. Custom templates generate dircolors, Fastfetch configuration, and Nautilus
   CSS.

Generated outputs such as `hypr/noctalia.lua`, `kitty/themes/noctalia.conf`,
`btop/themes/noctalia.theme`, `fastfetch/config.jsonc`, `gtk-*/noctalia.css`,
Qt color files, `nvim/lua/matugen.lua`, and `noctalia/generated/dircolors` are
recreated by Noctalia. App submodules may include initial fallback copies, but
they are not the canonical source. Do not add committed palette snapshots to the
master repository.

### Registry

`repositories.json` is the machine-readable catalog. Each repository entry
contains:

| Field | Meaning |
| --- | --- |
| `name` | Repository name |
| `url` | SSH clone URL |
| `localDirectory` | Submodule path in this repository |
| `deployTarget` | Intended deployment location under `$HOME` |
| `category` | Functional group (`desktop`, `theming`, `shell`, `development`) |
| `description` | Short description |
| `defaultBranch` | Branch tracked by the submodule |
| `integrationMethod` | `git-submodule` |
| `status` | `active` for current projects |

### Management scripts

- `scripts/validate-registry.sh` checks JSON validity, required fields, unique
  paths, `.gitmodules` synchronization, gitlink registration, and initialized
  submodule directories.
- `scripts/init-submodules.sh` synchronizes and initializes submodules without
  discarding local changes.
- `scripts/update-submodules.sh` updates clean submodules from their configured
  branches using `--remote --merge`, never force.
- `scripts/status.sh` reports superproject and submodule state.
- `scripts/list-repos.sh` displays the registry.
- `scripts/check-remotes.sh` tests remote reachability with non-interactive Git
  and SSH settings.

### Installation layer

`installation/deploy-configs.sh` copies tracked configuration files from
initialized submodules into `$HOME`. It supports a dry-run mode, backs up files
that differ before replacing them, never deletes unmatched files, and only seeds
Noctalia state files when they do not already exist.

## Scope boundaries

Included: desktop and shell dotfiles, Neovim, Noctalia theming configuration,
package manifests, installation helper scripts, and repository automation.

Excluded from submodules:

- Superseded legacy desktop configurations (`dunst`, `rofi`, `waybar`).
- Non-Arch coursework and unrelated repositories (`born2beroot`, 42/C/Python/
  CS50 projects).
- Secrets and private application data.
- System-wide files under `/etc`, the SDDM theme, and third-party desktop glue
  not yet represented by an independent repository.

## GitHub namespace

The personal namespace `eduaugusto42` is sufficient while the ecosystem is
personal and has no external maintainers. A dedicated GitHub Organization can be
introduced later if shared ownership, team permissions, or community
contributions justify migrating repositories; no transfer should happen without
explicit approval.
