{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  lld,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bear";
  version = "4.3.0";

  src = fetchFromGitHub {
    owner = "rizsotto";
    repo = "bear";
    tag = finalAttrs.version;
    hash = "sha256-leXyOLQ67rOSkXAShYQ3kTTkO0KFa56ooYJt5ChgKzo=";
  };

  cargoHash = "sha256-mEQpLErh1z7osAmH3WHZYwqSJNcFdNQVRFIMpFInVUw=";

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
