# vulnclaw-infra

Infrastructure and operational scripts for VulnClaw.

## AI Agent Instructions

Shared instruction source:

- `/Users/khanhldt/src/vulnclaw/vulnclaw-infra/AI_INSTRUCTIONS.md`

Wrapper files for agent compatibility:

- `/Users/khanhldt/src/vulnclaw/vulnclaw-infra/CLAUDE.md`
- `/Users/khanhldt/src/vulnclaw/vulnclaw-infra/AGENTS.md`

## Runbooks

Use the runbook that matches your role:

1. Onboarding person (create key pair only):
- `/Users/khanhldt/src/vulnclaw/vulnclaw-infra/runbooks/onboarding-create-key.md`

2. Current VulnClaw team (install teammate public key on box):
- `/Users/khanhldt/src/vulnclaw/vulnclaw-infra/runbooks/team-install-key.md`

Target box for team installation runbook:

- `personal.convictionaltrading.com` (SSH via browser console or SSH client)

## SSH key setup helper

Script path:

- `/Users/khanhldt/src/vulnclaw/vulnclaw-infra/scripts/setup_ssh_key.sh`

Create key only:

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_dev \
  --email "you@company.com"
```

Create key and install directly via SSH:

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_dev \
  --email "you@company.com" \
  --target-user ubuntu \
  --target-host personal.convictionaltrading.com
```

Optional flags:

- `--target-port 22`
- `--force`

This script installs only the **public key** on the target machine. Never copy your private key to a server.
