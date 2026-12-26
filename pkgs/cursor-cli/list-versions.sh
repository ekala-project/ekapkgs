#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://cursor.com/install |
  sed -nE 's|.*https://downloads\.cursor\.com/lab/([0-9]{4}\.[0-9]{2}\.[0-9]{2}-[a-f0-9]+)/.*|\1|p' |
  head -n 1
