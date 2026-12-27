#!/usr/bin/env bash
set -euo pipefail

# Runtime overrides (adjust defaults if your usernames/paths differ)
WIN_HOST="${WIN_HOST:-192.168.1.146}"
WIN_USER="${WIN_USER:-Admin}"
WIN_SCRIPT="${WIN_SCRIPT:-C:\\capstone\\scripts\\powershell\\onboard.ps1}"
WIN_SSH_KEY="${WIN_SSH_KEY:-}"
DEFAULT_PASS="${ONBOARD_DEFAULT_PASS:-PixelSteppe!2026}"
STAFF_ROOT="${STAFF_ROOT:-/srv/pixelsteppe/staff}"

usage() {
    cat <<'EOF'
Usage:
  ./onboard.sh <username> <role> [password] [--local-only] [--password-b64 <base64>]

Roles:
  developers | designers | pm | sales | management

Environment overrides:
  WIN_HOST, WIN_USER, WIN_SCRIPT, WIN_SSH_KEY, ONBOARD_DEFAULT_PASS
EOF
    exit 1
}

run_priv() {
    if [[ "${EUID}" -eq 0 ]]; then
        "$@"
    else
        sudo "$@"
    fi
}

LOCAL_ONLY=false
PASS_B64_INPUT=""
POSITIONAL=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --local-only)
            LOCAL_ONLY=true
            shift
            ;;
        --password-b64)
            [[ $# -ge 2 ]] || usage
            PASS_B64_INPUT="$2"
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            POSITIONAL+=("$1")
            shift
            ;;
    esac
done

[[ ${#POSITIONAL[@]} -ge 2 && ${#POSITIONAL[@]} -le 3 ]] || usage

USERNAME="${POSITIONAL[0]}"
ROLE="${POSITIONAL[1]}"
RAW_PASSWORD="${POSITIONAL[2]:-}"

# Validate username (<= 20 chars so Windows New-LocalUser also accepts it)
if [[ ! "$USERNAME" =~ ^[a-z][a-z0-9._-]{1,19}$ ]]; then
    echo "[ERROR] Invalid username '$USERNAME'. Use 2-20 chars: start with a-z, then a-z0-9._-" >&2
    exit 1
fi

# Validate Pixel Steppe Studio role
case "$ROLE" in
    developers|designers|pm|sales|management) ;;
    *)
        echo "[ERROR] Invalid role '$ROLE'. Allowed: developers, designers, pm, sales, management." >&2
        exit 1
        ;;
esac

# Resolve plain password and Base64 handoff value
if [[ -n "$PASS_B64_INPUT" ]]; then
    PASSWORD="$(printf '%s' "$PASS_B64_INPUT" | base64 -d)"
    PASS_B64="$PASS_B64_INPUT"
elif [[ -n "$RAW_PASSWORD" ]]; then
    PASSWORD="$RAW_PASSWORD"
    PASS_B64="$(printf '%s' "$PASSWORD" | base64 | tr -d '\r\n')"
else
    PASSWORD="$DEFAULT_PASS"
    PASS_B64="$(printf '%s' "$PASSWORD" | base64 | tr -d '\r\n')"
fi

# 1. Ensure role group exists (idempotent)
if ! getent group "$ROLE" >/dev/null 2>&1; then
    run_priv groupadd "$ROLE"
    echo "[LINUX] Created group '$ROLE'."
else
    echo "[LINUX] Group '$ROLE' already exists."
fi

# 2. Ensure 'git' group exists for developers (Variant 2 internal Git server)
if [[ "$ROLE" == "developers" ]]; then
    if ! getent group git >/dev/null 2>&1; then
        run_priv groupadd git
        echo "[LINUX] Created group 'git'."
    fi
fi

# 3. Ensure user exists; set password ONLY on initial creation (idempotent)
if ! id -u "$USERNAME" >/dev/null 2>&1; then
    run_priv useradd -m -s /bin/bash -g "$ROLE" "$USERNAME"
    printf '%s:%s\n' "$USERNAME" "$PASSWORD" | run_priv chpasswd
    echo "[LINUX] Created user '$USERNAME' with primary group '$ROLE'."
else
    echo "[LINUX] User '$USERNAME' already exists (password unchanged)."
    if ! id -nG "$USERNAME" | grep -qw "$ROLE"; then
        run_priv usermod -aG "$ROLE" "$USERNAME"
        echo "[LINUX] Added '$USERNAME' to group '$ROLE'."
    fi
fi

# 4. Grant developers membership in the 'git' group
if [[ "$ROLE" == "developers" ]]; then
    if ! id -nG "$USERNAME" | grep -qw "git"; then
        run_priv usermod -aG git "$USERNAME"
        echo "[LINUX] Added '$USERNAME' to group 'git'."
    else
        echo "[LINUX] User '$USERNAME' is already in group 'git'."
    fi
fi

# 5. Create employee workspace directory with least-privilege permissions (0750)
USER_DIR="${STAFF_ROOT}/${USERNAME}"
run_priv mkdir -p "$STAFF_ROOT"
run_priv chmod 0755 "$STAFF_ROOT"
run_priv mkdir -p "$USER_DIR"
run_priv chown "${USERNAME}:${ROLE}" "$USER_DIR"
run_priv chmod 0750 "$USER_DIR"
echo "[LINUX] Verified folder '$USER_DIR' (${USERNAME}:${ROLE}, mode 0750)."

# 6. Trigger Windows node unless --local-only guard is set
if [[ "$LOCAL_ONLY" == false ]]; then
    echo "[LINUX] Syncing employee '$USERNAME' to Windows node (${WIN_HOST})..."
    SSH_OPTS=(
        -o BatchMode=yes
        -o ConnectTimeout=10
        -o StrictHostKeyChecking=accept-new
    )
    if [[ -n "$WIN_SSH_KEY" ]]; then
        SSH_OPTS+=(-i "$WIN_SSH_KEY")
    fi

    ssh "${SSH_OPTS[@]}" "${WIN_USER}@${WIN_HOST}" \
        "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File \"${WIN_SCRIPT}\" -Username \"${USERNAME}\" -Role \"${ROLE}\" -PasswordBase64 \"${PASS_B64}\" -LocalOnly"
    echo "[OK] Dual-node onboarding complete for '$USERNAME' ($ROLE)."
fi