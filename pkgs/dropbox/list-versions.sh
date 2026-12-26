#!/usr/bin/env bash
set -euo pipefail

curl -fsSI -o /dev/null -w '%{redirect_url}\n' 'https://www.dropbox.com/download?plat=lnx.x86_64' |
  sed -nE 's|.*dropbox-lnx\.x86_64-([0-9]+\.[0-9]+\.[0-9]+)\.tar\.gz.*|\1|p'
