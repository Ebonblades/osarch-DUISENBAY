#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

OUTPUT_CSV="${OUTPUT_CSV:-${REPO_ROOT}/evidence/inventory.csv}"
LINUX_IP="${LINUX_IP:-192.168.1.119}"
WIN_HOSTS="${WIN_HOSTS:-192.168.1.146}"
WIN_USER="${WIN_USER:-Admin}"
WIN_SSH_KEY="${WIN_SSH_KEY:-}"

TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

csv_escape() {
    local val="${1//\"/\"\"}"
    printf '"%s"' "$val"
}

mkdir -p "$(dirname "$OUTPUT_CSV")"
TMP_CSV="$(mktemp "${OUTPUT_CSV}.XXXXXX")"
trap 'rm -f "${TMP_CSV:-}"' EXIT

printf 'timestamp_utc,ip_address,hostname,os,cpu_model,cpu_cores,ram_total_gib,disk_total_gib,disk_free_gib,status\n' > "$TMP_CSV"

# 1. Local Linux inventory
LINUX_HOST="$(hostname)"
LINUX_OS="$(awk -F= '/^PRETTY_NAME=/{gsub(/"/,"",$2); print $2; exit}' /etc/os-release 2>/dev/null || echo "Linux")"
LINUX_CPU_MODEL="$(lscpu 2>/dev/null | awk -F: '/^Model name:/{gsub(/^[ \t]+/,"",$2); print $2; exit}' || true)"
if [[ -z "${LINUX_CPU_MODEL:-}" ]]; then
    LINUX_CPU_MODEL="$(awk -F: '/^model name/{gsub(/^[ \t]+/,"",$2); print $2; exit}' /proc/cpuinfo 2>/dev/null || echo "Unknown")"
fi
LINUX_CPU_CORES="$(lscpu 2>/dev/null | awk -F: '/^CPU\(s\):/{gsub(/^[ \t]+/,"",$2); print $2; exit}' || nproc)"
LINUX_RAM_GIB="$(awk '/^MemTotal:/{printf "%.2f", $2/1048576}' /proc/meminfo)"
LINUX_DISK_TOTAL="$(df -Pk / | awk 'NR==2 {printf "%.2f", $2/1048576}')"
LINUX_DISK_FREE="$(df -Pk / | awk 'NR==2 {printf "%.2f", $4/1048576}')"

printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,OK\n' \
    "$TIMESTAMP" \
    "$LINUX_IP" \
    "$(csv_escape "$LINUX_HOST")" \
    "$(csv_escape "$LINUX_OS")" \
    "$(csv_escape "$LINUX_CPU_MODEL")" \
    "$LINUX_CPU_CORES" \
    "$LINUX_RAM_GIB" \
    "$LINUX_DISK_TOTAL" \
    "$LINUX_DISK_FREE" >> "$TMP_CSV"

# 2. Remote Windows inventory via OpenSSH + PowerShell CIM
PS_CMD='$i=[Globalization.CultureInfo]::InvariantCulture;$o=Get-CimInstance Win32_OperatingSystem;$c=Get-CimInstance Win32_Processor|Select-Object -First 1;$s=Get-CimInstance Win32_ComputerSystem;$d=Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='\''C:'\''";"{0}|{1}|{2}|{3}|{4}|{5}|{6}" -f $env:COMPUTERNAME,($o.Caption+" "+$o.Version),($c.Name -replace "\s+"," ").Trim(),$s.NumberOfLogicalProcessors,(([double]$s.TotalPhysicalMemory/1GB).ToString("F2",$i)),(([double]$d.Size/1GB).ToString("F2",$i)),(([double]$d.FreeSpace/1GB).ToString("F2",$i))'

SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new)
[[ -n "$WIN_SSH_KEY" ]] && SSH_OPTS+=(-i "$WIN_SSH_KEY")

PS_B64=""
if command -v iconv >/dev/null 2>&1 && command -v base64 >/dev/null 2>&1; then
    PS_B64="$(printf '%s' "$PS_CMD" | iconv -f UTF-8 -t UTF-16LE | base64 | tr -d '\r\n')"
fi

for HOST in $WIN_HOSTS; do
    WIN_LINE=""
    if [[ -n "$PS_B64" ]]; then
        WIN_LINE="$(ssh "${SSH_OPTS[@]}" "${WIN_USER}@${HOST}" \
            "powershell.exe -NoProfile -NonInteractive -EncodedCommand ${PS_B64}" 2>/dev/null | tr -d '\r' | tail -n 1 || true)"
    fi

    if [[ -n "$WIN_LINE" && "$WIN_LINE" == *"|"* ]]; then
        IFS='|' read -r W_HOST W_OS W_CPU W_CORES W_RAM W_DTOT W_DFREE <<< "$WIN_LINE"
        printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,OK\n' \
            "$TIMESTAMP" "$HOST" \
            "$(csv_escape "$W_HOST")" "$(csv_escape "$W_OS")" "$(csv_escape "$W_CPU")" \
            "$W_CORES" "$W_RAM" "$W_DTOT" "$W_DFREE" >> "$TMP_CSV"
    else
        echo "[WARN] Failed to collect inventory from Windows node ${HOST}." >&2
        printf '%s,%s,"UNREACHABLE","N/A","N/A",0,0.00,0.00,0.00,UNREACHABLE\n' "$TIMESTAMP" "$HOST" >> "$TMP_CSV"
    fi
done

mv -f "$TMP_CSV" "$OUTPUT_CSV"
echo "[OK] Inventory written to $OUTPUT_CSV"
