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

# CSV header
printf 'timestamp_utc,ip_address,hostname,os,cpu_model,cpu_cores,ram_total_gib,disk_total_gib,disk_free_gib,status\n' > "$TMP_CSV"

# 1. Collect local Ubuntu Server metrics
LINUX_HOST="$(hostname)"
LINUX_OS="$(awk -F= '/^PRETTY_NAME=/{gsub(/"/,"",$2); print $2; exit}' /etc/os-release)"
LINUX_CPU_MODEL="$(lscpu | awk -F: '/^Model name:/{gsub(/^[ \t]+/,"",$2); print $2; exit}')"
if [[ -z "$LINUX_CPU_MODEL" ]]; then
    LINUX_CPU_MODEL="$(awk -F: '/^model name/{gsub(/^[ \t]+/,"",$2); print $2; exit}' /proc/cpuinfo || echo "Unknown")"
fi
LINUX_CPU_CORES="$(lscpu | awk -F: '/^CPU\(s\):/{gsub(/^[ \t]+/,"",$2); print $2; exit}')"
LINUX_RAM_GIB="$(awk '/^MemTotal:/{printf "%.2f", $2/1048576}' /proc/meminfo)"
read -r LINUX_DISK_TOTAL LINUX_DISK_FREE < <(df -Pk / | awk 'NR==2 {printf "%.2f %.2f", $2/1048576, $4/1048576}')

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

# 2. Collect remote Windows metrics via PowerShell Get-CimInstance (-EncodedCommand avoids shell-quoting errors)
read -r -d '' PS_QUERY <<'EOF' || true
$ErrorActionPreference = 'Stop'
$inv = [System.Globalization.CultureInfo]::InvariantCulture
$os  = Get-CimInstance -ClassName Win32_OperatingSystem
$cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
$cs  = Get-CimInstance -ClassName Win32_ComputerSystem
$dsk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'"
$hostName = $env:COMPUTERNAME
$osName   = (("{0} {1}" -f $os.Caption.Trim(), $os.Version.Trim()) -replace '"', '""')
$cpuModel = (($cpu.Name -replace '\s+', ' ').Trim() -replace '"', '""')
$cpuCores = $cs.NumberOfLogicalProcessors
$ramGiB   = ([double]$cs.TotalPhysicalMemory / 1GB).ToString('F2', $inv)
$diskTot  = ([double]$dsk.Size / 1GB).ToString('F2', $inv)
$diskFree = ([double]$dsk.FreeSpace / 1GB).ToString('F2', $inv)
Write-Output ('"{0}","{1}","{2}",{3},{4},{5},{6}' -f $hostName, $osName, $cpuModel, $cpuCores, $ramGiB, $diskTot, $diskFree)
EOF

PS_ENCODED="$(printf '%s' "$PS_QUERY" | iconv -f UTF-8 -t UTF-16LE | base64 | tr -d '\r\n')"

SSH_OPTS=(
    -o BatchMode=yes
    -o ConnectTimeout=10
    -o StrictHostKeyChecking=accept-new
)
if [[ -n "$WIN_SSH_KEY" ]]; then
    SSH_OPTS+=(-i "$WIN_SSH_KEY")
fi

for HOST in $WIN_HOSTS; do
    if WIN_ROW="$(ssh "${SSH_OPTS[@]}" "${WIN_USER}@${HOST}" \
        "powershell.exe -NoProfile -NonInteractive -EncodedCommand ${PS_ENCODED}" 2>/dev/null | tr -d '\r' | tail -n 1)" \
        && [[ -n "$WIN_ROW" ]]; then
        printf '%s,%s,%s,OK\n' "$TIMESTAMP" "$HOST" "$WIN_ROW" >> "$TMP_CSV"
    else
        echo "[WARN] Failed to collect inventory from Windows node ${HOST}." >&2
        printf '%s,%s,"UNREACHABLE","N/A","N/A",0,0.00,0.00,0.00,UNREACHABLE\n' "$TIMESTAMP" "$HOST" >> "$TMP_CSV"
    fi
done

# Atomic replacement so partial files never overwrite evidence/inventory.csv
mv -f "$TMP_CSV" "$OUTPUT_CSV"
echo "[OK] Inventory written to $OUTPUT_CSV"