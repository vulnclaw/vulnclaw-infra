# vulnclaw-infra

Infrastructure and operational scripts for VulnClaw.

## SSH key setup helper

Use `scripts/setup_ssh_key.sh` to:

1. generate a new dedicated SSH key pair on your local machine
2. print the public key for manual install
3. optionally install the public key on a target server via SSH

This script installs only the **public key** on the target machine. Never copy your private key to a server.

## Usage

Create a key only:

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_dev \
  --email "you@company.com"
```

Create a key and install to a server:

```bash
./scripts/setup_ssh_key.sh \
  --key-name vulnclaw_dev \
  --email "you@company.com" \
  --target-user ubuntu \
  --target-host 203.0.113.10
```

Optional flags:

- `--target-port 22` for non-default SSH port
- `--force` to overwrite an existing key file

## What the script does on target machine

- creates `~/.ssh` if needed (mode `700`)
- appends the public key to `~/.ssh/authorized_keys` if missing
- sets `authorized_keys` mode to `600`

## Recommended next steps

After confirming key login works, harden SSH on the server:

- `PasswordAuthentication no`
- `PermitRootLogin no`
- restart SSH service after validation (`sshd -t` first)
