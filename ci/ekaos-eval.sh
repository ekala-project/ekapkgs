#!/usr/bin/env bash
# Fails if the minimal EkaOS installer ISO does not evaluate.
#
# ci/eval.sh only probes packages, and ci/module-lists.sh only checks that
# module list entries exist. Instantiating the ISO evaluates the whole module
# set (every module in module-list.nix is loaded) plus the system closure,
# image builder and bootloader, so a broken option or module surfaces here.
#
# Aliases are disabled and evaluation warnings are errors, as in ci/eval.sh.

set -euo pipefail

cd "$(dirname "$0")/.."

stderr="$(mktemp)"
trap 'rm -f "$stderr"' EXIT

if ! drv="$(nix-instantiate ekaos/configurations/iso-minimal.nix \
  --arg pkgs 'import ./. { system = "x86_64-linux"; config.aliases.nixpkgs = false; }' \
  --show-trace 2>"$stderr")"; then
  cat "$stderr" >&2
  exit 1
fi

# nix-instantiate always warns about the missing --add-root; ignore only that.
if grep -vF "you did not specify '--add-root'" "$stderr" | grep -qE '^(evaluation )?warning:'; then
  cat "$stderr" >&2
  echo
  echo "Evaluation emitted the warnings above; fix them or the job stays red."
  exit 1
fi

echo "Minimal EkaOS ISO evaluates: $drv"
