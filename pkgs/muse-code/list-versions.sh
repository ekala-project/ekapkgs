#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://api.meta.ai/muse-code/channels/muse-stable |
  sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p'
