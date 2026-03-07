# Onboarding

## Steps

For the person being onboarded.

1. Join Slack workspace: `vulnclaw.slack.com`.
2. Request access to shared docs folder:
   - `https://drive.google.com/drive/u/0/folders/1GMB1yLLwNdvtq8n7KQAZG_aDeCLz_g1Y`
3. Install and sign in to Tailscale on your local machine (same tailnet as the team).

Mac:
```bash
brew install --cask tailscale
```

Then open Tailscale app and sign in with your invited account.

4. Create a dedicated SSH key pair locally:

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_onebox \
  --email "your-email@company.com"
```

5. Share only the public key with the team:

```bash
cat ~/.ssh/vulnclaw_onebox.pub
```

6. After the team gives you the Tailscale DNS name and Linux username, add local SSH alias:

```bash
Host vulnclaw-onebox
  HostName <tailscale-dns-name>
  User <linux-user>
  IdentityFile ~/.ssh/vulnclaw_onebox
  IdentitiesOnly yes
```

Do not share your private key.

## Runbook

For the current VulnClaw team.

Target box:
- `personal.convictionaltrading.com`
- Access path: SSH via browser terminal from hosting provider, or normal SSH client.

1. Invite/approve the new teammate in Tailscale and confirm their device is connected.
2. Install the new public key for the target Linux user:

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

3. Append the provided public key:

```bash
cat >> ~/.ssh/authorized_keys <<'EOF'
ssh-ed25519 AAAA...REPLACE_WITH_REAL_PUBLIC_KEY... user@company.com
EOF
```

4. Get the server MagicDNS name (recommended, avoid fixed IP):

```bash
tailscale status --self --json | jq -r '.Self.DNSName'
```

5. Share the Tailscale DNS name and Linux username with the teammate.
6. Validate teammate access:

```bash
ssh vulnclaw-onebox
```
