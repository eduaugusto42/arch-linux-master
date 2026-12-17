# Arch Linux Master Repository

[![Validate](https://github.com/eduaugusto42/arch-linux-master/actions/workflows/validate.yml/badge.svg)](https://github.com/eduaugusto42/arch-linux-master/actions/workflows/validate.yml)

Central hub for my Arch Linux ecosystem: desktop configurations, shell and
editor setup, theme templates, package manifests, installation helpers, and
repository management automation.

## Overview

`arch-linux-master` is an orchestration repository. Each project keeps its own
Git repository and history; this repository connects them as Git submodules,
pins known-good commits, and provides shared documentation, scripts, and
validation.

The desktop is built around **Hyprland** and **Noctalia**. Noctalia generates
application colors from the wallpaper selected on each machine, so no wallpaper
or fixed palette is stored here. The current theme source is `wallpaper` with
the `m3-content` scheme.

## Objectives

- Provide a single entry point for the Arch Linux setup.
- Preserve the independence and history of every project.
- Keep package manifests and installation steps reproducible.
- Keep the project registry synchronized with `.gitmodules`.
- Validate repository structure, shell scripts, and Markdown in CI.
- Avoid secrets, destructive operations, and forced history changes.

## Architecture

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
    N -. templates .-> H
    N -. templates .-> K
    N -. templates .-> B
    N -. templates .-> F
    N -. templates .-> E
```

- **Submodules** hold each independent project at a pinned commit.
- **`repositories.json`** is the machine-readable registry.
- **`scripts/`** manages submodules, status, remotes, and registry validation.
- **`installation/`** deploys configuration files from the submodule checkouts
  into the live home directory with backups.
- **Generated theme outputs** are recreated by Noctalia from the selected
  wallpaper. Starter copies in app submodules are fallbacks, not canonical
  palette snapshots.

## Repository structure

```text
arch-linux-master/
├── README.md
├── CONTRIBUTING.md
├── SECURITY.md
├── .gitignore
├── .gitmodules
├── .markdownlint.json
├── .shellcheckrc
├── repositories.json
├── docs/
│   ├── architecture.md
│   ├── installation.md
│   ├── development.md
│   └── repository-management.md
├── packages/
│   ├── README.md
│   ├── native.txt
│   ├── aur.txt
│   └── versions.txt
├── system/
│   ├── README.md
│   ├── desktop/
│   │   ├── hypr/
│   │   ├── kitty/
│   │   ├── noctalia/
│   │   ├── btop/
│   │   └── fastfetch/
│   └── shell/
│       └── zsh-config/
├── installation/
│   ├── README.md
│   └── deploy-configs.sh
├── development/
│   ├── README.md
│   └── nvim/
├── automation/
│   └── README.md
├── scripts/
│   ├── lib/common.sh
│   ├── init-submodules.sh
│   ├── update-submodules.sh
│   ├── status.sh
│   ├── list-repos.sh
│   ├── check-remotes.sh
│   └── validate-registry.sh
├── resources/
│   └── README.md
└── .github/
    ├── ISSUE_TEMPLATE/
    ├── PULL_REQUEST_TEMPLATE.md
    └── workflows/
        └── validate.yml
```

## Project catalog

| Path | Repository | Category | Status | Notes |
|---|---|---|---|---|
| `system/desktop/hypr` | [`hypr`](https://github.com/eduaugusto42/hypr) | desktop | active | Hyprland Lua configuration; loads generated `noctalia.lua` |
| `system/desktop/kitty` | [`kitty`](https://github.com/eduaugusto42/kitty) | desktop | active | Kitty configuration including Noctalia theme |
| `system/desktop/noctalia` | [`noctalia`](https://github.com/eduaugusto42/noctalia) | theming | active | Templates, hooks, portable state, wallpaper-driven palette |
| `system/desktop/btop` | [`btop`](https://github.com/eduaugusto42/btop) | desktop | active | Btop config and Noctalia theme |
| `system/desktop/fastfetch` | [`fastfetch`](https://github.com/eduaugusto42/fastfetch) | desktop | active | Fastfetch configuration generated from Noctalia template |
| `system/shell/zsh-config` | [`zsh-config`](https://github.com/eduaugusto42/zsh-config) | shell | active | Zsh, Bash fallback, and local bin environment helpers |
| `development/nvim` | [`nvim`](https://github.com/eduaugusto42/nvim) | development | active | Lazy.nvim setup with Noctalia/base16 palette integration |

## Dependencies

- **Arch Linux** with `pacman`.
- **Git** and **OpenSSH** for SSH submodules.
- **Python 3** for JSON registry scripts.
- **Noctalia** for wallpaper-driven theming and template processing.
- An AUR helper such as `yay` for the packages in `packages/aur.txt`.
- `shellcheck` and `markdownlint-cli2` are optional locally and used in CI.

Noctalia is the source of truth for generated colors. It recreates outputs such
as `hypr/noctalia.lua`, `kitty/themes/noctalia.conf`,
`btop/themes/noctalia.theme`, `fastfetch/config.jsonc`, and `nvim/lua/matugen.lua`
from the wallpaper selected on each machine. Files with those names inside app
submodules are initial fallback copies; do not commit new palette snapshots.

## Clone and initialize

```bash
git clone git@github.com:eduaugusto42/arch-linux-master.git
cd arch-linux-master
./scripts/init-submodules.sh
```

Or initialize manually:

```bash
git submodule sync --recursive
git submodule update --init --recursive
```

## Updating submodules

Submodules use SSH URLs. See [docs/repository-management.md](docs/repository-management.md)
for the complete workflow.

```bash
./scripts/status.sh
./scripts/update-submodules.sh
git diff --submodule=log
git add .gitmodules system development
git commit -m "Update submodule pointers"
```

`update-submodules.sh` refuses to run when a submodule has uncommitted changes
and never force-updates or discards local work.

## Installation

Package manifests live in `packages/`:

```bash
sudo pacman -S --needed - < packages/native.txt
yay -S --needed - < packages/aur.txt
```

Deploy configuration files from the submodule checkouts into the live home
directory:

```bash
./installation/deploy-configs.sh --dry-run
./installation/deploy-configs.sh --apply
```

The deployment script backs up existing targets before copying files. It never
deletes unmatched files. See [docs/installation.md](docs/installation.md).

For a fresh machine, after deployment:

1. Start Hyprland/Noctalia.
2. Select a wallpaper in Noctalia. The palette is generated from that wallpaper.
3. Run `noctalia msg templates-apply` to regenerate application themes.
4. Verify with `noctalia msg color-scheme-get`.

## Repository management scripts

| Script | Purpose |
|---|---|
| `scripts/init-submodules.sh` | Initialize and synchronize all submodules |
| `scripts/update-submodules.sh` | Safely update submodules to their remote branch tips |
| `scripts/status.sh` | Show master and submodule status |
| `scripts/list-repos.sh` | List registry entries |
| `scripts/check-remotes.sh` | Check that registry remotes are reachable |
| `scripts/validate-registry.sh` | Validate `repositories.json` against `.gitmodules` and gitlinks |

All scripts are Bash, use strict error handling, and avoid destructive actions.

## Validation

Local checks:

```bash
./scripts/validate-registry.sh
bash -n scripts/*.sh scripts/lib/*.sh installation/*.sh
shellcheck scripts/*.sh scripts/lib/*.sh installation/*.sh
npx --yes markdownlint-cli2@0.17.2 "*.md" "docs/*.md" \
  "packages/*.md" "system/*.md" "installation/*.md" \
  "development/*.md" "automation/*.md" "resources/*.md" \
  ".github/**/*.md"
```

GitHub Actions runs registry validation, ShellCheck, Markdown linting, and a
submodule resolution check. CI rewrites SSH submodule URLs to HTTPS in the
runner because all integrated repositories are public. `.gitmodules` keeps SSH
URLs for local use.

## Adding a new repository

1. Create the standalone repository under `eduaugusto42`.
2. Add it as a submodule in the appropriate category:

   ```bash
   git submodule add -b main git@github.com:eduaugusto42/<repo>.git <path>
   ```

3. Add a matching entry to `repositories.json`.
4. Update the catalog in this README and `docs/architecture.md`.
5. Run `./scripts/validate-registry.sh` and commit.

## Contribution guidelines

See [CONTRIBUTING.md](CONTRIBUTING.md). Changes to a submodule must be committed
and pushed in that submodule's own repository first; then update the pointer in
this repository. Do not commit secrets, generated theme output, or unrelated
coursework.

## Security

See [SECURITY.md](SECURITY.md). Report vulnerabilities privately through GitHub
Security Advisories. Never open a public issue containing credentials or private
system details.

## License

No license file is included in this repository. The submodules remain
independent projects and may have their own license terms.
