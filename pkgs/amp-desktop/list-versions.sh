#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://static.ampcode.com/linux/dists/stable/main/binary-amd64/Packages |
  awk '
    /^Package:[[:space:]]*amp-desktop$/ { matched = 1; next }
    /^$/ { matched = 0; next }
    matched && /^Version:/ { print $2 }
  ' |
  sort -V |
  tail -n 1
