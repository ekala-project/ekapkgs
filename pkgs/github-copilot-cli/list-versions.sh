#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://registry.npmjs.org/@github/copilot/latest |
  sed -nE 's/.*"version":"([^"]+)".*/\1/p'
