#!/usr/bin/env bash
set -euo pipefail

list_arch() {
  local arch="$1"
  curl -fsSL "https://apt.ladybird.org/dists/noble/main/binary-${arch}/Packages" |
    awk '
      /^Package:[[:space:]]*ladybird$/ { matched = 1; next }
      /^$/ { matched = 0; next }
      matched && /^Version:/ { sub(/~ubuntu.*$/, "", $2); print $2 }
    ' |
    sort -u
}

comm -12 <(list_arch amd64) <(list_arch arm64) |
  sort -V |
  tail -n 1
