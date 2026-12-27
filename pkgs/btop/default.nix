{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  removeReferencesTo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "btop";
  version = "1.4.8";

  src = fetchFromGitHub {
    owner = "aristocratos";
    repo = "btop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NujxQ6d8K+cRlwPfcoJk9XC0GDeh6Omx8x+WkCbxTcs=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  installFlags = [ "PREFIX=$(out)" ];

  cmakeEntries = {
    BTOP_LTO = !stdenv.hostPlatform.isDarwin;
    BTOP_STATIC = stdenv.hostPlatform.isStatic;
    BTOP_FORTIFY = !stdenv.hostPlatform.isStatic;
  };

  hardeningDisable = lib.optionals stdenv.hostPlatform.isStatic [ "fortify" ];

  postInstall = ''
    ${removeReferencesTo}/bin/remove-references-to -t ${stdenv.cc.cc} $(readlink -f $out/bin/btop)
  '';

  meta = {
    description = "Monitor of resources";
    homepage = "https://github.com/aristocratos/btop";
    changelog = "https://github.com/aristocratos/btop/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "btop";
  };
})
