# Security Policy

## Reporting a vulnerability

Please report security issues privately through GitHub Security Advisories for
this repository. Do not open a public issue containing credentials, private
keys, personal paths, or sensitive system details.

## Scope

This repository contains configuration and management scripts. It does not
provide hosted services. Security-sensitive areas include:

- submodule URLs and Git configuration
- shell scripts that copy or back up files
- package installation instructions
- template hooks executed by Noctalia

## Guidelines

- Never commit access tokens, passwords, private keys, or session cookies.
- Do not include secrets in issue reports, logs, or screenshots.
- Review scripts before running them with elevated privileges.
- Report suspicious submodule changes or unexpected hooks immediately.
