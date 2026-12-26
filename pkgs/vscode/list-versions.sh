#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://update.code.visualstudio.com/api/update/linux-x64/stable/latest |
  sed -nE 's/.*"productVersion"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p'
