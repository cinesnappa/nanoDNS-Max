#!/usr/bin/env bash
# Sends nanodns-max.elf to the ELF loader on your PS5.
# Usage: ./send-to-ps5.sh PS5_IP [PORT]
set -euo pipefail
ip="${1:-}"; port="${2:-9021}"
[ -n "$ip" ] || read -rp "PS5 IP address: " ip
cd "$(dirname "$0")"
if ! timeout 5 bash -c 'exec 3<>"/dev/tcp/$1/$2"; cat nanodns-max.elf >&3' _ "$ip" "$port"; then
  echo "Could not send to $ip:$port. Is the PS5 on and the ELF loader running?" >&2
  exit 1
fi
echo "Sent. Look for the 'NanoDNS Max v1.0' pop-up on the PS5."
