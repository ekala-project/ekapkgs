#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://downloads.claude.ai/claude-code-releases/latest | tr -d '[:space:]'
echo
