#!/usr/bin/env bash
set -euo pipefail

# Connect to a level of the OverTheWire "Bandit" game over SSH.
# Usage: ./bandit.sh <level>      (level is a whole number from 0 to 34)
# SSH asks for the password itself; no password is stored in this script.

host="bandit.labs.overthewire.org"
port=2220
max_level=34

if [[ $# -ne 1 ]]; then
    echo "Error: expected exactly one argument, got $#." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

level="$1"

if [[ ! "$level" =~ ^[0-9]+$ ]]; then
    echo "Error: '$level' is not a number. The level must be digits only." >&2
    echo "Usage: $0 <level>" >&2
    exit 1
fi

if (( 10#$level > max_level )); then
    echo "Error: level $level is out of range (0-$max_level)." >&2
    exit 1
fi

user="bandit$((10#$level))"

ssh "${user}@${host}" -p "$port"
