# Onboarding

## Steps

For the person being onboarded.

1. Join Slack workspace: `vulnclaw.slack.com`.
2. Request access to shared docs folder:
   - `https://drive.google.com/drive/u/0/folders/1GMB1yLLwNdvtq8n7KQAZG_aDeCLz_g1Y`
3. Create a dedicated SSH key pair locally:

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_onebox \
  --email "your-email@company.com"
```

4. Share only the public key with the team:

```bash
cat ~/.ssh/vulnclaw_onebox.pub
```

Do not share your private key.

## Runbook

For the current VulnClaw team.

Target box:
- `personal.convictionaltrading.com`
- Access path: SSH via browser terminal from hosting provider, or normal SSH client.

Install the new public key for the target Linux user:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

Append the provided public key:

```bash
cat >> ~/.ssh/authorized_keys <<'EOF'
ssh-ed25519 AAAA...REPLACE_WITH_REAL_PUBLIC_KEY... user@company.com
EOF
```

Set up a stable local SSH alias using Tailscale DNS name (recommended):

```bash
# On the server, get the MagicDNS name (example: khanh-ms-7c02.tail123.ts.net)
tailscale status --self --json | jq -r '.Self.DNSName'
```

```bash
# On local machine, add ~/.ssh/config entry
Host vulnclaw-onebox
  HostName <tailscale-dns-name>
  User <linux-user>
  IdentityFile ~/.ssh/vulnclaw_onebox
  IdentitiesOnly yes
```

Validate teammate access:

```bash
ssh vulnclaw-onebox
```
