#!/usr/bin/env bash
set -euo pipefail

# The landing page omits the build number. The full version is in the
# control archive at the beginning of each Debian package.
header=$(mktemp)
trap 'rm -f "$header"' EXIT

version() {
  curl -fsSL --range 0-65535 --max-filesize 65536 \
    "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_${1}.deb" -o "$header"
  ar p "$header" control.tar.xz | tar -xJO ./control |
    sed -nE 's/^Version: ([0-9]+(\.[0-9]+){3})$/\1/p'
}

x64=$(version x86_64)
arm64=$(version arm64)
[[ -n $x64 && $x64 == "$arm64" ]]
echo "$x64"
