{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  lld,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bear";
  version = "4.3.1";

  src = fetchFromGitHub {
    owner = "rizsotto";
    repo = "bear";
    tag = finalAttrs.version;
    hash = "sha256-UTs8urDKiSSgLji3wTZMIxlBZgbwZp6TPc4hQ3K2jso=";
  };

  cargoHash = "sha256-RKfnfzdFazDxmYHoLe0alJJFSaeQacTVRF1ObE66kjQ=";

  nativeBuildInputs = [ lld ];

  # Upstream's install script lays out bin/bear, libexec/bear/{bin,lib}, the
  # man page and (if generated) shell completions.
  installPhase = ''
    runHook preInstall

    releaseDir=target/${stdenv.hostPlatform.rust.cargoShortTarget}/$cargoBuildType
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    $releaseDir/generate-completions $releaseDir/completions
  ''
  + ''
    SRCDIR=$releaseDir PREFIX=$out sh scripts/install.sh

    runHook postInstall
  '';

  # Functional tests use loopback networking.
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Tool that generates a compilation database for clang tooling";
    mainProgram = "bear";
    homepage = "https://github.com/rizsotto/Bear";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
