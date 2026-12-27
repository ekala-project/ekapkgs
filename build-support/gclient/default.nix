# The checked-in WebRTC DEPS manifests only need the unpacker, not the
# Python tooling for generating manifests.
{
  lib,
  buildPackages,
  fetchFromGitiles,
  fetchFromGitHub,
  makeSetupHook,
  writeText,
}:
let
  fetchers = { inherit fetchFromGitiles fetchFromGitHub; };
in
{
  importGclientDeps =
    file:
    let
      entries = lib.mapAttrs (_: dep: {
        path = fetchers.${dep.fetcher} dep.args;
      }) (lib.importJSON file);
      manifest = writeText "gclient-manifest.json" (builtins.toJSON entries);
    in
    entries
    // {
      inherit manifest;
      __toString = _: manifest;
    };

  gclientUnpackHook = makeSetupHook {
    name = "gclient-unpack-hook";
    substitutions.jq = lib.getExe buildPackages.jq;
    meta.license = lib.licenses.mit;
  } ./gclient-unpack-hook.sh;
}
