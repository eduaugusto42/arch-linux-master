# Contributing

## Scope

This repository is the central hub for the Arch Linux desktop ecosystem. It
contains orchestration files, package manifests, scripts, documentation, and
submodule pointers. Application configurations live in their own repositories.

## Workflow

1. Create a topic branch in the repository that owns the change.
2. Commit and push the change there.
3. In `arch-linux-master`, update the submodule pointer and registry/docs if
   needed.
4. Open a pull request and ensure the validation workflow passes.

Do not commit directly to a submodule's detached HEAD from this repository.
Do not modify submodule contents without also committing them in the submodule
repository.

## Submodule changes

```bash
cd <submodule-path>
git switch main
git pull --ff-only
# make changes, test, commit, push
cd ../..
git add <submodule-path>
git commit -m "Update <name> submodule"
```

Never force-push and never rewrite shared history.

## Checks

```bash
./scripts/validate-registry.sh
bash -n scripts/*.sh scripts/lib/*.sh installation/*.sh
shellcheck scripts/*.sh scripts/lib/*.sh installation/*.sh
npx --yes markdownlint-cli2@0.17.2 "*.md" "docs/*.md" \
  "packages/*.md" "system/*.md" "installation/*.md" \
  "development/*.md" "automation/*.md" "resources/*.md" \
  ".github/**/*.md"
```

## Commit messages

Use short imperative summaries, for example:

- `Add nvim submodule`
- `Update noctalia template settings`
- `Fix registry validation for SSH URLs`

## Rules

- Do not commit tokens, passwords, private keys, browser profiles, or shell history.
- Do not commit generated Noctalia color outputs unless there is a documented reason.
- Keep `repositories.json`, `.gitmodules`, and the README catalog synchronized.
- Keep changes reversible and preserve unrelated local work.
- Use ShellCheck-clean Bash with strict error handling for repository scripts.
