#!/usr/bin/env bash
set -euo pipefail

html=$(curl -fsSL https://lmstudio.ai/download)
printf '%s' "$html" |
  sed 's/\\"/"/g' |
  grep -oE '"linux":\{"x64":\{"version":"[0-9]+(\.[0-9]+)*","build":"[0-9]+"' |
  sed -E 's/.*"version":"([^"]+)","build":"([^"]+)"/\1-\2/' |
  awk 'NR == 1 { print }'
