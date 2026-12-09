{
  lib,
  clangStdenv,
  fetchFromGitHub,
  cmake,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "libdispatch";
  version = "6.4.3";

  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-corelibs-libdispatch";
    tag = "swift-${finalAttrs.version}-RELEASE";
    name = "swift-corelibs-libdispatch-${finalAttrs.version}-src";
    hash = "sha256-JdzCl3+H1rwRRvEksMS/kAduidWpGYND4iYGdWG96Bo=";
  };

  outputs = [
    "out"
    "dev"
    "man"
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  # Tags are swift-X.Y.Z-RELEASE; skip snapshot and branch tags
  passthru.ekapkgs-update.version-regex = "^swift-([0-9]+\\.[0-9]+(?:\\.[0-9]+)?)-RELEASE$";

  meta = {
    description = "Grand Central Dispatch";
    homepage = "https://github.com/swiftlang/swift-corelibs-libdispatch";
    platforms = lib.platforms.linux;
    license = lib.licenses.asl20;
  };
})
