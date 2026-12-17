# Automation

Repository automation lives in two places:

- `scripts/` — Bash utilities for submodule initialization, updates, status,
  registry listing, remote checks, and validation.
- `.github/workflows/validate.yml` — CI checks for registry consistency,
  submodule resolution, JSON validation, ShellCheck, and Markdown linting.

## Scripts

| Script | Purpose |
| --- | --- |
| `scripts/init-submodules.sh` | Synchronize and initialize all submodules |
| `scripts/update-submodules.sh` | Safely update submodules to remote branch tips |
| `scripts/status.sh` | Show superproject and submodule status |
| `scripts/list-repos.sh` | List registry entries |
| `scripts/check-remotes.sh` | Verify registry remotes are reachable |
| `scripts/validate-registry.sh` | Validate `repositories.json` against `.gitmodules` |

All scripts are non-destructive and avoid overwriting local modifications. See
[`../docs/repository-management.md`](../docs/repository-management.md) for usage
and recovery examples.
