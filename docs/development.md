# Development

## Repository layout

The master repository contains orchestration files and submodule pointers.
Application configurations are developed inside their own submodules.

```text
arch-linux-master/
├── README.md
├── CONTRIBUTING.md
├── SECURITY.md
├── repositories.json
├── docs/
├── packages/
├── system/
├── installation/
├── development/
├── automation/
├── scripts/
├── resources/
└── .github/
```

## Workflow for configuration changes

1. Initialize submodules if needed:

   ```bash
   ./scripts/init-submodules.sh
   ```

2. Enter the target submodule and work on its branch:

   ```bash
   cd system/desktop/kitty
   git switch main
   git pull --ff-only
   ```

3. Make and test the change in the submodule.
4. Commit and push in the submodule:

   ```bash
   git add <files>
   git commit -m "Describe the change"
   git push origin main
   ```

5. Update the pointer in the master repository:

   ```bash
   cd ../..
   git add system/desktop/kitty
   git commit -m "Update kitty submodule"
   git push origin main
   ```

Do not commit changes directly in a detached submodule checkout. Do not
force-push or rewrite shared history.

## Working on master-repository files

Keep changes small and reversible. Before committing:

```bash
bash -n scripts/*.sh scripts/lib/*.sh installation/*.sh
shellcheck scripts/*.sh scripts/lib/*.sh installation/*.sh
./scripts/validate-registry.sh
```

Markdown changes can be checked with:

```bash
npx --yes markdownlint-cli2@0.17.2 \
  "*.md" "docs/*.md" "packages/*.md" "system/*.md" \
  "installation/*.md" "development/*.md" "automation/*.md" \
  "resources/*.md" ".github/**/*.md"
```

If `shellcheck` or Node.js is not installed, the CI workflow runs the same
checks on pull requests and pushes.

## Adding a repository

1. Create or verify the standalone repository under `eduaugusto42`.
2. Add the submodule using SSH and the tracked branch:

   ```bash
   git submodule add -b main git@github.com:eduaugusto42/<repo>.git <path>
   ```

3. Add a complete entry to `repositories.json`.
4. Update `README.md` and `docs/architecture.md` if the catalog changes.
5. Run validation and commit the result.

## Registry schema

Each entry in `repositories.json` must define:

- `name`
- `url` (SSH GitHub URL ending in `.git`)
- `localDirectory` (relative submodule path with no `..`)
- `category`
- `description`
- `defaultBranch`
- `integrationMethod` (currently `git-submodule`)
- `status` (`active` for current projects)

`deployTarget` is optional metadata used for documentation and deployment
mapping. `scripts/validate-registry.sh` checks the required fields and confirms
that every registry entry matches `.gitmodules` and the gitlink index.

## Generated theme files

Noctalia regenerates colors from the selected wallpaper. Do not commit personal
wallpapers or generated palette dumps. Generated files that exist in app
submodules are starter fallbacks that Noctalia overwrites; the source of truth
is `system/desktop/noctalia` plus local Noctalia state.

## Script conventions

- Bash with `set -Eeuo pipefail`
- `#!/usr/bin/env bash`
- Clear `[info]`, `[warn]`, and `[error]` messages
- Quoted variables and safe path handling
- No destructive operations, no forced updates, no automatic commits
- ShellCheck-clean with the repository `.shellcheckrc`
- Prefer standard Arch tools (`git`, `python3`, `pacman`) over extra
  dependencies

## CI

`.github/workflows/validate.yml` runs on pushes and pull requests:

1. Checkout repository and submodules (SSH URLs rewritten to HTTPS in CI only)
2. Registry and `.gitmodules` validation
3. Bash syntax and ShellCheck
4. Markdown linting

All workflow permissions are read-only.

## Secrets policy

Never commit tokens, passwords, private keys, session cookies, browser profiles,
shell history, or service credentials. Report security issues privately as
described in `SECURITY.md`.
