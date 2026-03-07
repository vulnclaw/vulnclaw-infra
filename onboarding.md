# Onboarding

## Steps

For the person being onboarded.

1. Join Slack workspace: `vulnclaw.slack.com`.
2. Request access to shared docs folder:
   - `https://drive.google.com/drive/u/0/folders/1GMB1yLLwNdvtq8n7KQAZG_aDeCLz_g1Y`
3. Install and sign in to Tailscale on your local machine (same tailnet as the team).

Mac:
- Install Tailscale from the Mac App Store (search for `Tailscale`).
- Open Tailscale app and sign in with your invited account.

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

6. After the team gives you the Linux username, add local SSH alias:

```bash
Host vulnclaw-onebox
  HostName khanh-ms-7c02.tail1bf45c.ts.net
  User <linux-user>
  IdentityFile ~/.ssh/vulnclaw_onebox
  IdentitiesOnly yes
```

Do not share your private key.

## Runbook

For the current VulnClaw team.

Target box:
- Tailscale DNS: `khanh-ms-7c02.tail1bf45c.ts.net`
- Local SSH alias: `vulnclaw-onebox`
- Access path: SSH over Tailscale from local machine. Browser terminal is fallback only.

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

4. Share the Linux username with the teammate.
5. Validate teammate access:

```bash
ssh vulnclaw-onebox
```
