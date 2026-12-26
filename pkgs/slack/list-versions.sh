#!/usr/bin/env bash
set -euo pipefail

curl -fsSL 'https://slack.com/api/desktop.latestRelease?arch=x64&variant=deb' |
  sed -nE 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/p'
