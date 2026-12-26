#!/usr/bin/env bash
set -euo pipefail

list_arch() {
  local arch="$1"
  curl -fsSL "https://packages.perplexity.ai/deb/dists/stable/main/binary-${arch}/Packages" |
    sed -nE "s|^Filename:[[:space:]]*pool/main/p/perplexity/perplexity_(.+)_${arch}\\.deb\$|\1|p" |
    sort -u
}

comm -12 <(list_arch amd64) <(list_arch arm64) |
  sort -V |
  tail -n 1
