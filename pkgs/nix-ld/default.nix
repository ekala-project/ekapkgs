{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
}:

let
  libDir =
    if
      builtins.elem stdenv.hostPlatform.system [
        "x86_64-linux"
        "mips64-linux"
        "powerpc64le-linux"
      ]
    then
      "/lib64"
    else
      "/lib";
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nix-ld";
  version = "2.0.7";

  src = fetchFromGitHub {
    owner = "nix-community";
    repo = "nix-ld";
    tag = finalAttrs.version;
    hash = "sha256-1X4XlIo9iAvCHLK3kOhJ7iLvN2Ym7O8ln3XDDxmesaM=";
  };

  cargoHash = "sha256-sALalBTD49aIXTn7x1Qw4MgbxAojxrkUh6nU4lH9i9k=";

  hardeningDisable = [ "stackprotector" ];

  env = {
    NIX_SYSTEM = stdenv.hostPlatform.system;
    # nix-ld is a freestanding binary and uses unstable features
    RUSTC_BOOTSTRAP = "1";
  };

  preCheck = ''
    export NIX_LD=${stdenv.cc.bintools.dynamicLinker}
  '';

  postInstall = ''
    mkdir -p $out/libexec $out/nix-support
    ln -s $out/bin/nix-ld $out/libexec/nix-ld
    echo "${finalAttrs.passthru.ldPath}" > $out/nix-support/ldpath
  '';

  passthru = {
    # Where the system dynamic linker is expected; the module points it at nix-ld
    ldPath = "${libDir}/${baseNameOf stdenv.cc.bintools.dynamicLinker}";
  };

  meta = {
    description = "Run unpatched dynamic binaries on NixOS-like systems";
    homepage = "https://github.com/nix-community/nix-ld";
    license = lib.licenses.mit;
    mainProgram = "nix-ld";
    platforms = lib.platforms.linux;
  };
})
