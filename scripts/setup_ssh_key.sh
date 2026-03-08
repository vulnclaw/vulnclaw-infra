#!/usr/bin/env bash
set -euo pipefail

KEY_NAME=""
EMAIL=""
TARGET_USER=""
TARGET_HOST=""
TARGET_PORT="22"
INSTALL_USER=""
FORCE="false"

usage() {
  cat <<'EOF'
Usage:
  setup_ssh_key.sh --key-name <name> --email <email> [options]

Required:
  --key-name <name>        Key filename under ~/.ssh (example: vulnclaw_onebox)
  --email <email>          Comment for the SSH key

Optional:
  --target-user <user>     Target machine user for key install
  --target-host <host>     Target machine host/IP for key install
  --target-port <port>     SSH port (default: 22)
  --install-user <user>    Linux user account that should receive the key
  --force                  Overwrite existing key files
  -h, --help               Show this help

Examples:
  ./scripts/setup_ssh_key.sh --key-name vulnclaw_onebox --email you@company.com
  ./scripts/setup_ssh_key.sh --key-name vulnclaw_onebox --email you@company.com \
    --target-user operator --target-host personal.convictionaltrading.com \
    --install-user newhire
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --key-name)
      KEY_NAME="${2:-}"
      shift 2
      ;;
    --email)
      EMAIL="${2:-}"
      shift 2
      ;;
    --target-user)
      TARGET_USER="${2:-}"
      shift 2
      ;;
    --target-host)
      TARGET_HOST="${2:-}"
      shift 2
      ;;
    --target-port)
      TARGET_PORT="${2:-}"
      shift 2
      ;;
    --install-user)
      INSTALL_USER="${2:-}"
      shift 2
      ;;
    --force)
      FORCE="true"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$KEY_NAME" || -z "$EMAIL" ]]; then
  echo "--key-name and --email are required." >&2
  usage
  exit 1
fi

if ! command -v ssh-keygen >/dev/null 2>&1; then
  echo "ssh-keygen is required but not found." >&2
  exit 1
fi

if [[ -n "$TARGET_USER" && -z "$TARGET_HOST" ]]; then
  echo "--target-host is required when --target-user is provided." >&2
  exit 1
fi

if [[ -z "$TARGET_USER" && -n "$TARGET_HOST" ]]; then
  echo "--target-user is required when --target-host is provided." >&2
  exit 1
fi

if [[ -n "$INSTALL_USER" && ( -z "$TARGET_USER" || -z "$TARGET_HOST" ) ]]; then
  echo "--target-user and --target-host are required when --install-user is provided." >&2
  exit 1
fi

KEY_DIR="$HOME/.ssh"
KEY_PATH="$KEY_DIR/$KEY_NAME"
PUB_PATH="$KEY_PATH.pub"

mkdir -p "$KEY_DIR"
chmod 700 "$KEY_DIR"

if [[ -f "$KEY_PATH" || -f "$PUB_PATH" ]]; then
  if [[ "$FORCE" != "true" ]]; then
    echo "Key already exists at $KEY_PATH (use --force to overwrite)." >&2
    exit 1
  fi
  rm -f "$KEY_PATH" "$PUB_PATH"
fi

echo "Generating new ed25519 key pair at $KEY_PATH"
ssh-keygen -t ed25519 -C "$EMAIL" -f "$KEY_PATH" -N ""
chmod 600 "$KEY_PATH"
chmod 644 "$PUB_PATH"

echo
echo "Public key ($PUB_PATH):"
cat "$PUB_PATH"

if [[ -n "$TARGET_USER" && -n "$TARGET_HOST" ]]; then
  if [[ -z "$INSTALL_USER" ]]; then
    INSTALL_USER="$TARGET_USER"
  fi

  echo
  echo "Installing public key on ${TARGET_USER}@${TARGET_HOST}:${TARGET_PORT} for Linux user ${INSTALL_USER}"

  if ! command -v ssh >/dev/null 2>&1; then
    echo "ssh client is required but not found." >&2
    exit 1
  fi

  PUB_KEY_CONTENT="$(cat "$PUB_PATH")"
  PUB_KEY_B64="$(printf '%s' "$PUB_KEY_CONTENT" | base64 | tr -d '\n')"

  ssh -p "$TARGET_PORT" "$TARGET_USER@$TARGET_HOST" "bash -s -- '$INSTALL_USER' '$PUB_KEY_B64'" <<'EOF'
set -euo pipefail

install_user="$1"
pub_key="$(printf '%s' "$2" | base64 --decode)"

if ! id "$install_user" >/dev/null 2>&1; then
  echo "Install user '$install_user' not found on target host." >&2
  exit 1
fi

home_dir="$(getent passwd "$install_user" | cut -d: -f6)"
if [[ -z "$home_dir" ]]; then
  echo "Unable to resolve home directory for '$install_user'." >&2
  exit 1
fi

if [[ "$USER" == "$install_user" ]]; then
  mkdir -p "$home_dir/.ssh"
  chmod 700 "$home_dir/.ssh"
  touch "$home_dir/.ssh/authorized_keys"
  chmod 600 "$home_dir/.ssh/authorized_keys"
  grep -qxF "$pub_key" "$home_dir/.ssh/authorized_keys" || echo "$pub_key" >> "$home_dir/.ssh/authorized_keys"
  exit 0
fi

if command -v sudo >/dev/null 2>&1; then
  sudo mkdir -p "$home_dir/.ssh"
  sudo chown "$install_user:$install_user" "$home_dir/.ssh"
  sudo chmod 700 "$home_dir/.ssh"
  sudo touch "$home_dir/.ssh/authorized_keys"
  sudo chown "$install_user:$install_user" "$home_dir/.ssh/authorized_keys"
  sudo chmod 600 "$home_dir/.ssh/authorized_keys"
  sudo grep -qxF "$pub_key" "$home_dir/.ssh/authorized_keys" || echo "$pub_key" | sudo tee -a "$home_dir/.ssh/authorized_keys" >/dev/null
  exit 0
fi

if [[ "$(id -u)" -eq 0 ]]; then
  mkdir -p "$home_dir/.ssh"
  chown "$install_user:$install_user" "$home_dir/.ssh"
  chmod 700 "$home_dir/.ssh"
  touch "$home_dir/.ssh/authorized_keys"
  chown "$install_user:$install_user" "$home_dir/.ssh/authorized_keys"
  chmod 600 "$home_dir/.ssh/authorized_keys"
  grep -qxF "$pub_key" "$home_dir/.ssh/authorized_keys" || echo "$pub_key" >> "$home_dir/.ssh/authorized_keys"
  exit 0
fi

echo "Cannot install key for '$install_user' as '$USER'. Use sudo/root or set --install-user to current user." >&2
exit 1
EOF

  echo "Public key installed on target machine."
else
  echo
  echo "No target specified."
  echo "To install manually on a server:"
  echo "  NEW_LINUX_USER=<new-linux-user>"
  echo "  cat $PUB_PATH | ssh <operator-user>@<host> \"sudo -u \$NEW_LINUX_USER mkdir -p /home/\$NEW_LINUX_USER/.ssh && sudo -u \$NEW_LINUX_USER chmod 700 /home/\$NEW_LINUX_USER/.ssh && sudo -u \$NEW_LINUX_USER tee -a /home/\$NEW_LINUX_USER/.ssh/authorized_keys >/dev/null && sudo -u \$NEW_LINUX_USER chmod 600 /home/\$NEW_LINUX_USER/.ssh/authorized_keys\""
fi

echo
echo "Done. Test login with:"
echo "  ssh -i $KEY_PATH <user>@<host>"
