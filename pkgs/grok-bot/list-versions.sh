#!/usr/bin/env bash
set -euo pipefail

fetch_feed() {
  local arch="$1"
  local json version commit
  json=$(curl -fsSL "https://api2.cursor.sh/updates/api/update/linux-${arch}/sand/0.0.0/00000000-0000-0000-0000-000000000000/stable")
  version=$(printf '%s' "$json" | sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p')
  commit=$(printf '%s' "$json" | sed -nE 's|.*grokbot/stable/([0-9a-f]{40})/.*|\1|p')
  if [[ -z "$version" || -z "$commit" ]]; then
    return 1
  fi
  printf '%s-%s\n' "$version" "$commit"
}

x64=$(fetch_feed x64)
arm64=$(fetch_feed arm64)

if [[ "$x64" == "$arm64" ]]; then
  printf '%s\n' "$x64"
fi
