#!/usr/bin/env bash
# Tags alone omit the build timestamp and some releases have no Ubuntu 24.04 image.
set -euo pipefail

curl -fsSL 'https://api.github.com/repos/bambulab/BambuStudio/releases?per_page=100' |
  jq -er '
    .[] | select(.draft == false and .prerelease == false)
    | .tag_name as $tag
    | .assets[] | select(.state == "uploaded")
    | .name | capture("^BambuStudio_ubuntu24[.]04-(?<tag>v[0-9]+([.][0-9]+){3})-(?<stamp>[0-9]{14})[.]AppImage$")
    | select(.tag == $tag)
    | (.tag | ltrimstr("v")) + "-" + .stamp
  '
