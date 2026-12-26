#!/usr/bin/env bash
set -euo pipefail

list_arch() {
  local arch="$1"
  curl -fsSL "https://repo.nordvpn.com/deb/nordvpn/debian/dists/stable/main/binary-${arch}/Packages" |
    awk '
      /^Package:[[:space:]]*nordvpn$/ { matched = 1; next }
      /^$/ { matched = 0; next }
      matched && /^Version:/ { print $2 }
    ' |
    sort -u
}

comm -12 <(list_arch amd64) <(list_arch arm64) |
  sort -V |
  tail -n 1
