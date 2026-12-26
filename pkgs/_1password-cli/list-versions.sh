#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://app-updates.agilebits.com/check/1/0/CLI2/en/0 |
  sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p'
