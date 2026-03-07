# AI Instructions (Shared)

This repository uses a single shared instruction source for AI coding agents.

## Scope

- Applies to all files in this repository.
- Keep changes small, explicit, and easy to review.

## Collaboration rules

1. Prefer minimal diffs and avoid unrelated refactors.
2. Do not commit secrets, tokens, or private keys.
3. Keep shell scripts POSIX-friendly when practical.
4. Update documentation when behavior or runbooks change.
5. Validate script syntax before commit (for bash scripts: `bash -n`).

## Runbook content rules

1. Keep onboarding steps clear and role-specific.
2. Separate responsibilities for new joiners vs current team members.
3. Use concrete hostnames and commands.
4. Emphasize that only public keys are shared.

## Git expectations

1. Commit messages should be short and descriptive.
2. Always create a branch and open a Pull Request for changes.
3. Do not push directly to `main`.
