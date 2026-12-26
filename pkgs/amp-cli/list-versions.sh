#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://static.ampcode.com/cli/cli-version.txt | tr -d '[:space:]'
echo
