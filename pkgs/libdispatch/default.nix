{
  lib,
  clangStdenv,
  fetchFromGitHub,
  cmake,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "libdispatch";
  version = "6.4.4";

  src = fetchFromGitHub {
    owner = "apple";
    repo = "swift-corelibs-libdispatch";
    tag = "swift-${finalAttrs.version}-RELEASE";
    name = "swift-corelibs-libdispatch-${finalAttrs.version}-src";
    hash = "sha256-PMm98aW2yJsUDysZ0CJFRyZ8/UZ5uJ14UytQ9KNBUeE=";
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

  # clang 23 -Wunused-but-set-global under the project's -Werror
  env.NIX_CFLAGS_COMPILE = "-Wno-error=unused-but-set-global";

  # Tags are swift-X.Y.Z-RELEASE; skip snapshot and branch tags
  passthru.ekapkgs-update.version-regex = "^swift-([0-9]+\\.[0-9]+(?:\\.[0-9]+)?)-RELEASE$";

  meta = {
    description = "Grand Central Dispatch";
    homepage = "https://github.com/swiftlang/swift-corelibs-libdispatch";
    platforms = lib.platforms.linux;
    license = lib.licenses.asl20;
  };
})
