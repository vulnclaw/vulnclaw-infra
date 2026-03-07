#!/usr/bin/env bash
set -euo pipefail

KEY_NAME=""
EMAIL=""
TARGET_USER=""
TARGET_HOST=""
TARGET_PORT="22"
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
  --force                  Overwrite existing key files
  -h, --help               Show this help

Examples:
  ./scripts/setup_ssh_key.sh --key-name vulnclaw_onebox --email you@company.com
  ./scripts/setup_ssh_key.sh --key-name vulnclaw_onebox --email you@company.com \
    --target-user ubuntu --target-host personal.convictionaltrading.com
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
  echo
  echo "Installing public key on ${TARGET_USER}@${TARGET_HOST}:${TARGET_PORT}"

  if ! command -v ssh >/dev/null 2>&1; then
    echo "ssh client is required but not found." >&2
    exit 1
  fi

  PUB_KEY_CONTENT="$(cat "$PUB_PATH")"

  ssh -p "$TARGET_PORT" "$TARGET_USER@$TARGET_HOST" \
    "mkdir -p ~/.ssh && chmod 700 ~/.ssh && touch ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys && grep -qxF '$PUB_KEY_CONTENT' ~/.ssh/authorized_keys || echo '$PUB_KEY_CONTENT' >> ~/.ssh/authorized_keys"

  echo "Public key installed on target machine."
else
  echo
  echo "No target specified."
  echo "To install manually on a server:"
  echo "  cat $PUB_PATH | ssh <user>@<host> 'mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'"
fi

echo
echo "Done. Test login with:"
echo "  ssh -i $KEY_PATH <user>@<host>"
