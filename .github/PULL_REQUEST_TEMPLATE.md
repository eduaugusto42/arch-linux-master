# Pull Request

## Summary

Describe the change and why it is needed.

## Type of change

- [ ] Documentation or repository structure
- [ ] Shell script or automation
- [ ] Installation or deployment tooling
- [ ] Package manifest update
- [ ] Submodule pointer update
- [ ] GitHub configuration or workflow

## Validation

- [ ] `./scripts/validate-registry.sh` passes
- [ ] `bash -n scripts/*.sh scripts/lib/*.sh installation/*.sh` passes
- [ ] `shellcheck scripts/*.sh scripts/lib/*.sh installation/*.sh` passes
- [ ] Markdown lint passes for changed documentation
- [ ] Manual verification completed where applicable

## Safety checklist

- [ ] Submodule changes were committed and pushed in their own repositories first
- [ ] No secrets, tokens, passwords, private keys, or browser profile data are included
- [ ] No force-push or history rewrite is required
- [ ] No personal wallpaper or generated palette snapshot is committed
- [ ] Unrelated local changes were preserved

## Notes

Add any follow-up work, migration details, or compatibility notes here.
