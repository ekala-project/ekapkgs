#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://anoma.ly/release/hex/desktop/stable.json |
  sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p' |
  awk 'NR == 1 { print }'
