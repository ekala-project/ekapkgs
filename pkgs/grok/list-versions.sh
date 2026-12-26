#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://storage.googleapis.com/grok-build-public-artifacts/cli/unified/latest | tr -d '[:space:]'
echo
