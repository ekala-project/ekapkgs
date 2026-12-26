#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://packages.microsoft.com/repos/edge/dists/stable/main/binary-amd64/Packages |
  awk '
    /^Package:[[:space:]]*microsoft-edge-stable$/ { matched = 1; next }
    /^$/ { matched = 0; next }
    matched && /^Version:/ { print $2 }
  ' |
  sort -V |
  tail -n 1
