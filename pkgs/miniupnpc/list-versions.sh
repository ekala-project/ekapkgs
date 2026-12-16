#!/usr/bin/env bash
# The miniupnp monorepo tags each component separately (miniupnpc_2_3_5,
# miniupnpd_2_3_11, minissdpd_1_6_0, ...); list only miniupnpc's versions.
set -euo pipefail

git ls-remote --tags --refs https://github.com/miniupnp/miniupnp.git 'miniupnpc_*' |
  sed -nE 's|.*refs/tags/miniupnpc_([0-9]+(_[0-9]+)*)$|\1|p' |
  tr _ .
