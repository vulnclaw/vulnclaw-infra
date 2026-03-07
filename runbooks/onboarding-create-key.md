# Runbook: Onboarding Person (Create SSH Key Pair)

This runbook is for the new person joining the project.

## Goal

Create a dedicated SSH key pair and send only the public key to the VulnClaw team.

## Steps

1. Clone this repo and go to its directory.

```bash
cd /Users/khanhldt/src/vulnclaw/vulnclaw-infra
```

2. Generate a new key pair (create only, no server install):

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_personal_box \
  --email "your-email@company.com"
```

3. Copy the public key and share it with the team using a secure channel:

```bash
cat ~/.ssh/vulnclaw_personal_box.pub
```

4. Keep the private key on your machine only.

- Do not send `~/.ssh/vulnclaw_personal_box` to anyone.
- Only share `~/.ssh/vulnclaw_personal_box.pub`.

## What to send to the team

Send the full line from the `.pub` file (starts with `ssh-ed25519`).
