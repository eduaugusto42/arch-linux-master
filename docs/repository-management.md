# Repository Management

## Initializing submodules

```bash
./scripts/init-submodules.sh
```

The script:

1. Verifies it is running inside the master Git repository.
2. Checks initialized submodules for uncommitted changes and aborts if any are
   dirty.
3. Runs `git submodule sync --recursive`.
4. Runs `git submodule update --init --recursive`.
5. Prints the resulting submodule status.

## Checking status

```bash
./scripts/status.sh
```

Shows the superproject branch and working-tree state, followed by each
submodule's commit, branch, dirty state, and ahead/behind counters when an
upstream branch exists.

## Updating submodules

```bash
./scripts/update-submodules.sh
```

The script refuses to update if any initialized submodule has local changes. It
then runs:

```bash
git submodule update --remote --merge --recursive
```

It never uses `--force`. After it completes, review changed pointers:

```bash
git diff --submodule=log
git status --short
```

Commit the pointer updates in the master repository when the new commits are
ready:

```bash
git add .gitmodules system development
git commit -m "Update submodules"
```

## Updating a single submodule

```bash
cd system/desktop/kitty
git switch main
git pull --ff-only
cd ../..
git add system/desktop/kitty
git commit -m "Update kitty submodule"
```

## Listing integrated projects

```bash
./scripts/list-repos.sh
```

Reads `repositories.json` and prints name, category, status, branch, path, and
URL for every integrated repository.

## Checking remotes

```bash
./scripts/check-remotes.sh
```

Uses `git ls-remote` with `GIT_TERMINAL_PROMPT=0` and non-interactive SSH to test
whether every registry repository is reachable. It reports all failures and
exits non-zero if any repository is inaccessible.

## Validating the registry

```bash
./scripts/validate-registry.sh
```

Validation checks:

- `repositories.json` is valid JSON with a `repositories` array.
- Every entry has the required fields.
- Registry paths are unique, relative, and free of `..`.
- URLs use the expected SSH format and branches are present.
- `.gitmodules` paths, URLs, and branches match the registry.
- Each path is registered as a gitlink in the master index.
- Each submodule directory exists and is an initialized Git checkout.

CI runs this validation together with ShellCheck and Markdown linting.

## Synchronizing `.gitmodules`

If submodule URLs or branches change, update `.gitmodules` and mirror the change
in `repositories.json` before running:

```bash
git submodule sync --recursive
```

Then initialize or update submodules normally.

## Recovery scenarios

### Submodule directory is empty or missing

```bash
git submodule update --init --recursive
```

### A submodule has local changes

Commit the changes in the submodule repository, or stash them deliberately:

```bash
cd <submodule-path>
git status
```

`update-submodules.sh` will refuse to proceed until the submodule is clean.
Do not use `git submodule update --force` or `git reset --hard`.

### A submodule is on a detached HEAD

```bash
cd <submodule-path>
git switch main
```

Verify the branch and clean status before updating through the master
repository.

### Remote is unreachable

Check SSH authentication:

```bash
ssh -T git@github.com
./scripts/check-remotes.sh
```

Verify the repository exists and your account has access before changing
`.gitmodules` or `repositories.json`.

## CI submodule access

`.gitmodules` stores SSH URLs for local clones. In GitHub Actions, the workflow
rewrites them at runtime without editing tracked files:

```bash
git config --global url."https://github.com/".insteadOf "git@github.com:"
git submodule sync --recursive
git submodule update --init --recursive
```

If any integrated repository becomes private, this CI approach will need an
approved read-only deploy key or the submodule checkout step must be adjusted.
