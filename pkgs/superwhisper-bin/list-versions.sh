#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://api.github.com/repos/superultrainc/superwhisper-linux-releases/releases/latest |
  sed -nE 's/.*"tag_name"[[:space:]]*:[[:space:]]*"v?([^"]+)".*/\1/p'
