# Runbook: VulnClaw Team (Install Public Key)

This runbook is for the current team to install a new teammate's public key.

## Target machine

- Host: `personal.convictionaltrading.com`
- Access method: SSH via web browser console (hosting provider web SSH), or normal SSH client.

## Inputs required

1. Linux username on the box (example: `ubuntu`)
2. New teammate public key (single line starting with `ssh-ed25519`)

## Option A: Install using browser SSH console

1. Open your hosting provider dashboard.
2. Open the web SSH terminal for `personal.convictionaltrading.com`.
3. Log in as the target Linux user.
4. Run:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

5. Append the new public key (replace the value below):

```bash
cat >> ~/.ssh/authorized_keys <<'EOF'
ssh-ed25519 AAAA...REPLACE_WITH_REAL_PUBLIC_KEY... user@company.com
EOF
```

6. Verify key was added:

```bash
tail -n 5 ~/.ssh/authorized_keys
```

## Option B: Install from your local machine

If you can SSH to the host directly:

```bash
ssh <user>@personal.convictionaltrading.com \
  "mkdir -p ~/.ssh && chmod 700 ~/.ssh && touch ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Then append the teammate key similarly.

## Validation

Ask the teammate to test:

```bash
ssh -i ~/.ssh/vulnclaw_personal_box <user>@personal.convictionaltrading.com
```

If login succeeds, key install is complete.
