#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://downloads.1password.com/linux/debian/amd64/dists/stable/main/binary-amd64/Packages |
  awk '
    /^Package:[[:space:]]*1password$/ { matched = 1; next }
    /^$/ { matched = 0; next }
    matched && /^Version:/ { print $2 }
  ' |
  sort -V |
  tail -n 1
