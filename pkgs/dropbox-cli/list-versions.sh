#!/usr/bin/env bash
set -euo pipefail

curl -fsSL https://linux.dropbox.com/packages/ |
  sed -nE 's/.*href="nautilus-dropbox-([0-9]{4}\.[0-9]{2}\.[0-9]{2})\.tar\.bz2".*/\1/p'
