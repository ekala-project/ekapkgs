#!/usr/bin/env bash
set -euo pipefail

html=$(curl -fsSL https://antigravity.google/download/)
printf '%s' "$html" |
  grep -oE 'https://storage\.googleapis\.com/antigravity-public/antigravity-hub/[0-9]+(\.[0-9]+)+-[0-9]+/linux-x64/Antigravity\.tar\.gz' |
  sed -E 's|.*/antigravity-hub/([^/]+)/linux-x64/.*|\1|' |
  awk 'NR == 1 { print }'
