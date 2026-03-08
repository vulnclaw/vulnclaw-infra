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

Note: `./scripts/setup_ssh_key.sh` is only for the person being onboarded to generate their local key.
Operators should use the manual commands below to install the provided public key.

Target box:
- Tailscale DNS: `khanh-ms-7c02.tail1bf45c.ts.net`
- Local SSH alias: `vulnclaw-onebox`
- Access path: SSH over Tailscale from local machine. Browser terminal is fallback only.

1. Invite/approve the new teammate in Tailscale and confirm their device is connected.
2. Set variables for the new Linux account and their provided public key:

```bash
NEW_LINUX_USER=<linux-user-for-new-teammate>
NEW_PUBLIC_KEY='ssh-ed25519 AAAA...REPLACE_WITH_REAL_PUBLIC_KEY... user@company.com'
```

3. Install the new public key for the target Linux user.

Important: do not run `mkdir -p ~/.ssh` as the operator account when onboarding someone else.
Always write to the new user's home directory.

```bash
sudo -u "$NEW_LINUX_USER" mkdir -p "/home/$NEW_LINUX_USER/.ssh"
sudo -u "$NEW_LINUX_USER" chmod 700 "/home/$NEW_LINUX_USER/.ssh"
sudo -u "$NEW_LINUX_USER" touch "/home/$NEW_LINUX_USER/.ssh/authorized_keys"
sudo -u "$NEW_LINUX_USER" chmod 600 "/home/$NEW_LINUX_USER/.ssh/authorized_keys"
```

4. Append the provided public key:

```bash
printf '%s\n' "$NEW_PUBLIC_KEY" | sudo -u "$NEW_LINUX_USER" tee -a "/home/$NEW_LINUX_USER/.ssh/authorized_keys" >/dev/null
```

5. Share the Linux username with the teammate.
6. Validate teammate access:

```bash
ssh vulnclaw-onebox
```
