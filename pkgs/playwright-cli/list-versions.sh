#!/usr/bin/env bash
set -euo pipefail
curl -fsSL https://registry.npmjs.org/@playwright/cli/latest | jq -er '.version'
