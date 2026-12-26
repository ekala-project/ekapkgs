#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://www.sublimetext.com/updates/4/stable_update_check |
  sed -nE 's/.*"latest_version"[[:space:]]*:[[:space:]]*([0-9]+).*/\1/p'
