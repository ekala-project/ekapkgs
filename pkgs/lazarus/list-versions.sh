#!/bin/sh
# Print Lazarus release versions: tags lazarus_X_Y[_Z] as X.Y[.Z]. The
# repository also carries main_X_99 development and t-* branch-point tags.
git ls-remote --tags --refs https://github.com/fpc/Lazarus.git 'lazarus_*' |
  while read -r _ ref; do
    echo "${ref#refs/tags/lazarus_}"
  done | tr _ .
