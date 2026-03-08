#!/usr/bin/env bash
set -euo pipefail

KEY_NAME=""
EMAIL=""
FORCE="false"

usage() {
  cat <<'EOF'
Usage:
  setup_ssh_key.sh --key-name <name> --email <email> [--force]

Required:
  --key-name <name>        Key filename under ~/.ssh (example: vulnclaw_onebox)
  --email <email>          Comment for the SSH key

Optional:
  --force                  Overwrite existing key files
  -h, --help               Show this help

Examples:
  ./scripts/setup_ssh_key.sh --key-name vulnclaw_onebox --email you@company.com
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

echo
echo "Share ONLY the public key above with the team. Do not share your private key."
