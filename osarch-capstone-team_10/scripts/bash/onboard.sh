#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
    echo "Usage: $0 <username> <role: developers|designers|pm|sales|management> [--local-only]" >&2
    exit 1
fi

USERNAME="$1"
ROLE="$2"
LOCAL_ONLY=0
if [[ "${3:-}" == "--local-only" ]]; then
    LOCAL_ONLY=1
fi

if [[ ! "$USERNAME" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
    echo "Invalid username: $USERNAME" >&2
    exit 1
fi

case "$ROLE" in
    developers|designers|pm|sales|management) ;;
    *)
        echo "Invalid role: $ROLE" >&2
        exit 1
        ;;
esac

WIN_HOST="${WIN_HOST:-192.168.1.146}"
WIN_USER="${WIN_USER:-Admin}"
WIN_SSH_KEY="${WIN_SSH_KEY:-}"
WIN_SCRIPT_PATH="${WIN_SCRIPT_PATH:-C:/capstone/scripts/powershell/onboard.ps1}"
BASE_DIR="/srv/pixelsteppe/staff"
USER_DIR="${BASE_DIR}/${USERNAME}"

SUDO=""
if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    SUDO="sudo"
fi

if ! getent group "$ROLE" >/dev/null 2>&1; then
    $SUDO groupadd "$ROLE"
    echo "[LNX] Created group '$ROLE'."
else
    echo "[LNX] Group '$ROLE' already exists."
fi

if ! id "$USERNAME" >/dev/null 2>&1; then
    $SUDO useradd -m -s /bin/bash -g "$ROLE" "$USERNAME"
    echo "[LNX] Created user '$USERNAME'."
else
    echo "[LNX] User '$USERNAME' already exists."
fi

if [[ "$ROLE" == "developers" ]]; then
    if ! getent group git >/dev/null 2>&1; then
        $SUDO groupadd git
    fi
    if ! id -nG "$USERNAME" | grep -qw git; then
        $SUDO usermod -aG git "$USERNAME"
        echo "[LNX] Added '$USERNAME' to 'git' group."
    fi
fi

$SUDO mkdir -p "$USER_DIR"
$SUDO chown "${USERNAME}:${ROLE}" "$USER_DIR"
$SUDO chmod 0750 "$USER_DIR"
echo "[LNX] Verified workspace '$USER_DIR'."

if [[ "$LOCAL_ONLY" -eq 0 ]]; then
    SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new)
    [[ -n "$WIN_SSH_KEY" ]] && SSH_OPTS+=(-i "$WIN_SSH_KEY")
    ssh "${SSH_OPTS[@]}" "${WIN_USER}@${WIN_HOST}" \
        "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"${WIN_SCRIPT_PATH}\" -Username \"${USERNAME}\" -Role \"${ROLE}\" -LocalOnly"
    echo "[SYNC] Triggered Windows onboarding for '${USERNAME}' on ${WIN_HOST}."
fi
