#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://static.devin.ai/cli/current/manifest.json |
  sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p'
