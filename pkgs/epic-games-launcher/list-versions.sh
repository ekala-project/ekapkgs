#!/usr/bin/env bash
set -euo pipefail

# Keep the build identifier. Epic uses it in the versioned asset URL.
location=$(curl -fsSI -o /dev/null -w '%{redirect_url}' \
  https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncher-x86_64.deb)
[[ $location =~ /Builds/EGLv2/([0-9]+\.[0-9]+\.[0-9]+)%2[Bb](g[[:xdigit:]]+)/Linux/EpicGamesLauncher-x86_64\.deb(\?|$) ]]
printf '%s+%s\n' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
